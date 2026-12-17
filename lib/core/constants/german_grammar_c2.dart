import '../../models/study_model.dart';

/// 3 bài Ngữ pháp Tiếng Đức cao nhất **C2 (Goethe-Zertifikat C2 / GDS)**
/// nối tiếp 24 bài A1–C1, nâng tổng lộ trình lên **27 bài học & 162 câu bài tập kiểm tra**.
const List<GermanGrammarLesson> kGermanGrammarLessonsC2 = <GermanGrammarLesson>[
  // ===========================================================================
  // C2 — BÀI 25: TIỂU TỪ TÌNH THÁI BẢN NGỮ (MODALPARTIKELN)
  // ===========================================================================
  GermanGrammarLesson(
    id: 'gram_c2_25_modalpartikeln',
    cefrLevel: GermanCefrLevel.c2,
    order: 25,
    title: 'Tiểu từ tình thái bản ngữ (Modalpartikeln)',
    germanTitle: 'Modalpartikeln: doch, ja, eben, halt, mal, wohl, bloß',
    summary:
        'Bí quyết nói tự nhiên 100% như người Đức bản ngữ: tạo sắc thái thân thiện, ngạc nhiên, nhắc nhở, chấp nhận hay thúc giục chỉ bằng 1 tiểu từ nhỏ.',
    readMinutes: 8,
    iconKey: 'heart',
    colorHex: '#991B1B',
    sections: [
      GermanGrammarSection(
        heading: '1. Bảng 7 tiểu từ tình thái đắt giá nhất & Sắc thái thật',
        body:
            'Tiểu từ tình thái (Modalpartikeln / Abtönungspartikeln) đứng ở vùng giữa câu (Mittelfeld — sau động từ và đại từ nhân xưng), KHÔNG mang trọng âm và không thay đổi nghĩa gốc, nhưng đổi hoàn toàn cảm xúc người nghe!',
        tableHeaders: ['Tiểu từ', 'Sắc thái / Cảm xúc', 'Ví dụ tự nhiên'],
        tableRows: [
          ['doch', 'Nhắc điều đối phương biết rồi / mềm hóa mệnh lệnh', 'Komm doch mal vorbei! (Ghé chơi đi mà!)'],
          ['ja', 'Ngạc nhiên / đồng thuận điều hiển nhiên', 'Das ist ja fantastisch! (Trời, tuyệt quá!)'],
          ['eben / halt', 'Chấp nhận thực tế khó thay đổi ("đành chịu vậy")', 'Das dauert halt seine Zeit. (Thì việc đó vốn tốn thời gian mà.)'],
          ['mal', 'Làm nhẹ yêu cầu/đề nghị cho thân thiện', 'Kannst du mir mal helfen? (Giúp mình chút nhé?)'],
          ['wohl', 'Suy đoán có cơ sở ("chắc là...")', 'Er wird wohl noch im Stau stehen. (Chắc anh ấy vẫn đang kẹt xe.)'],
          ['bloß / nur', 'Lo lắng / nhấn mạnh lời cảnh báo hoặc câu ước', 'Pass bloß auf! (Nhớ cẩn thận đấy nhé!)'],
        ],
        examples: [
          StudyExampleSentence(
            sentence: 'Du wusstest doch, dass die Sitzung heute früher beginnt!',
            translation: 'Bạn thừa biết là cuộc họp hôm nay bắt đầu sớm hơn mà!',
          ),
          StudyExampleSentence(
            sentence: 'Wenn ich bloß früher mit dem Lernen angefangen hätte!',
            translation: 'Giá mà mình bắt đầu học sớm hơn thì tốt biết mấy!',
          ),
        ],
        tip:
            'Quy tắc vị trí C2: Modalpartikeln KHÔNG BAO GIỜ đứng ở vị trí 1 đầu câu và KHÔNG BAO GIỜ được hỏi lại bằng câu hỏi riêng lẻ.',
      ),
    ],
    quiz: [
      GermanGrammarQuizQuestion(
        prompt: 'Chọn tiểu từ thể hiện sự ngạc nhiên vui vẻ: "Du sprichst ___ fließend Deutsch!"',
        options: ['ja', 'halt', 'bloß', 'wohl'],
        correctIndex: 0,
        explanation: '"ja" trong câu trần thuật diễn tả sự ngạc nhiên đầy hứng thú ("Ôi bạn nói tiếng Đức trôi chảy thế!").',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Chọn tiểu từ diễn tả sự chấp nhận thực tế ("đành vậy thôi"): "Man kann nicht alles perfekt planen, so ist das Leben ___."',
        options: ['mal', 'halt', 'denn', 'bloß'],
        correctIndex: 1,
        explanation: '"halt" (hoặc "eben") diễn tả thái độ chấp nhận thực tế không thể thay đổi.',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Câu nào dùng tiểu từ "doch" đúng vị trí chuẩn C2?',
        options: [
          'Doch komm heute Abend vorbei!',
          'Komm doch heute Abend mal vorbei!',
          'Komm heute Abend vorbei doch!',
          'Vorbei komm doch heute Abend!',
        ],
        correctIndex: 1,
        explanation: 'Tiểu từ tình thái đứng trong Mittelfeld (ngay sau động từ mệnh lệnh "Komm"), kết hợp "doch + mal" cực tự nhiên!',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Chọn tiểu từ diễn tả suy đoán có cơ sở ("chắc là..."): "Er antwortet nicht, er wird ___ noch im Meeting sein."',
        options: ['wohl', 'mal', 'denn', 'bloß'],
        correctIndex: 0,
        explanation: '"wohl" (thường đi kèm Futur I hoặc Präsens) biểu thị sự phỏng đoán hợp lý.',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Chọn tiểu từ để làm mềm lời nhờ vả cho thân thiện: "Kannst du mir kurz ___ das Fenster öffnen?"',
        options: ['mal', 'bloß', 'halt', 'eben'],
        correctIndex: 0,
        explanation: '"mal" làm giảm tính ra lệnh, khiến câu đề nghị nghe nhẹ nhàng và gần gũi như người bản ngữ.',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Chọn tiểu từ tăng mạnh sắc thái cảnh báo hoặc câu ước: "Pass ___ auf, die Straße ist glatt!"',
        options: ['bloß', 'mal', 'wohl', 'eben'],
        correctIndex: 0,
        explanation: '"bloß" (hoặc "nur") nhấn mạnh cảnh báo khẩn thiết hoặc niềm nuối tiếc trong câu ước.',
      ),
    ],
  ),

  // ===========================================================================
  // C2 — BÀI 26: GIẢ ĐỊNH QUÁ KHỨ & SO SÁNH KHÔNG CÓ THẬT (ALS OB)
  // ===========================================================================
  GermanGrammarLesson(
    id: 'gram_c2_26_irrealis_advanced',
    cefrLevel: GermanCefrLevel.c2,
    order: 26,
    title: 'Giả định quá khứ & Mệnh đề so sánh "als ob / als"',
    germanTitle: 'Konjunktiv II Vergangenheit & Irreale Vergleichssätze',
    summary:
        'Diễn đạt nuối tiếc quá khứ tinh tế (hätte/wäre + Partizip II), đảo ngữ bỏ "wenn" trang trọng và câu so sánh giả định "như thể là..." ở mức C2.',
    readMinutes: 8,
    iconKey: 'clock',
    colorHex: '#DC2626',
    sections: [
      GermanGrammarSection(
        heading: '1. Giả định quá khứ & Lược bỏ "wenn" phong cách C2',
        body:
            'Để nói về điều ĐÃ KHÔNG XẢY RA trong quá khứ: dùng "hätte / wäre + Partizip II". Đặc biệt ở văn phong C2, ta thường lược bỏ "wenn" và đưa động từ chia lên đầu mệnh đề điều kiện!',
        tableHeaders: ['Cấu trúc', 'Công thức', 'Ví dụ chuẩn C2'],
        tableRows: [
          ['Giả định quá khứ (hätte/wäre)', 'hätte / wäre + Partizip II', 'Hätte ich das gewusst, wäre ich geblieben.'],
          ['Với Modalverb trong quá khứ', 'hätte + Infinitiv + Modal-Infinitiv', 'Wir hätten früher abfahren müssen. (Lẽ ra ta phải đi sớm hơn.)'],
          ['So sánh giả định (als ob)', 'als ob + ... + Konjunktiv II cuối câu', 'Er tut so, als ob er alles verstanden hätte.'],
          ['So sánh rút gọn (als + đảo ngữ)', 'als + Konjunktiv II ngay sau als', 'Er tut so, als hätte er alles verstanden.'],
        ],
        examples: [
          StudyExampleSentence(
            sentence: 'Hätten wir die Sicherheitslücke eher entdeckt, wäre der Schaden vermeidbar gewesen.',
            translation: 'Giá như chúng ta phát hiện lỗ hổng bảo mật sớm hơn thì thiệt hại đã có thể tránh được.',
          ),
          StudyExampleSentence(
            sentence: 'Sie argumentiert so souverän, als habe sie das Gesetz selbst verfasst.',
            translation: 'Cô ấy lập luận tự tin đến mức cứ như thể chính cô đã soạn thảo bộ luật đó vậy.',
          ),
        ],
        tip:
            'Chú ý cấu trúc "Doppelter Infinitiv" (2 nguyên mẫu cuối câu): khi có Modalverb ở giả định quá khứ luôn dùng "hätte" (KHÔNG dùng wäre): "Ich hätte das wissen sollen."',
      ),
    ],
    quiz: [
      GermanGrammarQuizQuestion(
        prompt: 'Chuyển sang dạng đảo ngữ bỏ "wenn" đúng chuẩn C2: "Wenn er früher gekommen wäre, ..."',
        options: [
          'Gekommen wäre er früher, ...',
          'Wäre er früher gekommen, ...',
          'Er wäre früher gekommen, ...',
          'Früher wäre er gekommen, ...',
        ],
        correctIndex: 1,
        explanation: 'Khi bỏ "wenn", động từ chia ("Wäre") đứng ngay đầu câu ở vị trí 1!',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Chọn dạng rút gọn "als" tương đương "als ob er müde wäre":',
        options: [
          'als er müde wäre',
          'als wäre er müde',
          'als er wäre müde',
          'als müde wäre er',
        ],
        correctIndex: 1,
        explanation: 'Sau "als" (không có "ob"), động từ Konjunktiv II lập tức đứng ngay sau "als" (đảo ngữ): "als wäre er müde".',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Điền đúng với động từ khuyết thiếu quá khứ: "Du ___ das Backup rechtzeitig erstellen ___."',
        options: [
          'wärst ... sollen',
          'hättest ... gesollt',
          'hättest ... sollen',
          'würdest ... sollen',
        ],
        correctIndex: 2,
        explanation: 'Với Modalverb ở quá khứ giả định, dùng "hättest + Infinitiv + Infinitiv (sollen)" — cấu trúc Doppelter Infinitiv!',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Hoàn thành câu giả định quá khứ không có thật: "Hätte ich das früher gewusst, ___ ich sofort geblieben."',
        options: ['hätte', 'wäre', 'bin', 'wurde'],
        correctIndex: 1,
        explanation: '"bleiben" đi với trợ động từ "sein" → giả định quá khứ dùng "wäre geblieben".',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Chọn câu so sánh giả định đúng với "als ob": "Er spricht so sicher, ___."',
        options: [
          'als ob hätte er das Buch geschrieben',
          'als ob er das Buch geschrieben hätte',
          'als ob er hätte das Buch geschrieben',
          'als ob geschrieben er das Buch hätte',
        ],
        correctIndex: 1,
        explanation: '"als ob" mở ra mệnh đề phụ nên động từ chia ("hätte") đứng tận cùng ở cuối câu.',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Trong cấu trúc Doppelter Infinitiv giả định quá khứ với Modalverb, trợ động từ LUÔN là từ nào?',
        options: ['wäre', 'hätte', 'würde', 'werde'],
        correctIndex: 1,
        explanation: 'Kể cả khi động từ chính là động từ di chuyển ("abfahren"), cứ có Modalverb thì luôn dùng "hätte" ("Wir hätten früher abfahren müssen").',
      ),
    ],
  ),

  // ===========================================================================
  // C2 — BÀI 27: ĐỊNH NGỮ MỞ RỘNG & VĂN PHONG HỌC THUẬT C2
  // ===========================================================================
  GermanGrammarLesson(
    id: 'gram_c2_27_extended_attributes',
    cefrLevel: GermanCefrLevel.c2,
    order: 27,
    title: 'Định ngữ phân từ mở rộng & Liên kết văn bản C2',
    germanTitle: 'Erweiterte Partizipialattribute & Textkohärenz',
    summary:
        'Làm chủ "vũ khí nén thông tin" đặc trưng nhất của báo chí lớn (FAZ, Die Zeit), luật pháp và luận văn đại học Đức: biến cả mệnh đề quan hệ dài thành một cụm định ngữ sắc bén.',
    readMinutes: 9,
    iconKey: 'study',
    colorHex: '#14161A',
    sections: [
      GermanGrammarSection(
        heading: '1. Nén Mệnh đề quan hệ thành Cụm định ngữ phân từ mở rộng',
        body:
            'Trong tiếng Đức C2, thay vì viết câu có 3–4 mệnh đề quan hệ rườm rà, người bản ngữ đưa toàn bộ thông tin bổ nghĩa vào GIỮA mạo từ và danh từ, khóa lại bằng Partizip I (chủ động) hoặc Partizip II (bị động / đã hoàn thành) có chia đuôi tính từ!',
        tableHeaders: ['Dạng mệnh đề quan hệ (B1)', 'Dạng định ngữ mở rộng chuẩn C2'],
        tableRows: [
          [
            'eine App, die Millionen Menschen täglich nutzen',
            'eine von Millionen Menschen täglich genutzte App',
          ],
          [
            'ein Algorithmus, der extrem schnell lernt',
            'ein extrem schnell lernender Algorithmus',
          ],
          [
            'ein Problem, das unbedingt gelöst werden muss',
            'ein unbedingt zu lösendes Problem (Gerundivum)',
          ],
        ],
        examples: [
          StudyExampleSentence(
            sentence: 'Die gestern im Bundestag nach hitziger Debatte verabschiedete Reform tritt im Januar in Kraft.',
            translation: 'Cuộc cải cách được thông qua hôm qua tại Quốc hội sau cuộc tranh luận nảy lửa sẽ có hiệu lực vào tháng Giêng.',
          ),
          StudyExampleSentence(
            sentence: 'Ein kaum zu überschätzender Faktor für den Lernerfolg ist tägliche Konsequenz.',
            translation: 'Một yếu tố khó có thể đánh giá quá cao cho thành công học tập chính là sự kiên trì mỗi ngày.',
          ),
        ],
        tip:
            'Bí kíp đọc hiểu C2 siêu nhanh: khi thấy mạo từ (der/die/das/ein) cách rất xa danh từ, hãy nhảy mắt đọc Danh từ + Phân từ đứng ngay trước nó trước, rồi mới đọc ngược phần bổ nghĩa ở giữa!',
      ),
    ],
    quiz: [
      GermanGrammarQuizQuestion(
        prompt: 'Chuyển sang định ngữ mở rộng C2: "die Daten, die gestern sorgfältig analysiert wurden"',
        options: [
          'die gestern sorgfältig analysierenden Daten',
          'die gestern sorgfältig analysierten Daten',
          'die analysierten gestern sorgfältig Daten',
          'die gestern zu analysierenden Daten',
        ],
        correctIndex: 1,
        explanation: 'Nghĩa bị động đã hoàn thành → dùng Partizip II ("analysiert") + đuôi số nhiều sau "die" (-en) đứng ngay trước danh từ "Daten".',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Cấu trúc Gerundivum ("zu + Partizip I") diễn tả ý nghĩa nào trong "eine nicht zu unterschätzende Gefahr"?',
        options: [
          'Một mối nguy đã bị xem nhẹ trong quá khứ',
          'Một mối nguy không được phép / không thể xem nhẹ',
          'Một mối nguy đang tự đánh giá thấp mình',
          'Một mối nguy sẽ không bao giờ xảy ra',
        ],
        correctIndex: 1,
        explanation: '"zu + Partizip I" (Gerundivum) tương đương bị động với "müssen / können / dürfen": không thể / không được phép xem nhẹ.',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Chọn dạng đúng cho nghĩa chủ động đang diễn ra: "ein ___ System (das selbstständig lernt)"',
        options: [
          'selbstständig gelerntes',
          'selbstständig lernendes',
          'selbstständig zu lernendes',
          'lernend selbstständiges',
        ],
        correctIndex: 1,
        explanation: 'Nghĩa chủ động đang diễn ra → Partizip I ("lernend") + đuôi giống trung sau "ein" (-es) → "ein selbstständig lernendes System".',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Chuyển sang dạng Gerundivum chuẩn C2: "ein Problem, das dringend gelöst werden muss"',
        options: [
          'ein dringend gelöstes Problem',
          'ein dringend lösendes Problem',
          'ein dringend zu lösendes Problem',
          'ein zu dringend gelöstes Problem',
        ],
        correctIndex: 2,
        explanation: 'Nghĩa bị động bắt buộc ("muss gelöst werden") chuyển thành "zu + Partizip I + đuôi tính từ" → "ein dringend zu lösendes Problem".',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Chuyển ngược định ngữ mở rộng về mệnh đề quan hệ: "die von Millionen Menschen genutzte App"',
        options: [
          'die App, die Millionen Menschen nutzt',
          'die App, die von Millionen Menschen genutzt wird',
          'die App, die genutzt werden muss',
          'die App, die niemand nutzt',
        ],
        correctIndex: 1,
        explanation: 'Partizip II ("genutzt") + "von ..." tương ứng với mệnh đề quan hệ bị động "die von Millionen Menschen genutzt wird".',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Trong một cụm định ngữ phân từ mở rộng kiểu C2, vị trí của phân từ chia đuôi nằm ở đâu?',
        options: [
          'Ngay sau mạo từ ở đầu cụm',
          'Ngay trước danh từ chính ở cuối cụm',
          'Sau danh từ chính',
          'Tách ra đứng ở cuối câu',
        ],
        correctIndex: 1,
        explanation: 'Toàn bộ bổ ngữ thời gian/nơi chốn/tác nhân đứng giữa mạo từ và phân từ, còn phân từ chia đuôi chốt ngay trước danh từ chính.',
      ),
    ],
  ),
];
