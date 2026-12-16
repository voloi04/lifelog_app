import '../../models/study_model.dart';

/// Toàn bộ từ vựng tiếng Đức trình độ **A1 (Goethe-Zertifikat A1 / Start Deutsch 1)**
/// gồm 7 chủ đề nền tảng (~154 từ cốt lõi), đầy đủ mạo từ `der/die/das`, số nhiều / chia động từ,
/// phiên âm, nhiều nghĩa tiếng Việt, giải thích chuẩn A1 & ví dụ thực tế.
const List<GermanVocabWord> kGermanVocabA1 = <GermanVocabWord>[
  // ===========================================================================
  // 1. CHÀO HỎI & GIAO TIẾP (a1_greetings) — 22 từ
  // ===========================================================================
  GermanVocabWord(
    id: 'de_a1_greet_01',
    topicId: 'a1_greetings',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Hallo',
    wordType: StudyWordType.phrase,
    phonetic: '/haˈloː/',
    meanings: ['Xin chào (thân mật)', 'Chào bạn'],
    explanation:
        'Thuộc chuẩn A1. Lời chào phổ biến nhất dùng cả ngày với bạn bè, người quen hoặc đồng nghiệp thân thiết.',
    examples: [
      StudyExampleSentence(
        sentence: 'Hallo Anna, wie geht es dir?',
        translation: 'Chào Anna, bạn khỏe không?',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_greet_02',
    topicId: 'a1_greetings',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Guten Morgen',
    wordType: StudyWordType.phrase,
    phonetic: '/ˈɡuːtn̩ ˈmɔʁɡn̩/',
    meanings: ['Chào buổi sáng'],
    explanation:
        'Thuộc chuẩn A1. Lời chào lịch sự dùng từ sáng sớm đến khoảng 11 giờ trưa. "Guten" chia ở Akkusativ vì viết tắt của "Ich wünsche Ihnen einen guten Morgen".',
    examples: [
      StudyExampleSentence(
        sentence: 'Guten Morgen, Herr Müller!',
        translation: 'Chào buổi sáng, ông Müller!',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_greet_03',
    topicId: 'a1_greetings',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Guten Tag',
    wordType: StudyWordType.phrase,
    phonetic: '/ˈɡuːtn̩ taːk/',
    meanings: ['Xin chào (lịch sự ban ngày)'],
    explanation:
        'Thuộc chuẩn A1. Lời chào trang trọng chuẩn nhất tại Đức từ 11 giờ đến khoảng 18 giờ khi gặp người lạ, khách hàng hoặc thầy cô.',
    examples: [
      StudyExampleSentence(
        sentence: 'Guten Tag, kann ich Ihnen helfen?',
        translation: 'Xin chào, tôi có thể giúp gì cho ông/bà?',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_greet_04',
    topicId: 'a1_greetings',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Auf Wiedersehen',
    wordType: StudyWordType.phrase,
    phonetic: '/aʊ̯f ˈviːdɐˌzeːən/',
    meanings: ['Tạm biệt (trang trọng)', 'Hẹn gặp lại'],
    explanation:
        'Thuộc chuẩn A1. Dùng khi tạm biệt lịch sự trực tiếp (gặp mặt). Khi nói chuyện qua điện thoại người Đức đổi thành "Auf Wiederhören".',
    examples: [
      StudyExampleSentence(
        sentence: 'Vielen Dank und auf Wiedersehen!',
        translation: 'Cảm ơn rất nhiều và hẹn gặp lại!',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_greet_05',
    topicId: 'a1_greetings',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Tschüss',
    wordType: StudyWordType.phrase,
    phonetic: '/tʃʏs/',
    meanings: ['Tạm biệt (thân mật)', 'Bye'],
    explanation:
        'Thuộc chuẩn A1. Lời tạm biệt tự nhiên nhất trong đời sống hằng ngày giữa bạn bè, gia đình và đồng nghiệp.',
    examples: [
      StudyExampleSentence(
        sentence: 'Tschüss, bis morgen!',
        translation: 'Tạm biệt nhé, hẹn gặp ngày mai!',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_greet_06',
    topicId: 'a1_greetings',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Entschuldigung',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Entschuldigungen',
    phonetic: '/ɛntˈʃʊldɪɡʊŋ/',
    meanings: ['Xin lỗi', 'Cho tôi hỏi nhờ', 'Lời xin lỗi'],
    explanation:
        'Thuộc chuẩn A1. Danh từ đuôi "-ung" LUÔN mang giống cái (die). Trong giao tiếp đứng một mình để xin lỗi hoặc thu hút sự chú ý lịch sự.',
    examples: [
      StudyExampleSentence(
        sentence: 'Entschuldigung, wo ist der Bahnhof?',
        translation: 'Xin lỗi cho hỏi, nhà ga ở đâu ạ?',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_greet_07',
    topicId: 'a1_greetings',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Bitte',
    wordType: StudyWordType.phrase,
    phonetic: '/ˈbɪtə/',
    meanings: ['Làm ơn', 'Không có gì (đáp lại Danke)', 'Xin mời'],
    explanation:
        'Thuộc chuẩn A1. Từ đa năng quan trọng bậc nhất tiếng Đức: dùng để nhờ vả lịch sự, đưa đồ cho ai đó hoặc đáp lại lời cảm ơn.',
    examples: [
      StudyExampleSentence(
        sentence: 'Einen Kaffee, bitte!',
        translation: 'Cho tôi một ly cà phê, làm ơn!',
      ),
      StudyExampleSentence(
        sentence: 'Danke schön! – Bitte schön!',
        translation: 'Cảm ơn nhiều! – Không có gì đâu!',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_greet_08',
    topicId: 'a1_greetings',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Danke',
    wordType: StudyWordType.phrase,
    phonetic: '/ˈdaŋkə/',
    meanings: ['Cảm ơn'],
    explanation:
        'Thuộc chuẩn A1. Có thể nhấn mạnh hơn bằng "Vielen Dank" (Cảm ơn rất nhiều) hoặc "Danke sehr / Danke schön".',
    examples: [
      StudyExampleSentence(
        sentence: 'Danke für deine Hilfe!',
        translation: 'Cảm ơn vì sự giúp đỡ của bạn!',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_greet_09',
    topicId: 'a1_greetings',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Name',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Namen',
    phonetic: '/ˈnaːmə/',
    meanings: ['Tên', 'Họ và tên'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống đực (der) nhóm N-Deklination (ở Akkusativ/Dativ thành "den/dem Namen"). Phân biệt Vorname (tên) và Nachname (họ).',
    examples: [
      StudyExampleSentence(
        sentence: 'Wie ist Ihr Name, bitte?',
        translation: 'Xin hỏi tên ông/bà là gì ạ?',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_greet_10',
    topicId: 'a1_greetings',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Sprache',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Sprachen',
    phonetic: '/ˈʃpʁaːxə/',
    meanings: ['Ngôn ngữ', 'Tiếng nói'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống cái (die), số nhiều thêm "-n" (die Sprachen). Hay gặp trong "Fremdsprache" (ngoại ngữ) và "Muttersprache" (tiếng mẹ đẻ).',
    examples: [
      StudyExampleSentence(
        sentence: 'Welche Sprachen sprichst du?',
        translation: 'Bạn nói được những ngôn ngữ nào?',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_greet_11',
    topicId: 'a1_greetings',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Gespräch',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Gespräche',
    phonetic: '/ɡəˈʃpʁɛːç/',
    meanings: ['Cuộc trò chuyện', 'Cuộc hội thoại'],
    explanation:
        'Thuộc chuẩn A1–A2. Danh từ bắt đầu bằng tiền tố "Ge-" thường mang giống trung (das). Dùng với động từ "ein Gespräch führen" (trò chuyện).',
    examples: [
      StudyExampleSentence(
        sentence: 'Danke für das nette Gespräch.',
        translation: 'Cảm ơn vì cuộc trò chuyện dễ chịu này.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_greet_12',
    topicId: 'a1_greetings',
    cefrLevel: GermanCefrLevel.a1,
    word: 'heißen',
    wordType: StudyWordType.verb,
    grammarForm: 'heißt · hat geheißen',
    phonetic: '/ˈhaɪ̯sn̩/',
    meanings: ['Tên là', 'Có nghĩa là'],
    explanation:
        'Thuộc chuẩn A1. Động từ có đuôi "-ß" nên ngôi "du" chỉ thêm "-t" (du heißt), không thêm "-st".',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich heiße Minh und komme aus Vietnam.',
        translation: 'Tôi tên là Minh và đến từ Việt Nam.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_greet_13',
    topicId: 'a1_greetings',
    cefrLevel: GermanCefrLevel.a1,
    word: 'kommen',
    wordType: StudyWordType.verb,
    grammarForm: 'kommt · ist gekommen',
    phonetic: '/ˈkɔmən/',
    meanings: ['Đến', 'Đến từ (kommen aus)'],
    explanation:
        'Thuộc chuẩn A1. Động từ chỉ sự di chuyển nên thì Perfekt chia với trợ động từ "sein" (ist gekommen). Dùng "aus + Dativ" khi nói quê quán.',
    examples: [
      StudyExampleSentence(
        sentence: 'Woher kommst du? – Ich komme aus Hanoi.',
        translation: 'Bạn đến từ đâu? – Tôi đến từ Hà Nội.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_greet_14',
    topicId: 'a1_greetings',
    cefrLevel: GermanCefrLevel.a1,
    word: 'wohnen',
    wordType: StudyWordType.verb,
    grammarForm: 'wohnt · hat gewohnt',
    phonetic: '/ˈvoːnən/',
    meanings: ['Sống tại', 'Cư trú ở'],
    explanation:
        'Thuộc chuẩn A1. Động từ có quy tắc hoàn toàn, luôn đi cùng giới từ "in + Dativ" để chỉ nơi ở (chỗ ở cụ thể). Khác với "leben" (sinh sống nói chung).',
    examples: [
      StudyExampleSentence(
        sentence: 'Wir wohnen seit zwei Jahren in Berlin.',
        translation: 'Chúng tôi sống ở Berlin được hai năm rồi.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_greet_15',
    topicId: 'a1_greetings',
    cefrLevel: GermanCefrLevel.a1,
    word: 'sprechen',
    wordType: StudyWordType.verb,
    grammarForm: 'spricht · hat gesprochen',
    phonetic: '/ˈʃpʁɛçn̩/',
    meanings: ['Nói', 'Nói chuyện', 'Giao tiếp bằng ngôn ngữ'],
    explanation:
        'Thuộc chuẩn A1. Động từ bất quy tắc đổi nguyên âm e → i ở ngôi du/er/sie/es (du sprichst, er spricht). Cấu trúc: sprechen mit + Dativ (nói chuyện với ai).',
    examples: [
      StudyExampleSentence(
        sentence: 'Sie spricht sehr gut Deutsch und Englisch.',
        translation: 'Cô ấy nói tiếng Đức và tiếng Anh rất giỏi.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_greet_16',
    topicId: 'a1_greetings',
    cefrLevel: GermanCefrLevel.a1,
    word: 'verstehen',
    wordType: StudyWordType.verb,
    grammarForm: 'versteht · hat verstanden',
    phonetic: '/fɛɐ̯ˈʃteːən/',
    meanings: ['Hiểu', 'Nắm được ý'],
    explanation:
        'Thuộc chuẩn A1. Tiền tố "ver-" không tách nên ở Perfekt KHÔNG thêm "ge-" (hat verstanden). Rất hữu ích trong lớp học: "Ich verstehe das nicht".',
    examples: [
      StudyExampleSentence(
        sentence: 'Entschuldigung, ich verstehe das Wort nicht.',
        translation: 'Xin lỗi, tôi không hiểu từ này.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_greet_17',
    topicId: 'a1_greetings',
    cefrLevel: GermanCefrLevel.a1,
    word: 'fragen',
    wordType: StudyWordType.verb,
    grammarForm: 'fragt · hat gefragt',
    phonetic: '/ˈfʁaːɡn̩/',
    meanings: ['Hỏi', 'Thăm hỏi'],
    explanation:
        'Thuộc chuẩn A1. Động từ có quy tắc, tân ngữ chỉ người đứng ở Akkusativ (jemanden fragen). Danh từ tương ứng là "die Frage" (câu hỏi).',
    examples: [
      StudyExampleSentence(
        sentence: 'Darf ich dich etwas fragen?',
        translation: 'Tôi có thể hỏi bạn một chuyện được không?',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_greet_18',
    topicId: 'a1_greetings',
    cefrLevel: GermanCefrLevel.a1,
    word: 'antworten',
    wordType: StudyWordType.verb,
    grammarForm: 'antwortet · hat geantwortet',
    phonetic: '/ˈantvɔʁtn̩/',
    meanings: ['Trả lời', 'Hồi âm'],
    explanation:
        'Thuộc chuẩn A1. Gốc kết thúc bằng "-t" nên thêm "-e-" khi chia (du antwortest, er antwortet). Đi với Dativ khi chỉ người (jemandem antworten).',
    examples: [
      StudyExampleSentence(
        sentence: 'Bitte antworte mir bis heute Abend.',
        translation: 'Làm ơn trả lời tôi trước tối nay nhé.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_greet_19',
    topicId: 'a1_greetings',
    cefrLevel: GermanCefrLevel.a1,
    word: 'helfen',
    wordType: StudyWordType.verb,
    grammarForm: 'hilft · hat geholfen',
    phonetic: '/ˈhɛlfn̩/',
    meanings: ['Giúp đỡ', 'Hỗ trợ'],
    explanation:
        'Thuộc chuẩn A1. Đổi nguyên âm e → i (du hilfst, er hilft) và LUÔN đi với Dativ (mir, dir, Ihnen) — lỗi hay sai nhất của người mới học!',
    examples: [
      StudyExampleSentence(
        sentence: 'Kannst du mir bitte kurz helfen?',
        translation: 'Bạn có thể giúp tôi một chút được không?',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_greet_20',
    topicId: 'a1_greetings',
    cefrLevel: GermanCefrLevel.a1,
    word: 'brauchen',
    wordType: StudyWordType.verb,
    grammarForm: 'braucht · hat gebraucht',
    phonetic: '/ˈbʁaʊ̯xn̩/',
    meanings: ['Cần', 'Cần đến'],
    explanation:
        'Thuộc chuẩn A1. Luôn đi với tân ngữ ở Akkusativ (einen Stift, deine Hilfe).',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich brauche mehr Zeit zum Lernen.',
        translation: 'Tôi cần thêm thời gian để học.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_greet_21',
    topicId: 'a1_greetings',
    cefrLevel: GermanCefrLevel.a1,
    word: 'wissen',
    wordType: StudyWordType.verb,
    grammarForm: 'weiß · hat gewusst',
    phonetic: '/ˈvɪsn̩/',
    meanings: ['Biết (thông tin, sự thật)'],
    explanation:
        'Thuộc chuẩn A1. Chia đặc biệt: ich weiß, du weißt, er/sie/es weiß. Khác với "kennen" (quen biết người/nơi chốn).',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich weiß leider nicht, wann der Bus kommt.',
        translation: 'Tiếc quá, tôi không biết khi nào xe buýt đến.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_greet_22',
    topicId: 'a1_greetings',
    cefrLevel: GermanCefrLevel.a1,
    word: 'gern',
    wordType: StudyWordType.adverb,
    grammarForm: 'lieber · am liebsten',
    phonetic: '/ɡɛʁn/',
    meanings: ['Thích (làm gì)', 'Rất sẵn lòng'],
    explanation:
        'Thuộc chuẩn A1. Người Đức dùng trạng từ "gern/gerne" sau động từ để diễn tả sở thích (thay vì chỉ dùng "mögen"). So sánh hơn là "lieber".',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich lerne sehr gern Deutsch.',
        translation: 'Tôi rất thích học tiếng Đức.',
      ),
    ],
  ),

  // ===========================================================================
  // 2. GIA ĐÌNH & CON NGƯỜI (a1_family) — 22 từ
  // ===========================================================================
  GermanVocabWord(
    id: 'de_a1_fam_01',
    topicId: 'a1_family',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Familie',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Familien',
    phonetic: '/faˈmiːli̯ə/',
    meanings: ['Gia đình'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống cái (die), trọng âm rơi vào âm tiết thứ 2 ("mi"). Đi với động từ số ít khi nói về một gia đình.',
    examples: [
      StudyExampleSentence(
        sentence: 'Meine Familie wohnt in Süddeutschland.',
        translation: 'Gia đình tôi sống ở miền Nam nước Đức.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_fam_02',
    topicId: 'a1_family',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Mutter',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Mütter',
    phonetic: '/ˈmʊtɐ/',
    meanings: ['Mẹ', 'Má'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống cái (die), số nhiều đổi nguyên âm u → ü (die Mütter). Gọi thân mật trong nhà là "Mama".',
    examples: [
      StudyExampleSentence(
        sentence: 'Meine Mutter kocht am liebsten Suppe.',
        translation: 'Mẹ tôi thích nấu súp nhất.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_fam_03',
    topicId: 'a1_family',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Vater',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Väter',
    phonetic: '/ˈfaːtɐ/',
    meanings: ['Bố', 'Cha'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống đực (der), số nhiều đổi a → ä (die Väter). Chữ "V" đầu từ đọc là /f/ như chữ "ph".',
    examples: [
      StudyExampleSentence(
        sentence: 'Mein Vater arbeitet als Ingenieur.',
        translation: 'Bố tôi làm nghề kỹ sư.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_fam_04',
    topicId: 'a1_family',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Eltern',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Plural (chỉ có số nhiều)',
    phonetic: '/ˈɛltɐn/',
    meanings: ['Bố mẹ', 'Phụ huynh'],
    explanation:
        'Thuộc chuẩn A1. LUÔN ở dạng số nhiều (die Eltern) nên động từ chia số nhiều (Meine Eltern sind...).',
    examples: [
      StudyExampleSentence(
        sentence: 'Am Wochenende besuche ich meine Eltern.',
        translation: 'Cuối tuần tôi về thăm bố mẹ.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_fam_05',
    topicId: 'a1_family',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Kind',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Kinder',
    phonetic: '/kɪnt/',
    meanings: ['Đứa trẻ', 'Con cái'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống trung (das), số nhiều thêm "-er" (die Kinder). Chữ "d" cuối từ đọc vô thanh thành /t/.',
    examples: [
      StudyExampleSentence(
        sentence: 'Die Kinder spielen fröhlich im Park.',
        translation: 'Lũ trẻ đang chơi đùa vui vẻ trong công viên.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_fam_06',
    topicId: 'a1_family',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Sohn',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Söhne',
    phonetic: '/zoːn/',
    meanings: ['Con trai'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống đực (der), chữ "h" kéo dài nguyên âm o, số nhiều đổi thành "die Söhne".',
    examples: [
      StudyExampleSentence(
        sentence: 'Ihr Sohn geht schon in die Schule.',
        translation: 'Con trai của cô ấy đã đi học rồi.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_fam_07',
    topicId: 'a1_family',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Tochter',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Töchter',
    phonetic: '/ˈtɔxtɐ/',
    meanings: ['Con gái'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống cái (die), số nhiều thêm dấu Umlaut "die Töchter".',
    examples: [
      StudyExampleSentence(
        sentence: 'Unsere Tochter lernt Klavier.',
        translation: 'Con gái chúng tôi đang học đàn piano.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_fam_08',
    topicId: 'a1_family',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Bruder',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Brüder',
    phonetic: '/ˈbʁuːdɐ/',
    meanings: ['Anh trai', 'Em trai'],
    explanation:
        'Thuộc chuẩn A1. Tiếng Đức không phân biệt anh/em trai riêng biệt; dùng "der ältere Bruder" (anh) và "der jüngere Bruder" (em).',
    examples: [
      StudyExampleSentence(
        sentence: 'Mein jüngerer Bruder studiert Informatik.',
        translation: 'Em trai tôi đang học đại học ngành Công nghệ thông tin.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_fam_09',
    topicId: 'a1_family',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Schwester',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Schwestern',
    phonetic: '/ˈʃvɛstɐ/',
    meanings: ['Chị gái', 'Em gái'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống cái (die), số nhiều thêm "-n". Từ chỉ chung cả anh chị em ruột là "die Geschwister".',
    examples: [
      StudyExampleSentence(
        sentence: 'Hast du Geschwister? – Ja, eine Schwester.',
        translation: 'Bạn có anh chị em không? – Có, một người chị/em gái.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_fam_10',
    topicId: 'a1_family',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Großeltern',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Plural',
    phonetic: '/ˈɡʁoːsˌʔɛltɐn/',
    meanings: ['Ông bà (nội/ngoại)'],
    explanation:
        'Thuộc chuẩn A1. Ghép từ "groß" + "Eltern", luôn dùng số nhiều. Từng người là "der Großvater / Opa" (ông) và "die Großmutter / Oma" (bà).',
    examples: [
      StudyExampleSentence(
        sentence: 'Meine Großeltern leben auf dem Land.',
        translation: 'Ông bà tôi sống ở vùng quê.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_fam_11',
    topicId: 'a1_family',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Freund',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Freunde',
    phonetic: '/fʁɔɪ̯nt/',
    meanings: ['Bạn (nam)', 'Bạn trai (mein Freund)'],
    explanation:
        'Thuộc chuẩn A1. Chú ý sắc thái rất quan trọng: "mein Freund" thường có nghĩa là "bạn trai (người yêu)", còn bạn bè bình thường nói "ein Freund von mir".',
    examples: [
      StudyExampleSentence(
        sentence: 'Ein Freund von mir wohnt in München.',
        translation: 'Một người bạn của tôi sống ở Munich.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_fam_12',
    topicId: 'a1_family',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Freundin',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Freundinnen',
    phonetic: '/ˈfʁɔɪ̯ndɪn/',
    meanings: ['Bạn (nữ)', 'Bạn gái (meine Freundin)'],
    explanation:
        'Thuộc chuẩn A1. Hậu tố "-in" tạo danh từ chỉ nữ giới và luôn mang giống cái (die), số nhiều gấp đôi "n" thành "-innen".',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich treffe heute meine beste Freundin.',
        translation: 'Hôm nay tôi đi gặp cô bạn thân nhất của mình.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_fam_13',
    topicId: 'a1_family',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Mann',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Männer',
    phonetic: '/man/',
    meanings: ['Người đàn ông', 'Chồng (mein Mann)'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống đực (der), số nhiều "die Männer". Dùng "Ehemann" khi muốn nhấn mạnh trang trọng "người chồng".',
    examples: [
      StudyExampleSentence(
        sentence: 'Der Mann dort drüben ist unser Lehrer.',
        translation: 'Người đàn ông ở đằng kia là thầy giáo của chúng tôi.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_fam_14',
    topicId: 'a1_family',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Frau',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Frauen',
    phonetic: '/fʁaʊ̯/',
    meanings: ['Người phụ nữ', 'Vợ (meine Frau)', 'Bà / Cô (danh xưng)'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống cái (die). Khi dùng làm danh xưng lịch sự đứng trước họ: "Frau Schmidt" (cô/bà Schmidt).',
    examples: [
      StudyExampleSentence(
        sentence: 'Frau Weber kommt heute etwas später.',
        translation: 'Cô Weber hôm nay đến muộn hơn một chút.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_fam_15',
    topicId: 'a1_family',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Nachbar',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Nachbarn',
    phonetic: '/ˈnaxbaːɐ̯/',
    meanings: ['Hàng xóm (nam)'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống đực (der), dạng nữ là "die Nachbarin". Thuộc nhóm N-Deklination (den/dem Nachbarn).',
    examples: [
      StudyExampleSentence(
        sentence: 'Unsere Nachbarn sind sehr hilfsbereit.',
        translation: 'Hàng xóm của chúng tôi rất hay giúp đỡ.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_fam_16',
    topicId: 'a1_family',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Kollege',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Kollegen',
    phonetic: '/kɔˈleːɡə/',
    meanings: ['Đồng nghiệp (nam)'],
    explanation:
        'Thuộc chuẩn A1–A2. Danh từ giống đực (der), dạng nữ là "die Kollegin". Rất hay dùng khi nói về công việc văn phòng.',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich gehe mit meinem Kollegen essen.',
        translation: 'Tôi đi ăn cùng đồng nghiệp của mình.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_fam_17',
    topicId: 'a1_family',
    cefrLevel: GermanCefrLevel.a1,
    word: 'jung',
    wordType: StudyWordType.adjective,
    grammarForm: 'jünger · am jüngsten',
    phonetic: '/jʊŋ/',
    meanings: ['Trẻ', 'Trẻ tuổi'],
    explanation:
        'Thuộc chuẩn A1. Tính từ cơ bản, trái nghĩa với "alt". Khi so sánh hơn/nhất thêm dấu Umlaut (jünger).',
    examples: [
      StudyExampleSentence(
        sentence: 'Sie ist noch sehr jung, aber schon sehr klug.',
        translation: 'Cô ấy còn rất trẻ nhưng đã rất thông minh.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_fam_18',
    topicId: 'a1_family',
    cefrLevel: GermanCefrLevel.a1,
    word: 'alt',
    wordType: StudyWordType.adjective,
    grammarForm: 'älter · am ältesten',
    phonetic: '/alt/',
    meanings: ['Già', 'Cũ', 'Bao nhiêu tuổi (Wie alt...?)'],
    explanation:
        'Thuộc chuẩn A1. Dùng trong mẫu câu hỏi tuổi chuẩn nhất: "Wie alt bist du?" – "Ich bin 22 Jahre alt."',
    examples: [
      StudyExampleSentence(
        sentence: 'Wie alt ist dein Großvater?',
        translation: 'Ông của bạn bao nhiêu tuổi rồi?',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_fam_19',
    topicId: 'a1_family',
    cefrLevel: GermanCefrLevel.a1,
    word: 'freundlich',
    wordType: StudyWordType.adjective,
    grammarForm: 'freundlicher · am freundlichsten',
    phonetic: '/ˈfʁɔɪ̯ntlɪç/',
    meanings: ['Thân thiện', 'Tử tế', 'Hòa nhã'],
    explanation:
        'Thuộc chuẩn A1. Tính từ đuôi "-lich" cực phổ biến. Trái nghĩa là "unfreundlich" (thiếu thân thiện).',
    examples: [
      StudyExampleSentence(
        sentence: 'Die Verkäuferin war wirklich sehr freundlich.',
        translation: 'Chị nhân viên bán hàng thật sự rất thân thiện.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_fam_20',
    topicId: 'a1_family',
    cefrLevel: GermanCefrLevel.a1,
    word: 'nett',
    wordType: StudyWordType.adjective,
    grammarForm: 'netter · am nettesten',
    phonetic: '/nɛt/',
    meanings: ['Dễ thương', 'Tốt bụng', 'Dễ mến'],
    explanation:
        'Thuộc chuẩn A1. Dùng cực nhiều trong hội thoại hằng ngày để khen người khác dễ mến hoặc hành động tử tế ("Das ist sehr nett von dir").',
    examples: [
      StudyExampleSentence(
        sentence: 'Das ist wirklich sehr nett von Ihnen!',
        translation: 'Ông/bà thật sự quá tốt bụng!',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_fam_21',
    topicId: 'a1_family',
    cefrLevel: GermanCefrLevel.a1,
    word: 'verheiratet',
    wordType: StudyWordType.adjective,
    phonetic: '/fɛɐ̯ˈhaɪ̯ʁaːtət/',
    meanings: ['Đã kết hôn', 'Có gia đình'],
    explanation:
        'Thuộc chuẩn A1. Bắt buộc xuất hiện trong phần điền biểu mẫu (Formular) thi Goethe A1 ở mục "Familienstand" (Tình trạng hôn nhân).',
    examples: [
      StudyExampleSentence(
        sentence: 'Sind Sie verheiratet oder ledig?',
        translation: 'Ông/bà đã kết hôn hay còn độc thân?',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_fam_22',
    topicId: 'a1_family',
    cefrLevel: GermanCefrLevel.a1,
    word: 'ledig',
    wordType: StudyWordType.adjective,
    phonetic: '/ˈleːdɪç/',
    meanings: ['Độc thân (chưa kết hôn)'],
    explanation:
        'Thuộc chuẩn A1. Thuật ngữ hành chính chuẩn trên giấy tờ/biểu mẫu Đức; trong giao tiếp đời thường có thể dùng "Single".',
    examples: [
      StudyExampleSentence(
        sentence: 'Mein Bruder ist noch ledig.',
        translation: 'Anh trai tôi vẫn còn độc thân.',
      ),
    ],
  ),

  // ===========================================================================
  // 3. THỜI GIAN, GIỜ GIẤC & LỊCH (a1_time) — 22 từ
  // ===========================================================================
  GermanVocabWord(
    id: 'de_a1_time_01',
    topicId: 'a1_time',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Zeit',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Zeiten',
    phonetic: '/tsaɪ̯t/',
    meanings: ['Thời gian', 'Thời điểm'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống cái (die). Cụm kinh điển: "Ich habe keine Zeit" (Tôi không có thời gian).',
    examples: [
      StudyExampleSentence(
        sentence: 'Hast du heute Nachmittag ein bisschen Zeit?',
        translation: 'Chiều nay bạn có chút thời gian không?',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_time_02',
    topicId: 'a1_time',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Uhr',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Uhren',
    phonetic: '/uːɐ̯/',
    meanings: ['Đồng hồ', 'Giờ (mốc giờ trên đồng hồ)'],
    explanation:
        'Thuộc chuẩn A1. Phân biệt rõ với "die Stunde": "Uhr" là mốc giờ (um 8 Uhr = lúc 8 giờ) hoặc cái đồng hồ; "Stunde" là khoảng thời gian 60 phút.',
    examples: [
      StudyExampleSentence(
        sentence: 'Der Unterricht beginnt um neun Uhr.',
        translation: 'Tiết học bắt đầu lúc chín giờ.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_time_03',
    topicId: 'a1_time',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Stunde',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Stunden',
    phonetic: '/ˈʃtʊndə/',
    meanings: ['Tiếng đồng hồ (khoảng thời gian)', 'Tiết học'],
    explanation:
        'Thuộc chuẩn A1. Dùng để đo độ dài thời gian (zwei Stunden = 2 tiếng) chứ KHÔNG dùng để báo mốc giờ.',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich lerne jeden Tag eine Stunde Deutsch.',
        translation: 'Mỗi ngày tôi học tiếng Đức một tiếng.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_time_04',
    topicId: 'a1_time',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Minute',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Minuten',
    phonetic: '/miˈnuːtə/',
    meanings: ['Phút'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống cái (die), số nhiều thêm "-n". Hay dùng trong "in fünf Minuten" (trong 5 phút nữa).',
    examples: [
      StudyExampleSentence(
        sentence: 'Der Zug kommt in zehn Minuten.',
        translation: 'Chuyến tàu sẽ đến trong mười phút nữa.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_time_05',
    topicId: 'a1_time',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Tag',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Tage',
    phonetic: '/taːk/',
    meanings: ['Ngày', 'Ban ngày'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống đực (der). Tất cả các ngày trong tuần (Montag...Sonntag) cũng đều mang giống đực (der)!',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich wünsche dir einen schönen Tag!',
        translation: 'Chúc bạn một ngày tốt lành!',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_time_06',
    topicId: 'a1_time',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Woche',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Wochen',
    phonetic: '/ˈvɔxə/',
    meanings: ['Tuần lễ'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống cái (die). Cụm thông dụng: "nächste Woche" (tuần sau), "letzte Woche" (tuần trước).',
    examples: [
      StudyExampleSentence(
        sentence: 'Nächste Woche habe ich eine Prüfung.',
        translation: 'Tuần sau tôi có một kỳ thi.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_time_07',
    topicId: 'a1_time',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Monat',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Monate',
    phonetic: '/ˈmoːnat/',
    meanings: ['Tháng'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống đực (der). Mẹo nhớ: cả 12 tháng trong năm (Januar đến Dezember) đều mang mạo từ "der"!',
    examples: [
      StudyExampleSentence(
        sentence: 'Ein Jahr hat zwölf Monate.',
        translation: 'Một năm có mười hai tháng.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_time_08',
    topicId: 'a1_time',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Jahr',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Jahre',
    phonetic: '/jaːɐ̯/',
    meanings: ['Năm'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống trung (das), số nhiều "die Jahre" (trong Dativ số nhiều là "vor zwei Jahren").',
    examples: [
      StudyExampleSentence(
        sentence: 'Dieses Jahr möchte ich nach Deutschland reisen.',
        translation: 'Năm nay tôi muốn đi du lịch sang Đức.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_time_09',
    topicId: 'a1_time',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Morgen',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Morgen',
    phonetic: '/ˈmɔʁɡn̩/',
    meanings: ['Buổi sáng'],
    explanation:
        'Thuộc chuẩn A1. Viết hoa là danh từ "der Morgen" (buổi sáng — dùng "am Morgen"); viết thường "morgen" là trạng từ "ngày mai".',
    examples: [
      StudyExampleSentence(
        sentence: 'Am Morgen trinke ich immer einen Kaffee.',
        translation: 'Vào buổi sáng tôi luôn uống một ly cà phê.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_time_10',
    topicId: 'a1_time',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Abend',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Abende',
    phonetic: '/ˈaːbn̩t/',
    meanings: ['Buổi tối'],
    explanation:
        'Thuộc chuẩn A1. Các buổi trong ngày trừ "die Nacht" đều mang giống đực: der Morgen, der Mittag, der Nachmittag, der Abend.',
    examples: [
      StudyExampleSentence(
        sentence: 'Heute Abend kochen wir zusammen.',
        translation: 'Tối nay chúng tôi sẽ nấu ăn cùng nhau.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_time_11',
    topicId: 'a1_time',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Nacht',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Nächte',
    phonetic: '/naxt/',
    meanings: ['Ban đêm', 'Đêm'],
    explanation:
        'Thuộc chuẩn A1. Ngoại lệ duy nhất trong các buổi mang giống cái (die) và đi với giới từ "in der Nacht" (khác với "am Morgen/Abend").',
    examples: [
      StudyExampleSentence(
        sentence: 'Gute Nacht und schlaf gut!',
        translation: 'Chúc ngủ ngon nhé!',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_time_12',
    topicId: 'a1_time',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Wochenende',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Wochenenden',
    phonetic: '/ˈvɔxn̩ˌʔɛndə/',
    meanings: ['Cuối tuần'],
    explanation:
        'Thuộc chuẩn A1. Danh từ ghép từ "Woche" + "das Ende" → lấy giống theo từ cuối cùng (das). Đi với "am Wochenende".',
    examples: [
      StudyExampleSentence(
        sentence: 'Was machst du am Wochenende?',
        translation: 'Cuối tuần bạn làm gì?',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_time_13',
    topicId: 'a1_time',
    cefrLevel: GermanCefrLevel.a1,
    word: 'heute',
    wordType: StudyWordType.adverb,
    phonetic: '/ˈhɔɪ̯tə/',
    meanings: ['Hôm nay'],
    explanation:
        'Thuộc chuẩn A1. Trạng từ chỉ thời gian cốt lõi. Nếu đứng đầu câu, động từ phải đứng ngay vị trí số 2 (Heute gehe ich...).',
    examples: [
      StudyExampleSentence(
        sentence: 'Heute ist das Wetter wunderbar.',
        translation: 'Hôm nay thời tiết thật tuyệt vời.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_time_14',
    topicId: 'a1_time',
    cefrLevel: GermanCefrLevel.a1,
    word: 'morgen',
    wordType: StudyWordType.adverb,
    phonetic: '/ˈmɔʁɡn̩/',
    meanings: ['Ngày mai'],
    explanation:
        'Thuộc chuẩn A1. Viết thường là trạng từ "ngày mai". Nếu muốn nói "sáng mai" người Đức nói "morgen früh" hoặc "morgen Vormittag".',
    examples: [
      StudyExampleSentence(
        sentence: 'Morgen fahren wir ans Meer.',
        translation: 'Ngày mai chúng tôi đi biển.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_time_15',
    topicId: 'a1_time',
    cefrLevel: GermanCefrLevel.a1,
    word: 'gestern',
    wordType: StudyWordType.adverb,
    phonetic: '/ˈɡɛstɐn/',
    meanings: ['Hôm qua'],
    explanation:
        'Thuộc chuẩn A1. Thường đi kèm thì quá khứ hoàn thành (Perfekt) hoặc Präteritum của sein/haben.',
    examples: [
      StudyExampleSentence(
        sentence: 'Gestern war ich im Kino.',
        translation: 'Hôm qua tôi đã đi xem phim ở rạp.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_time_16',
    topicId: 'a1_time',
    cefrLevel: GermanCefrLevel.a1,
    word: 'jetzt',
    wordType: StudyWordType.adverb,
    phonetic: '/jɛtst/',
    meanings: ['Bây giờ', 'Hiện tại'],
    explanation:
        'Thuộc chuẩn A1. Dùng để nhấn mạnh thời điểm đang diễn ra ngay lúc này. Cụm quen thuộc: "Bis jetzt" (Cho đến bây giờ).',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich muss jetzt leider gehen.',
        translation: 'Tiếc quá, bây giờ tôi phải đi rồi.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_time_17',
    topicId: 'a1_time',
    cefrLevel: GermanCefrLevel.a1,
    word: 'immer',
    wordType: StudyWordType.adverb,
    phonetic: '/ˈɪmɐ/',
    meanings: ['Luôn luôn', 'Lúc nào cũng'],
    explanation:
        'Thuộc chuẩn A1. Trạng từ tần suất 100%, trái nghĩa với "nie" (không bao giờ).',
    examples: [
      StudyExampleSentence(
        sentence: 'Sie kommt immer pünktlich zur Arbeit.',
        translation: 'Cô ấy luôn đi làm đúng giờ.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_time_18',
    topicId: 'a1_time',
    cefrLevel: GermanCefrLevel.a1,
    word: 'oft',
    wordType: StudyWordType.adverb,
    grammarForm: 'öfter · am häufigsten',
    phonetic: '/ɔft/',
    meanings: ['Thường xuyên', 'Hay'],
    explanation:
        'Thuộc chuẩn A1. Dùng với câu hỏi tần suất "Wie oft...?" (Bao lâu một lần?).',
    examples: [
      StudyExampleSentence(
        sentence: 'Wir gehen oft zusammen spazieren.',
        translation: 'Chúng tôi thường đi dạo cùng nhau.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_time_19',
    topicId: 'a1_time',
    cefrLevel: GermanCefrLevel.a1,
    word: 'manchmal',
    wordType: StudyWordType.adverb,
    phonetic: '/ˈmançmaːl/',
    meanings: ['Thỉnh thoảng', 'Đôi khi'],
    explanation:
        'Thuộc chuẩn A1. Trạng từ tần suất trung bình, nằm giữa "oft" (thường xuyên) và "selten" (hiếm khi).',
    examples: [
      StudyExampleSentence(
        sentence: 'Manchmal trinke ich abends Tee.',
        translation: 'Thỉnh thoảng buổi tối tôi uống trà.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_time_20',
    topicId: 'a1_time',
    cefrLevel: GermanCefrLevel.a1,
    word: 'nie',
    wordType: StudyWordType.adverb,
    phonetic: '/niː/',
    meanings: ['Không bao giờ'],
    explanation:
        'Thuộc chuẩn A1. Đã mang nghĩa phủ định sẵn nên KHÔNG dùng thêm "nicht" trong cùng một mệnh đề.',
    examples: [
      StudyExampleSentence(
        sentence: 'Er trinkt nie Kaffee am Abend.',
        translation: 'Anh ấy không bao giờ uống cà phê vào buổi tối.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_time_21',
    topicId: 'a1_time',
    cefrLevel: GermanCefrLevel.a1,
    word: 'früh',
    wordType: StudyWordType.adjective,
    grammarForm: 'früher · am frühesten',
    phonetic: '/fʁyː/',
    meanings: ['Sớm'],
    explanation:
        'Thuộc chuẩn A1. Trái nghĩa với "spät". Dạng so sánh hơn "früher" còn có nghĩa rất hay gặp là "ngày xưa / trước đây".',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich stehe jeden Tag früh auf.',
        translation: 'Mỗi ngày tôi đều thức dậy sớm.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_time_22',
    topicId: 'a1_time',
    cefrLevel: GermanCefrLevel.a1,
    word: 'spät',
    wordType: StudyWordType.adjective,
    grammarForm: 'später · am spätesten',
    phonetic: '/ʃpɛːt/',
    meanings: ['Muộn', 'Trễ'],
    explanation:
        'Thuộc chuẩn A1. Gặp liên tục trong câu hỏi giờ "Wie spät ist es?" (Mấy giờ rồi?) và lời chào "Bis später!" (Gặp lại sau nhé!).',
    examples: [
      StudyExampleSentence(
        sentence: 'Wie spät ist es jetzt?',
        translation: 'Bây giờ là mấy giờ rồi?',
      ),
    ],
  ),

  // ===========================================================================
  // 4. ĂN UỐNG & NHÀ HÀNG (a1_food) — 24 từ
  // ===========================================================================
  GermanVocabWord(
    id: 'de_a1_food_01',
    topicId: 'a1_food',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Wasser',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'Pl. hiếm dùng',
    phonetic: '/ˈvasɐ/',
    meanings: ['Nước lọc', 'Nước'],
    explanation:
        'Thuộc chuẩn A1. Ở Đức gọi nước trong nhà hàng hay phân biệt "stilles Wasser" (nước không ga) và "Wasser mit Kohlensäure / Sprudel" (nước có ga).',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich möchte bitte ein stilles Wasser.',
        translation: 'Làm ơn cho tôi một ly nước không ga.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_food_02',
    topicId: 'a1_food',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Kaffee',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Kaffees',
    phonetic: '/ˈkafe/',
    meanings: ['Cà phê'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống đực (der). Lưu ý: "der Kaffee" (trọng âm 1) là thức uống cà phê; còn "das Café" (trọng âm 2) là quán cà phê.',
    examples: [
      StudyExampleSentence(
        sentence: 'Trinkst du deinen Kaffee mit Milch und Zucker?',
        translation: 'Bạn uống cà phê với sữa và đường không?',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_food_03',
    topicId: 'a1_food',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Tee',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Tees',
    phonetic: '/teː/',
    meanings: ['Trà'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống đực (der), âm "ee" đọc kéo dài. Phổ biến: grüner Tee (trà xanh), schwarzer Tee (trà đen).',
    examples: [
      StudyExampleSentence(
        sentence: 'Bei kaltem Wetter trinke ich gern heißen Tee.',
        translation: 'Khi trời lạnh tôi thích uống trà nóng.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_food_04',
    topicId: 'a1_food',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Brot',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Brote',
    phonetic: '/bʁoːt/',
    meanings: ['Bánh mì (ổ lớn)'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống trung (das). Ẩm thực Đức cực nổi tiếng với hàng trăm loại bánh mì (Vollkornbrot, Schwarzbrot).',
    examples: [
      StudyExampleSentence(
        sentence: 'Wir kaufen frisches Brot in der Bäckerei.',
        translation: 'Chúng tôi mua bánh mì mới ra lò ở tiệm bánh.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_food_05',
    topicId: 'a1_food',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Brötchen',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Brötchen',
    phonetic: '/ˈbʁøːtçən/',
    meanings: ['Bánh mì tròn nhỏ (ăn sáng)'],
    explanation:
        'Thuộc chuẩn A1. Mẹo cực hay: MỌI danh từ có hậu tố thu nhỏ "-chen" hoặc "-lein" LUÔN mang giống trung (das)!',
    examples: [
      StudyExampleSentence(
        sentence: 'Zum Frühstück esse ich zwei Brötchen mit Käse.',
        translation: 'Bữa sáng tôi ăn hai chiếc bánh mì nhỏ với phô mai.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_food_06',
    topicId: 'a1_food',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Käse',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'Pl. hiếm dùng',
    phonetic: '/ˈkɛːzə/',
    meanings: ['Phô mai'],
    explanation:
        'Thuộc chuẩn A1. Ngoại lệ cần chú ý: dù kết thúc bằng "-e", "der Käse" lại mang giống đực (der) chứ không phải die!',
    examples: [
      StudyExampleSentence(
        sentence: 'Magst du Brot mit Butter und Käse?',
        translation: 'Bạn có thích bánh mì ăn với bơ và phô mai không?',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_food_07',
    topicId: 'a1_food',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Fleisch',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/flaɪ̯ʃ/',
    meanings: ['Thịt'],
    explanation:
        'Thuộc chuẩn A1. Danh từ không đếm được, giống trung (das): Rindfleisch (thịt bò), Schweinefleisch (thịt heo), Hähnchenfleisch (thịt gà).',
    examples: [
      StudyExampleSentence(
        sentence: 'Er ist Vegetarier und isst kein Fleisch.',
        translation: 'Anh ấy ăn chay và không ăn thịt.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_food_08',
    topicId: 'a1_food',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Fisch',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Fische',
    phonetic: '/fɪʃ/',
    meanings: ['Cá'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống đực (der). Tổ hợp "sch" luôn phát âm /ʃ/ (tròn môi mạnh).',
    examples: [
      StudyExampleSentence(
        sentence: 'Am Freitag gibt es im Restaurant frischen Fisch.',
        translation: 'Thứ Sáu nhà hàng có món cá tươi.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_food_09',
    topicId: 'a1_food',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Obst',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/oːpst/',
    meanings: ['Trái cây', 'Hoa quả'],
    explanation:
        'Thuộc chuẩn A1. Danh từ tập hợp giống trung (das), luôn dùng ở số ít.',
    examples: [
      StudyExampleSentence(
        sentence: 'Frisches Obst ist sehr gesund.',
        translation: 'Trái cây tươi rất tốt cho sức khỏe.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_food_10',
    topicId: 'a1_food',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Gemüse',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/ɡəˈmyːzə/',
    meanings: ['Rau củ', 'Rau xanh'],
    explanation:
        'Thuộc chuẩn A1. Danh từ bắt đầu bằng "Ge-" mang giống trung (das), thường dùng số ít cho rau củ nói chung.',
    examples: [
      StudyExampleSentence(
        sentence: 'Auf dem Markt kaufen wir viel Gemüse.',
        translation: 'Ngoài chợ chúng tôi mua rất nhiều rau củ.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_food_11',
    topicId: 'a1_food',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Apfel',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Äpfel',
    phonetic: '/ˈapfl̩/',
    meanings: ['Quả táo'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống đực (der), số nhiều đổi nguyên âm a → ä (die Äpfel). Nước ép táo là "der Apfelsaft".',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich esse jeden Morgen einen Apfel.',
        translation: 'Mỗi sáng tôi ăn một quả táo.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_food_12',
    topicId: 'a1_food',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Suppe',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Suppen',
    phonetic: '/ˈzʊpə/',
    meanings: ['Món súp', 'Canh'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống cái (die), số nhiều thêm "-n". Ví dụ: Gemüsesuppe (súp rau củ), Tomatensuppe (súp cà chua).',
    examples: [
      StudyExampleSentence(
        sentence: 'Die warme Suppe schmeckt fantastisch.',
        translation: 'Món súp ấm này ngon tuyệt vời.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_food_13',
    topicId: 'a1_food',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Kuchen',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Kuchen',
    phonetic: '/ˈkuːxn̩/',
    meanings: ['Bánh ngọt', 'Bánh nướng'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống đực (der), số ít và số nhiều giữ nguyên hình thức. Cặp quen thuộc ở Đức: "Kaffee und Kuchen" (trà chiều).',
    examples: [
      StudyExampleSentence(
        sentence: 'Sonntags essen wir oft Kaffee und Kuchen.',
        translation: 'Các ngày Chủ nhật chúng tôi thường dùng cà phê và bánh ngọt.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_food_14',
    topicId: 'a1_food',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Frühstück',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Frühstücke',
    phonetic: '/ˈfʁyːʃtʏk/',
    meanings: ['Bữa sáng'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống trung (das). Động từ tương ứng là "frühstücken" (ăn sáng).',
    examples: [
      StudyExampleSentence(
        sentence: 'Das Frühstück im Hotel ist im Preis inklusive.',
        translation: 'Bữa sáng ở khách sạn đã bao gồm trong giá phòng.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_food_15',
    topicId: 'a1_food',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Mittagessen',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Mittagessen',
    phonetic: '/ˈmɪtaːkˌʔɛsn̩/',
    meanings: ['Bữa trưa'],
    explanation:
        'Thuộc chuẩn A1. Ghép từ "Mittag" + "das Essen" → giống trung (das). Cụm: "zum Mittagessen" (cho bữa trưa).',
    examples: [
      StudyExampleSentence(
        sentence: 'Um zwölf Uhr machen wir Pause zum Mittagessen.',
        translation: 'Mười hai giờ chúng tôi nghỉ giải lao ăn trưa.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_food_16',
    topicId: 'a1_food',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Abendessen',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Abendessen',
    phonetic: '/ˈaːbn̩tˌʔɛsn̩/',
    meanings: ['Bữa tối'],
    explanation:
        'Thuộc chuẩn A1. Ở Đức nhiều gia đình ăn tối nhẹ với bánh mì gọi là "Abendbrot".',
    examples: [
      StudyExampleSentence(
        sentence: 'Was gibt es heute zum Abendessen?',
        translation: 'Hôm nay bữa tối có món gì thế?',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_food_17',
    topicId: 'a1_food',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Restaurant',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Restaurants',
    phonetic: '/ʁɛstoˈʁɑ̃ː/',
    meanings: ['Nhà hàng'],
    explanation:
        'Thuộc chuẩn A1. Từ mượn tiếng Pháp, giống trung (das), số nhiều thêm "-s". Dùng "im Restaurant" (ở trong nhà hàng).',
    examples: [
      StudyExampleSentence(
        sentence: 'Wir haben einen Tisch im Restaurant reserviert.',
        translation: 'Chúng tôi đã đặt trước một bàn ở nhà hàng.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_food_18',
    topicId: 'a1_food',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Speisekarte',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Speisekarten',
    phonetic: '/ˈʃpaɪ̯zəˌkaʁtə/',
    meanings: ['Thực đơn (Menu)'],
    explanation:
        'Thuộc chuẩn A1. Ghép từ "Speise" (món ăn) + "die Karte" (tấm thẻ/bảng) → giống cái (die).',
    examples: [
      StudyExampleSentence(
        sentence: 'Können wir bitte die Speisekarte haben?',
        translation: 'Làm ơn cho chúng tôi xem thực đơn được không?',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_food_19',
    topicId: 'a1_food',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Rechnung',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Rechnungen',
    phonetic: '/ˈʁɛçnʊŋ/',
    meanings: ['Hóa đơn thanh toán'],
    explanation:
        'Thuộc chuẩn A1. Đuôi "-ung" luôn mang giống cái (die). Câu kinh điển khi tính tiền: "Die Rechnung, bitte!" hoặc "Zahlen, bitte!".',
    examples: [
      StudyExampleSentence(
        sentence: 'Entschuldigung, die Rechnung bitte!',
        translation: 'Xin lỗi, cho chúng tôi hóa đơn thanh toán nhé!',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_food_20',
    topicId: 'a1_food',
    cefrLevel: GermanCefrLevel.a1,
    word: 'essen',
    wordType: StudyWordType.verb,
    grammarForm: 'isst · hat gegessen',
    phonetic: '/ˈɛsn̩/',
    meanings: ['Ăn'],
    explanation:
        'Thuộc chuẩn A1. Bất quy tắc đổi e → i (du isst, er isst) và Partizip II có chữ "g" chèn giữa: "gegessen" (không phải geessen!).',
    examples: [
      StudyExampleSentence(
        sentence: 'Was isst du am liebsten?',
        translation: 'Bạn thích ăn món gì nhất?',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_food_21',
    topicId: 'a1_food',
    cefrLevel: GermanCefrLevel.a1,
    word: 'trinken',
    wordType: StudyWordType.verb,
    grammarForm: 'trinkt · hat getrunken',
    phonetic: '/ˈtʁɪŋkn̩/',
    meanings: ['Uống'],
    explanation:
        'Thuộc chuẩn A1. Hiện tại chia theo quy tắc (trinkst, trinkt), nhưng ở quá khứ Perfekt đổi nguyên âm thành "hat getrunken".',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich habe heute schon zwei Liter Wasser getrunken.',
        translation: 'Hôm nay tôi đã uống hai lít nước rồi.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_food_22',
    topicId: 'a1_food',
    cefrLevel: GermanCefrLevel.a1,
    word: 'kochen',
    wordType: StudyWordType.verb,
    grammarForm: 'kocht · hat gekocht',
    phonetic: '/ˈkɔxn̩/',
    meanings: ['Nấu ăn', 'Đun sôi'],
    explanation:
        'Thuộc chuẩn A1. Động từ có quy tắc hoàn toàn. Người đầu bếp là "der Koch / die Köchin".',
    examples: [
      StudyExampleSentence(
        sentence: 'Am Sonntag koche ich ein vietnamesisches Gericht.',
        translation: 'Chủ nhật tôi sẽ nấu một món ăn Việt Nam.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_food_23',
    topicId: 'a1_food',
    cefrLevel: GermanCefrLevel.a1,
    word: 'bestellen',
    wordType: StudyWordType.verb,
    grammarForm: 'bestellt · hat bestellt',
    phonetic: '/bəˈʃtɛlən/',
    meanings: ['Gọi món', 'Đặt hàng (online)'],
    explanation:
        'Thuộc chuẩn A1. Tiền tố "be-" KHÔNG tách nên Perfekt không thêm "ge-" (hat bestellt). Dùng cả ở nhà hàng lẫn đặt mua hàng.',
    examples: [
      StudyExampleSentence(
        sentence: 'Möchten Sie schon bestellen?',
        translation: 'Ông/bà đã muốn gọi món chưa ạ?',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_food_24',
    topicId: 'a1_food',
    cefrLevel: GermanCefrLevel.a1,
    word: 'lecker',
    wordType: StudyWordType.adjective,
    grammarForm: 'leckerer · am leckersten',
    phonetic: '/ˈlɛkɐ/',
    meanings: ['Ngon miệng', 'Rất ngon'],
    explanation:
        'Thuộc chuẩn A1. Tính từ khen đồ ăn phổ biến nhất trong đời sống hằng ngày tại Đức (bên cạnh động từ "schmecken").',
    examples: [
      StudyExampleSentence(
        sentence: 'Der Kuchen ist unglaublich lecker!',
        translation: 'Chiếc bánh ngọt này ngon không thể tin nổi!',
      ),
    ],
  ),

  // ===========================================================================
  // 5. NHÀ CỬA & ĐỒ VẬT (a1_home) — 22 từ
  // ===========================================================================
  GermanVocabWord(
    id: 'de_a1_home_01',
    topicId: 'a1_home',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Haus',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Häuser',
    phonetic: '/haʊ̯s/',
    meanings: ['Ngôi nhà', 'Tòa nhà'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống trung (das), số nhiều "die Häuser". Ghi nhớ 2 cụm cực quan trọng: "zu Hause" (ở nhà) và "nach Hause" (về nhà).',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich bleibe heute Abend zu Hause.',
        translation: 'Tối nay tôi ở nhà.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_home_02',
    topicId: 'a1_home',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Wohnung',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Wohnungen',
    phonetic: '/ˈvoːnʊŋ/',
    meanings: ['Căn hộ', 'Nhà chung cư'],
    explanation:
        'Thuộc chuẩn A1. Đuôi "-ung" luôn mang giống cái (die). Rất phổ biến khi thuê nhà ở Đức (eine Wohnung mieten).',
    examples: [
      StudyExampleSentence(
        sentence: 'Unsere Wohnung hat drei Zimmer und einen Balkon.',
        translation: 'Căn hộ của chúng tôi có ba phòng và một ban công.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_home_03',
    topicId: 'a1_home',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Zimmer',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Zimmer',
    phonetic: '/ˈtsɪmɐ/',
    meanings: ['Căn phòng'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống trung (das), số nhiều không đổi. Dùng ghép hàng loạt tên phòng (Schlafzimmer, Wohnzimmer, Arbeitszimmer).',
    examples: [
      StudyExampleSentence(
        sentence: 'Mein Zimmer ist klein, aber sehr gemütlich.',
        translation: 'Phòng của tôi nhỏ nhưng rất ấm cúng.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_home_04',
    topicId: 'a1_home',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Küche',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Küchen',
    phonetic: '/ˈkʏçə/',
    meanings: ['Nhà bếp', 'Phòng bếp'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống cái (die). Chú ý phân biệt phát âm giữa "die Küche" (nhà bếp, âm ü ngắn) và "der Kuchen" (bánh ngọt, âm u dài).',
    examples: [
      StudyExampleSentence(
        sentence: 'Die neue Küche ist hell und modern.',
        translation: 'Căn bếp mới sáng sủa và hiện đại.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_home_05',
    topicId: 'a1_home',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Bad',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Bäder',
    phonetic: '/baːt/',
    meanings: ['Phòng tắm', 'Bồn tắm'],
    explanation:
        'Thuộc chuẩn A1. Cách gọi ngắn gọn phổ biến của "das Badezimmer" (phòng tắm).',
    examples: [
      StudyExampleSentence(
        sentence: 'Das Bad liegt rechts neben dem Schlafzimmer.',
        translation: 'Phòng tắm nằm bên phải ngay cạnh phòng ngủ.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_home_06',
    topicId: 'a1_home',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Schlafzimmer',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Schlafzimmer',
    phonetic: '/ˈʃlaːfˌtsɪmɐ/',
    meanings: ['Phòng ngủ'],
    explanation:
        'Thuộc chuẩn A1. Ghép từ động từ "schlafen" (ngủ) + "das Zimmer" (phòng) → giống trung (das).',
    examples: [
      StudyExampleSentence(
        sentence: 'Im Schlafzimmer steht ein großes Bett.',
        translation: 'Trong phòng ngủ có đặt một chiếc giường lớn.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_home_07',
    topicId: 'a1_home',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Wohnzimmer',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Wohnzimmer',
    phonetic: '/ˈvoːnˌtsɪmɐ/',
    meanings: ['Phòng khách'],
    explanation:
        'Thuộc chuẩn A1. Ghép từ "wohnen" (sống) + "das Zimmer" (phòng) → giống trung (das).',
    examples: [
      StudyExampleSentence(
        sentence: 'Abends sitzen wir zusammen im Wohnzimmer.',
        translation: 'Buổi tối chúng tôi ngồi cùng nhau trong phòng khách.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_home_08',
    topicId: 'a1_home',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Tisch',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Tische',
    phonetic: '/tɪʃ/',
    meanings: ['Cái bàn'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống đực (der). Mở rộng: der Schreibtisch (bàn làm việc/học tập), der Esstisch (bàn ăn).',
    examples: [
      StudyExampleSentence(
        sentence: 'Das Buch liegt auf dem Tisch.',
        translation: 'Quyển sách đang nằm trên bàn.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_home_09',
    topicId: 'a1_home',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Stuhl',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Stühle',
    phonetic: '/ʃtuːl/',
    meanings: ['Cái ghế (có tựa)'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống đực (der), số nhiều đổi u → ü (die Stühle).',
    examples: [
      StudyExampleSentence(
        sentence: 'Ist dieser Stuhl noch frei?',
        translation: 'Chiếc ghế này còn trống không ạ?',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_home_10',
    topicId: 'a1_home',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Bett',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Betten',
    phonetic: '/bɛt/',
    meanings: ['Cái giường'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống trung (das). Cụm quen thuộc: "ins Bett gehen" (đi ngủ).',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich bin müde und gehe jetzt ins Bett.',
        translation: 'Tôi mệt rồi và bây giờ đi ngủ đây.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_home_11',
    topicId: 'a1_home',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Schrank',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Schränke',
    phonetic: '/ʃʁaŋk/',
    meanings: ['Cái tủ'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống đực (der), số nhiều "die Schränke". Từ ghép hay gặp: der Kleiderschrank (tủ quần áo), der Kühlschrank (tủ lạnh).',
    examples: [
      StudyExampleSentence(
        sentence: 'Die Jacken hängen im Schrank.',
        translation: 'Mấy chiếc áo khoác treo trong tủ.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_home_12',
    topicId: 'a1_home',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Fenster',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Fenster',
    phonetic: '/ˈfɛnstɐ/',
    meanings: ['Cửa sổ'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống trung (das), số nhiều giữ nguyên. Dùng với động từ "öffnen / aufmachen" (mở) và "schließen / zumachen" (đóng).',
    examples: [
      StudyExampleSentence(
        sentence: 'Kannst du bitte das Fenster aufmachen?',
        translation: 'Bạn mở giúp mình cửa sổ được không?',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_home_13',
    topicId: 'a1_home',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Tür',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Türen',
    phonetic: '/tyːɐ̯/',
    meanings: ['Cánh cửa', 'Cửa ra vào'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống cái (die), số nhiều thêm "-en".',
    examples: [
      StudyExampleSentence(
        sentence: 'Mach bitte die Tür zu, es ist kalt draußen.',
        translation: 'Làm ơn đóng cửa lại nhé, ngoài trời lạnh lắm.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_home_14',
    topicId: 'a1_home',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Schlüssel',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Schlüssel',
    phonetic: '/ˈʃlʏsl̩/',
    meanings: ['Chìa khóa'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống đực (der), số ít và số nhiều giống nhau. Chú ý đuôi "-el" thường gặp ở giống đực.',
    examples: [
      StudyExampleSentence(
        sentence: 'Wo habe ich meinen Schlüssel hingelegt?',
        translation: 'Mình đã đặt chìa khóa ở đâu rồi nhỉ?',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_home_15',
    topicId: 'a1_home',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Miete',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Mieten',
    phonetic: '/ˈmiːtə/',
    meanings: ['Tiền thuê nhà'],
    explanation:
        'Thuộc chuẩn A1. Ở Đức khi thuê nhà cần phân biệt "Kaltmiete" (tiền nhà chưa điện/nước/sưởi) và "Warmmiete" (đã gồm chi phí phụ).',
    examples: [
      StudyExampleSentence(
        sentence: 'Die Miete beträgt 650 Euro im Monat.',
        translation: 'Tiền thuê nhà là 650 Euro mỗi tháng.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_home_16',
    topicId: 'a1_home',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Balkon',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Balkone',
    phonetic: '/balˈkoːn/',
    meanings: ['Ban công'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống đực (der), dùng với giới từ "auf dem Balkon" (ở trên ban công).',
    examples: [
      StudyExampleSentence(
        sentence: 'Im Sommer frühstücken wir auf dem Balkon.',
        translation: 'Mùa hè chúng tôi ăn sáng ngoài ban công.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_home_17',
    topicId: 'a1_home',
    cefrLevel: GermanCefrLevel.a1,
    word: 'groß',
    wordType: StudyWordType.adjective,
    grammarForm: 'größer · am größten',
    phonetic: '/ɡʁoːs/',
    meanings: ['To', 'Lớn', 'Cao (chiều cao người)'],
    explanation:
        'Thuộc chuẩn A1. Lưu ý: tiếng Đức dùng "groß" để hỏi chiều cao con người ("Wie groß bist du?"), còn "hoch" dùng cho nhà/núi.',
    examples: [
      StudyExampleSentence(
        sentence: 'Das Wohnzimmer ist sehr groß und offen.',
        translation: 'Phòng khách rất rộng và thoáng.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_home_18',
    topicId: 'a1_home',
    cefrLevel: GermanCefrLevel.a1,
    word: 'klein',
    wordType: StudyWordType.adjective,
    grammarForm: 'kleiner · am kleinsten',
    phonetic: '/klaɪ̯n/',
    meanings: ['Nhỏ', 'Bé', 'Thấp'],
    explanation:
        'Thuộc chuẩn A1. Trái nghĩa trực tiếp của "groß". Không thêm Umlaut khi so sánh hơn.',
    examples: [
      StudyExampleSentence(
        sentence: 'Wir suchen eine kleine Wohnung im Zentrum.',
        translation: 'Chúng tôi đang tìm một căn hộ nhỏ ở trung tâm.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_home_19',
    topicId: 'a1_home',
    cefrLevel: GermanCefrLevel.a1,
    word: 'hell',
    wordType: StudyWordType.adjective,
    grammarForm: 'heller · am hellsten',
    phonetic: '/hɛl/',
    meanings: ['Sáng sủa', 'Màu nhạt'],
    explanation:
        'Thuộc chuẩn A1. Trái nghĩa với "dunkel" (tối). Rất hay gặp trong tin đăng cho thuê nhà tại Đức.',
    examples: [
      StudyExampleSentence(
        sentence: 'Durch die großen Fenster ist das Zimmer sehr hell.',
        translation: 'Nhờ những ô cửa sổ lớn nên căn phòng rất sáng sủa.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_home_20',
    topicId: 'a1_home',
    cefrLevel: GermanCefrLevel.a1,
    word: 'ruhig',
    wordType: StudyWordType.adjective,
    grammarForm: 'ruhiger · am ruhigsten',
    phonetic: '/ˈʁuːɪç/',
    meanings: ['Yên tĩnh', 'Bình tĩnh'],
    explanation:
        'Thuộc chuẩn A1. Trái nghĩa với "laut" (ồn ào). Đuôi "-ig" ở cuối từ đọc mềm thành /ɪç/.',
    examples: [
      StudyExampleSentence(
        sentence: 'Die Straße ist nachts sehr ruhig.',
        translation: 'Con phố vào ban đêm rất yên tĩnh.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_home_21',
    topicId: 'a1_home',
    cefrLevel: GermanCefrLevel.a1,
    word: 'sauber',
    wordType: StudyWordType.adjective,
    grammarForm: 'sauberer · am saubersten',
    phonetic: '/ˈzaʊ̯bɐ/',
    meanings: ['Sạch sẽ', 'Gọn gàng'],
    explanation:
        'Thuộc chuẩn A1–A2. Trái nghĩa với "schmutzig" (bẩn). Cụm động từ: "sauber machen" (dọn dẹp sạch sẽ).',
    examples: [
      StudyExampleSentence(
        sentence: 'Die Wohnung ist immer ordentlich und sauber.',
        translation: 'Căn hộ lúc nào cũng ngăn nắp và sạch sẽ.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_home_22',
    topicId: 'a1_home',
    cefrLevel: GermanCefrLevel.a1,
    word: 'gemütlich',
    wordType: StudyWordType.adjective,
    grammarForm: 'gemütlicher · am gemütlichsten',
    phonetic: '/ɡəˈmyːtlɪç/',
    meanings: ['Ấm cúng', 'Thoải mái', 'Dễ chịu'],
    explanation:
        'Thuộc chuẩn A1–A2. Một trong những từ mang bản sắc văn hóa Đức nhất: diễn tả cảm giác ấm áp, thư giãn và gần gũi.',
    examples: [
      StudyExampleSentence(
        sentence: 'Dieses kleine Café ist besonders gemütlich.',
        translation: 'Quán cà phê nhỏ này đặc biệt ấm cúng.',
      ),
    ],
  ),

  // ===========================================================================
  // 6. ĐI LẠI & THÀNH PHỐ (a1_transport) — 22 từ
  // ===========================================================================
  GermanVocabWord(
    id: 'de_a1_tr_01',
    topicId: 'a1_transport',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Stadt',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Städte',
    phonetic: '/ʃtat/',
    meanings: ['Thành phố', 'Nội thành'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống cái (die), số nhiều "die Städte". Cụm: "in der Stadt" (trong thành phố), "in die Stadt gehen" (vào trung tâm).',
    examples: [
      StudyExampleSentence(
        sentence: 'Hamburg ist eine wunderschöne Stadt am Wasser.',
        translation: 'Hamburg là một thành phố tuyệt đẹp bên mặt nước.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_tr_02',
    topicId: 'a1_transport',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Straße',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Straßen',
    phonetic: '/ˈʃtʁaːsə/',
    meanings: ['Con đường', 'Đường phố'],
    explanation:
        'Thuộc chuẩn A1. Viết với chữ "ß" vì nguyên âm "a" đứng trước đọc dài. Khi ghi địa chỉ hay viết tắt là "Str.".',
    examples: [
      StudyExampleSentence(
        sentence: 'Gehen Sie diese Straße immer geradeaus.',
        translation: 'Ông/bà cứ đi thẳng theo con đường này.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_tr_03',
    topicId: 'a1_transport',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Bahnhof',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Bahnhöfe',
    phonetic: '/ˈbaːnhoːf/',
    meanings: ['Nhà ga tàu hỏa'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống đực (der). Ga trung tâm thành phố gọi là "der Hauptbahnhof" (viết tắt Hbf). Đi với "am Bahnhof".',
    examples: [
      StudyExampleSentence(
        sentence: 'Wir treffen uns um zehn Uhr am Hauptbahnhof.',
        translation: 'Chúng ta gặp nhau lúc mười giờ tại nhà ga trung tâm nhé.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_tr_04',
    topicId: 'a1_transport',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Flughafen',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Flughäfen',
    phonetic: '/ˈfluːkˌhaːfn̩/',
    meanings: ['Sân bay'],
    explanation:
        'Thuộc chuẩn A1. Ghép từ "Flug" (chuyến bay) + "der Hafen" (bến cảng) → giống đực (der). Dùng "am Flughafen" (tại sân bay).',
    examples: [
      StudyExampleSentence(
        sentence: 'Die S-Bahn fährt direkt zum Flughafen.',
        translation: 'Tàu S-Bahn chạy thẳng ra sân bay.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_tr_05',
    topicId: 'a1_transport',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Haltestelle',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Haltestellen',
    phonetic: '/ˈhaltəˌʃtɛlə/',
    meanings: ['Trạm dừng (xe buýt, tàu điện)'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống cái (die). Phổ biến: Bushaltestelle (trạm xe buýt).',
    examples: [
      StudyExampleSentence(
        sentence: 'Die nächste Haltestelle ist gleich um die Ecke.',
        translation: 'Trạm dừng gần nhất nằm ngay góc đường kia.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_tr_06',
    topicId: 'a1_transport',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Zug',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Züge',
    phonetic: '/tsuːk/',
    meanings: ['Tàu hỏa', 'Chuyến tàu'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống đực (der), số nhiều "die Züge". Đi bằng tàu nói: "mit dem Zug fahren" (mit + Dativ).',
    examples: [
      StudyExampleSentence(
        sentence: 'Der Zug nach Frankfurt hat fünf Minuten Verspätung.',
        translation: 'Chuyến tàu đi Frankfurt bị trễ năm phút.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_tr_07',
    topicId: 'a1_transport',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Bus',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Busse',
    phonetic: '/bʊs/',
    meanings: ['Xe buýt'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống đực (der), số nhiều gấp đôi "s" (die Busse). Dùng "mit dem Bus fahren".',
    examples: [
      StudyExampleSentence(
        sentence: 'Jeden Morgen fahre ich mit dem Bus zur Schule.',
        translation: 'Mỗi sáng tôi đi học bằng xe buýt.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_tr_08',
    topicId: 'a1_transport',
    cefrLevel: GermanCefrLevel.a1,
    word: 'U-Bahn',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die U-Bahnen',
    phonetic: '/ˈuːˌbaːn/',
    meanings: ['Tàu điện ngầm'],
    explanation:
        'Thuộc chuẩn A1. Viết tắt của "die Untergrundbahn" → giống cái (die). Khác với "die S-Bahn" (tàu nhanh ngoại ô/nội đô).',
    examples: [
      StudyExampleSentence(
        sentence: 'Mit der U-Bahn bin ich in zwanzig Minuten da.',
        translation: 'Đi tàu điện ngầm thì hai mươi phút là tôi tới nơi.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_tr_09',
    topicId: 'a1_transport',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Auto',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Autos',
    phonetic: '/ˈaʊ̯to/',
    meanings: ['Xe ô tô', 'Xe hơi'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống trung (das), số nhiều thêm "-s". Lưu ý: đi bằng ô tô là "mit dem Auto fahren".',
    examples: [
      StudyExampleSentence(
        sentence: 'Er fährt im Urlaub mit dem Auto nach Italien.',
        translation: 'Kỳ nghỉ anh ấy lái ô tô sang Ý.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_tr_10',
    topicId: 'a1_transport',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Fahrrad',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Fahrräder',
    phonetic: '/ˈfaːɐ̯ˌʁaːt/',
    meanings: ['Xe đạp'],
    explanation:
        'Thuộc chuẩn A1. Ghép từ "fahren" + "das Rad" (bánh xe) → giống trung (das). Người Đức rất chuộng đi xe đạp hằng ngày!',
    examples: [
      StudyExampleSentence(
        sentence: 'Im Frühling fahre ich oft mit dem Fahrrad zur Arbeit.',
        translation: 'Mùa xuân tôi thường đạp xe đi làm.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_tr_11',
    topicId: 'a1_transport',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Fahrkarte',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Fahrkarten',
    phonetic: '/ˈfaːɐ̯ˌkaʁtə/',
    meanings: ['Vé tàu / Vé xe công cộng'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống cái (die). Từ đồng nghĩa hiện đại rất phổ biến ở Đức là "das Ticket".',
    examples: [
      StudyExampleSentence(
        sentence: 'Man kann die Fahrkarte am Automaten kaufen.',
        translation: 'Bạn có thể mua vé tàu ở máy bán vé tự động.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_tr_12',
    topicId: 'a1_transport',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Hotel',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Hotels',
    phonetic: '/hoˈtɛl/',
    meanings: ['Khách sạn'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống trung (das), số nhiều thêm "-s". Cụm: "ein Zimmer im Hotel buchen".',
    examples: [
      StudyExampleSentence(
        sentence: 'Das Hotel liegt direkt im Stadtzentrum.',
        translation: 'Khách sạn nằm ngay giữa trung tâm thành phố.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_tr_13',
    topicId: 'a1_transport',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Apotheke',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Apotheken',
    phonetic: '/apoˈteːkə/',
    meanings: ['Hiệu thuốc', 'Nhà thuốc'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống cái (die). Ở Đức hiệu thuốc luôn có biểu tượng chữ "A" màu đỏ nổi bật.',
    examples: [
      StudyExampleSentence(
        sentence: 'Die Apotheke ist heute bis 19 Uhr geöffnet.',
        translation: 'Hiệu thuốc hôm nay mở cửa đến 19 giờ.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_tr_14',
    topicId: 'a1_transport',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Krankenhaus',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Krankenhäuser',
    phonetic: '/ˈkʁaŋkn̩ˌhaʊ̯s/',
    meanings: ['Bệnh viện'],
    explanation:
        'Thuộc chuẩn A1. Ghép từ "krank" (ốm) + "das Haus" (nhà) → giống trung (das). Dùng "im Krankenhaus" (ở bệnh viện).',
    examples: [
      StudyExampleSentence(
        sentence: 'Meine Tante arbeitet als Ärztin im Krankenhaus.',
        translation: 'Dì tôi làm bác sĩ ở bệnh viện.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_tr_15',
    topicId: 'a1_transport',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Supermarkt',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Supermärkte',
    phonetic: '/ˈzuːpɐˌmaʁkt/',
    meanings: ['Siêu thị'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống đực (der), số nhiều đổi a → ä. Lưu ý văn hóa Đức: hầu hết siêu thị đóng cửa ngày Chủ nhật!',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich gehe noch schnell in den Supermarkt.',
        translation: 'Tôi tranh thủ chạy ra siêu thị một lát.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_tr_16',
    topicId: 'a1_transport',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Bank',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Banken (ngân hàng) / die Bänke (ghế dài)',
    phonetic: '/baŋk/',
    meanings: ['Ngân hàng', 'Ghế băng công viên'],
    explanation:
        'Thuộc chuẩn A1. Cùng là "die Bank" nhưng số nhiều khác nhau: ngân hàng là "die Banken", còn ghế băng dài là "die Bänke".',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich muss heute noch zur Bank gehen.',
        translation: 'Hôm nay tôi còn phải đi ra ngân hàng.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_tr_17',
    topicId: 'a1_transport',
    cefrLevel: GermanCefrLevel.a1,
    word: 'fahren',
    wordType: StudyWordType.verb,
    grammarForm: 'fährt · ist gefahren',
    phonetic: '/ˈfaːʁən/',
    meanings: ['Đi bằng phương tiện', 'Lái xe'],
    explanation:
        'Thuộc chuẩn A1. Động từ mạnh đổi a → ä (du fährst, er fährt), Perfekt chia với "sein" (ist gefahren). Dùng cho mọi phương tiện di chuyển trên mặt đất/nước.',
    examples: [
      StudyExampleSentence(
        sentence: 'Wann fährst du nach Berlin?',
        translation: 'Khi nào bạn đi Berlin?',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_tr_18',
    topicId: 'a1_transport',
    cefrLevel: GermanCefrLevel.a1,
    word: 'gehen',
    wordType: StudyWordType.verb,
    grammarForm: 'geht · ist gegangen',
    phonetic: '/ˈɡeːən/',
    meanings: ['Đi bộ', 'Đi đến', 'Ổn/được (Wie geht es dir?)'],
    explanation:
        'Thuộc chuẩn A1. Perfekt bất quy tắc "ist gegangen". Lưu ý: "zu Fuß gehen" (đi bộ), còn "Wie geht es dir?" là hỏi thăm sức khỏe.',
    examples: [
      StudyExampleSentence(
        sentence: 'Wir gehen heute zu Fuß ins Büro.',
        translation: 'Hôm nay chúng tôi đi bộ đến văn phòng.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_tr_19',
    topicId: 'a1_transport',
    cefrLevel: GermanCefrLevel.a1,
    word: 'fliegen',
    wordType: StudyWordType.verb,
    grammarForm: 'fliegt · ist geflogen',
    phonetic: '/ˈfliːɡn̩/',
    meanings: ['Bay', 'Đi bằng máy bay'],
    explanation:
        'Thuộc chuẩn A1. Perfekt chia với "sein" (ist geflogen). Chỉ hướng tới quốc gia không mạo từ dùng "nach" (nach Deutschland fliegen).',
    examples: [
      StudyExampleSentence(
        sentence: 'Nächsten Monat fliege ich nach Vietnam.',
        translation: 'Tháng tới tôi sẽ bay về Việt Nam.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_tr_20',
    topicId: 'a1_transport',
    cefrLevel: GermanCefrLevel.a1,
    word: 'ankommen',
    wordType: StudyWordType.verb,
    grammarForm: 'kommt an · ist angekommen',
    phonetic: '/ˈanˌkɔmən/',
    meanings: ['Đến nơi', 'Cập bến / Tới ga'],
    explanation:
        'Thuộc chuẩn A1. Động từ tách (trennbares Verb): ở thì hiện tại tiền tố "an" nhảy ra cuối câu! Perfekt đặt "ge" ở giữa: "angekommen".',
    examples: [
      StudyExampleSentence(
        sentence: 'Der Zug kommt pünktlich um 14 Uhr an.',
        translation: 'Chuyến tàu đến ga đúng 14 giờ.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_tr_21',
    topicId: 'a1_transport',
    cefrLevel: GermanCefrLevel.a1,
    word: 'abfahren',
    wordType: StudyWordType.verb,
    grammarForm: 'fährt ab · ist abgefahren',
    phonetic: '/ˈapˌfaːʁən/',
    meanings: ['Khởi hành', 'Rời bến / Xuất phát'],
    explanation:
        'Thuộc chuẩn A1. Động từ tách trái nghĩa với "ankommen". Ở ga tàu thường thấy bảng "Abfahrt" (Giờ khởi hành) và "Ankunft" (Giờ đến).',
    examples: [
      StudyExampleSentence(
        sentence: 'Von welchem Gleis fährt der Zug ab?',
        translation: 'Chuyến tàu khởi hành từ đường ray số mấy?',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_tr_22',
    topicId: 'a1_transport',
    cefrLevel: GermanCefrLevel.a1,
    word: 'umsteigen',
    wordType: StudyWordType.verb,
    grammarForm: 'steigt um · ist umgestiegen',
    phonetic: '/ˈʊmˌʃtaɪ̯ɡn̩/',
    meanings: ['Chuyển tàu', 'Đổi tuyến xe'],
    explanation:
        'Thuộc chuẩn A1. Động từ tách siêu thực tế khi di chuyển công cộng ở Đức. Đi cùng bộ đôi: "einsteigen" (lên xe) và "aussteigen" (xuống xe).',
    examples: [
      StudyExampleSentence(
        sentence: 'In Köln müssen wir einmal umsteigen.',
        translation: 'Ở Köln chúng ta phải chuyển tàu một lần.',
      ),
    ],
  ),

  // ===========================================================================
  // 7. MUA SẮM & QUẦN ÁO (a1_shopping) — 20 từ
  // ===========================================================================
  GermanVocabWord(
    id: 'de_a1_shop_01',
    topicId: 'a1_shopping',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Geld',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Gelder (hiếm)',
    phonetic: '/ɡɛlt/',
    meanings: ['Tiền', 'Tiền bạc'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống trung (das). Cụm thường gặp: "Bargeld" (tiền mặt), "Geld abheben" (rút tiền).',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich habe leider nicht genug Bargeld dabei.',
        translation: 'Tiếc quá, tôi không mang đủ tiền mặt theo người.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_shop_02',
    topicId: 'a1_shopping',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Preis',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Preise',
    phonetic: '/pʁaɪ̯s/',
    meanings: ['Giá cả', 'Giải thưởng'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống đực (der). Ngoài nghĩa giá tiền còn có nghĩa là "giải thưởng" (einen Preis gewinnen).',
    examples: [
      StudyExampleSentence(
        sentence: 'Der Preis für diese Jacke ist wirklich fair.',
        translation: 'Giá của chiếc áo khoác này thật sự hợp lý.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_shop_03',
    topicId: 'a1_shopping',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Angebot',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Angebote',
    phonetic: '/ˈanɡəˌboːt/',
    meanings: ['Khuyến mãi', 'Ưu đãi', 'Lời đề nghị'],
    explanation:
        'Thuộc chuẩn A1. Cụm rất hay thấy trên biển giảm giá siêu thị Đức: "im Angebot" (đang giảm giá khuyến mãi).',
    examples: [
      StudyExampleSentence(
        sentence: 'Diese Woche sind Äpfel im Angebot.',
        translation: 'Tuần này táo đang có chương trình giảm giá.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_shop_04',
    topicId: 'a1_shopping',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Kasse',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Kassen',
    phonetic: '/ˈkasə/',
    meanings: ['Quầy thu ngân', 'Quầy tính tiền'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống cái (die). Cụm: "an der Kasse bezahlen" (thanh toán tại quầy thu ngân).',
    examples: [
      StudyExampleSentence(
        sentence: 'An der Kasse gibt es heute eine lange Schlange.',
        translation: 'Ở quầy thu ngân hôm nay xếp hàng dài quá.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_shop_05',
    topicId: 'a1_shopping',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Tasche',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Taschen',
    phonetic: '/ˈtaʃə/',
    meanings: ['Cái túi xách', 'Túi áo/túi quần'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống cái (die). Ở siêu thị Đức nhân viên thường hỏi "Brauchen Sie eine Tasche/Tüte?" (Bạn có cần túi đựng không?).',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich nehme beim Einkaufen immer meine eigene Tasche mit.',
        translation: 'Khi đi mua sắm tôi luôn mang theo túi riêng của mình.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_shop_06',
    topicId: 'a1_shopping',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Kleidung',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/ˈklaɪ̯dʊŋ/',
    meanings: ['Quần áo', 'Trang phục'],
    explanation:
        'Thuộc chuẩn A1. Đuôi "-ung" luôn giống cái (die), là danh từ tập hợp không đếm được.',
    examples: [
      StudyExampleSentence(
        sentence: 'Im Winter braucht man warme Kleidung.',
        translation: 'Vào mùa đông người ta cần quần áo ấm.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_shop_07',
    topicId: 'a1_shopping',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Hemd',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Hemden',
    phonetic: '/hɛmt/',
    meanings: ['Áo sơ mi'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống trung (das), số nhiều thêm "-en". Áo thun là "das T-Shirt".',
    examples: [
      StudyExampleSentence(
        sentence: 'Das weiße Hemd passt perfekt zum Anzug.',
        translation: 'Chiếc áo sơ mi trắng rất hợp với bộ vest.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_shop_08',
    topicId: 'a1_shopping',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Hose',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Hosen',
    phonetic: '/ˈhoːzə/',
    meanings: ['Cái quần'],
    explanation:
        'Thuộc chuẩn A1. Khác tiếng Anh ("pants" số nhiều), 1 chiếc quần trong tiếng Đức dùng SỐ ÍT "eine Hose" (giống cái)!',
    examples: [
      StudyExampleSentence(
        sentence: 'Diese blaue Hose ist sehr bequem.',
        translation: 'Chiếc quần màu xanh dương này mặc rất thoải mái.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_shop_09',
    topicId: 'a1_shopping',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Kleid',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Kleider',
    phonetic: '/klaɪ̯t/',
    meanings: ['Chiếc váy liền (đầm)'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống trung (das). Phân biệt với chân váy rời là "der Rock".',
    examples: [
      StudyExampleSentence(
        sentence: 'Sie trägt heute ein schönes Sommerkleid.',
        translation: 'Hôm nay cô ấy mặc một chiếc váy mùa hè rất đẹp.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_shop_10',
    topicId: 'a1_shopping',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Jacke',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Jacken',
    phonetic: '/ˈjakə/',
    meanings: ['Áo khoác'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống cái (die). Áo khoác mưa là "die Regenjacke", áo khoác mùa đông là "die Winterjacke".',
    examples: [
      StudyExampleSentence(
        sentence: 'Zieh dir eine warme Jacke an!',
        translation: 'Hãy mặc thêm một chiếc áo khoác ấm vào nhé!',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_shop_11',
    topicId: 'a1_shopping',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Schuh',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Schuhe',
    phonetic: '/ʃuː/',
    meanings: ['Chiếc giày', 'Đôi giày (die Schuhe)'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống đực (der), thực tế hay dùng ở số nhiều "die Schuhe" hoặc "ein Paar Schuhe" (một đôi giày).',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich möchte neue Sportschuhe kaufen.',
        translation: 'Tôi muốn mua một đôi giày thể thao mới.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_shop_12',
    topicId: 'a1_shopping',
    cefrLevel: GermanCefrLevel.a1,
    word: 'Mantel',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Mäntel',
    phonetic: '/ˈmantl̩/',
    meanings: ['Áo choàng dài', 'Áo măng tô'],
    explanation:
        'Thuộc chuẩn A1. Danh từ giống đực (der), số nhiều đổi a → ä (die Mäntel).',
    examples: [
      StudyExampleSentence(
        sentence: 'Dein langer Mantel sieht sehr elegant aus.',
        translation: 'Chiếc áo măng tô dài của bạn trông rất thanh lịch.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_shop_13',
    topicId: 'a1_shopping',
    cefrLevel: GermanCefrLevel.a1,
    word: 'kaufen',
    wordType: StudyWordType.verb,
    grammarForm: 'kauft · hat gekauft',
    phonetic: '/ˈkaʊ̯fn̩/',
    meanings: ['Mua'],
    explanation:
        'Thuộc chuẩn A1. Đi với tân ngữ trực tiếp ở Akkusativ. Nếu muốn nói "đi mua sắm (thực phẩm/đồ dùng)" nói chung, dùng động từ tách "einkaufen".',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich kaufe ein Geschenk für meine Schwester.',
        translation: 'Tôi mua một món quà cho em gái.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_shop_14',
    topicId: 'a1_shopping',
    cefrLevel: GermanCefrLevel.a1,
    word: 'verkaufen',
    wordType: StudyWordType.verb,
    grammarForm: 'verkauft · hat verkauft',
    phonetic: '/fɛɐ̯ˈkaʊ̯fn̩/',
    meanings: ['Bán'],
    explanation:
        'Thuộc chuẩn A1. Tiền tố "ver-" không tách nên Perfekt không có "ge-" (hat verkauft). Trái nghĩa với "kaufen".',
    examples: [
      StudyExampleSentence(
        sentence: 'Mein Freund verkauft sein altes Fahrrad.',
        translation: 'Bạn tôi đang bán chiếc xe đạp cũ của cậu ấy.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_shop_15',
    topicId: 'a1_shopping',
    cefrLevel: GermanCefrLevel.a1,
    word: 'bezahlen',
    wordType: StudyWordType.verb,
    grammarForm: 'bezahlt · hat bezahlt',
    phonetic: '/bəˈtsaːlən/',
    meanings: ['Thanh toán', 'Trả tiền'],
    explanation:
        'Thuộc chuẩn A1. Tiền tố "be-" không tách (hat bezahlt). Cụm quen thuộc: "bar bezahlen" (trả tiền mặt), "mit Karte bezahlen" (quẹt thẻ).',
    examples: [
      StudyExampleSentence(
        sentence: 'Kann ich hier mit Karte bezahlen?',
        translation: 'Ở đây tôi có thể thanh toán bằng thẻ không?',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_shop_16',
    topicId: 'a1_shopping',
    cefrLevel: GermanCefrLevel.a1,
    word: 'kosten',
    wordType: StudyWordType.verb,
    grammarForm: 'kostet · hat gekostet',
    phonetic: '/ˈkɔstn̩/',
    meanings: ['Có giá (bao nhiêu tiền)', 'Tốn'],
    explanation:
        'Thuộc chuẩn A1. Gốc kết thúc "-t" nên ngôi 3 số ít là "kostet". Câu hỏi giá chuẩn nhất: "Wie viel kostet das?" hoặc "Was kostet das?".',
    examples: [
      StudyExampleSentence(
        sentence: 'Wie viel kostet diese Tasche?',
        translation: 'Chiếc túi này giá bao nhiêu tiền ạ?',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_shop_17',
    topicId: 'a1_shopping',
    cefrLevel: GermanCefrLevel.a1,
    word: 'suchen',
    wordType: StudyWordType.verb,
    grammarForm: 'sucht · hat gesucht',
    phonetic: '/ˈzuːxn̩/',
    meanings: ['Tìm kiếm'],
    explanation:
        'Thuộc chuẩn A1. Chú ý: khác với tiếng Anh ("look for"), "suchen" đi thẳng với Akkusativ KHÔNG cần giới từ (Ich suche eine Jacke).',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich suche ein gutes Wörterbuch.',
        translation: 'Tôi đang tìm một cuốn từ điển tốt.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_shop_18',
    topicId: 'a1_shopping',
    cefrLevel: GermanCefrLevel.a1,
    word: 'finden',
    wordType: StudyWordType.verb,
    grammarForm: 'findet · hat gefunden',
    phonetic: '/ˈfɪndn̩/',
    meanings: ['Tìm thấy', 'Cảm thấy / Nhận xét (Wie findest du...?)'],
    explanation:
        'Thuộc chuẩn A1. Có 2 nghĩa cực kỳ hay dùng: tìm ra đồ vật VÀ đưa ra ý kiến cá nhân ("Ich finde das Kleid sehr schön").',
    examples: [
      StudyExampleSentence(
        sentence: 'Wie findest du diese Farbe?',
        translation: 'Bạn thấy màu này thế nào?',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_shop_19',
    topicId: 'a1_shopping',
    cefrLevel: GermanCefrLevel.a1,
    word: 'billig',
    wordType: StudyWordType.adjective,
    grammarForm: 'billiger · am billigsten',
    phonetic: '/ˈbɪlɪç/',
    meanings: ['Rẻ', 'Giá rẻ'],
    explanation:
        'Thuộc chuẩn A1. Nếu muốn khen "giá phải chăng, hời" (sắc thái lịch sự hơn "rẻ tiền"), người Đức hay dùng "günstig" hoặc "preiswert".',
    examples: [
      StudyExampleSentence(
        sentence: 'Die Schuhe waren im Ausverkauf sehr billig.',
        translation: 'Đôi giày trong đợt xả hàng rất rẻ.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a1_shop_20',
    topicId: 'a1_shopping',
    cefrLevel: GermanCefrLevel.a1,
    word: 'teuer',
    wordType: StudyWordType.adjective,
    grammarForm: 'teurer · am teuersten',
    phonetic: '/ˈtɔɪ̯ɐ/',
    meanings: ['Đắt đỏ', 'Mắc tiền'],
    explanation:
        'Thuộc chuẩn A1. Trái nghĩa với "billig / günstig". Khi thêm đuôi tính từ, chữ "e" ở giữa rụng đi: "ein teures Auto" (không phải teueres!).',
    examples: [
      StudyExampleSentence(
        sentence: 'Das Hotel ist mir leider zu teuer.',
        translation: 'Khách sạn đó tiếc là quá đắt đối với tôi.',
      ),
    ],
  ),
];
