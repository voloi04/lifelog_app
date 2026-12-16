import '../../models/study_model.dart';

/// Toàn bộ từ vựng tiếng Đức trình độ **A2 & B1 (Goethe-Zertifikat A2 / B1)**
/// gồm 7 chủ đề mở rộng & chuyên sâu (5 chủ đề A2 + 2 chủ đề B1, tổng 142 từ).
const List<GermanVocabWord> kGermanVocabA2B1 = <GermanVocabWord>[
  // ===========================================================================
  // 8. CÔNG VIỆC & NGHỀ NGHIỆP (a2_work) — 22 từ (A2)
  // ===========================================================================
  GermanVocabWord(
    id: 'de_a2_work_01',
    topicId: 'a2_work',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Beruf',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Berufe',
    phonetic: '/bəˈʁuːf/',
    meanings: ['Nghề nghiệp', 'Chuyên môn'],
    explanation:
        'Thuộc chuẩn A2 (gặp từ cuối A1). Mẫu câu hỏi nghề nghiệp chuẩn: "Was sind Sie von Beruf?" (Ông/bà làm nghề gì?).',
    examples: [
      StudyExampleSentence(
        sentence: 'Was bist du von Beruf? – Ich bin Softwareentwickler.',
        translation: 'Bạn làm nghề gì? – Tôi là lập trình viên phần mềm.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_work_02',
    topicId: 'a2_work',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Arbeit',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Arbeiten',
    phonetic: '/ˈaʁbaɪ̯t/',
    meanings: ['Công việc', 'Việc làm', 'Nơi làm việc'],
    explanation:
        'Thuộc chuẩn A1–A2. Danh từ giống cái (die). Cụm quen thuộc: "zur Arbeit gehen" (đi làm), "bei der Arbeit sein" (đang ở chỗ làm).',
    examples: [
      StudyExampleSentence(
        sentence: 'Die Arbeit im Team macht mir viel Spaß.',
        translation: 'Làm việc theo nhóm mang lại cho tôi rất nhiều niềm vui.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_work_03',
    topicId: 'a2_work',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Büro',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Büros',
    phonetic: '/byˈʁoː/',
    meanings: ['Văn phòng', 'Phòng làm việc'],
    explanation:
        'Thuộc chuẩn A2. Từ mượn tiếng Pháp, giống trung (das), số nhiều thêm "-s". Cụm: "im Büro" (trong văn phòng), "ins Büro" (tới văn phòng).',
    examples: [
      StudyExampleSentence(
        sentence: 'Montags arbeite ich im Büro, freitags im Homeoffice.',
        translation: 'Thứ Hai tôi làm ở văn phòng, thứ Sáu làm tại nhà.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_work_04',
    topicId: 'a2_work',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Firma',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Firmen',
    phonetic: '/ˈfɪʁma/',
    meanings: ['Công ty', 'Doanh nghiệp'],
    explanation:
        'Thuộc chuẩn A2. Danh từ giống cái (die), số nhiều bất quy tắc "die Firmen". Làm cho công ty dùng giới từ "bei" (bei einer Firma arbeiten).',
    examples: [
      StudyExampleSentence(
        sentence: 'Er arbeitet seit fünf Jahren bei einer großen Firma.',
        translation: 'Anh ấy đã làm việc năm năm tại một công ty lớn.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_work_05',
    topicId: 'a2_work',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Chef',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Chefs',
    phonetic: '/ʃɛf/',
    meanings: ['Sếp (nam)', 'Giám đốc / Quản lý'],
    explanation:
        'Thuộc chuẩn A2. Chữ "Ch" ở đây đọc là /ʃ/ theo tiếng Pháp. Dạng nữ là "die Chefin".',
    examples: [
      StudyExampleSentence(
        sentence: 'Mein Chef hat morgen ein wichtiges Meeting.',
        translation: 'Sếp của tôi ngày mai có một cuộc họp quan trọng.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_work_06',
    topicId: 'a2_work',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Gehalt',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Gehälter',
    phonetic: '/ɡəˈhalt/',
    meanings: ['Tiền lương (nhân viên văn phòng)'],
    explanation:
        'Thuộc chuẩn A2. Mang giống trung (das) khi nghĩa là tiền lương. Ở Đức hay phân biệt Bruttogehalt (lương trước thuế) và Nettogehalt (thực lĩnh).',
    examples: [
      StudyExampleSentence(
        sentence: 'Am Ende des Monats bekomme ich mein Gehalt.',
        translation: 'Cuối tháng tôi nhận tiền lương.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_work_07',
    topicId: 'a2_work',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Vertrag',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Verträge',
    phonetic: '/fɛɐ̯ˈtʁaːk/',
    meanings: ['Hợp đồng'],
    explanation:
        'Thuộc chuẩn A2. Ghép phổ biến: der Arbeitsvertrag (hợp đồng lao động), der Mietvertrag (hợp đồng thuê nhà). Động từ: "unterschreiben" (ký).',
    examples: [
      StudyExampleSentence(
        sentence: 'Gestern habe ich meinen neuen Arbeitsvertrag unterschrieben.',
        translation: 'Hôm qua tôi đã ký hợp đồng lao động mới.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_work_08',
    topicId: 'a2_work',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Bewerbung',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Bewerbungen',
    phonetic: '/bəˈvɛʁbʊŋ/',
    meanings: ['Hồ sơ xin việc', 'Đơn ứng tuyển'],
    explanation:
        'Thuộc chuẩn A2. Đuôi "-ung" luôn giống cái (die). Gồm CV (der Lebenslauf) và thư xin việc (das Anschreiben).',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich habe heute drei Bewerbungen abgeschickt.',
        translation: 'Hôm nay tôi đã gửi đi ba bộ hồ sơ xin việc.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_work_09',
    topicId: 'a2_work',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Vorstellungsgespräch',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Vorstellungsgespräche',
    phonetic: '/ˈfoːɐ̯ʃtɛlʊŋsɡəˌʃpʁɛːç/',
    meanings: ['Buổi phỏng vấn xin việc'],
    explanation:
        'Thuộc chuẩn A2–B1. Ví dụ điển hình của danh từ ghép tiếng Đức (Vorstellung + s + das Gespräch) → lấy giống trung (das) của từ cuối.',
    examples: [
      StudyExampleSentence(
        sentence: 'Am Donnerstag habe ich ein Vorstellungsgespräch.',
        translation: 'Thứ Năm tới tôi có một buổi phỏng vấn xin việc.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_work_10',
    topicId: 'a2_work',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Erfahrung',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Erfahrungen',
    phonetic: '/ɛɐ̯ˈfaːʁʊŋ/',
    meanings: ['Kinh nghiệm', 'Trải nghiệm'],
    explanation:
        'Thuộc chuẩn A2. Đuôi "-ung" giống cái (die). Cụm chuẩn: "Erfahrung sammeln" (tích lũy kinh nghiệm), "Berufserfahrung" (kinh nghiệm làm việc).',
    examples: [
      StudyExampleSentence(
        sentence: 'Sie hat viel Erfahrung im Projektmanagement.',
        translation: 'Cô ấy có nhiều kinh nghiệm trong quản lý dự án.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_work_11',
    topicId: 'a2_work',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Aufgabe',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Aufgaben',
    phonetic: '/ˈaʊ̯fˌɡaːbə/',
    meanings: ['Nhiệm vụ', 'Đầu việc', 'Bài tập'],
    explanation:
        'Thuộc chuẩn A2. Danh từ giống cái (die). Cụm: "eine Aufgabe erledigen" (hoàn thành một nhiệm vụ).',
    examples: [
      StudyExampleSentence(
        sentence: 'Diese Aufgabe müssen wir bis Freitag fertigstellen.',
        translation: 'Nhiệm vụ này chúng ta phải làm xong trước thứ Sáu.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_work_12',
    topicId: 'a2_work',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Termin',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Termine',
    phonetic: '/tɛʁˈmiːn/',
    meanings: ['Cuộc hẹn', 'Lịch hẹn (bác sĩ, hành chính, đối tác)'],
    explanation:
        'Thuộc chuẩn A2. Văn hóa Đức cực coi trọng lịch hẹn: "einen Termin vereinbaren" (đặt hẹn), "einen Termin absagen" (hủy hẹn).',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich möchte gern einen Termin beim Arzt vereinbaren.',
        translation: 'Tôi muốn đặt một lịch hẹn khám với bác sĩ.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_work_13',
    topicId: 'a2_work',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Besprechung',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Besprechungen',
    phonetic: '/bəˈʃpʁɛçʊŋ/',
    meanings: ['Cuộc họp', 'Buổi thảo luận công việc'],
    explanation:
        'Thuộc chuẩn A2. Từ thuần Đức của "das Meeting". Đuôi "-ung" luôn là giống cái (die).',
    examples: [
      StudyExampleSentence(
        sentence: 'Die Besprechung dauert ungefähr eine Stunde.',
        translation: 'Cuộc họp kéo dài khoảng một tiếng đồng hồ.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_work_14',
    topicId: 'a2_work',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Urlaub',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Urlaube',
    phonetic: '/ˈuːɐ̯laʊ̯p/',
    meanings: ['Kỳ nghỉ phép', 'Chuyến nghỉ dưỡng'],
    explanation:
        'Thuộc chuẩn A2. Dùng cho người đi làm nghỉ phép ("Urlaub nehmen"), còn học sinh/sinh viên nghỉ hè gọi là "die Ferien".',
    examples: [
      StudyExampleSentence(
        sentence: 'Im August mache ich zwei Wochen Urlaub.',
        translation: 'Tháng Tám tôi nghỉ phép hai tuần.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_work_15',
    topicId: 'a2_work',
    cefrLevel: GermanCefrLevel.a2,
    word: 'arbeiten',
    wordType: StudyWordType.verb,
    grammarForm: 'arbeitet · hat gearbeitet',
    phonetic: '/ˈaʁbaɪ̯tn̩/',
    meanings: ['Làm việc'],
    explanation:
        'Thuộc chuẩn A1–A2. Gốc kết thúc bằng "-t" nên chèn "-e-" khi chia (du arbeitest, er arbeitet, ihr arbeitet).',
    examples: [
      StudyExampleSentence(
        sentence: 'Sie arbeitet seit einem Jahr als Designerin.',
        translation: 'Cô ấy làm thiết kế được một năm nay rồi.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_work_16',
    topicId: 'a2_work',
    cefrLevel: GermanCefrLevel.a2,
    word: 'verdienen',
    wordType: StudyWordType.verb,
    grammarForm: 'verdient · hat verdient',
    phonetic: '/fɛɐ̯ˈdiːnən/',
    meanings: ['Kiếm tiền', 'Xứng đáng'],
    explanation:
        'Thuộc chuẩn A2. Tiền tố "ver-" không tách (hat verdient). Vừa dùng cho thu nhập ("Geld verdienen") vừa dùng cho sự xứng đáng.',
    examples: [
      StudyExampleSentence(
        sentence: 'Nach so viel Arbeit hast du eine Pause verdient.',
        translation: 'Sau chừng ấy công việc, bạn xứng đáng được nghỉ ngơi.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_work_17',
    topicId: 'a2_work',
    cefrLevel: GermanCefrLevel.a2,
    word: 'sich bewerben',
    wordType: StudyWordType.verb,
    grammarForm: 'bewirbt sich · hat sich beworben',
    phonetic: '/zɪç bəˈvɛʁbn̩/',
    meanings: ['Ứng tuyển', 'Nộp đơn xin việc'],
    explanation:
        'Thuộc chuẩn A2. Động từ phản thân đổi nguyên âm e → i (du bewirbst dich). Giới từ cố định: "sich bewerben um + Akkusativ" (ứng tuyển vị trí nào).',
    examples: [
      StudyExampleSentence(
        sentence: 'Er bewirbt sich um eine Stelle in München.',
        translation: 'Anh ấy đang ứng tuyển một vị trí công việc ở Munich.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_work_18',
    topicId: 'a2_work',
    cefrLevel: GermanCefrLevel.a2,
    word: 'kündigen',
    wordType: StudyWordType.verb,
    grammarForm: 'kündigt · hat gekündigt',
    phonetic: '/ˈkʏndɪɡn̩/',
    meanings: ['Nghỉ việc', 'Chấm dứt hợp đồng (nhà, mạng, việc)'],
    explanation:
        'Thuộc chuẩn A2–B1. Động từ rất quan trọng trong đời sống ở Đức: dùng khi hủy hợp đồng nhà, sim điện thoại, bảo hiểm hoặc xin nghỉ việc.',
    examples: [
      StudyExampleSentence(
        sentence: 'Man muss den Mietvertrag drei Monate vorher kündigen.',
        translation: 'Phải báo hủy hợp đồng thuê nhà trước ba tháng.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_work_19',
    topicId: 'a2_work',
    cefrLevel: GermanCefrLevel.a2,
    word: 'organisieren',
    wordType: StudyWordType.verb,
    grammarForm: 'organisiert · hat organisiert',
    phonetic: '/ɔʁɡaniˈziːʁən/',
    meanings: ['Tổ chức', 'Sắp xếp'],
    explanation:
        'Thuộc chuẩn A2. Mẹo ngữ pháp vàng: MỌI động từ đuôi "-ieren" KHÔNG thêm "ge-" ở thì Perfekt (organisiert, studiert, telefoniert)!',
    examples: [
      StudyExampleSentence(
        sentence: 'Wir organisieren nächste Woche ein kleines Fest.',
        translation: 'Tuần tới chúng tôi sẽ tổ chức một bữa tiệc nhỏ.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_work_20',
    topicId: 'a2_work',
    cefrLevel: GermanCefrLevel.a2,
    word: 'planen',
    wordType: StudyWordType.verb,
    grammarForm: 'plant · hat geplant',
    phonetic: '/ˈplaːnən/',
    meanings: ['Lên kế hoạch', 'Dự định'],
    explanation:
        'Thuộc chuẩn A2. Động từ có quy tắc hoàn toàn. Danh từ tương ứng là "der Plan" (kế hoạch).',
    examples: [
      StudyExampleSentence(
        sentence: 'Wir planen eine Reise durch Süddeutschland.',
        translation: 'Chúng tôi đang lên kế hoạch cho chuyến đi xuyên miền Nam nước Đức.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_work_21',
    topicId: 'a2_work',
    cefrLevel: GermanCefrLevel.a2,
    word: 'erfolgreich',
    wordType: StudyWordType.adjective,
    grammarForm: 'erfolgreicher · am erfolgreichsten',
    phonetic: '/ɛɐ̯ˈfɔlkʁaɪ̯ç/',
    meanings: ['Thành công', 'Đạt kết quả tốt'],
    explanation:
        'Thuộc chuẩn A2. Ghép từ "der Erfolg" (sự thành công) + "-reich" (giàu có, đầy).',
    examples: [
      StudyExampleSentence(
        sentence: 'Unser Projekt war dieses Jahr sehr erfolgreich.',
        translation: 'Dự án của chúng tôi năm nay đã rất thành công.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_work_22',
    topicId: 'a2_work',
    cefrLevel: GermanCefrLevel.a2,
    word: 'pünktlich',
    wordType: StudyWordType.adjective,
    grammarForm: 'pünktlicher · am pünktlichsten',
    phonetic: '/ˈpʏŋktlɪç/',
    meanings: ['Đúng giờ'],
    explanation:
        'Thuộc chuẩn A2. Tính từ biểu tượng cho tác phong đúng giờ của người Đức! Trái nghĩa là "unpünktlich".',
    examples: [
      StudyExampleSentence(
        sentence: 'Bitte sei morgen pünktlich um acht Uhr da.',
        translation: 'Ngày mai làm ơn có mặt đúng 8 giờ nhé.',
      ),
    ],
  ),

  // ===========================================================================
  // 9. HỌC TẬP & TRƯỜNG LỚP (a2_education) — 20 từ (A2)
  // ===========================================================================
  GermanVocabWord(
    id: 'de_a2_edu_01',
    topicId: 'a2_education',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Schule',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Schulen',
    phonetic: '/ˈʃuːlə/',
    meanings: ['Trường học (phổ thông)'],
    explanation:
        'Thuộc chuẩn A1–A2. Dùng cho trường tiểu học/trung học hoặc trường ngôn ngữ (die Sprachschule). Đại học dùng "die Universität".',
    examples: [
      StudyExampleSentence(
        sentence: 'Die Schule beginnt um halb acht.',
        translation: 'Trường học bắt đầu lúc bảy giờ rưỡi.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_edu_02',
    topicId: 'a2_education',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Universität',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Universitäten',
    phonetic: '/univɛʁziˈtɛːt/',
    meanings: ['Trường đại học'],
    explanation:
        'Thuộc chuẩn A2. Mẹo giống cực dễ nhớ: MỌI danh từ đuôi "-tät" LUÔN mang giống cái (die)! Viết ngắn thông dụng là "die Uni".',
    examples: [
      StudyExampleSentence(
        sentence: 'Sie studiert Medizin an der Universität Heidelberg.',
        translation: 'Cô ấy học ngành Y tại Đại học Heidelberg.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_edu_03',
    topicId: 'a2_education',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Kurs',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Kurse',
    phonetic: '/kʊʁs/',
    meanings: ['Khóa học'],
    explanation:
        'Thuộc chuẩn A1–A2. Danh từ giống đực (der): der Deutschkurs (khóa tiếng Đức), der Integrationskurs (khóa hội nhập).',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich besuche einen Deutschkurs für das Niveau A2.',
        translation: 'Tôi đang theo học một khóa tiếng Đức trình độ A2.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_edu_04',
    topicId: 'a2_education',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Prüfung',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Prüfungen',
    phonetic: '/ˈpʁyːfʊŋ/',
    meanings: ['Kỳ thi', 'Bài thi chứng chỉ'],
    explanation:
        'Thuộc chuẩn A2. Đuôi "-ung" giống cái (die). Bộ cụm động từ thi cử: "eine Prüfung machen" (đi thi), "bestehen" (đậu), "durchfallen" (trượt).',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich bereite mich gut auf die Goethe-Prüfung vor.',
        translation: 'Tôi đang chuẩn bị kỹ lưỡng cho kỳ thi Goethe.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_edu_05',
    topicId: 'a2_education',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Zeugnis',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Zeugnisse',
    phonetic: '/ˈtsɔɪ̯knɪs/',
    meanings: ['Bảng điểm', 'Bằng tốt nghiệp / Chứng nhận'],
    explanation:
        'Thuộc chuẩn A2. Danh từ đuôi "-nis" đa số mang giống trung (das), số nhiều gấp đôi "s" thành "-nisse".',
    examples: [
      StudyExampleSentence(
        sentence: 'Am Ende des Schuljahres bekommen alle Schüler ihr Zeugnis.',
        translation: 'Cuối năm học tất cả học sinh đều nhận bảng điểm của mình.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_edu_06',
    topicId: 'a2_education',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Hausaufgabe',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Hausaufgaben',
    phonetic: '/ˈhaʊ̯sʔaʊ̯fˌɡaːbə/',
    meanings: ['Bài tập về nhà'],
    explanation:
        'Thuộc chuẩn A1–A2. Thường dùng ở dạng số nhiều "die Hausaufgaben machen" (làm bài tập về nhà).',
    examples: [
      StudyExampleSentence(
        sentence: 'Hast du schon alle Hausaufgaben gemacht?',
        translation: 'Bạn đã làm hết bài tập về nhà chưa?',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_edu_07',
    topicId: 'a2_education',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Wörterbuch',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Wörterbücher',
    phonetic: '/ˈvœʁtɐˌbuːx/',
    meanings: ['Cuốn từ điển'],
    explanation:
        'Thuộc chuẩn A1–A2. Ghép từ "Wörter" (các từ) + "das Buch" (sách) → giống trung (das).',
    examples: [
      StudyExampleSentence(
        sentence: 'Bei unbekannten Wörtern schaue ich im Wörterbuch nach.',
        translation: 'Gặp từ lạ tôi tra trong từ điển.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_edu_08',
    topicId: 'a2_education',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Unterricht',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/ˈʊntɐˌʁɪçt/',
    meanings: ['Giờ học', 'Buổi giảng dạy'],
    explanation:
        'Thuộc chuẩn A2. Danh từ giống đực (der), không đếm được. Dùng "im Unterricht" (trong giờ học).',
    examples: [
      StudyExampleSentence(
        sentence: 'Im Unterricht sprechen wir fast nur Deutsch.',
        translation: 'Trong giờ học chúng tôi gần như chỉ nói tiếng Đức.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_edu_09',
    topicId: 'a2_education',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Lehrer',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Lehrer',
    phonetic: '/ˈleːʁɐ/',
    meanings: ['Thầy giáo', 'Giáo viên (nam)'],
    explanation:
        'Thuộc chuẩn A1–A2. Danh từ chỉ nghề nghiệp nam đuôi "-er" mang giống đực (der); nữ giáo viên là "die Lehrerin".',
    examples: [
      StudyExampleSentence(
        sentence: 'Unser Deutschlehrer erklärt die Grammatik sehr klar.',
        translation: 'Thầy giáo tiếng Đức của chúng tôi giải thích ngữ pháp rất dễ hiểu.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_edu_10',
    topicId: 'a2_education',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Student',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Studenten',
    phonetic: '/ʃtuˈdɛnt/',
    meanings: ['Sinh viên đại học (nam)'],
    explanation:
        'Thuộc chuẩn A2. CHÚ Ý: "Student/Studentin" CHỈ dùng cho sinh viên đại học! Học sinh cấp 1–3 phải dùng "der Schüler / die Schülerin".',
    examples: [
      StudyExampleSentence(
        sentence: 'Als Student bekommt man Rabatt im Museum.',
        translation: 'Là sinh viên bạn sẽ được giảm giá vé vào bảo tàng.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_edu_11',
    topicId: 'a2_education',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Bibliothek',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Bibliotheken',
    phonetic: '/biblioˈteːk/',
    meanings: ['Thư viện'],
    explanation:
        'Thuộc chuẩn A2. Danh từ giống cái (die). Sinh viên ở Đức thường gọi tắt thân mật là "die Bib".',
    examples: [
      StudyExampleSentence(
        sentence: 'In der Bibliothek kann man ruhig lernen.',
        translation: 'Trong thư viện có thể học bài rất yên tĩnh.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_edu_12',
    topicId: 'a2_education',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Fach',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Fächer',
    phonetic: '/fax/',
    meanings: ['Môn học', 'Ngành học', 'Ngăn tủ'],
    explanation:
        'Thuộc chuẩn A2. Danh từ giống trung (das), số nhiều "die Fächer". Môn yêu thích là "das Lieblingsfach".',
    examples: [
      StudyExampleSentence(
        sentence: 'Mathematik war früher mein Lieblingsfach.',
        translation: 'Toán học trước đây là môn học yêu thích của tôi.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_edu_13',
    topicId: 'a2_education',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Note',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Noten',
    phonetic: '/ˈnoːtə/',
    meanings: ['Điểm số (thang 1–6 ở Đức)', 'Nốt nhạc'],
    explanation:
        'Thuộc chuẩn A2. Lưu ý thú vị ở Đức: thang điểm ngược với Việt Nam — điểm 1 là xuất sắc nhất (sehr gut), điểm 6 là kém nhất!',
    examples: [
      StudyExampleSentence(
        sentence: 'Sie hat eine sehr gute Note in Deutsch bekommen.',
        translation: 'Cô ấy đã đạt một điểm số rất cao môn tiếng Đức.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_edu_14',
    topicId: 'a2_education',
    cefrLevel: GermanCefrLevel.a2,
    word: 'lernen',
    wordType: StudyWordType.verb,
    grammarForm: 'lernt · hat gelernt',
    phonetic: '/ˈlɛʁnən/',
    meanings: ['Học', 'Học thuộc', 'Học kỹ năng'],
    explanation:
        'Thuộc chuẩn A1–A2. Dùng cho việc học kiến thức, học ngoại ngữ, học lái xe. Khác với "studieren" (chỉ dùng cho học đại học).',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich lerne jeden Tag zwanzig neue Vokabeln.',
        translation: 'Mỗi ngày tôi học hai mươi từ vựng mới.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_edu_15',
    topicId: 'a2_education',
    cefrLevel: GermanCefrLevel.a2,
    word: 'studieren',
    wordType: StudyWordType.verb,
    grammarForm: 'studiert · hat studiert',
    phonetic: '/ʃtuˈdiːʁən/',
    meanings: ['Học đại học', 'Theo học chuyên ngành'],
    explanation:
        'Thuộc chuẩn A2. Đuôi "-ieren" không thêm "ge-" ở Perfekt (hat studiert). CHỈ dùng cho bậc đại học, không dùng cho học sinh phổ thông.',
    examples: [
      StudyExampleSentence(
        sentence: 'Mein Cousin studiert Architektur in Berlin.',
        translation: 'Anh họ tôi học ngành Kiến trúc ở Berlin.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_edu_16',
    topicId: 'a2_education',
    cefrLevel: GermanCefrLevel.a2,
    word: 'üben',
    wordType: StudyWordType.verb,
    grammarForm: 'übt · hat geübt',
    phonetic: '/ˈyːbn̩/',
    meanings: ['Luyện tập', 'Thực hành'],
    explanation:
        'Thuộc chuẩn A2. Dùng cho luyện nói, luyện viết, luyện nhạc cụ. Danh từ là "die Übung" (bài tập thực hành).',
    examples: [
      StudyExampleSentence(
        sentence: 'Um fließend zu sprechen, muss man regelmäßig üben.',
        translation: 'Để nói trôi chảy thì phải luyện tập đều đặn.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_edu_17',
    topicId: 'a2_education',
    cefrLevel: GermanCefrLevel.a2,
    word: 'wiederholen',
    wordType: StudyWordType.verb,
    grammarForm: 'wiederholt · hat wiederholt',
    phonetic: '/viːdɐˈhoːlən/',
    meanings: ['Ôn lại', 'Nhắc lại / Lặp lại'],
    explanation:
        'Thuộc chuẩn A2. Với nghĩa "nhắc lại / ôn tập", trọng âm rơi vào "-ho-" nên KHÔNG tách và Perfekt là "hat wiederholt".',
    examples: [
      StudyExampleSentence(
        sentence: 'Können Sie den Satz bitte noch einmal wiederholen?',
        translation: 'Thầy/cô có thể nhắc lại câu đó một lần nữa được không ạ?',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_edu_18',
    topicId: 'a2_education',
    cefrLevel: GermanCefrLevel.a2,
    word: 'bestehen',
    wordType: StudyWordType.verb,
    grammarForm: 'besteht · hat bestanden',
    phonetic: '/bəˈʃteːən/',
    meanings: ['Thi đậu / Vượt qua kỳ thi', 'Bao gồm (aus + Dativ)'],
    explanation:
        'Thuộc chuẩn A2. Tiền tố "be-" không tách (hat bestanden). Rất hay gặp trong lời chúc thi cử: "Viel Erfolg, du bestehst bestimmt!".',
    examples: [
      StudyExampleSentence(
        sentence: 'Hurra, ich habe die B1-Prüfung bestanden!',
        translation: 'Hoan hô, tôi đã thi đậu chứng chỉ B1 rồi!',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_edu_19',
    topicId: 'a2_education',
    cefrLevel: GermanCefrLevel.a2,
    word: 'durchfallen',
    wordType: StudyWordType.verb,
    grammarForm: 'fällt durch · ist durchgefallen',
    phonetic: '/ˈdʊʁçˌfalən/',
    meanings: ['Thi trượt', 'Không đạt kỳ thi'],
    explanation:
        'Thuộc chuẩn A2. Động từ tách, Perfekt chia với "sein" (ist durchgefallen). Đi kèm giới từ "bei der Prüfung".',
    examples: [
      StudyExampleSentence(
        sentence: 'Er hat wenig gelernt und ist bei der Prüfung durchgefallen.',
        translation: 'Cậu ấy học ít quá nên đã thi trượt.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_edu_20',
    topicId: 'a2_education',
    cefrLevel: GermanCefrLevel.a2,
    word: 'erklären',
    wordType: StudyWordType.verb,
    grammarForm: 'erklärt · hat erklärt',
    phonetic: '/ɛɐ̯ˈklɛːʁən/',
    meanings: ['Giải thích', 'Giảng giải'],
    explanation:
        'Thuộc chuẩn A2. Tiền tố "er-" không tách (hat erklärt). Cấu trúc chuẩn: jemandem (Dativ) etwas (Akkusativ) erklären.',
    examples: [
      StudyExampleSentence(
        sentence: 'Kannst du mir diese Regel kurz erklären?',
        translation: 'Bạn có thể giải thích nhanh giúp mình quy tắc này không?',
      ),
    ],
  ),

  // ===========================================================================
  // 10. SỨC KHỎE & CƠ THỂ (a2_health) — 20 từ (A2)
  // ===========================================================================
  GermanVocabWord(
    id: 'de_a2_hlth_01',
    topicId: 'a2_health',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Gesundheit',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/ɡəˈzʊnthaɪ̯t/',
    meanings: ['Sức khỏe', 'Chúc sức khỏe (khi ai đó hắt xì)'],
    explanation:
        'Thuộc chuẩn A2. Mẹo vàng: MỌI danh từ đuôi "-heit" và "-keit" LUÔN mang giống cái (die)! Khi ai đó hắt hơi, người Đức lịch sự nói "Gesundheit!".',
    examples: [
      StudyExampleSentence(
        sentence: 'Gesundheit ist wichtiger als Geld.',
        translation: 'Sức khỏe quan trọng hơn tiền bạc.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_hlth_02',
    topicId: 'a2_health',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Körper',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Körper',
    phonetic: '/ˈkœʁpɐ/',
    meanings: ['Cơ thể', 'Thân thể'],
    explanation:
        'Thuộc chuẩn A2. Danh từ giống đực (der), số nhiều không đổi.',
    examples: [
      StudyExampleSentence(
        sentence: 'Ausreichend Schlaf ist sehr wichtig für den Körper.',
        translation: 'Ngủ đủ giấc rất quan trọng cho cơ thể.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_hlth_03',
    topicId: 'a2_health',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Kopf',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Köpfe',
    phonetic: '/kɔpf/',
    meanings: ['Cái đầu'],
    explanation:
        'Thuộc chuẩn A1–A2. Danh từ giống đực (der). Ghép phổ biến: "Kopfschmerzen haben" (bị đau đầu).',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich habe heute starke Kopfschmerzen.',
        translation: 'Hôm nay tôi bị đau đầu dữ dội.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_hlth_04',
    topicId: 'a2_health',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Bauch',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Bäuche',
    phonetic: '/baʊ̯x/',
    meanings: ['Bụng'],
    explanation:
        'Thuộc chuẩn A2. Danh từ giống đực (der). Đau bụng là "Bauchschmerzen".',
    examples: [
      StudyExampleSentence(
        sentence: 'Mein Bauch tut seit heute Morgen weh.',
        translation: 'Bụng tôi bị đau từ sáng nay.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_hlth_05',
    topicId: 'a2_health',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Rücken',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Rücken',
    phonetic: '/ˈʁʏkn̩/',
    meanings: ['Lưng'],
    explanation:
        'Thuộc chuẩn A2. Danh từ giống đực (der). Rất hay gặp với dân văn phòng: "Rückenschmerzen" (đau lưng).',
    examples: [
      StudyExampleSentence(
        sentence: 'Schwimmen ist sehr gut für den Rücken.',
        translation: 'Bơi lội rất tốt cho lưng.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_hlth_06',
    topicId: 'a2_health',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Herz',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Herzen',
    phonetic: '/hɛʁts/',
    meanings: ['Trái tim', 'Tấm lòng'],
    explanation:
        'Thuộc chuẩn A2. Danh từ giống trung (das) đặc biệt (ở Dativ có thể gặp "von ganzem Herzen" — từ tận đáy lòng).',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich danke dir von ganzem Herzen!',
        translation: 'Tôi cảm ơn bạn từ tận đáy lòng!',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_hlth_07',
    topicId: 'a2_health',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Arzt',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Ärzte',
    phonetic: '/aːɐ̯tst/',
    meanings: ['Bác sĩ (nam)'],
    explanation:
        'Thuộc chuẩn A1–A2. Nữ bác sĩ là "die Ärztin". Đi khám bác sĩ dùng giới từ "zum Arzt gehen" (chỉ người dùng "zu", không dùng "in"!).',
    examples: [
      StudyExampleSentence(
        sentence: 'Wenn das Fieber bleibt, geh bitte zum Arzt.',
        translation: 'Nếu cơn sốt vẫn còn thì hãy đi khám bác sĩ nhé.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_hlth_08',
    topicId: 'a2_health',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Praxis',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Praxen',
    phonetic: '/ˈpʁaksɪs/',
    meanings: ['Phòng khám bác sĩ', 'Thực tiễn / Thực hành'],
    explanation:
        'Thuộc chuẩn A2. Danh từ giống cái (die), số nhiều bất quy tắc "die Praxen". Ở Đức đi khám bệnh ban đầu thường tới "Arztpraxis" (phòng khám tư).',
    examples: [
      StudyExampleSentence(
        sentence: 'Die Praxis ist mittwochnachmittags geschlossen.',
        translation: 'Phòng khám đóng cửa vào các chiều thứ Tư.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_hlth_09',
    topicId: 'a2_health',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Rezept',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Rezepte',
    phonetic: '/ʁeˈtsɛpt/',
    meanings: ['Đơn thuốc bác sĩ', 'Công thức nấu ăn'],
    explanation:
        'Thuộc chuẩn A2. Danh từ giống trung (das) có 2 nghĩa rất hay gặp: đơn kê thuốc để mua ở hiệu thuốc VÀ công thức món ăn.',
    examples: [
      StudyExampleSentence(
        sentence: 'Für dieses Antibiotikum brauchen Sie ein Rezept.',
        translation: 'Với loại kháng sinh này ông/bà cần có đơn thuốc của bác sĩ.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_hlth_10',
    topicId: 'a2_health',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Medikament',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Medikamente',
    phonetic: '/medikaˈmɛnt/',
    meanings: ['Thuốc uống', 'Dược phẩm'],
    explanation:
        'Thuộc chuẩn A2. Danh từ đuôi "-ment" thường mang giống trung (das). Uống thuốc trong tiếng Đức dùng động từ "einnehmen" (chứ không dùng "trinken"!).',
    examples: [
      StudyExampleSentence(
        sentence: 'Nehmen Sie das Medikament dreimal täglich nach dem Essen ein.',
        translation: 'Ông/bà hãy uống thuốc ngày ba lần sau bữa ăn.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_hlth_11',
    topicId: 'a2_health',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Krankheit',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Krankheiten',
    phonetic: '/ˈkʁaŋkhaɪ̯t/',
    meanings: ['Căn bệnh', 'Ốm đau'],
    explanation:
        'Thuộc chuẩn A2. Đuôi "-heit" luôn giống cái (die). Trái nghĩa với "die Gesundheit".',
    examples: [
      StudyExampleSentence(
        sentence: 'Bewegung hilft gegen viele Krankheiten.',
        translation: 'Vận động giúp phòng tránh nhiều căn bệnh.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_hlth_12',
    topicId: 'a2_health',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Fieber',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/ˈfiːbɐ/',
    meanings: ['Cơn sốt'],
    explanation:
        'Thuộc chuẩn A2. Danh từ giống trung (das), thường dùng không mạo từ với "haben" (Ich habe Fieber = Tôi bị sốt).',
    examples: [
      StudyExampleSentence(
        sentence: 'Das Kind hat 39 Grad Fieber.',
        translation: 'Đứa bé bị sốt 39 độ.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_hlth_13',
    topicId: 'a2_health',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Schmerz',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Schmerzen',
    phonetic: '/ʃmɛʁts/',
    meanings: ['Cơn đau', 'Nỗi đau'],
    explanation:
        'Thuộc chuẩn A2. Khi nói về triệu chứng cơ thể hầu như luôn dùng số nhiều "Schmerzen haben" (Kopfschmerzen, Zahnschmerzen...).',
    examples: [
      StudyExampleSentence(
        sentence: 'Nach der Behandlung habe ich keine Schmerzen mehr.',
        translation: 'Sau khi điều trị tôi không còn đau nữa.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_hlth_14',
    topicId: 'a2_health',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Husten',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/ˈhuːstn̩/',
    meanings: ['Cơn ho', 'Chứng ho'],
    explanation:
        'Thuộc chuẩn A2. Danh từ giống đực (der). Hay đi cùng "der Schnupfen" (sổ mũi) khi bị cảm lạnh (die Erkältung).',
    examples: [
      StudyExampleSentence(
        sentence: 'Gegen starken Husten hilft warmer Honigtee.',
        translation: 'Trà mật ong ấm giúp dịu cơn ho nặng.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_hlth_15',
    topicId: 'a2_health',
    cefrLevel: GermanCefrLevel.a2,
    word: 'sich fühlen',
    wordType: StudyWordType.verb,
    grammarForm: 'fühlt sich · hat sich gefühlt',
    phonetic: '/zɪç ˈfyːlən/',
    meanings: ['Cảm thấy (sức khỏe / tinh thần)'],
    explanation:
        'Thuộc chuẩn A2. Động từ phản thân với Akkusativ (ich fühle mich, du fühlst dich). Rất tự nhiên khi trả lời bác sĩ hoặc bạn bè.',
    examples: [
      StudyExampleSentence(
        sentence: 'Heute fühle ich mich schon viel besser.',
        translation: 'Hôm nay tôi đã cảm thấy khỏe hơn nhiều rồi.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_hlth_16',
    topicId: 'a2_health',
    cefrLevel: GermanCefrLevel.a2,
    word: 'untersuchen',
    wordType: StudyWordType.verb,
    grammarForm: 'untersucht · hat untersucht',
    phonetic: '/ʊntɐˈzuːxn̩/',
    meanings: ['Khám bệnh', 'Kiểm tra / Nghiên cứu kỹ'],
    explanation:
        'Thuộc chuẩn A2. Trọng âm rơi vào "-su-" nên KHÔNG tách và Perfekt là "hat untersucht". Danh từ là "die Untersuchung" (buổi khám).',
    examples: [
      StudyExampleSentence(
        sentence: 'Die Ärztin untersucht das kranke Kind sorgfältig.',
        translation: 'Nữ bác sĩ khám cẩn thận cho em bé bị ốm.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_hlth_17',
    topicId: 'a2_health',
    cefrLevel: GermanCefrLevel.a2,
    word: 'heilen',
    wordType: StudyWordType.verb,
    grammarForm: 'heilt · hat/ist geheilt',
    phonetic: '/ˈhaɪ̯lən/',
    meanings: ['Chữa khỏi', 'Lành lại (vết thương)'],
    explanation:
        'Thuộc chuẩn A2–B1. Khi là ngoại động từ (bác sĩ chữa cho bệnh nhân) dùng "haben"; khi tự lành dùng "sein".',
    examples: [
      StudyExampleSentence(
        sentence: 'Die kleine Wunde ist schnell geheilt.',
        translation: 'Vết thương nhỏ đã mau chóng lành lại.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_hlth_18',
    topicId: 'a2_health',
    cefrLevel: GermanCefrLevel.a2,
    word: 'wehtun',
    wordType: StudyWordType.verb,
    grammarForm: 'tut weh · hat wehgetan',
    phonetic: '/ˈveːˌtuːn/',
    meanings: ['Làm đau', 'Bị đau nhức'],
    explanation:
        'Thuộc chuẩn A2. Động từ tách cực kỳ phổ biến, luôn đi với Dativ chỉ người bị đau (Mein Kopf tut mir weh = Đầu tôi bị đau).',
    examples: [
      StudyExampleSentence(
        sentence: 'Seit gestern tut mir der Hals weh.',
        translation: 'Từ hôm qua cổ họng tôi bị đau.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_hlth_19',
    topicId: 'a2_health',
    cefrLevel: GermanCefrLevel.a2,
    word: 'gesund',
    wordType: StudyWordType.adjective,
    grammarForm: 'gesünder · am gesündesten',
    phonetic: '/ɡəˈzʊnt/',
    meanings: ['Khỏe mạnh', 'Lành mạnh (đồ ăn, lối sống)'],
    explanation:
        'Thuộc chuẩn A1–A2. Trái nghĩa với "krank" (ốm) hoặc "ungesund" (không tốt cho sức khỏe).',
    examples: [
      StudyExampleSentence(
        sentence: 'Wir achten auf eine gesunde Ernährung.',
        translation: 'Chúng tôi chú ý đến chế độ ăn uống lành mạnh.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_hlth_20',
    topicId: 'a2_health',
    cefrLevel: GermanCefrLevel.a2,
    word: 'krank',
    wordType: StudyWordType.adjective,
    grammarForm: 'kränker · am kränksten',
    phonetic: '/kʁaŋk/',
    meanings: ['Ốm', 'Bị bệnh'],
    explanation:
        'Thuộc chuẩn A1–A2. Cụm rất quan trọng ở Đức: "sich krankmelden" (báo nghỉ ốm với công ty/trường học).',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich bin leider krank und kann heute nicht kommen.',
        translation: 'Tiếc quá, tôi bị ốm nên hôm nay không thể đến được.',
      ),
    ],
  ),

  // ===========================================================================
  // 11. THỜI TIẾT, THIÊN NHIÊN & DU LỊCH (a2_travel) — 20 từ (A2)
  // ===========================================================================
  GermanVocabWord(
    id: 'de_a2_trv_01',
    topicId: 'a2_travel',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Wetter',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/ˈvɛtɐ/',
    meanings: ['Thời tiết'],
    explanation:
        'Thuộc chuẩn A1–A2. Danh từ giống trung (das), chủ đề mở lời kinh điển ở Đức ("Wie ist das Wetter heute?").',
    examples: [
      StudyExampleSentence(
        sentence: 'Bei schönem Wetter machen wir einen Ausflug.',
        translation: 'Trời đẹp chúng tôi sẽ đi dã ngoại.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_trv_02',
    topicId: 'a2_travel',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Sonne',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Sonnen',
    phonetic: '/ˈzɔnə/',
    meanings: ['Mặt trời', 'Ánh nắng'],
    explanation:
        'Thuộc chuẩn A2. Danh từ giống cái (die). Cụm chuẩn: "Die Sonne scheint" (Trời đang nắng).',
    examples: [
      StudyExampleSentence(
        sentence: 'Heute scheint den ganzen Tag die Sonne.',
        translation: 'Hôm nay mặt trời chiếu nắng cả ngày.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_trv_03',
    topicId: 'a2_travel',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Regen',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/ˈʁeːɡn̩/',
    meanings: ['Cơn mưa', 'Mưa'],
    explanation:
        'Thuộc chuẩn A2. Mẹo giống cực tiện: hầu hết hiện tượng thời tiết (der Regen, der Schnee, der Wind, der Nebel) đều mang giống đực (der)!',
    examples: [
      StudyExampleSentence(
        sentence: 'Nimm wegen des Regens einen Regenschirm mit.',
        translation: 'Vì trời mưa nên nhớ mang theo ô nhé.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_trv_04',
    topicId: 'a2_travel',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Schnee',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/ʃneː/',
    meanings: ['Tuyết'],
    explanation:
        'Thuộc chuẩn A2. Danh từ giống đực (der). Động từ tương ứng là "schneien" (Es schneit = Trời đang có tuyết rơi).',
    examples: [
      StudyExampleSentence(
        sentence: 'Im Dezember liegt in den Alpen viel Schnee.',
        translation: 'Tháng Mười Hai trên dãy Alps phủ rất nhiều tuyết.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_trv_05',
    topicId: 'a2_travel',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Wind',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Winde',
    phonetic: '/vɪnt/',
    meanings: ['Gió'],
    explanation:
        'Thuộc chuẩn A2. Danh từ giống đực (der). Tính từ là "windig" (Es ist heute sehr windig = Hôm nay rất nhiều gió).',
    examples: [
      StudyExampleSentence(
        sentence: 'An der Nordsee weht oft ein starker Wind.',
        translation: 'Ở vùng biển Bắc thường thổi những cơn gió mạnh.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_trv_06',
    topicId: 'a2_travel',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Wolke',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Wolken',
    phonetic: '/ˈvɔlkə/',
    meanings: ['Đám mây'],
    explanation:
        'Thuộc chuẩn A2. Danh từ giống cái (die). Tính từ "bewölkt" có nghĩa là "trời nhiều mây âm u".',
    examples: [
      StudyExampleSentence(
        sentence: 'Am Himmel sieht man heute keine einzige Wolke.',
        translation: 'Trên bầu trời hôm nay không thấy một gợn mây nào.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_trv_07',
    topicId: 'a2_travel',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Temperatur',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Temperaturen',
    phonetic: '/tɛmpəʁaˈtuːɐ̯/',
    meanings: ['Nhiệt độ'],
    explanation:
        'Thuộc chuẩn A2. Mẹo nhớ giống: danh từ đuôi "-ur" (die Kultur, die Natur, die Temperatur) thường mang giống cái (die).',
    examples: [
      StudyExampleSentence(
        sentence: 'Die Temperatur liegt heute bei 24 Grad.',
        translation: 'Nhiệt độ hôm nay ở mức 24 độ C.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_trv_08',
    topicId: 'a2_travel',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Meer',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Meere',
    phonetic: '/meːɐ̯/',
    meanings: ['Biển', 'Đại dương'],
    explanation:
        'Thuộc chuẩn A2. Danh từ giống trung (das). Dùng giới từ "an": "ans Meer fahren" (đi ra biển — Akkusativ), "am Meer liegen" (ở bên biển — Dativ).',
    examples: [
      StudyExampleSentence(
        sentence: 'Im Sommer fahren wir am liebsten ans Meer.',
        translation: 'Mùa hè chúng tôi thích đi biển nhất.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_trv_09',
    topicId: 'a2_travel',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Berg',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Berge',
    phonetic: '/bɛʁk/',
    meanings: ['Ngọn núi', 'Vùng núi (die Berge)'],
    explanation:
        'Thuộc chuẩn A2. Danh từ giống đực (der). Cụm quen thuộc: "in die Berge fahren" (đi lên núi du lịch).',
    examples: [
      StudyExampleSentence(
        sentence: 'Von diesem Berg hat man eine tolle Aussicht.',
        translation: 'Từ ngọn núi này có tầm nhìn tuyệt đẹp.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_trv_10',
    topicId: 'a2_travel',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Wald',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Wälder',
    phonetic: '/valt/',
    meanings: ['Khu rừng'],
    explanation:
        'Thuộc chuẩn A2. Danh từ giống đực (der), số nhiều "die Wälder". Nước Đức nổi tiếng với khu rừng Đen "der Schwarzwald".',
    examples: [
      StudyExampleSentence(
        sentence: 'Am Sonntag gehen wir im Wald spazieren.',
        translation: 'Chủ nhật chúng tôi đi dạo trong rừng.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_trv_11',
    topicId: 'a2_travel',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Fluss',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Flüsse',
    phonetic: '/flʊs/',
    meanings: ['Con sông'],
    explanation:
        'Thuộc chuẩn A2. Danh từ giống đực (der), số nhiều đổi u → ü (die Flüsse). Sông lớn nhất Đức là "der Rhein".',
    examples: [
      StudyExampleSentence(
        sentence: 'Der Fluss fließt mitten durch die Stadt.',
        translation: 'Con sông chảy ngang qua giữa lòng thành phố.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_trv_12',
    topicId: 'a2_travel',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Natur',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/naˈtuːɐ̯/',
    meanings: ['Thiên nhiên', 'Tự nhiên'],
    explanation:
        'Thuộc chuẩn A2. Đuôi "-ur" luôn giống cái (die). Rất hay đi trong cụm "in der Natur sein" (hòa mình vào thiên nhiên).',
    examples: [
      StudyExampleSentence(
        sentence: 'Nach einer langen Woche entspanne ich mich gern in der Natur.',
        translation: 'Sau một tuần dài tôi thích thư giãn giữa thiên nhiên.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_trv_13',
    topicId: 'a2_travel',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Reise',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Reisen',
    phonetic: '/ˈʁaɪ̯zə/',
    meanings: ['Chuyến du lịch', 'Chuyến đi xa'],
    explanation:
        'Thuộc chuẩn A2. Danh từ giống cái (die). Câu chúc lên đường bình an chuẩn Đức: "Gute Reise!".',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich wünsche euch eine wunderschöne Reise!',
        translation: 'Chúc các bạn có một chuyến du lịch thật tuyệt vời!',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_trv_14',
    topicId: 'a2_travel',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Koffer',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Koffer',
    phonetic: '/ˈkɔfɐ/',
    meanings: ['Cái vali'],
    explanation:
        'Thuộc chuẩn A2. Danh từ giống đực (der). Cụm: "den Koffer packen" (xếp hành lý vào vali).',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich muss heute Abend noch meinen Koffer packen.',
        translation: 'Tối nay tôi vẫn còn phải xếp vali.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_trv_15',
    topicId: 'a2_travel',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Reisepass',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Reisepässe',
    phonetic: '/ˈʁaɪ̯zəˌpas/',
    meanings: ['Hộ chiếu'],
    explanation:
        'Thuộc chuẩn A2. Ghép từ "Reise" + "der Pass" → giống đực (der). Có thể gọi ngắn gọn là "der Pass".',
    examples: [
      StudyExampleSentence(
        sentence: 'Vergiss deinen Reisepass am Flughafen nicht!',
        translation: 'Đừng quên hộ chiếu khi ra sân bay nhé!',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_trv_16',
    topicId: 'a2_travel',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Sehenswürdigkeit',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Sehenswürdigkeiten',
    phonetic: '/ˈzeːənsˌvʏʁdɪçkaɪ̯t/',
    meanings: ['Địa điểm tham quan nổi tiếng', 'Danh lam thắng cảnh'],
    explanation:
        'Thuộc chuẩn A2. Từ dài nhưng rất logic: sehen (xem) + würdig (đáng) + -keit (đuôi danh từ giống cái die) = thứ đáng để tham quan!',
    examples: [
      StudyExampleSentence(
        sentence: 'Das Brandenburger Tor ist eine berühmte Sehenswürdigkeit.',
        translation: 'Cổng Brandenburg là một điểm tham quan nổi tiếng.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_trv_17',
    topicId: 'a2_travel',
    cefrLevel: GermanCefrLevel.a2,
    word: 'regnen',
    wordType: StudyWordType.verb,
    grammarForm: 'regnet · hat geregnet',
    phonetic: '/ˈʁeːɡnən/',
    meanings: ['Trời mưa'],
    explanation:
        'Thuộc chuẩn A2. Động từ thời tiết luôn đi với chủ ngữ giả "es": "Es regnet" (Trời đang mưa), "Es hat geregnet" (Trời đã mưa).',
    examples: [
      StudyExampleSentence(
        sentence: 'Es regnet schon seit zwei Stunden.',
        translation: 'Trời đã mưa suốt hai tiếng đồng hồ rồi.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_trv_18',
    topicId: 'a2_travel',
    cefrLevel: GermanCefrLevel.a2,
    word: 'scheinen',
    wordType: StudyWordType.verb,
    grammarForm: 'scheint · hat geschienen',
    phonetic: '/ˈʃaɪ̯nən/',
    meanings: ['Chiếu sáng (mặt trời)', 'Có vẻ như'],
    explanation:
        'Thuộc chuẩn A2. Nghĩa A2 là chiếu sáng ("Die Sonne scheint"); lên B1 mở rộng nghĩa "có vẻ như" ("Er scheint müde zu sein").',
    examples: [
      StudyExampleSentence(
        sentence: 'Endlich scheint wieder die Sonne!',
        translation: 'Cuối cùng trời cũng nắng trở lại rồi!',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_trv_19',
    topicId: 'a2_travel',
    cefrLevel: GermanCefrLevel.a2,
    word: 'wandern',
    wordType: StudyWordType.verb,
    grammarForm: 'wandert · ist gewandert',
    phonetic: '/ˈvandɐn/',
    meanings: ['Đi bộ đường dài (leo núi/xuyên rừng)'],
    explanation:
        'Thuộc chuẩn A2. Hoạt động ngoài trời cực kỳ được yêu thích tại Đức! Perfekt chia với "sein" (ist gewandert).',
    examples: [
      StudyExampleSentence(
        sentence: 'Im Herbst wandern wir gern in den Bergen.',
        translation: 'Mùa thu chúng tôi thích đi bộ đường dài trên núi.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_trv_20',
    topicId: 'a2_travel',
    cefrLevel: GermanCefrLevel.a2,
    word: 'buchen',
    wordType: StudyWordType.verb,
    grammarForm: 'bucht · hat gebucht',
    phonetic: '/ˈbuːxn̩/',
    meanings: ['Đặt vé / Đặt phòng trước'],
    explanation:
        'Thuộc chuẩn A2. Dùng cho đặt vé máy bay (einen Flug buchen), đặt phòng khách sạn hoặc tour du lịch.',
    examples: [
      StudyExampleSentence(
        sentence: 'Wir haben den Flug schon vor zwei Monaten gebucht.',
        translation: 'Chúng tôi đã đặt vé máy bay từ hai tháng trước rồi.',
      ),
    ],
  ),

  // ===========================================================================
  // 12. CẢM XÚC & TÍNH CÁCH (a2_feelings) — 20 từ (A2)
  // ===========================================================================
  GermanVocabWord(
    id: 'de_a2_feel_01',
    topicId: 'a2_feelings',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Gefühl',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Gefühle',
    phonetic: '/ɡəˈfyːl/',
    meanings: ['Cảm xúc', 'Cảm giác'],
    explanation:
        'Thuộc chuẩn A2. Tiền tố "Ge-" giống trung (das). Cụm hay dùng: "Ich habe das Gefühl, dass..." (Tôi có cảm giác rằng...).',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich habe ein sehr gutes Gefühl bei dieser Prüfung.',
        translation: 'Tôi có cảm giác rất tốt về kỳ thi lần này.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_feel_02',
    topicId: 'a2_feelings',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Freude',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Freuden',
    phonetic: '/ˈfʁɔɪ̯də/',
    meanings: ['Niềm vui', 'Sự hân hoan'],
    explanation:
        'Thuộc chuẩn A2. Danh từ giống cái (die). Cụm đẹp: "jemandem eine Freude machen" (làm ai đó vui lòng).',
    examples: [
      StudyExampleSentence(
        sentence: 'Mit diesen Blumen machst du ihr eine große Freude.',
        translation: 'Với bó hoa này bạn sẽ làm cô ấy vô cùng vui sướng.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_feel_03',
    topicId: 'a2_feelings',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Angst',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Ängste',
    phonetic: '/aŋst/',
    meanings: ['Nỗi sợ hãi', 'Lo sợ'],
    explanation:
        'Thuộc chuẩn A2. Cấu trúc bắt buộc nhớ: "Angst haben vor + Dativ" (sợ cái gì đó), KHÔNG dùng giới từ "über" hay "von".',
    examples: [
      StudyExampleSentence(
        sentence: 'Hab keine Angst vor Fehlern beim Sprechen!',
        translation: 'Đừng sợ mắc lỗi khi nói tiếng Đức nhé!',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_feel_04',
    topicId: 'a2_feelings',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Stress',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/ʃtʁɛs/',
    meanings: ['Căng thẳng', 'Áp lực'],
    explanation:
        'Thuộc chuẩn A2. Danh từ giống đực (der). Tính từ liên quan: "stressig" (gây căng thẳng), "gestresst" (đang bị stress).',
    examples: [
      StudyExampleSentence(
        sentence: 'Diese Woche habe ich leider viel Stress bei der Arbeit.',
        translation: 'Tuần này tiếc là tôi bị áp lực công việc quá.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_feel_05',
    topicId: 'a2_feelings',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Hoffnung',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Hoffnungen',
    phonetic: '/ˈhɔfnʊŋ/',
    meanings: ['Niềm hy vọng'],
    explanation:
        'Thuộc chuẩn A2–B1. Đuôi "-ung" luôn giống cái (die). Cụm truyền cảm hứng: "Die Hoffnung stirbt zuletzt" (Hy vọng là điều tắt sau cùng).',
    examples: [
      StudyExampleSentence(
        sentence: 'Gib die Hoffnung niemals auf!',
        translation: 'Đừng bao giờ từ bỏ hy vọng!',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_feel_06',
    topicId: 'a2_feelings',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Glück',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/ɡlʏk/',
    meanings: ['Sự may mắn', 'Hạnh phúc'],
    explanation:
        'Thuộc chuẩn A2. Mang cả 2 nghĩa "may mắn" (Viel Glück! = Chúc may mắn!) và "hạnh phúc". Cụm: "Zum Glück!" (May quá!).',
    examples: [
      StudyExampleSentence(
        sentence: 'Viel Glück bei deinem Vorstellungsgespräch!',
        translation: 'Chúc bạn thật nhiều may mắn trong buổi phỏng vấn!',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_feel_07',
    topicId: 'a2_feelings',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Geduld',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/ɡəˈdʊlt/',
    meanings: ['Sự kiên nhẫn', 'Nhẫn nại'],
    explanation:
        'Thuộc chuẩn A2–B1. Ngoại lệ cần lưu ý: dù bắt đầu bằng "Ge-", "die Geduld" mang giống cái (die)!',
    examples: [
      StudyExampleSentence(
        sentence: 'Beim Sprachenlernen braucht man vor allem Geduld.',
        translation: 'Khi học ngoại ngữ, điều cần nhất chính là sự kiên nhẫn.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_feel_08',
    topicId: 'a2_feelings',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Mut',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/muːt/',
    meanings: ['Lòng dũng cảm', 'Sự can đảm'],
    explanation:
        'Thuộc chuẩn A2–B1. Danh từ giống đực (der). Tính từ tương ứng là "mutig" (dũng cảm).',
    examples: [
      StudyExampleSentence(
        sentence: 'Für einen Neuanfang im Ausland braucht man viel Mut.',
        translation: 'Để bắt đầu lại ở nước ngoài cần rất nhiều sự can đảm.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_feel_09',
    topicId: 'a2_feelings',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Meinung',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Meinungen',
    phonetic: '/ˈmaɪ̯nʊŋ/',
    meanings: ['Ý kiến', 'Quan điểm'],
    explanation:
        'Thuộc chuẩn A2–B1. Đuôi "-ung" giống cái (die). Cụm thi nói B1 cực ăn điểm: "Meiner Meinung nach..." (Theo quan điểm của tôi...).',
    examples: [
      StudyExampleSentence(
        sentence: 'Meiner Meinung nach ist tägliches Üben am effektivsten.',
        translation: 'Theo quan điểm của tôi, luyện tập mỗi ngày là hiệu quả nhất.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_feel_10',
    topicId: 'a2_feelings',
    cefrLevel: GermanCefrLevel.a2,
    word: 'Stimmung',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Stimmungen',
    phonetic: '/ˈʃtɪmʊŋ/',
    meanings: ['Tâm trạng', 'Bầu không khí'],
    explanation:
        'Thuộc chuẩn A2. Đuôi "-ung" giống cái (die). Dùng cho cả tâm trạng cá nhân lẫn không khí buổi tiệc ("gute Stimmung").',
    examples: [
      StudyExampleSentence(
        sentence: 'Auf dem Konzert war eine großartige Stimmung.',
        translation: 'Tại buổi hòa nhạc bầu không khí thật tuyệt vời.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_feel_11',
    topicId: 'a2_feelings',
    cefrLevel: GermanCefrLevel.a2,
    word: 'sich freuen',
    wordType: StudyWordType.verb,
    grammarForm: 'freut sich · hat sich gefreut',
    phonetic: '/zɪç ˈfʁɔɪ̯ən/',
    meanings: ['Vui mừng', 'Mong chờ (auf)', 'Hài lòng về điều đã/đang có (über)'],
    explanation:
        'Thuộc chuẩn A2. Cặp giới từ kinh điển thi A2/B1: "sich freuen AUF + Akk" (háo hức chờ tương lai) vs. "sich freuen ÜBER + Akk" (vui về hiện tại/quá khứ)!',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich freue mich schon sehr auf das Wochenende!',
        translation: 'Tôi đang rất mong chờ đến cuối tuần!',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_feel_12',
    topicId: 'a2_feelings',
    cefrLevel: GermanCefrLevel.a2,
    word: 'sich ärgern',
    wordType: StudyWordType.verb,
    grammarForm: 'ärgert sich · hat sich geärgert',
    phonetic: '/zɪç ˈɛʁɡɐn/',
    meanings: ['Bực mình', 'Tức giận'],
    explanation:
        'Thuộc chuẩn A2. Luôn đi cùng giới từ "über + Akkusativ" (bực mình về chuyện gì).',
    examples: [
      StudyExampleSentence(
        sentence: 'Er ärgert sich über die Verspätung des Zuges.',
        translation: 'Anh ấy bực mình vì chuyến tàu bị trễ.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_feel_13',
    topicId: 'a2_feelings',
    cefrLevel: GermanCefrLevel.a2,
    word: 'hoffen',
    wordType: StudyWordType.verb,
    grammarForm: 'hofft · hat gehofft',
    phonetic: '/ˈhɔfn̩/',
    meanings: ['Hy vọng', 'Mong rằng'],
    explanation:
        'Thuộc chuẩn A2. Rất hay nối với câu phụ "dass" (Ich hoffe, dass...) hoặc đi với "auf + Akkusativ".',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich hoffe, dass wir uns bald wiedersehen.',
        translation: 'Tôi hy vọng rằng chúng ta sẽ sớm gặp lại nhau.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_feel_14',
    topicId: 'a2_feelings',
    cefrLevel: GermanCefrLevel.a2,
    word: 'vermissen',
    wordType: StudyWordType.verb,
    grammarForm: 'vermisst · hat vermisst',
    phonetic: '/fɛɐ̯ˈmɪsn̩/',
    meanings: ['Nhớ nhung (ai/nơi nào)'],
    explanation:
        'Thuộc chuẩn A2. Tiền tố "ver-" không tách (hat vermisst), đi trực tiếp với tân ngữ Akkusativ ("Ich vermisse dich").',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich vermisse das Essen meiner Mutter.',
        translation: 'Tôi nhớ đồ ăn mẹ nấu quá.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_feel_15',
    topicId: 'a2_feelings',
    cefrLevel: GermanCefrLevel.a2,
    word: 'überraschen',
    wordType: StudyWordType.verb,
    grammarForm: 'überrascht · hat überrascht',
    phonetic: '/yːbɐˈʁaʃn̩/',
    meanings: ['Làm bất ngờ', 'Gây ngạc nhiên'],
    explanation:
        'Thuộc chuẩn A2. Không tách (hat überrascht). Tính từ "überrascht sein" = cảm thấy ngạc nhiên.',
    examples: [
      StudyExampleSentence(
        sentence: 'Dein Besuch hat mich wirklich positiv überrascht!',
        translation: 'Chuyến ghé thăm của bạn thật sự làm tôi bất ngờ vui vẻ!',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_feel_16',
    topicId: 'a2_feelings',
    cefrLevel: GermanCefrLevel.a2,
    word: 'zufrieden',
    wordType: StudyWordType.adjective,
    grammarForm: 'zufriedener · am zufriedensten',
    phonetic: '/tsuˈfʁiːdn̩/',
    meanings: ['Hài lòng', 'Mãn nguyện'],
    explanation:
        'Thuộc chuẩn A2. Đi với giới từ cố định "mit + Dativ" (hài lòng với điều gì). Trái nghĩa là "unzufrieden".',
    examples: [
      StudyExampleSentence(
        sentence: 'Bist du mit deinem neuen Job zufrieden?',
        translation: 'Bạn có hài lòng với công việc mới không?',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_feel_17',
    topicId: 'a2_feelings',
    cefrLevel: GermanCefrLevel.a2,
    word: 'traurig',
    wordType: StudyWordType.adjective,
    grammarForm: 'trauriger · am traurigsten',
    phonetic: '/ˈtʁaʊ̯ʁɪç/',
    meanings: ['Buồn bã', 'Đáng buồn'],
    explanation:
        'Thuộc chuẩn A2. Trái nghĩa với "glücklich / fröhlich".',
    examples: [
      StudyExampleSentence(
        sentence: 'Warum siehst du heute so traurig aus?',
        translation: 'Sao hôm nay trông bạn buồn thế?',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_feel_18',
    topicId: 'a2_feelings',
    cefrLevel: GermanCefrLevel.a2,
    word: 'nervös',
    wordType: StudyWordType.adjective,
    grammarForm: 'nervöser · am nervösesten',
    phonetic: '/nɛʁˈvøːs/',
    meanings: ['Hồi hộp', 'Lo lắng / Căng thẳng'],
    explanation:
        'Thuộc chuẩn A2. Hay dùng trước kỳ thi, phỏng vấn hoặc thuyết trình.',
    examples: [
      StudyExampleSentence(
        sentence: 'Vor der mündlichen Prüfung war ich etwas nervös.',
        translation: 'Trước kỳ thi nói tôi có hơi hồi hộp một chút.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_feel_19',
    topicId: 'a2_feelings',
    cefrLevel: GermanCefrLevel.a2,
    word: 'mutig',
    wordType: StudyWordType.adjective,
    grammarForm: 'mutiger · am mutigsten',
    phonetic: '/ˈmuːtɪç/',
    meanings: ['Dũng cảm', 'Can đảm'],
    explanation:
        'Thuộc chuẩn A2. Bắt nguồn từ danh từ "der Mut". Đuôi "-ig" ở cuối đọc /ɪç/.',
    examples: [
      StudyExampleSentence(
        sentence: 'Es war sehr mutig von dir, allein nach Deutschland zu gehen.',
        translation: 'Bạn thật dũng cảm khi một mình sang Đức.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_a2_feel_20',
    topicId: 'a2_feelings',
    cefrLevel: GermanCefrLevel.a2,
    word: 'geduldig',
    wordType: StudyWordType.adjective,
    grammarForm: 'geduldiger · am geduldigsten',
    phonetic: '/ɡəˈdʊldɪç/',
    meanings: ['Kiên nhẫn', 'Điềm đạm'],
    explanation:
        'Thuộc chuẩn A2. Trái nghĩa là "ungeduldig" (nóng vội, thiếu kiên nhẫn).',
    examples: [
      StudyExampleSentence(
        sentence: 'Unsere Lehrerin ist immer sehr geduldig mit uns.',
        translation: 'Cô giáo của chúng tôi lúc nào cũng rất kiên nhẫn với cả lớp.',
      ),
    ],
  ),

  // ===========================================================================
  // 13. CÔNG NGHỆ & TRUYỀN THÔNG (b1_tech) — 20 từ (B1)
  // ===========================================================================
  GermanVocabWord(
    id: 'de_b1_tech_01',
    topicId: 'b1_tech',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Computer',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Computer',
    phonetic: '/kɔmˈpjuːtɐ/',
    meanings: ['Máy vi tính'],
    explanation:
        'Thuộc chuẩn A2–B1. Danh từ giống đực (der). Dùng với giới từ "am Computer arbeiten" (làm việc trên máy tính).',
    examples: [
      StudyExampleSentence(
        sentence: 'Viele Menschen arbeiten acht Stunden täglich am Computer.',
        translation: 'Nhiều người làm việc tám tiếng mỗi ngày trên máy tính.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_tech_02',
    topicId: 'b1_tech',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Handy',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Handys',
    phonetic: '/ˈhɛndi/',
    meanings: ['Điện thoại di động'],
    explanation:
        'Thuộc chuẩn A2–B1. "Từ giả Anh" nổi tiếng của người Đức! Tiếng Anh không gọi điện thoại là Handy, nhưng ở Đức đây là từ phổ biến nhất (giống trung das).',
    examples: [
      StudyExampleSentence(
        sentence: 'Im Unterricht schalten wir unsere Handys stumm.',
        translation: 'Trong giờ học chúng tôi tắt chuông điện thoại.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_tech_03',
    topicId: 'b1_tech',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Internet',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/ˈɪntɐnɛt/',
    meanings: ['Mạng Internet'],
    explanation:
        'Thuộc chuẩn A2–B1. Danh từ giống trung (das). Dùng giới từ "im Internet" (trên mạng — ví dụ "im Internet recherchieren").',
    examples: [
      StudyExampleSentence(
        sentence: 'Heute findet man fast alle Informationen im Internet.',
        translation: 'Ngày nay người ta tìm thấy hầu hết mọi thông tin trên Internet.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_tech_04',
    topicId: 'b1_tech',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Nachricht',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Nachrichten',
    phonetic: '/ˈnaːxʁɪçt/',
    meanings: ['Tin nhắn', 'Tin tức thời sự (die Nachrichten)'],
    explanation:
        'Thuộc chuẩn B1. Số ít là "1 tin nhắn", số nhiều "die Nachrichten" là chương trình bản tin thời sự truyền hình.',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich schicke dir später eine kurze Nachricht.',
        translation: 'Lát nữa tôi sẽ gửi cho bạn một tin nhắn ngắn.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_tech_05',
    topicId: 'b1_tech',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Passwort',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Passwörter',
    phonetic: '/ˈpasvɔʁt/',
    meanings: ['Mật khẩu'],
    explanation:
        'Thuộc chuẩn B1. Ghép với "das Wort" → giống trung (das), số nhiều "die Passwörter".',
    examples: [
      StudyExampleSentence(
        sentence: 'Man sollte für jedes Konto ein sicheres Passwort wählen.',
        translation: 'Người ta nên chọn một mật khẩu an toàn cho từng tài khoản.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_tech_06',
    topicId: 'b1_tech',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Datei',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Dateien',
    phonetic: '/daˈtaɪ̯/',
    meanings: ['Tệp tin (File)'],
    explanation:
        'Thuộc chuẩn B1. Danh từ giống cái (die). Phổ biến trong môi trường học tập và công sở ("eine Datei anhängen" = đính kèm tệp).',
    examples: [
      StudyExampleSentence(
        sentence: 'Bitte speichern Sie die Datei vor dem Schließen.',
        translation: 'Làm ơn lưu tệp tin lại trước khi đóng.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_tech_07',
    topicId: 'b1_tech',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Anwendung',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Anwendungen',
    phonetic: '/ˈanvɛndʊŋ/',
    meanings: ['Ứng dụng phần mềm', 'Sự áp dụng'],
    explanation:
        'Thuộc chuẩn B1. Đuôi "-ung" giống cái (die). Từ thuần Đức trang trọng của "die App".',
    examples: [
      StudyExampleSentence(
        sentence: 'Diese Anwendung hilft mir beim täglichen Deutschlernen.',
        translation: 'Ứng dụng này giúp tôi học tiếng Đức mỗi ngày.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_tech_08',
    topicId: 'b1_tech',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Sicherheit',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Sicherheiten',
    phonetic: '/ˈzɪçɐhaɪ̯t/',
    meanings: ['Sự an toàn', 'An ninh / Bảo mật'],
    explanation:
        'Thuộc chuẩn B1. Đuôi "-heit" luôn giống cái (die). Rất hay xuất hiện trong chủ đề giao thông và công nghệ.',
    examples: [
      StudyExampleSentence(
        sentence: 'Im digitalen Alltag spielt Sicherheit eine große Rolle.',
        translation: 'Trong đời sống số, bảo mật đóng một vai trò rất lớn.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_tech_09',
    topicId: 'b1_tech',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Datenschutz',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/ˈdaːtn̩ˌʃʊts/',
    meanings: ['Bảo vệ dữ liệu cá nhân'],
    explanation:
        'Thuộc chuẩn B1. Từ khóa cực kỳ quan trọng tại Đức và châu Âu (DSGVO). Ghép từ "Daten" + "der Schutz" → giống đực (der).',
    examples: [
      StudyExampleSentence(
        sentence: 'In Deutschland wird der Datenschutz sehr ernst genommen.',
        translation: 'Ở Đức vấn đề bảo vệ dữ liệu cá nhân được xem trọng cực kỳ.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_tech_10',
    topicId: 'b1_tech',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Netzwerk',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Netzwerke',
    phonetic: '/ˈnɛtsvɛʁk/',
    meanings: ['Mạng lưới', 'Mạng xã hội (soziale Netzwerke)'],
    explanation:
        'Thuộc chuẩn B1. Chủ đề thi nói/viết B1 cực hay ra: ưu nhược điểm của "soziale Netzwerke" (mạng xã hội).',
    examples: [
      StudyExampleSentence(
        sentence: 'Soziale Netzwerke verbinden Menschen auf der ganzen Welt.',
        translation: 'Mạng xã hội kết nối con người trên khắp thế giới.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_tech_11',
    topicId: 'b1_tech',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Werbung',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Werbungen',
    phonetic: '/ˈvɛʁbʊŋ/',
    meanings: ['Quảng cáo'],
    explanation:
        'Thuộc chuẩn B1. Đuôi "-ung" giống cái (die). Cụm: "Werbung machen für + Akkusativ" (quảng cáo cho sản phẩm gì).',
    examples: [
      StudyExampleSentence(
        sentence: 'Zu viel Werbung im Internet stört viele Nutzer.',
        translation: 'Quá nhiều quảng cáo trên mạng gây phiền cho nhiều người dùng.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_tech_12',
    topicId: 'b1_tech',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Information',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Informationen',
    phonetic: '/ɪnfɔʁmaˈtsjoːn/',
    meanings: ['Thông tin', 'Quầy hướng dẫn'],
    explanation:
        'Thuộc chuẩn A2–B1. Mẹo vàng: MỌI danh từ đuôi "-tion" LUÔN mang giống cái (die)! Khác tiếng Anh, trong tiếng Đức đếm được số nhiều "Informationen".',
    examples: [
      StudyExampleSentence(
        sentence: 'Vielen Dank für die schnellen Informationen.',
        translation: 'Cảm ơn rất nhiều vì những thông tin nhanh chóng.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_tech_13',
    topicId: 'b1_tech',
    cefrLevel: GermanCefrLevel.b1,
    word: 'herunterladen',
    wordType: StudyWordType.verb,
    grammarForm: 'lädt herunter · hat heruntergeladen',
    phonetic: '/hɛˈʁʊntɐˌlaːdn̩/',
    meanings: ['Tải xuống (Download)'],
    explanation:
        'Thuộc chuẩn B1. Động từ tách, gốc "laden" đổi a → ä (lädt herunter). Trái nghĩa là "hochladen" (tải lên / Upload).',
    examples: [
      StudyExampleSentence(
        sentence: 'Du kannst die Lernmaterialien kostenlos herunterladen.',
        translation: 'Bạn có thể tải tài liệu học tập miễn phí về máy.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_tech_14',
    topicId: 'b1_tech',
    cefrLevel: GermanCefrLevel.b1,
    word: 'speichern',
    wordType: StudyWordType.verb,
    grammarForm: 'speichert · hat gespeichert',
    phonetic: '/ˈʃpaɪ̯çɐn/',
    meanings: ['Lưu lại (dữ liệu, ảnh, ghi chú)'],
    explanation:
        'Thuộc chuẩn B1. Động từ có quy tắc đuôi "-ern" (ich speichere, wir speichern).',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich speichere alle wichtigen Fotos zusätzlich als Backup.',
        translation: 'Tôi lưu thêm bản sao lưu cho tất cả ảnh quan trọng.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_tech_15',
    topicId: 'b1_tech',
    cefrLevel: GermanCefrLevel.b1,
    word: 'löschen',
    wordType: StudyWordType.verb,
    grammarForm: 'löscht · hat gelöscht',
    phonetic: '/ˈlœʃn̩/',
    meanings: ['Xóa (tệp, tin nhắn)', 'Dập tắt (lửa)'],
    explanation:
        'Thuộc chuẩn B1. Nghĩa kỹ thuật là xóa dữ liệu; nghĩa gốc ngoài đời còn là dập lửa (Feuer löschen).',
    examples: [
      StudyExampleSentence(
        sentence: 'Hast du die alte Nachricht aus Versehen gelöscht?',
        translation: 'Bạn lỡ tay xóa mất tin nhắn cũ rồi à?',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_tech_16',
    topicId: 'b1_tech',
    cefrLevel: GermanCefrLevel.b1,
    word: 'teilen',
    wordType: StudyWordType.verb,
    grammarForm: 'teilt · hat geteilt',
    phonetic: '/ˈtaɪ̯lən/',
    meanings: ['Chia sẻ', 'Chia đôi / Phân chia'],
    explanation:
        'Thuộc chuẩn B1. Dùng cả chia sẻ bài đăng online lẫn chia nhau đồ ăn/tiền nhà ("eine Wohnung teilen").',
    examples: [
      StudyExampleSentence(
        sentence: 'Teile niemals private Passwörter mit Fremden.',
        translation: 'Đừng bao giờ chia sẻ mật khẩu cá nhân với người lạ.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_tech_17',
    topicId: 'b1_tech',
    cefrLevel: GermanCefrLevel.b1,
    word: 'verbinden',
    wordType: StudyWordType.verb,
    grammarForm: 'verbindet · hat verbunden',
    phonetic: '/fɛɐ̯ˈbɪndn̩/',
    meanings: ['Kết nối', 'Liên kết', 'Nối máy điện thoại'],
    explanation:
        'Thuộc chuẩn B1. Tiền tố "ver-" không tách (hat verbunden). Danh từ tương ứng là "die Verbindung" (kết nối mạng / chuyến tàu nối tiếp).',
    examples: [
      StudyExampleSentence(
        sentence: 'Mein Handy verbindet sich automatisch mit dem WLAN.',
        translation: 'Điện thoại của tôi tự động kết nối với Wi-Fi.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_tech_18',
    topicId: 'b1_tech',
    cefrLevel: GermanCefrLevel.b1,
    word: 'funktionieren',
    wordType: StudyWordType.verb,
    grammarForm: 'funktioniert · hat funktioniert',
    phonetic: '/fʊŋktsjoˈniːʁən/',
    meanings: ['Hoạt động (máy móc, kế hoạch)', 'Vận hành tốt'],
    explanation:
        'Thuộc chuẩn B1. Đuôi "-ieren" không thêm "ge-" ở Perfekt (hat funktioniert). Rất hay dùng khi báo lỗi thiết bị: "Das WLAN funktioniert nicht".',
    examples: [
      StudyExampleSentence(
        sentence: 'Nach dem Neustart funktioniert alles wieder einwandfrei.',
        translation: 'Sau khi khởi động lại, mọi thứ lại hoạt động trơn tru.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_tech_19',
    topicId: 'b1_tech',
    cefrLevel: GermanCefrLevel.b1,
    word: 'digital',
    wordType: StudyWordType.adjective,
    phonetic: '/diɡiˈtaːl/',
    meanings: ['Kỹ thuật số', 'Trực tuyến'],
    explanation:
        'Thuộc chuẩn B1. Từ khóa trọng tâm khi bàn về giáo dục và làm việc hiện đại ("digitales Lernen").',
    examples: [
      StudyExampleSentence(
        sentence: 'Digitale Lernkarten sparen viel Papier und Zeit.',
        translation: 'Thẻ học kỹ thuật số giúp tiết kiệm rất nhiều giấy và thời gian.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_tech_20',
    topicId: 'b1_tech',
    cefrLevel: GermanCefrLevel.b1,
    word: 'zuverlässig',
    wordType: StudyWordType.adjective,
    grammarForm: 'zuverlässiger · am zuverlässigsten',
    phonetic: '/ˈtsuːfɛɐ̯ˌlɛsɪç/',
    meanings: ['Đáng tin cậy', 'Ổn định / Chắc chắn'],
    explanation:
        'Thuộc chuẩn B1. Tính từ cực được khen trong cả CV xin việc (người đáng tin cậy) lẫn đánh giá thiết bị/phần mềm.',
    examples: [
      StudyExampleSentence(
        sentence: 'Diese App ist schnell und sehr zuverlässig.',
        translation: 'Ứng dụng này nhanh và rất đáng tin cậy.',
      ),
    ],
  ),

  // ===========================================================================
  // 14. XÃ HỘI, MÔI TRƯỜNG & TƯƠNG LAI (b1_society) — 20 từ (B1)
  // ===========================================================================
  GermanVocabWord(
    id: 'de_b1_soc_01',
    topicId: 'b1_society',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Umwelt',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/ˈʊmvɛlt/',
    meanings: ['Môi trường'],
    explanation:
        'Thuộc chuẩn B1. Chủ đề tủ của đề thi Goethe B1! Ghép với "die Welt" → giống cái (die). Từ khóa đi kèm: "der Umweltschutz" (bảo vệ môi trường).',
    examples: [
      StudyExampleSentence(
        sentence: 'Jeder Einzelne kann im Alltag die Umwelt schützen.',
        translation: 'Mỗi cá nhân đều có thể bảo vệ môi trường trong đời sống hằng ngày.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_soc_02',
    topicId: 'b1_society',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Klimawandel',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/ˈkliːmaˌvandl̩/',
    meanings: ['Biến đổi khí hậu'],
    explanation:
        'Thuộc chuẩn B1. Ghép từ "das Klima" (khí hậu) + "der Wandel" (sự biến đổi) → giống đực (der).',
    examples: [
      StudyExampleSentence(
        sentence: 'Der Klimawandel ist eine globale Herausforderung.',
        translation: 'Biến đổi khí hậu là một thách thức toàn cầu.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_soc_03',
    topicId: 'b1_society',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Energie',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Energien',
    phonetic: '/enɛʁˈɡiː/',
    meanings: ['Năng lượng', 'Điện năng'],
    explanation:
        'Thuộc chuẩn B1. Đuôi "-ie" thường giống cái (die). Cụm B1 rất hay gặp: "erneuerbare Energien" (năng lượng tái tạo) và "Energie sparen" (tiết kiệm điện).',
    examples: [
      StudyExampleSentence(
        sentence: 'Wir sollten zu Hause bewusst Energie sparen.',
        translation: 'Chúng ta nên chủ động tiết kiệm năng lượng ở nhà.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_soc_04',
    topicId: 'b1_society',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Müll',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/mʏl/',
    meanings: ['Rác thải'],
    explanation:
        'Thuộc chuẩn B1. Ở Đức văn hóa phân loại rác rất nghiêm ngặt: "Müll trennen" (phân loại rác), "Müll vermeiden" (hạn chế rác thải).',
    examples: [
      StudyExampleSentence(
        sentence: 'In Deutschland trennt man den Müll nach Papier, Plastik und Bio.',
        translation: 'Ở Đức người ta phân loại rác theo giấy, nhựa và rác hữu cơ.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_soc_05',
    topicId: 'b1_society',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Recycling',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/ʁiˈsaɪ̯klɪŋ/',
    meanings: ['Tái chế'],
    explanation:
        'Thuộc chuẩn B1. Từ mượn tiếng Anh mang giống trung (das). Hệ thống hoàn tiền vỏ chai "das Pfand" là đặc trưng nổi tiếng của Đức.',
    examples: [
      StudyExampleSentence(
        sentence: 'Durch Recycling werden wertvolle Rohstoffe gespart.',
        translation: 'Nhờ tái chế mà tiết kiệm được nhiều nguyên liệu quý giá.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_soc_06',
    topicId: 'b1_society',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Gesellschaft',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Gesellschaften',
    phonetic: '/ɡəˈzɛlʃaft/',
    meanings: ['Xã hội', 'Sự đồng hành'],
    explanation:
        'Thuộc chuẩn B1. Mẹo vàng: MỌI danh từ đuôi "-schaft" (Freundschaft, Wirtschaft, Gesellschaft) LUÔN mang giống cái (die)!',
    examples: [
      StudyExampleSentence(
        sentence: 'Bildung ist das Fundament einer starken Gesellschaft.',
        translation: 'Giáo dục là nền tảng của một xã hội vững mạnh.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_soc_07',
    topicId: 'b1_society',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Kultur',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Kulturen',
    phonetic: '/kʊlˈtuːɐ̯/',
    meanings: ['Văn hóa'],
    explanation:
        'Thuộc chuẩn B1. Đuôi "-ur" luôn giống cái (die).',
    examples: [
      StudyExampleSentence(
        sentence: 'Durch Reisen lernt man fremde Kulturen besser kennen.',
        translation: 'Nhờ du lịch người ta hiểu rõ hơn các nền văn hóa khác.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_soc_08',
    topicId: 'b1_society',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Gesetz',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Gesetze',
    phonetic: '/ɡəˈzɛts/',
    meanings: ['Đạo luật', 'Pháp luật'],
    explanation:
        'Thuộc chuẩn B1. Tiền tố "Ge-" giống trung (das). Cụm: "gegen das Gesetz verstoßen" (vi phạm pháp luật).',
    examples: [
      StudyExampleSentence(
        sentence: 'Das neue Gesetz tritt am ersten Januar in Kraft.',
        translation: 'Đạo luật mới bắt đầu có hiệu lực từ ngày mùng 1 tháng Giêng.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_soc_09',
    topicId: 'b1_society',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Freiheit',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Freiheiten',
    phonetic: '/ˈfʁaɪ̯haɪ̯t/',
    meanings: ['Sự tự do'],
    explanation:
        'Thuộc chuẩn B1. Đuôi "-heit" luôn giống cái (die). Phổ biến: "Meinungsfreiheit" (tự do ngôn luận).',
    examples: [
      StudyExampleSentence(
        sentence: 'Freiheit bedeutet auch, Verantwortung zu übernehmen.',
        translation: 'Tự do cũng đồng nghĩa với việc dám chịu trách nhiệm.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_soc_10',
    topicId: 'b1_society',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Verantwortung',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Verantwortungen',
    phonetic: '/fɛɐ̯ˈʔantvɔʁtʊŋ/',
    meanings: ['Trách nhiệm'],
    explanation:
        'Thuộc chuẩn B1. Đuôi "-ung" giống cái (die). Cụm ghi điểm cao trong bài viết B1: "Verantwortung tragen / übernehmen für + Akk".',
    examples: [
      StudyExampleSentence(
        sentence: 'Wir tragen gemeinsam Verantwortung für unsere Zukunft.',
        translation: 'Chúng ta cùng nhau gánh vác trách nhiệm cho tương lai của mình.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_soc_11',
    topicId: 'b1_society',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Zukunft',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Nur Singular',
    phonetic: '/ˈtsuːkʊnft/',
    meanings: ['Tương lai'],
    explanation:
        'Thuộc chuẩn B1. Đuôi "-kunft" giống cái (die). Cụm chuẩn: "in Zukunft" (trong tương lai), "für die Zukunft planen".',
    examples: [
      StudyExampleSentence(
        sentence: 'In Zukunft möchte ich fließend Deutsch sprechen.',
        translation: 'Trong tương lai tôi muốn nói tiếng Đức thật trôi chảy.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_soc_12',
    topicId: 'b1_society',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Ziel',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'die Ziele',
    phonetic: '/tsiːl/',
    meanings: ['Mục tiêu', 'Đích đến'],
    explanation:
        'Thuộc chuẩn B1. Danh từ giống trung (das). Cụm: "ein Ziel erreichen" (đạt được mục tiêu), "sich ein Ziel setzen" (đặt ra mục tiêu).',
    examples: [
      StudyExampleSentence(
        sentence: 'Mein Ziel ist es, dieses Jahr das B1-Zertifikat zu erreichen.',
        translation: 'Mục tiêu của tôi là đạt chứng chỉ B1 trong năm nay.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_soc_13',
    topicId: 'b1_society',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Entscheidung',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Entscheidungen',
    phonetic: '/ɛntˈʃaɪ̯dʊŋ/',
    meanings: ['Quyết định'],
    explanation:
        'Thuộc chuẩn B1. Đuôi "-ung" giống cái (die). Cụm động từ chuẩn người bản xứ: "eine Entscheidung treffen" (đưa ra quyết định — không dùng "machen"!).',
    examples: [
      StudyExampleSentence(
        sentence: 'Das war die beste Entscheidung meines Lebens.',
        translation: 'Đó là quyết định đúng đắn nhất trong cuộc đời tôi.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_soc_14',
    topicId: 'b1_society',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Vorteil',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Vorteile',
    phonetic: '/ˈfoːɐ̯taɪ̯l/',
    meanings: ['Ưu điểm', 'Lợi thế'],
    explanation:
        'Thuộc chuẩn B1. Từ khóa KHÔNG THỂ THIẾU trong phần thuyết trình & viết luận B1 ("Die Vorteile und Nachteile").',
    examples: [
      StudyExampleSentence(
        sentence: 'Ein großer Vorteil des Homeoffice ist die gesparte Zeit.',
        translation: 'Một ưu điểm lớn của làm việc tại nhà là tiết kiệm được thời gian.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_soc_15',
    topicId: 'b1_society',
    cefrLevel: GermanCefrLevel.b1,
    word: 'Nachteil',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Nachteile',
    phonetic: '/ˈnaːxtaɪ̯l/',
    meanings: ['Nhược điểm', 'Bất lợi'],
    explanation:
        'Thuộc chuẩn B1. Trái nghĩa trực tiếp với "der Vorteil". Cả hai đều mang giống đực (der).',
    examples: [
      StudyExampleSentence(
        sentence: 'Der Nachteil einer Großstadt sind die hohen Mieten.',
        translation: 'Nhược điểm của thành phố lớn là tiền thuê nhà cao.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_soc_16',
    topicId: 'b1_society',
    cefrLevel: GermanCefrLevel.b1,
    word: 'schützen',
    wordType: StudyWordType.verb,
    grammarForm: 'schützt · hat geschützt',
    phonetic: '/ˈʃʏtsn̩/',
    meanings: ['Bảo vệ', 'Che chở'],
    explanation:
        'Thuộc chuẩn B1. Cấu trúc: jemanden/etwas schützen vor + Dativ (bảo vệ ai/cái gì khỏi điều gì).',
    examples: [
      StudyExampleSentence(
        sentence: 'Wir müssen den Wald und das Wasser schützen.',
        translation: 'Chúng ta phải bảo vệ rừng và nguồn nước.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_soc_17',
    topicId: 'b1_society',
    cefrLevel: GermanCefrLevel.b1,
    word: 'sparen',
    wordType: StudyWordType.verb,
    grammarForm: 'spart · hat gespart',
    phonetic: '/ˈʃpaːʁən/',
    meanings: ['Tiết kiệm (tiền, thời gian, năng lượng)'],
    explanation:
        'Thuộc chuẩn B1. Động từ có quy tắc, dùng rất linh hoạt với Geld, Zeit, Wasser, Strom.',
    examples: [
      StudyExampleSentence(
        sentence: 'Ich spare jeden Monat Geld für eine Reise nach Europa.',
        translation: 'Mỗi tháng tôi tiết kiệm tiền cho chuyến đi châu Âu.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_soc_18',
    topicId: 'b1_society',
    cefrLevel: GermanCefrLevel.b1,
    word: 'sich entscheiden',
    wordType: StudyWordType.verb,
    grammarForm: 'entscheidet sich · hat sich entschieden',
    phonetic: '/zɪç ɛntˈʃaɪ̯dn̩/',
    meanings: ['Quyết định lựa chọn'],
    explanation:
        'Thuộc chuẩn B1. Tiền tố "ent-" không tách (hat sich entschieden). Đi cùng giới từ "für + Akkusativ" (chọn điều gì) hoặc "gegen" (phản đối).',
    examples: [
      StudyExampleSentence(
        sentence: 'Sie hat sich für ein Studium in Deutschland entschieden.',
        translation: 'Cô ấy đã quyết định chọn du học đại học tại Đức.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_soc_19',
    topicId: 'b1_society',
    cefrLevel: GermanCefrLevel.b1,
    word: 'vergleichen',
    wordType: StudyWordType.verb,
    grammarForm: 'vergleicht · hat verglichen',
    phonetic: '/fɛɐ̯ˈɡlaɪ̯çn̩/',
    meanings: ['So sánh'],
    explanation:
        'Thuộc chuẩn B1. Bất quy tắc ở Perfekt (hat verglichen). Đi với giới từ "mit + Dativ" (so sánh với cái gì).',
    examples: [
      StudyExampleSentence(
        sentence: 'Vor dem Kauf vergleiche ich immer die Preise.',
        translation: 'Trước khi mua tôi luôn so sánh giá cả.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_b1_soc_20',
    topicId: 'b1_society',
    cefrLevel: GermanCefrLevel.b1,
    word: 'nachhaltig',
    wordType: StudyWordType.adjective,
    grammarForm: 'nachhaltiger · am nachhaltigsten',
    phonetic: '/ˈnaːxhaltɪç/',
    meanings: ['Bền vững', 'Thân thiện lâu dài với môi trường'],
    explanation:
        'Thuộc chuẩn B1. Từ khóa hiện đại cực phổ biến tại Đức về lối sống xanh và kinh tế tuần hoàn ("nachhaltig leben").',
    examples: [
      StudyExampleSentence(
        sentence: 'Immer mehr junge Menschen möchten nachhaltig leben.',
        translation: 'Ngày càng nhiều người trẻ muốn sống một lối sống bền vững.',
      ),
    ],
  ),
];
