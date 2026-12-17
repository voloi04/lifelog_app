import '../../models/study_model.dart';

/// 9 bài Ngữ pháp Tiếng Đức nâng cao **B2 & C1 (Goethe B2 / C1 / TestDaF / DSH)**
/// nối tiếp 15 bài A1–B1 (mỗi bài 6 câu bài tập kiểm tra không lộ đáp án).
const List<GermanGrammarLesson> kGermanGrammarLessonsB2C1 = <GermanGrammarLesson>[
  // ===========================================================================
  // B2 — BÀI 16: CÁCH 2 (GENITIV) & GIỚI TỪ GENITIV
  // ===========================================================================
  GermanGrammarLesson(
    id: 'gram_b2_16_genitiv',
    cefrLevel: GermanCefrLevel.b2,
    order: 16,
    title: 'Cách 2 (Genitiv) & Giới từ đi với Genitiv',
    germanTitle: 'Genitiv & Präpositionen mit Genitiv',
    summary:
        'Làm chủ cách sở hữu trang trọng và nhóm giới từ ăn điểm tuyệt đối ở B2/C1: wegen, trotz, während, statt, aufgrund, innerhalb.',
    readMinutes: 7,
    iconKey: 'shield',
    colorHex: '#DC2626',
    sections: [
      GermanGrammarSection(
        heading: '1. Bảng mạo từ & Đuôi danh từ ở Genitiv',
        body:
            'Genitiv diễn tả quan hệ sở hữu ("của...") hoặc đứng sau các giới từ trang trọng. Nhớ quy tắc vàng: Đực & Trung đổi thành "des" và danh từ thêm đuôi "-s" (hoặc "-es" với từ 1 âm tiết như des Tages, des Hauses); Cái & Số nhiều đổi thành "der"!',
        tableHeaders: ['Giống', 'Xác định', 'Bất định', 'Ví dụ chuẩn'],
        tableRows: [
          ['Đực (der → des +s/es)', 'des', 'eines', 'wegen des starken Regens'],
          ['Cái (die → der)', 'der', 'einer', 'trotz der schwierigen Lage'],
          ['Trung (das → des +s/es)', 'des', 'eines', 'während des gesamten Jahres'],
          ['Số nhiều (die → der)', 'der', '—', 'aufgrund der neuen Gesetze'],
        ],
        examples: [
          StudyExampleSentence(
            sentence: 'Trotz des schlechten Wetters sind wir in den Bergen gewandert.',
            translation: 'Bất chấp thời tiết xấu, chúng tôi vẫn đi bộ đường dài trên núi.',
          ),
          StudyExampleSentence(
            sentence: 'Aufgrund der hohen Nachfrage wurde ein zusätzlicher Kurs eröffnet.',
            translation: 'Do nhu cầu cao nên một khóa học bổ sung đã được mở.',
          ),
        ],
        tip:
            'Bộ 6 giới từ Genitiv phải thuộc nằm lòng ở B2: wegen (vì), trotz (bất chấp), während (trong suốt), statt/anstatt (thay vì), aufgrund (dựa trên/do), innerhalb/außerhalb (bên trong/ngoài).',
      ),
    ],
    quiz: [
      GermanGrammarQuizQuestion(
        prompt: 'Điền đúng cho giống đực ("Regen"): "Wegen ___ Regens bleiben wir zu Hause."',
        options: ['dem', 'des', 'der', 'den'],
        correctIndex: 1,
        explanation: '"wegen" đi với Genitiv; giống đực đổi thành "des" và danh từ thêm "-s" → "des Regens".',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Điền đúng cho giống cái ("Prüfung"): "Während ___ Prüfung darf man kein Handy benutzen."',
        options: ['die', 'des', 'der', 'dem'],
        correctIndex: 2,
        explanation: '"Prüfung" giống cái → ở Genitiv đổi thành "der Prüfung".',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Giới từ nào mang nghĩa "bất chấp / mặc dù có..." và đi với Genitiv?',
        options: ['wegen', 'statt', 'trotz', 'während'],
        correctIndex: 2,
        explanation: '"trotz + Genitiv" diễn tả sự tương phản (tương đương câu phụ "obwohl").',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Chọn cụm Genitiv đúng cho giống trung 1 âm tiết ("Jahr"): "während ___" (trong suốt cả năm)',
        options: [
          'des ganzen Jahres',
          'dem ganzen Jahr',
          'der ganzen Jahre',
          'den ganzen Jahren',
        ],
        correctIndex: 0,
        explanation: 'Danh từ giống đực/trung 1 âm tiết thêm đuôi "-es" ở Genitiv → "des ganzen Jahres".',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Hoàn thành câu (số nhiều "Gesetze"): "Aufgrund ___ neuen Gesetze wurden die Regeln strenger."',
        options: ['des', 'der', 'den', 'die'],
        correctIndex: 1,
        explanation: 'Ở cách Genitiv, cả giống cái và số nhiều đều dùng mạo từ "der" → "der neuen Gesetze".',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Giới từ Genitiv nào mang nghĩa "thay vì..."?',
        options: ['innerhalb', 'statt', 'während', 'aufgrund'],
        correctIndex: 1,
        explanation: '"statt / anstatt + Genitiv" = thay vì (VD: Statt eines Autos kaufte er ein E-Bike).',
      ),
    ],
  ),

  // ===========================================================================
  // B2 — BÀI 17: LIÊN TỪ ĐÔI (ZWEITEILIGE KONNEKTOREN)
  // ===========================================================================
  GermanGrammarLesson(
    id: 'gram_b2_17_two_part_connectors',
    cefrLevel: GermanCefrLevel.b2,
    order: 17,
    title: 'Liên từ đôi (Zweiteilige Konnektoren)',
    germanTitle: 'sowohl...als auch, weder...noch, je...desto',
    summary:
        'Nâng cấp văn phong viết luận B2 sắc bén bằng 6 cặp liên từ đôi cân xứng và cấu trúc tăng tiến "je ... desto ...".',
    readMinutes: 7,
    iconKey: 'link',
    colorHex: '#B91C1C',
    sections: [
      GermanGrammarSection(
        heading: '1. Sáu cặp liên từ đôi hay gặp nhất trong đề Goethe B2',
        body:
            'Liên từ đôi giúp câu văn mạch lạc, giàu sức lập luận hơn rất nhiều so với chỉ dùng "und / aber / oder":',
        tableHeaders: ['Cặp liên từ', 'Ý nghĩa', 'Ví dụ chuẩn'],
        tableRows: [
          ['sowohl ... als auch', 'vừa ... vừa ...', 'Sie spricht sowohl Deutsch als auch Japanisch.'],
          ['nicht nur ... sondern auch', 'không chỉ ... mà còn ...', 'Sport ist nicht nur gesund, sondern macht auch Spaß.'],
          ['weder ... noch', 'không ... mà cũng chẳng ...', 'Er trinkt weder Kaffee noch Alkohol.'],
          ['entweder ... oder', 'hoặc ... hoặc ...', 'Wir fahren entweder mit dem Zug oder mit dem Bus.'],
          ['zwar ... aber', 'tuy rằng ... nhưng ...', 'Die Wohnung ist zwar klein, aber sehr hell.'],
          ['je (+So sánh hơn) ... desto ...', 'càng ... càng ...', 'Je mehr man übt, desto sicherer spricht man.'],
        ],
        examples: [
          StudyExampleSentence(
            sentence: 'Je früher wir anfangen, desto entspannter erreichen wir unser Ziel.',
            translation: 'Chúng ta bắt đầu càng sớm thì đạt mục tiêu càng nhẹ nhàng.',
          ),
          StudyExampleSentence(
            sentence: 'Das Konzept ist zwar ambitioniert, aber absolut realistisch.',
            translation: 'Ý tưởng này tuy tham vọng nhưng hoàn toàn khả thi.',
          ),
        ],
        tip:
            'Chú ý trật tự của "je ... desto ...": Vế "je" là câu phụ nên động từ đứng CUỐI; vế "desto + so sánh hơn" kéo ĐỘNG TỪ CHIA đứng ngay sát sau cụm so sánh hơn!',
      ),
    ],
    quiz: [
      GermanGrammarQuizQuestion(
        prompt: 'Hoàn thành câu: "Er hat ___ Zeit ___ Lust auf eine lange Sitzung." (không có cả hai)',
        options: [
          'sowohl ... als auch',
          'weder ... noch',
          'entweder ... oder',
          'zwar ... aber',
        ],
        correctIndex: 1,
        explanation: '"weder ... noch" dùng để phủ định đồng thời cả hai vế (không dùng thêm nicht/kein).',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Chọn câu đúng ngữ pháp với cấu trúc "je ... desto ...":',
        options: [
          'Je mehr lerne ich, desto besser ich verstehe.',
          'Je mehr ich lerne, desto besser verstehe ich.',
          'Je ich mehr lerne, desto ich besser verstehe.',
          'Je mehr ich lerne, desto ich verstehe besser.',
        ],
        correctIndex: 1,
        explanation: 'Vế "je" đẩy động từ xuống cuối ("lerne"); vế "desto + besser" kéo động từ chia ("verstehe") đứng ngay sau nó.',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Cặp liên từ nào mang nghĩa "tuy rằng ... nhưng ..."?',
        options: ['weder ... noch', 'entweder ... oder', 'zwar ... aber', 'je ... desto'],
        correctIndex: 2,
        explanation: '"zwar ... aber" thừa nhận một mặt ở vế trước rồi đối lập nhẹ ở vế sau.',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Hoàn thành câu mang nghĩa "vừa ... vừa ...": "Sie spricht ___ fließend Deutsch ___ Japanisch."',
        options: [
          'weder ... noch',
          'sowohl ... als auch',
          'entweder ... oder',
          'je ... desto',
        ],
        correctIndex: 1,
        explanation: '"sowohl ... als auch" kết hợp đồng thời cả hai yếu tố mang nghĩa khẳng định.',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Hoàn thành câu mang nghĩa lựa chọn 1 trong 2: "Wir fahren ___ mit dem Zug ___ mit dem Bus."',
        options: [
          'zwar ... aber',
          'entweder ... oder',
          'weder ... noch',
          'nicht nur ... sondern auch',
        ],
        correctIndex: 1,
        explanation: '"entweder ... oder" biểu đạt sự lựa chọn giữa hai phương án.',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Cặp nào điền đúng cho câu: "Sport ist ___ gesund, ___ macht auch viel Spaß."',
        options: [
          'nicht nur ... sondern',
          'weder ... noch',
          'sowohl ... als',
          'zwar ... oder',
        ],
        correctIndex: 0,
        explanation: '"nicht nur ..., sondern auch ..." = không chỉ ... mà còn ... để nhấn mạnh bổ sung ý.',
      ),
    ],
  ),

  // ===========================================================================
  // B2 — BÀI 18: PLUSQUAMPERFEKT & MỆNH ĐỀ THỜI GIAN (NACHDEM / BEVOR)
  // ===========================================================================
  GermanGrammarLesson(
    id: 'gram_b2_18_plusquamperfekt',
    cefrLevel: GermanCefrLevel.b2,
    order: 18,
    title: 'Quá khứ hoàn thành (Plusquamperfekt) & nachdem / bevor',
    germanTitle: 'Plusquamperfekt & Temporalsätze',
    summary:
        'Diễn tả rạch ròi sự việc xảy ra TRƯỚC một mốc quá khứ khác — cặp phối hợp thì chuẩn xác nhất của B2.',
    readMinutes: 6,
    iconKey: 'clock',
    colorHex: '#DC2626',
    sections: [
      GermanGrammarSection(
        heading: '1. Công thức Plusquamperfekt & Luật phối thì với "nachdem"',
        body:
            'Công thức: [hatte / war chia theo chủ ngữ] + ... + [Partizip II ở cuối].\nNguyên tắc vàng với "nachdem" (sau khi): Hành động xảy ra TRƯỚC trong mệnh đề "nachdem" LUÔN lùi 1 bậc thì so với mệnh đề chính!',
        tableHeaders: ['Mệnh đề phụ (nachdem — xảy ra trước)', 'Mệnh đề chính (xảy ra sau)'],
        tableRows: [
          ['Plusquamperfekt (hatte / war + P.II)', 'Präteritum hoặc Perfekt'],
          ['Perfekt (habe / bin + P.II)', 'Präsens hoặc Futur'],
        ],
        examples: [
          StudyExampleSentence(
            sentence: 'Nachdem ich die B1-Prüfung bestanden hatte, begann ich sofort mit B2.',
            translation: 'Sau khi đã thi đậu chứng chỉ B1, tôi bắt đầu ngay với B2.',
          ),
          StudyExampleSentence(
            sentence: 'Bevor wir abreisten, hatten wir alle Koffer sorgfältig gepackt.',
            translation: 'Trước khi lên đường, chúng tôi đã xếp gọn gàng tất cả vali.',
          ),
        ],
        tip:
            'Mẹo nhớ: "nachdem" luôn đi với chênh lệch thì (Plusquamperfekt → Präteritum/Perfekt), trong khi "als" dùng cho 1 sự kiện duy nhất trong quá khứ và "wenn" dùng cho sự việc lặp lại!',
      ),
    ],
    quiz: [
      GermanGrammarQuizQuestion(
        prompt: 'Điền đúng thì Plusquamperfekt: "Nachdem sie in Berlin angekommen ___, rief sie uns an."',
        options: ['hatte', 'war', 'ist', 'wurde'],
        correctIndex: 1,
        explanation: '"ankommen" đi với trợ động từ "sein" → Plusquamperfekt dùng Präteritum của sein là "war".',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Khi muốn kể "Hồi tôi còn nhỏ (1 giai đoạn duy nhất trong quá khứ)...", dùng liên từ nào?',
        options: ['wenn', 'als', 'ob', 'nachdem'],
        correctIndex: 1,
        explanation: '"als" dùng cho mốc/giai đoạn xảy ra 1 lần trong quá khứ ("Als ich ein Kind war...").',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Công thức chuẩn của Plusquamperfekt là gì?',
        options: [
          'habe/bin + Partizip II',
          'hatte/war + Partizip II',
          'würde + Infinitiv',
          'wird + Partizip II',
        ],
        correctIndex: 1,
        explanation: 'Plusquamperfekt dùng dạng Präteritum của haben/sein (hatte/war) + Partizip II.',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Phối thì đúng với "nachdem" ở hiện tại: "Nachdem ich gefrühstückt habe, ___ ich zur Arbeit."',
        options: ['ging', 'gehe', 'war gegangen', 'hatte gegangen'],
        correctIndex: 1,
        explanation: 'Khi vế "nachdem" ở Perfekt (hành động trước), vế chính đi ở Präsens (hoặc Futur) → "gehe".',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Chọn câu đúng với "bevor": "___ wir abreisten, hatten wir alle Fenster geschlossen."',
        options: ['Nachdem', 'Bevor', 'Seitdem', 'Während'],
        correctIndex: 1,
        explanation: '"Bevor" (trước khi) đặt trước hành động xảy ra sau ("abreisten").',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Để diễn tả hành động lặp đi lặp lại trong quá khứ ("Mỗi khi trời mưa, tôi thường đọc sách"), dùng liên từ nào?',
        options: ['als', 'immer wenn', 'nachdem', 'bis'],
        correctIndex: 1,
        explanation: 'Sự việc lặp lại nhiều lần (kể cả trong quá khứ) dùng "(immer) wenn"; "als" chỉ dùng cho sự việc xảy ra 1 lần.',
      ),
    ],
  ),

  // ===========================================================================
  // B2 — BÀI 19: ĐỘNG TỪ + GIỚI TỪ CỐ ĐỊNH & DA(R)- / WO(R)-
  // ===========================================================================
  GermanGrammarLesson(
    id: 'gram_b2_19_verbs_prepositions',
    cefrLevel: GermanCefrLevel.b2,
    order: 19,
    title: 'Động từ + Giới từ cố định & da(r)- / wo(r)-',
    germanTitle: 'Verben mit Präpositionen & Pronominaladverbien',
    summary:
        'Thuộc lòng những cặp Động từ + Giới từ cố định ăn điểm B2 và cách dùng "darauf / worüber" thay cho sự vật hoặc dẫn vào mệnh đề dass.',
    readMinutes: 7,
    iconKey: 'target',
    colorHex: '#E11D48',
    sections: [
      GermanGrammarSection(
        heading: '1. Nhóm Động từ + Giới từ cố định siêu quan trọng',
        body:
            'Trong tiếng Đức, nhiều động từ khóa chặt với 1 giới từ và 1 cách (Akk/Dat) cố định. Khi hỏi hoặc thay thế cho SỰ VẬT (không phải người!), ta ghép "wo(r) + giới từ" và "da(r) + giới từ" (chèn "-r-" nếu giới từ mở đầu bằng nguyên âm a, e, i, o, u)!',
        tableHeaders: ['Động từ + Giới từ + Cách', 'Hỏi (Sự vật)', 'Thay thế / Dẫn dass'],
        tableRows: [
          ['warten auf + Akk (chờ)', 'Worauf wartest du?', 'Ich warte darauf.'],
          ['achten auf + Akk (chú ý)', 'Worauf achtest du?', 'Ich achte darauf, dass...'],
          ['sich freuen über + Akk (vui về)', 'Worüber freust du dich?', 'Ich freue mich darüber.'],
          ['abhängen von + Dat (phụ thuộc)', 'Wovon hängt das ab?', 'Es hängt davon ab, ob...'],
          ['teilnehmen an + Dat (tham gia)', 'Woran nimmst du teil?', 'Ich nehme daran teil.'],
          ['denken an + Akk (nghĩ tới)', 'Woran denkst du?', 'Ich denke oft daran.'],
        ],
        examples: [
          StudyExampleSentence(
            sentence: 'Der Erfolg hängt stark davon ab, wie regelmäßig man übt.',
            translation: 'Thành công phụ thuộc lớn vào việc ta luyện tập đều đặn ra sao.',
          ),
          StudyExampleSentence(
            sentence: 'Ich freue mich sehr darauf, bald fließend Deutsch zu sprechen.',
            translation: 'Tôi rất mong chờ đến ngày sớm nói tiếng Đức trôi chảy.',
          ),
        ],
        tip:
            'QUY TẮC NHỚ ĐỜI: Với NGƯỜI tuyệt đối KHÔNG dùng wo-/da-! Phải dùng "Auf wen wartest du? – Auf meinen Freund." (với sự vật mới dùng "Worauf? – Auf den Bus / Darauf").',
      ),
    ],
    quiz: [
      GermanGrammarQuizQuestion(
        prompt: 'Điền từ dẫn câu phụ đúng với "achten auf": "Ich achte ___, dass ich täglich lerne."',
        options: ['dafür', 'darauf', 'davon', 'damit'],
        correctIndex: 1,
        explanation: '"achten auf" + nguyên âm "a" → chèn "-r-" thành "darauf".',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Đặt câu hỏi đúng cho NGƯỜI: "Bạn đang chờ ai thế?" (warten auf + Akk)',
        options: [
          'Worauf wartest du?',
          'Auf wen wartest du?',
          'Auf wem wartest du?',
          'Darauf wartest du?',
        ],
        correctIndex: 1,
        explanation: 'Hỏi về NGƯỜI không dùng "worauf" mà dùng "Giới từ + wen/wem" → "Auf wen wartest du?".',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Động từ "abhängen" luôn đi với giới từ và cách nào?',
        options: ['von + Dativ', 'über + Akkusativ', 'auf + Akkusativ', 'für + Akkusativ'],
        correctIndex: 0,
        explanation: '"abhängen von + Dativ" (phụ thuộc vào... → "Es hängt davon ab").',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Đặt câu hỏi đúng cho SỰ VẬT với "sich freuen über": "___ freust du dich so sehr?"',
        options: ['Über wen', 'Worüber', 'Woran', 'Wofür'],
        correctIndex: 1,
        explanation: 'Hỏi về sự vật: wo + r + über = "Worüber?" (vì "über" mở đầu bằng nguyên âm!).',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Điền đúng với "teilnehmen an": "Nimmst du morgen am Workshop teil?" – "Ja, ich nehme ___ teil."',
        options: ['dafür', 'davon', 'daran', 'darüber'],
        correctIndex: 2,
        explanation: '"teilnehmen an + Dativ" → thay thế sự vật bằng "da + r + an = daran".',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Động từ "denken" (nghĩ tới ai/điều gì) luôn đi với giới từ nào?',
        options: ['an + Akkusativ', 'von + Dativ', 'mit + Dativ', 'aus + Dativ'],
        correctIndex: 0,
        explanation: '"denken an + Akkusativ" ("Ich denke oft an meine Familie" / "Ich denke oft daran").',
      ),
    ],
  ),

  // ===========================================================================
  // B2 — BÀI 20: PHÂN TỪ LÀM TÍNH TỪ (PARTIZIP I & II ALS ADJEKTIV)
  // ===========================================================================
  GermanGrammarLesson(
    id: 'gram_b2_20_participles',
    cefrLevel: GermanCefrLevel.b2,
    order: 20,
    title: 'Phân từ làm Tính từ (Partizip I & II)',
    germanTitle: 'Partizip I & II als Adjektiv',
    summary:
        'Cách biến mọi động từ thành tính từ cô đọng chuẩn báo chí B2/C1: Partizip I (đang diễn ra, chủ động) vs. Partizip II (đã xong, bị động).',
    readMinutes: 6,
    iconKey: 'edit',
    colorHex: '#991B1B',
    sections: [
      GermanGrammarSection(
        heading: '1. Phân biệt nhanh Partizip I và Partizip II',
        body:
            'Khi đặt trước danh từ, cả Partizip I và Partizip II đều chia ĐUÔI TÍNH TỪ bình thường như mọi tính từ khác!',
        tableHeaders: ['Dạng', 'Cách tạo', 'Ý nghĩa', 'Ví dụ chuẩn'],
        tableRows: [
          ['Partizip I', 'Infinitiv + d', 'Chủ động · Đang diễn ra', 'die steigenden Preise (giá đang tăng)'],
          ['Partizip II', 'ge-...-t / -en', 'Bị động · Đã hoàn thành', 'das gelöste Problem (vấn đề đã được giải quyết)'],
        ],
        examples: [
          StudyExampleSentence(
            sentence: 'Die rasch wachsende Stadt baut viele neue Wohnungen.',
            translation: 'Thành phố đang phát triển nhanh xây dựng nhiều căn hộ mới.',
          ),
          StudyExampleSentence(
            sentence: 'Das gestern unterschriebene Dokument liegt schon im Büro.',
            translation: 'Tài liệu được ký hôm qua đã nằm sẵn trong văn phòng.',
          ),
        ],
        tip:
            'Ở trình độ C1, cụm phân từ mở rộng đứng trước danh từ thay cho cả một mệnh đề quan hệ ("die von Experten empfohlene Methode" = phương pháp được các chuyên gia khuyến nghị)!',
      ),
    ],
    quiz: [
      GermanGrammarQuizQuestion(
        prompt: 'Chọn đúng để diễn đạt "đứa trẻ ĐANG cười" (lachen — chủ động, hiện tại):',
        options: [
          'das gelachte Kind',
          'das lachende Kind',
          'das lachen Kind',
          'das gelachende Kind',
        ],
        correctIndex: 1,
        explanation: 'Chủ động đang diễn ra dùng Partizip I ("lachend") + đuôi tính từ "-e" → "das lachende Kind".',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Chọn đúng để diễn đạt "chiếc xe ĐÃ ĐƯỢC SỬA xong" (reparieren — bị động, hoàn thành):',
        options: [
          'das reparierende Auto',
          'das reparierte Auto',
          'das gereparierte Auto',
          'das reparieren Auto',
        ],
        correctIndex: 1,
        explanation: 'Bị động hoàn thành dùng Partizip II ("repariert", không có ge-) + "-e" → "das reparierte Auto".',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Partizip I của mọi động từ (trừ sein/tun) được tạo theo công thức nào?',
        options: [
          'ge- + gốc + -t',
          'Infinitiv + -d',
          'gốc + -bar',
          'Präteritum + -en',
        ],
        correctIndex: 1,
        explanation: 'Cực kỳ có quy tắc: lấy nguyên mẫu Infinitiv + "-d" (lernen → lernend, wachsen → wachsend).',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Chọn đúng cụm mang nghĩa "những mức giá ĐANG tăng" (steigen — số nhiều sau "die"):',
        options: [
          'die gestiegenen Preise',
          'die steigenden Preise',
          'die steigende Preise',
          'die steigen Preise',
        ],
        correctIndex: 1,
        explanation: 'Đang diễn ra dùng Partizip I ("steigend") + đuôi số nhiều sau "die" (-en) → "die steigenden Preise".',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Chọn đúng cụm mang nghĩa "vấn đề ĐÃ ĐƯỢC GIẢI QUYẾT" (lösen):',
        options: [
          'das lösende Problem',
          'das gelöste Problem',
          'das lösen Problem',
          'das gelösten Problem',
        ],
        correctIndex: 1,
        explanation: 'Bị động đã hoàn tất dùng Partizip II ("gelöst") + đuôi "-e" sau "das" → "das gelöste Problem".',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Khi dùng Partizip I hoặc Partizip II đứng TRƯỚC danh từ, ta phải lưu ý điều gì?',
        options: [
          'Giữ nguyên không bao giờ thêm đuôi',
          'Chia đuôi tính từ (Adjektivdeklination) như mọi tính từ bình thường',
          'Luôn thêm đuôi -en ở tất cả các trường hợp',
          'Đặt sau danh từ',
        ],
        correctIndex: 1,
        explanation: 'Phân từ làm định ngữ đứng trước danh từ tuân theo 100% quy tắc chia đuôi tính từ theo giống, số và cách.',
      ),
    ],
  ),

  // ===========================================================================
  // C1 — BÀI 21: DANH TỪ HÓA & ĐỘNG TỪ HÓA (NOMINALISIERUNG)
  // ===========================================================================
  GermanGrammarLesson(
    id: 'gram_c1_21_nominalization',
    cefrLevel: GermanCefrLevel.c1,
    order: 21,
    title: 'Danh từ hóa (Nominalisierung vs. Verbalisierung)',
    germanTitle: 'Nominalstil & Verbalstil (C1 / TestDaF)',
    summary:
        'Vũ khí tối thượng của văn phong học thuật Đức: chuyển đổi linh hoạt giữa câu phụ (weil/obwohl/bevor) và cụm danh từ cô đọng (wegen/trotz/vor).',
    readMinutes: 8,
    iconKey: 'study',
    colorHex: '#B45309',
    sections: [
      GermanGrammarSection(
        heading: '1. Bảng chuyển đổi Vàng: Câu phụ (Verbalstil) ↔ Cụm danh từ (Nominalstil)',
        body:
            'Tiếng Đức học thuật, luật pháp và đề thi DSH/TestDaF đặc biệt yêu thích Nominalstil (nén cả mệnh đề thành cụm giới từ + danh từ):',
        tableHeaders: ['Quan hệ', 'Verbalstil (Câu phụ)', 'Nominalstil (Cụm danh từ C1)'],
        tableRows: [
          ['Nguyên nhân', 'weil die Kosten steigen', 'wegen / aufgrund der steigenden Kosten'],
          ['Tương phản', 'obwohl er wenig Zeit hat', 'trotz seines Zeitmangels'],
          ['Thời gian', 'bevor das Projekt beginnt', 'vor Beginn des Projekts'],
          ['Thời gian', 'nachdem der Vertrag geprüft wurde', 'nach Prüfung des Vertrags'],
          ['Mục đích', 'damit die Sicherheit steigt', 'zur Steigerung der Sicherheit'],
          ['Điều kiện', 'wenn die Daten fehlen', 'bei Fehlen der Daten'],
        ],
        examples: [
          StudyExampleSentence(
            sentence: 'Nach gründlicher Analyse der Daten traf das Team eine klare Entscheidung.',
            translation: 'Sau khi phân tích kỹ lưỡng dữ liệu, nhóm đã đưa ra một quyết định rõ ràng.',
          ),
          StudyExampleSentence(
            sentence: 'Zur Förderung der Gesundheit empfiehlt sich tägliche Bewegung.',
            translation: 'Nhằm tăng cường sức khỏe, việc vận động mỗi ngày rất được khuyến nghị.',
          ),
        ],
        tip:
            'Trong bài viết C1, bí quyết đạt điểm cao nhất là CÂN BẰNG: xen kẽ câu Verbalstil dễ đọc với các cụm Nominalstil sắc sảo (tránh dồn 5 danh từ liên tiếp gây nặng nề!).',
      ),
    ],
    quiz: [
      GermanGrammarQuizQuestion(
        prompt: 'Chuyển sang Nominalstil đúng cho "weil die Mieten steigen":',
        options: [
          'trotz der steigenden Mieten',
          'aufgrund der steigenden Mieten',
          'vor den steigenden Mieten',
          'bei den steigenden Mieten',
        ],
        correctIndex: 1,
        explanation: 'Nguyên nhân ("weil") chuyển sang cụm danh từ bằng "wegen / aufgrund + Genitiv".',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Chuyển sang Nominalstil đúng cho "damit das Klima geschützt wird":',
        options: [
          'zum Schutz des Klimas',
          'trotz des Klimaschutzes',
          'während des Klimaschutzes',
          'ohne Schutz des Klimas',
        ],
        correctIndex: 0,
        explanation: 'Mục đích ("damit / um...zu") chuyển sang Nominalstil bằng "zu / zwecks" → "zum Schutz des Klimas".',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Giới từ "bei + Dativ" trong Nominalstil thường thay thế cho câu phụ nào?',
        options: ['obwohl (mặc dù)', 'wenn (nếu / khi)', 'damit (để)', 'ohne dass (mà không)'],
        correctIndex: 1,
        explanation: '"bei + Danh từ" thường nén mệnh đề điều kiện/thời điểm "wenn" (VD: Bei Regen = Wenn es regnet).',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Chuyển sang Nominalstil đúng cho "obwohl er wenig Zeit hat":',
        options: [
          'wegen seines Zeitmangels',
          'trotz seines Zeitmangels',
          'vor seinem Zeitmangel',
          'zur Zeitmangel',
        ],
        correctIndex: 1,
        explanation: 'Quan hệ nhượng bộ ("obwohl") chuyển sang cụm danh từ bằng "trotz + Genitiv".',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Chuyển sang Nominalstil đúng cho "bevor das Projekt beginnt":',
        options: [
          'nach Beginn des Projekts',
          'vor Beginn des Projekts',
          'trotz Beginns des Projekts',
          'zum Beginn des Projekts',
        ],
        correctIndex: 1,
        explanation: '"bevor" (trước khi) tương ứng với giới từ "vor + Dativ" trong Nominalstil.',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Chuyển ngược từ Nominalstil về Verbalstil cho "nach gründlicher Prüfung des Vertrags":',
        options: [
          'bevor der Vertrag geprüft wurde',
          'nachdem der Vertrag gründlich geprüft wurde',
          'obwohl der Vertrag geprüft wurde',
          'damit der Vertrag geprüft wird',
        ],
        correctIndex: 1,
        explanation: '"nach + Danh từ hành động" mở rộng thành mệnh đề phụ với "nachdem".',
      ),
    ],
  ),

  // ===========================================================================
  // C1 — BÀI 22: LỜI NÓI GIÁN TIẾP (KONJUNKTIV I)
  // ===========================================================================
  GermanGrammarLesson(
    id: 'gram_c1_22_konjunktiv1',
    cefrLevel: GermanCefrLevel.c1,
    order: 22,
    title: 'Lời nói gián tiếp (Konjunktiv I — Báo chí & Học thuật)',
    germanTitle: 'Indirekte Rede & Konjunktiv I',
    summary:
        'Cách tường thuật khách quan phát ngôn của chuyên gia, báo chí và trích dẫn nghiên cứu bằng Konjunktiv I (er sei, sie habe, es gebe).',
    readMinutes: 7,
    iconKey: 'book',
    colorHex: '#CA8A04',
    sections: [
      GermanGrammarSection(
        heading: '1. Cách tạo Konjunktiv I & Quy tắc dự phòng (Ersatzregel)',
        body:
            'Tạo Konjunktiv I: lấy gốc Infinitiv + đuôi "-e" ở ngôi 3 số ít (er komme, sie habe, es gebe). Riêng "sein" có dạng đặc biệt "er/sie/es sei" (số nhiều: sie seien).\nQUY TẮC DỰ PHÒNG QUAN TRỌNG: Nếu dạng Konjunktiv I TRÙNG HỆT với thì Hiện tại (Indikativ — hay gặp ở ngôi "sie" số nhiều như "sie kommen"), ta phải chuyển sang Konjunktiv II ("sie kämen") hoặc "würden + Infinitiv" để người đọc nhận ra đây là lời trích dẫn!',
        tableHeaders: ['Động từ', 'Indikativ (er/sie/es)', 'Konjunktiv I (er/sie/es)', 'Ví dụ trích dẫn'],
        tableRows: [
          ['sein', 'ist', 'sei ★', 'Er sagt, die Methode sei effektiv.'],
          ['haben', 'hat', 'habe', 'Sie betont, sie habe genug Beweise.'],
          ['können', 'kann', 'könne', 'Die Studie zeigt, KI könne helfen.'],
          ['werden', 'wird', 'werde', 'Es heißt, das Gesetz werde geprüft.'],
          ['geben', 'gibt', 'gebe', 'Der Bericht erklärt, es gebe Fortschritte.'],
        ],
        examples: [
          StudyExampleSentence(
            sentence: 'Die Forscherin erklärte, das neue Verfahren sei deutlich effizienter.',
            translation: 'Nữ nhà nghiên cứu cho biết quy trình mới hiệu quả hơn hẳn.',
          ),
          StudyExampleSentence(
            sentence: 'Laut dem Artikel gebe es noch erheblichen Handlungsbedarf.',
            translation: 'Theo bài báo, vẫn còn rất nhiều việc cần phải hành động.',
          ),
        ],
        tip:
            'Khi trích dẫn ở C1, bạn KHÔNG CẦN dùng "dass" — dùng trực tiếp Konjunktiv I giúp câu ngắn gọn và đậm chất báo chí Đức (Tagesschau / FAZ / Die Zeit)!',
      ),
    ],
    quiz: [
      GermanGrammarQuizQuestion(
        prompt: 'Chọn dạng Konjunktiv I đúng của "sein": "Der Experte sagt, das Risiko ___ gering."',
        options: ['ist', 'sei', 'war', 'bin'],
        correctIndex: 1,
        explanation: 'Konjunktiv I ngôi 3 số ít của "sein" là "sei".',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Chọn dạng Konjunktiv I đúng của "können": "Sie meint, man ___ das Problem lösen."',
        options: ['kann', 'konnte', 'könne', 'gekonnt'],
        correctIndex: 2,
        explanation: 'Gốc "könn-" + "-e" → Konjunktiv I là "könne".',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Khi dạng Konjunktiv I trùng hoàn toàn với Indikativ (ví dụ "sie sagen"), ta dùng quy tắc dự phòng nào?',
        options: [
          'Giữ nguyên Indikativ',
          'Chuyển sang Konjunktiv II hoặc würden + Infinitiv',
          'Đổi sang thì Futur I',
          'Bỏ hẳn động từ',
        ],
        correctIndex: 1,
        explanation: 'Ersatzregel: khi Konjunktiv I trùng Indikativ thì lùi sang Konjunktiv II (hoặc würden + Infinitiv).',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Chọn dạng Konjunktiv I đúng của "geben": "Laut dem Bericht ___ es deutliche Fortschritte."',
        options: ['gibt', 'gab', 'gebe', 'gegeben'],
        correctIndex: 2,
        explanation: 'Konjunktiv I lấy gốc nguyên mẫu "geb-" + "-e" (không đổi nguyên âm!) → "es gebe".',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Chọn dạng Konjunktiv I đúng của "haben" (ngôi 3 số ít): "Sie betont, sie ___ genug Beweise."',
        options: ['hat', 'habe', 'hatte', 'haben'],
        correctIndex: 1,
        explanation: 'Gốc "hab-" + "-e" → "sie habe".',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Chọn dạng Konjunktiv I số nhiều đúng của "sein": "Der Minister erklärte, die Maßnahmen ___ notwendig."',
        options: ['sind', 'seien', 'waren', 'sei'],
        correctIndex: 1,
        explanation: '"sein" là động từ duy nhất có Konjunktiv I số nhiều khác biệt rõ rệt với Indikativ: "sie seien".',
      ),
    ],
  ),

  // ===========================================================================
  // C1 — BÀI 23: CỤM ĐỘNG TỪ HỌC THUẬT (FUNKTIONSVERBGEFÜGE)
  // ===========================================================================
  GermanGrammarLesson(
    id: 'gram_c1_23_funktionsverbgefuege',
    cefrLevel: GermanCefrLevel.c1,
    order: 23,
    title: 'Cụm Danh–Động từ C1 (Funktionsverbgefüge)',
    germanTitle: 'Nomen-Verb-Verbindungen (C1)',
    summary:
        'Những cụm cố định giúp bài viết & nói tiếng Đức của bạn nghe chuẩn người bản xứ học thuật tức thì: in Kraft treten, zur Verfügung stehen, eine Rolle spielen...',
    readMinutes: 7,
    iconKey: 'award',
    colorHex: '#92400E',
    sections: [
      GermanGrammarSection(
        heading: '1. 10 cụm Funktionsverbgefüge kinh điển nhất trong đề C1',
        body:
            'Trong Funktionsverbgefüge, ý nghĩa chính nằm ở DANH TỪ còn động từ đi kèm bị khóa cố định theo thói quen ngôn ngữ (không tự ý đổi sang "machen"!).',
        tableHeaders: ['Cụm Danh–Động từ C1', 'Động từ tương đương', 'Nghĩa tiếng Việt'],
        tableRows: [
          ['eine Entscheidung treffen', 'entscheiden', 'đưa ra quyết định'],
          ['Maßnahmen ergreifen', 'handeln', 'triển khai biện pháp'],
          ['Kritik üben an + Dat', 'kritisieren', 'phê bình / chỉ trích'],
          ['zur Verfügung stehen / stellen', 'verfügbar sein / bereitstellen', 'có sẵn / cung cấp'],
          ['in Kraft treten', 'gültig werden', 'bắt đầu có hiệu lực (luật)'],
          ['in Frage kommen', 'möglich sein', 'được cân nhắc / khả dĩ'],
          ['in Kauf nehmen', 'akzeptieren', 'chấp nhận đánh đổi rủi ro'],
          ['Rücksicht nehmen auf + Akk', 'berücksichtigen', 'quan tâm để ý tới'],
          ['zum Ausdruck bringen', 'ausdrücken', 'bày tỏ / thể hiện'],
          ['eine wichtige Rolle spielen', 'wichtig sein', 'đóng vai trò quan trọng'],
        ],
        examples: [
          StudyExampleSentence(
            sentence: 'Für weitere Fragen stehe ich Ihnen jederzeit gern zur Verfügung.',
            translation: 'Nếu có thêm câu hỏi nào, tôi luôn sẵn sàng hỗ trợ ông/bà bất cứ lúc nào.',
          ),
          StudyExampleSentence(
            sentence: 'Wer erfolgreich sein will, muss anfangs manche Mühen in Kauf nehmen.',
            translation: 'Ai muốn thành công thì ban đầu phải chấp nhận đánh đổi những vất vả.',
          ),
        ],
      ),
    ],
    quiz: [
      GermanGrammarQuizQuestion(
        prompt: 'Động từ cố định nào đi với "eine Entscheidung ___" (đưa ra quyết định)?',
        options: ['machen', 'treffen', 'nehmen', 'stellen'],
        correctIndex: 1,
        explanation: 'Cụm chuẩn người Đức luôn là "eine Entscheidung treffen"!',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Cụm "in Kraft treten" (Das neue Gesetz tritt am 1. Januar in Kraft) có nghĩa là gì?',
        options: [
          'Bị hủy bỏ',
          'Bắt đầu có hiệu lực pháp lý',
          'Đang được thảo luận',
          'Hết hạn sử dụng',
        ],
        correctIndex: 1,
        explanation: '"in Kraft treten" = chính thức bắt đầu có hiệu lực (trái nghĩa: "außer Kraft treten").',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Điền đúng cụm: "Wir müssen ___ auf die Umwelt nehmen." (quan tâm, cân nhắc tới)',
        options: ['Rücksicht', 'Vorteil', 'Kraft', 'Frage'],
        correctIndex: 0,
        explanation: '"Rücksicht nehmen auf + Akkusativ" = lưu tâm, tôn trọng, cân nhắc tới ai/điều gì.',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Điền động từ chuẩn C1: "Die Regierung will sofort wirksame Maßnahmen ___." (triển khai biện pháp)',
        options: ['ergreifen', 'spielen', 'treten', 'üben'],
        correctIndex: 0,
        explanation: 'Cụm cố định học thuật: "Maßnahmen ergreifen" (= handeln / triển khai biện pháp).',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Cụm "etwas in Kauf nehmen" diễn tả ý nghĩa nào?',
        options: [
          'Mua hàng trả góp',
          'Chấp nhận đánh đổi một bất lợi/rủi ro',
          'Từ chối hoàn toàn một đề xuất',
          'Trả lại hàng hóa',
        ],
        correctIndex: 1,
        explanation: '"in Kauf nehmen" = chấp nhận mặt trái / đánh đổi để đạt mục tiêu lớn hơn.',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Hoàn thành câu kết email cực lịch sự chuẩn C1: "Für weitere Fragen ___ ich Ihnen gern zur Verfügung."',
        options: ['mache', 'stehe', 'nehme', 'bringe'],
        correctIndex: 1,
        explanation: '"zur Verfügung stehen" = luôn sẵn sàng hỗ trợ (còn "zur Verfügung stellen" = cung cấp cái gì).',
      ),
    ],
  ),

  // ===========================================================================
  // C1 — BÀI 24: THAY THẾ THỂ BỊ ĐỘNG (PASSIVERSATZFORMEN)
  // ===========================================================================
  GermanGrammarLesson(
    id: 'gram_c1_24_passiv_alternatives',
    cefrLevel: GermanCefrLevel.c1,
    order: 24,
    title: 'Thay thế Thể Bị động (Passiversatzformen C1)',
    germanTitle: 'sich lassen + Infinitiv, sein + zu + Infinitiv, -bar',
    summary:
        'Biến đổi câu bị động lặp đi lặp lại thành văn phong C1 siêu mượt bằng "sich lassen", "sein + zu + Infinitiv" và tính từ đuôi "-bar/-lich".',
    readMinutes: 7,
    iconKey: 'layers',
    colorHex: '#B45309',
    sections: [
      GermanGrammarSection(
        heading: '1. Ba công thức thay thế Bị động hay xuất hiện nhất trong đề thi C1',
        body:
            'Thay vì câu nào cũng lặp "kann ... werden" hoặc "muss ... werden", người Đức học thuật sử dụng 3 cấu trúc tinh gọn cực đẹp sau:',
        tableHeaders: ['Cấu trúc Passiversatz', 'Tương đương với Passiv', 'Ví dụ chuẩn C1'],
        tableRows: [
          ['sich lassen + Infinitiv', 'kann + Partizip II + werden', 'Das Problem lässt sich leicht lösen.'],
          ['sein + zu + Infinitiv', 'kann HOẶC muss + P.II + werden', 'Die Regel ist unbedingt zu beachten.'],
          ['Tính từ đuôi -bar / -lich', 'kann + Partizip II + werden', 'Das Wasser ist trinkbar / lösbar.'],
        ],
        examples: [
          StudyExampleSentence(
            sentence: 'Viele Missverständnisse lassen sich durch offene Gespräche vermeiden.',
            translation: 'Nhiều hiểu lầm có thể được tránh nhờ những cuộc trò chuyện cởi mở.',
          ),
          StudyExampleSentence(
            sentence: 'Die Bewerbungsfrist ist strikt einzuhalten.',
            translation: 'Thời hạn nộp hồ sơ bắt buộc phải được tuân thủ nghiêm ngặt.',
          ),
        ],
        tip:
            'Chú ý động từ tách với "sein + zu + Infinitiv": "zu" luôn chui vào GIỮA tiền tố và gốc động từ (einhalten → einzuhalten, ausfüllen → auszufüllen)!',
      ),
    ],
    quiz: [
      GermanGrammarQuizQuestion(
        prompt: 'Câu "Das Problem lässt sich schnell lösen" tương đương với câu Bị động nào?',
        options: [
          'Das Problem muss schnell gelöst werden.',
          'Das Problem kann schnell gelöst werden.',
          'Das Problem wurde schnell gelöst.',
          'Das Problem darf nicht gelöst werden.',
        ],
        correctIndex: 1,
        explanation: '"sich lassen + Infinitiv" luôn thay thế cho bị động mang sắc thái KHẢ NĂNG ("kann ... werden").',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Chọn dạng đúng với động từ tách "ausfüllen": "Das Formular ist vollständig ___."',
        options: ['zu ausfüllen', 'auszufüllen', 'ausgefüllt', 'ausfüllen zu'],
        correctIndex: 1,
        explanation: 'Động từ tách đặt "zu" vào giữa tiền tố và gốc → "auszufüllen".',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Tính từ "lösbar" (Das Problem ist lösbar) thay thế cho cấu trúc nào?',
        options: [
          'kann gelöst werden (có thể giải quyết được)',
          'muss verboten werden',
          'wurde vergessen',
          'darf nicht gesehen werden',
        ],
        correctIndex: 0,
        explanation: 'Hậu tố "-bar" gắn vào gốc động từ mang nghĩa bị động có thể thực hiện được (trinkbar, lesbar, lösbar).',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Chuyển câu "Die Regeln müssen unbedingt beachtet werden" sang dạng "sein + zu + Infinitiv":',
        options: [
          'Die Regeln lassen sich unbedingt beachten.',
          'Die Regeln sind unbedingt zu beachten.',
          'Die Regeln werden unbedingt zu beachten.',
          'Die Regeln haben unbedingt zu beachten.',
        ],
        correctIndex: 1,
        explanation: '"sein + zu + Infinitiv" thay thế cho "muss/kann + Partizip II + werden".',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Điền dạng đúng: "Viele Fehler ___ sich durch sorgfältiges Korrekturlesen vermeiden."',
        options: ['lässt', 'lassen', 'werden', 'sind'],
        correctIndex: 1,
        explanation: 'Chủ ngữ số nhiều "Viele Fehler" nên động từ "lassen" chia ở số nhiều → "lassen sich ... vermeiden".',
      ),
      GermanGrammarQuizQuestion(
        prompt: 'Chọn câu có hậu tố "-bar" đúng nghĩa "Nước máy ở đây uống được":',
        options: [
          'Das Leitungswasser ist hier trinkbar.',
          'Das Leitungswasser ist hier getrunkenbar.',
          'Das Leitungswasser ist hier trinkenbar.',
          'Das Leitungswasser lässt sich trinkbar.',
        ],
        correctIndex: 0,
        explanation: 'Gốc động từ "trink-" + "-bar" = "trinkbar" (= kann getrunken werden).',
      ),
    ],
  ),
];
