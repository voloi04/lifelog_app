import '../../models/study_model.dart';
import 'german_grammar_b2_c1.dart';
import 'german_grammar_c2.dart';

/// Giáo trình Ngữ pháp Tiếng Đức trọn bộ **27 bài từ A1 → A2 → B1 → B2 → C1 → C2** (81 câu bài tập),
/// mỗi bài gồm: công thức cốt lõi, bảng tóm tắt trực quan, ví dụ có phát âm `de-DE`,
/// lưu ý tránh sai thường gặp & bộ 3 câu mini-quiz kiểm tra hiểu bài ngay lập tức (Admin có thể tùy chỉnh).
abstract final class GermanGrammarCatalog {
  static const List<GermanGrammarLesson> _a1ToB1Lessons = <GermanGrammarLesson>[
    // =========================================================================
    // A1 — BÀI 1: MẠO TỪ DER / DIE / DAS & QUY TẮC NHỚ GIỐNG
    // =========================================================================
    GermanGrammarLesson(
      id: 'gram_a1_01_articles',
      cefrLevel: GermanCefrLevel.a1,
      order: 1,
      title: 'Mạo từ der / die / das & Quy tắc nhớ giống',
      germanTitle: 'Artikel & Genus-Regeln',
      summary:
          'Nắm chắc 3 giống danh từ (Maskulinum, Femininum, Neutrum) và mẹo nhận diện 80% giống từ qua đuôi chữ.',
      readMinutes: 5,
      iconKey: 'tag',
      colorHex: '#10B981',
      sections: [
        GermanGrammarSection(
          heading: '1. Ba giống danh từ & Mạo từ số nhiều',
          body:
              'Mọi danh từ tiếng Đức đều viết hoa chữ cái đầu và mang 1 trong 3 giống cố định. Khi chuyển sang số nhiều (Plural), cả 3 giống đều dùng chung mạo từ "die" (không có mạo từ bất định số nhiều).',
          tableHeaders: ['Giống', 'Xác định', 'Bất định', 'Phủ định', 'Ví dụ'],
          tableRows: [
            ['Đực (Maskulinum)', 'der', 'ein', 'kein', 'der Tisch'],
            ['Cái (Femininum)', 'die', 'eine', 'keine', 'die Lampe'],
            ['Trung (Neutrum)', 'das', 'ein', 'kein', 'das Buch'],
            ['Số nhiều (Plural)', 'die', '—', 'keine', 'die Bücher'],
          ],
          examples: [
            StudyExampleSentence(
              sentence: 'Das ist ein Apfel. Der Apfel ist sehr süß.',
              translation: 'Đây là một quả táo. Quả táo đó rất ngọt.',
            ),
            StudyExampleSentence(
              sentence: 'Ich habe leider keine Zeit.',
              translation: 'Tiếc quá, tôi không có thời gian.',
            ),
          ],
          tip:
              'Mẹo vàng: Luôn học danh từ kèm mạo từ màu (der = xanh dương, die = đỏ hồng, das = xanh ngọc) — đừng bao giờ chỉ học mỗi "Tisch" mà hãy học "der Tisch"!',
        ),
        GermanGrammarSection(
          heading: '2. Bảng nhận diện giống cực nhanh qua đuôi danh từ',
          body:
              'Dù nhiều từ phải học thuộc, có hàng loạt đuôi từ cố định 100% giúp bạn đoán đúng ngay cả với từ hoàn toàn mới:',
          tableHeaders: ['Mạo từ', 'Nhóm ý nghĩa / Đuôi từ chuẩn', 'Ví dụ'],
          tableRows: [
            [
              'der (Đực)',
              'Ngày, tháng, mùa, thời tiết; đuôi -er (người), -ling, -ismus, -or',
              'der Montag, der Regen, der Lehrer',
            ],
            [
              'die (Cái)',
              'Đuôi -ung, -heit, -keit, -schaft, -tion, -tät, -in, -ei, -ie',
              'die Wohnung, die Gesundheit, die Universität',
            ],
            [
              'das (Trung)',
              'Đuôi -chen, -lein, -ment, -um, -tum; tiền tố Ge- (đa số)',
              'das Brötchen, das Medikament, das Gespräch',
            ],
          ],
          tip:
              'Với danh từ ghép (như das Schlafzimmer = schlafen + das Zimmer), giống của cả từ ghép LUÔN theo giống của từ đứng CUỐI CÙNG!',
        ),
      ],
      quiz: [
        GermanGrammarQuizQuestion(
          prompt: 'Danh từ "die Gesundheit" (sức khỏe) mang giống cái vì kết thúc bằng đuôi nào?',
          options: ['-heit', '-er', '-chen', '-ment'],
          correctIndex: 0,
          explanation: 'Mọi danh từ kết thúc bằng "-heit" hoặc "-keit" luôn mang mạo từ "die".',
        ),
        GermanGrammarQuizQuestion(
          prompt: 'Chọn mạo từ đúng cho danh từ ghép "___ Wörterbuch" (Wörter + das Buch):',
          options: ['der', 'die', 'das', 'den'],
          correctIndex: 2,
          explanation: 'Từ ghép lấy giống theo từ cuối cùng ("das Buch") nên là "das Wörterbuch".',
        ),
        GermanGrammarQuizQuestion(
          prompt: 'Chọn câu phủ định đúng cho danh từ số nhiều: "Ich habe ___ Geschwister."',
          options: ['kein', 'keine', 'nicht ein', 'keinen'],
          correctIndex: 1,
          explanation: 'Ở số nhiều (Plural), mạo từ phủ định luôn là "keine".',
        ),
      ],
    ),

    // =========================================================================
    // A1 — BÀI 2: CHIA ĐỘNG TỪ HIỆN TẠI (PRÄSENS) & SEIN / HABEN
    // =========================================================================
    GermanGrammarLesson(
      id: 'gram_a1_02_present_verbs',
      cefrLevel: GermanCefrLevel.a1,
      order: 2,
      title: 'Chia động từ Hiện tại (Präsens) & sein / haben',
      germanTitle: 'Präsens, sein & haben',
      summary:
          'Quy tắc chia đuôi -e / -st / -t / -en, động từ đổi nguyên âm và bảng chia bắt buộc thuộc của sein & haben.',
      readMinutes: 6,
      iconKey: 'bolt',
      colorHex: '#0284C7',
      sections: [
        GermanGrammarSection(
          heading: '1. Công thức chia động từ có quy tắc (Mẹo nhớ: E-ST-T-EN-T-EN)',
          body:
              'Bỏ đuôi "-en" ở động từ nguyên mẫu (ví dụ: lernen → gốc "lern-") rồi ghép đuôi tương ứng theo chủ ngữ:',
          tableHeaders: ['Chủ ngữ', 'Đuôi', 'lernen', 'sein (là/ở)', 'haben (có)'],
          tableRows: [
            ['ich', '-e', 'lerne', 'bin', 'habe'],
            ['du', '-st', 'lernst', 'bist', 'hast'],
            ['er / sie / es', '-t', 'lernt', 'ist', 'hat'],
            ['wir', '-en', 'lernen', 'sind', 'haben'],
            ['ihr', '-t', 'lernt', 'seid', 'habt'],
            ['sie / Sie', '-en', 'lernen', 'sind', 'haben'],
          ],
          examples: [
            StudyExampleSentence(
              sentence: 'Ich bin Student und lerne seit drei Monaten Deutsch.',
              translation: 'Tôi là sinh viên và đã học tiếng Đức được ba tháng.',
            ),
            StudyExampleSentence(
              sentence: 'Hast du morgen Abend Zeit?',
              translation: 'Tối mai bạn có thời gian không?',
            ),
          ],
          tip:
              'Nếu gốc động từ kết thúc bằng -t hoặc -d (arbeiten, antworten), chèn thêm "-e-" ở ngôi du/er/ihr: du arbeitest, er arbeitet!',
        ),
        GermanGrammarSection(
          heading: '2. Động từ đổi nguyên âm (chỉ ở ngôi du và er/sie/es)',
          body:
              'Một số động từ thông dụng đổi nguyên âm gốc ở đúng 2 ngôi "du" và "er/sie/es" (wir/ihr/sie giữ nguyên!):',
          tableHeaders: ['Kiểu đổi', 'Nguyên mẫu', 'du', 'er / sie / es'],
          tableRows: [
            ['a → ä', 'fahren (đi xe)', 'fährst', 'fährt'],
            ['e → i', 'sprechen (nói)', 'sprichst', 'spricht'],
            ['e → i', 'essen (ăn)', 'isst', 'isst'],
            ['e → ie', 'lesen (đọc)', 'liest', 'liest'],
          ],
        ),
      ],
      quiz: [
        GermanGrammarQuizQuestion(
          prompt: 'Chia đúng động từ "sprechen": "Meine Schwester ___ drei Sprachen."',
          options: ['sprecht', 'spricht', 'spreche', 'sprechen'],
          correctIndex: 1,
          explanation: '"sprechen" đổi e → i ở ngôi 3 số ít → "sie spricht".',
        ),
        GermanGrammarQuizQuestion(
          prompt: 'Chọn dạng đúng của "sein": "Woher ___ ihr?"',
          options: ['sind', 'bist', 'seid', 'ist'],
          correctIndex: 2,
          explanation: 'Ngôi "ihr" (các bạn) của "sein" là "seid" (không nhầm với "seit" = kể từ).',
        ),
        GermanGrammarQuizQuestion(
          prompt: 'Chia đúng động từ "arbeiten": "Er ___ bei einer Bank."',
          options: ['arbeitt', 'arbeitst', 'arbeitet', 'arbeiten'],
          correctIndex: 2,
          explanation: 'Gốc "arbeit-" kết thúc bằng -t nên chèn thêm -e- → "er arbeitet".',
        ),
      ],
    ),

    // =========================================================================
    // A1 — BÀI 3: TRẬT TỰ CÂU V2 & CÂU HỎI
    // =========================================================================
    GermanGrammarLesson(
      id: 'gram_a1_03_word_order',
      cefrLevel: GermanCefrLevel.a1,
      order: 3,
      title: 'Trật tự câu tiếng Đức (V2) & Câu hỏi',
      germanTitle: 'Satzbau (V2) & Fragesätze',
      summary:
          'Quy tắc vàng vị trí số 2 của động từ chia, đảo chủ ngữ khi nhấn mạnh thời gian và cách đặt câu hỏi W-Fragen / Ja-Nein.',
      readMinutes: 5,
      iconKey: 'compass',
      colorHex: '#0EA5E9',
      sections: [
        GermanGrammarSection(
          heading: '1. Quy tắc bất di bất dịch: Động từ chia luôn ở Vị trí 2 (V2)',
          body:
              'Trong câu trần thuật tiếng Đức, bạn có thể đưa thời gian hoặc nơi chốn lên Vị trí 1 để nhấn mạnh — khi đó động từ chia vẫn bám chặt Vị trí 2 và chủ ngữ lui ngay sang Vị trí 3!',
          tableHeaders: ['Vị trí 1', 'Vị trí 2 (Động từ)', 'Vị trí 3', 'Phần còn lại'],
          tableRows: [
            ['Ich', 'fahre', 'morgen', 'nach Berlin.'],
            ['Morgen', 'fahre', 'ich', 'nach Berlin.'],
            ['Am Wochenende', 'besuchen', 'wir', 'unsere Eltern.'],
          ],
          examples: [
            StudyExampleSentence(
              sentence: 'Heute Abend koche ich eine warme Suppe.',
              translation: 'Tối nay tôi sẽ nấu một nồi súp nóng.',
            ),
          ],
          tip:
              'Lỗi sai số 1 của người Việt khi nói tiếng Đức: viết "Heute ich gehe..." (sai!). Phải đảo ngay thành "Heute gehe ich..." để động từ ở đúng Vị trí 2!',
        ),
        GermanGrammarSection(
          heading: '2. Hai kiểu câu hỏi chuẩn',
          body:
              '• Câu hỏi có từ để hỏi (W-Fragen): Từ để hỏi (Wer, Was, Wo, Wann, Warum, Wie) ở Vị trí 1 → Động từ chia ở Vị trí 2.\n• Câu hỏi Có/Không (Ja/Nein-Fragen): Đưa thẳng Động từ chia lên Vị trí 1!',
          examples: [
            StudyExampleSentence(
              sentence: 'Wann kommt der Zug in München an?',
              translation: 'Khi nào chuyến tàu đến Munich?',
            ),
            StudyExampleSentence(
              sentence: 'Sprichst du schon ein bisschen Deutsch?',
              translation: 'Bạn đã nói được một chút tiếng Đức rồi chưa?',
            ),
          ],
        ),
      ],
      quiz: [
        GermanGrammarQuizQuestion(
          prompt: 'Câu nào có trật tự từ đúng ngữ pháp tiếng Đức?',
          options: [
            'Morgen ich fahre nach Hamburg.',
            'Morgen fahre ich nach Hamburg.',
            'Fahre morgen ich nach Hamburg.',
            'Ich morgen fahre nach Hamburg.',
          ],
          correctIndex: 1,
          explanation: 'Khi trạng từ "Morgen" đứng Vị trí 1, động từ "fahre" phải giữ nguyên Vị trí 2.',
        ),
        GermanGrammarQuizQuestion(
          prompt: 'Đặt câu hỏi Có/Không đúng: "Bạn có uống trà không?"',
          options: [
            'Du trinkst Tee?',
            'Trinkst du Tee?',
            'Was trinkst du Tee?',
            'Tee trinkst du?',
          ],
          correctIndex: 1,
          explanation: 'Câu hỏi Ja/Nein luôn đưa động từ chia ("Trinkst") lên Vị trí 1.',
        ),
        GermanGrammarQuizQuestion(
          prompt: 'Từ để hỏi "Woher" dùng để hỏi về điều gì?',
          options: [
            'Ở đâu (vị trí tĩnh)',
            'Đi đâu (hướng tới)',
            'Từ đâu đến (nguồn gốc / quê quán)',
            'Khi nào (thời gian)',
          ],
          correctIndex: 2,
          explanation: 'Wo (ở đâu), Wohin (đi đâu), Woher (từ đâu đến: Woher kommst du?).',
        ),
      ],
    ),

    // =========================================================================
    // A1 — BÀI 4: NOMINATIV & AKKUSATIV
    // =========================================================================
    GermanGrammarLesson(
      id: 'gram_a1_04_akkusativ',
      cefrLevel: GermanCefrLevel.a1,
      order: 4,
      title: 'Cách 1 (Nominativ) & Cách 4 (Akkusativ)',
      germanTitle: 'Nominativ & Akkusativ',
      summary:
          'Phân biệt chủ ngữ và tân ngữ trực tiếp — quy tắc "chỉ duy nhất giống đực der → den / ein → einen biến đổi!".',
      readMinutes: 6,
      iconKey: 'target',
      colorHex: '#E11D48',
      sections: [
        GermanGrammarSection(
          heading: '1. Bảng biến đổi Nominativ → Akkusativ (Cực dễ nhớ!)',
          body:
              'Nominativ là CHỦ NGỮ (ai/cái gì thực hiện hành động). Akkusativ là TÂN NGỮ TRỰC TIẾP (chịu tác động của các động từ như haben, kaufen, essen, trinken, suchen, finden, sehen, brauchen...). Tin vui: chỉ duy nhất GIỐNG ĐỰC (der) thay đổi!',
          tableHeaders: ['Giống', 'Nominativ (Chủ ngữ)', 'Akkusativ (Tân ngữ trực tiếp)'],
          tableRows: [
            ['Đực (Maskulinum)', 'der / ein / kein', 'den / einen / keinen  ★ ĐỔI!'],
            ['Cái (Femininum)', 'die / eine / keine', 'die / eine / keine'],
            ['Trung (Neutrum)', 'das / ein / kein', 'das / ein / kein'],
            ['Số nhiều (Plural)', 'die / — / keine', 'die / — / keine'],
          ],
          examples: [
            StudyExampleSentence(
              sentence: 'Ich trinke einen Kaffee und esse einen Apfel.',
              translation: 'Tôi uống một ly cà phê và ăn một quả táo.',
            ),
            StudyExampleSentence(
              sentence: 'Wir suchen eine helle Wohnung und einen Balkon.',
              translation: 'Chúng tôi đang tìm một căn hộ sáng sủa và một ban công.',
            ),
          ],
          tip:
              'Các giới từ LUÔN kéo theo Akkusativ (mẹo nhớ: F-U-D-G-O): für, um, durch, gegen, ohne! Ví dụ: "Das Geschenk ist für meinen Vater."',
        ),
      ],
      quiz: [
        GermanGrammarQuizQuestion(
          prompt: 'Chọn đáp án đúng (der Kaffee): "Ich möchte bitte ___ Kaffee."',
          options: ['ein', 'eine', 'einen', 'einem'],
          correctIndex: 2,
          explanation: '"der Kaffee" là giống đực, làm tân ngữ trực tiếp của "möchte" → Akkusativ là "einen".',
        ),
        GermanGrammarQuizQuestion(
          prompt: 'Chọn đáp án đúng (das Buch): "Ich suche ___ Buch."',
          options: ['den', 'das', 'dem', 'einen'],
          correctIndex: 1,
          explanation: 'Giống trung (das) giữ nguyên ở Akkusativ → "das Buch".',
        ),
        GermanGrammarQuizQuestion(
          prompt: 'Giới từ nào sau đây LUÔN đi với Akkusativ?',
          options: ['mit', 'für', 'bei', 'von'],
          correctIndex: 1,
          explanation: 'Nhóm F-U-D-G-O (für, um, durch, gegen, ohne) luôn đi với Akkusativ.',
        ),
      ],
    ),

    // =========================================================================
    // A1 — BÀI 5: ĐỘNG TỪ KHUYẾT THIẾU (MODALVERBEN)
    // =========================================================================
    GermanGrammarLesson(
      id: 'gram_a1_05_modal_verbs',
      cefrLevel: GermanCefrLevel.a1,
      order: 5,
      title: 'Động từ khuyết thiếu (Modalverben)',
      germanTitle: 'können, müssen, wollen, dürfen, sollen, möchten',
      summary:
          'Cách chia 6 động từ khuyết thiếu cực kỳ hay dùng và cấu trúc khung câu "Modalverb vị trí 2 ... Nguyên mẫu cuối câu".',
      readMinutes: 6,
      iconKey: 'layers',
      colorHex: '#D97706',
      sections: [
        GermanGrammarSection(
          heading: '1. Cấu trúc khung câu (Satzklammer)',
          body:
              'Động từ khuyết thiếu chia theo chủ ngữ đứng ở Vị trí 2, còn động từ chính ở dạng NGUYÊN MẪU (Infinitiv) luôn nhảy về CUỐI CÂU! Đặc biệt: ngôi "ich" và "er/sie/es" chia GIỐNG HỆT NHAU (không thêm -e hay -t).',
          tableHeaders: ['Động từ', 'Ý nghĩa', 'ich / er / sie / es', 'wir / sie / Sie'],
          tableRows: [
            ['können', 'có thể (khả năng)', 'kann', 'können'],
            ['müssen', 'phải (bắt buộc)', 'muss', 'müssen'],
            ['wollen', 'muốn (ý định mạnh)', 'will', 'wollen'],
            ['möchten', 'muốn (lịch sự)', 'möchte', 'möchten'],
            ['dürfen', 'được phép', 'darf', 'dürfen'],
            ['sollen', 'nên (lời khuyên/nghĩa vụ)', 'soll', 'sollen'],
          ],
          examples: [
            StudyExampleSentence(
              sentence: 'Ich kann schon ein bisschen Deutsch sprechen.',
              translation: 'Tôi đã có thể nói một chút tiếng Đức rồi.',
            ),
            StudyExampleSentence(
              sentence: 'Hier darf man leider nicht parken.',
              translation: 'Ở đây tiếc là không được phép đỗ xe.',
            ),
          ],
          tip:
              'Chú ý lớn: "nicht müssen" = KHÔNG CẦN PHẢI (làm cũng được), còn "nicht dürfen" = BỊ CẤM / KHÔNG ĐƯỢC PHÉP!',
        ),
      ],
      quiz: [
        GermanGrammarQuizQuestion(
          prompt: 'Chọn dạng đúng: "Er ___ heute lange arbeiten."',
          options: ['musst', 'muss', 'müssen', 'müsst'],
          correctIndex: 1,
          explanation: 'Với Modalverben, ngôi "ich" và "er/sie/es" giống nhau không thêm -t → "er muss".',
        ),
        GermanGrammarQuizQuestion(
          prompt: 'Động từ chính đi cùng Modalverb đứng ở đâu trong câu trần thuật?',
          options: [
            'Ngay sau Modalverb ở vị trí 3',
            'Đầu câu ở vị trí 1',
            'Cuối câu ở dạng nguyên mẫu (Infinitiv)',
            'Giữa câu ở dạng quá khứ',
          ],
          correctIndex: 2,
          explanation: 'Cấu trúc Satzklammer: Modalverb ở Vị trí 2, động từ chính nguyên mẫu đứng ở cuối câu.',
        ),
        GermanGrammarQuizQuestion(
          prompt: '"Hier darf man nicht rauchen" mang nghĩa gì?',
          options: [
            'Ở đây không cần hút thuốc',
            'Ở đây bị cấm hút thuốc',
            'Ở đây nên hút thuốc',
            'Ở đây có thể hút thuốc',
          ],
          correctIndex: 1,
          explanation: '"nicht dürfen" luôn mang nghĩa "không được phép / bị cấm".',
        ),
      ],
    ),

    // =========================================================================
    // A1 — BÀI 6: ĐỘNG TỪ TÁCH (TRENNBARE VERBEN)
    // =========================================================================
    GermanGrammarLesson(
      id: 'gram_a1_06_separable_verbs',
      cefrLevel: GermanCefrLevel.a1,
      order: 6,
      title: 'Động từ tách (Trennbare Verben)',
      germanTitle: 'Trennbare & Untrennbare Verben',
      summary:
          'Hiểu bản chất động từ tách như aufstehen, einkaufen, ankommen và nhận biết tiền tố nào tách / không tách.',
      readMinutes: 5,
      iconKey: 'puzzle',
      colorHex: '#14B8A6',
      sections: [
        GermanGrammarSection(
          heading: '1. Cách hoạt động của động từ tách',
          body:
              'Khi chia ở thì Hiện tại (Präsens) hoặc Câu mệnh lệnh, phần GỐC chia theo chủ ngữ đứng ở Vị trí 2, còn TIỀN TỐ bay về cuối câu. Khi đi cùng Modalverb, động từ tách GIỮ NGUYÊN dính liền ở cuối câu!',
          tableHeaders: ['Tiền tố TÁCH (có trọng âm)', 'Ví dụ tách trong câu'],
          tableRows: [
            ['ab-, an-, auf-, aus-, ein-', 'Der Zug kommt um 10 Uhr an.'],
            ['mit-, nach-, vor-, weg-, zu-', 'Ich kaufe im Supermarkt ein.'],
            ['zurück-, zusammen-, um-', 'Wir steigen in Köln um.'],
          ],
          examples: [
            StudyExampleSentence(
              sentence: 'Ich stehe jeden Tag um sieben Uhr auf.',
              translation: 'Mỗi ngày tôi thức dậy lúc bảy giờ.',
            ),
            StudyExampleSentence(
              sentence: 'Morgen muss ich sehr früh aufstehen.',
              translation: 'Ngày mai tôi phải thức dậy rất sớm.',
            ),
          ],
          tip:
              'Nhớ ngay 8 tiền tố KHÔNG BAO GIỜ TÁCH: be-, emp-, ent-, er-, ge-, miss-, ver-, zer- (ví dụ: verstehen, bezahlen, verkaufen, erklären)!',
        ),
      ],
      quiz: [
        GermanGrammarQuizQuestion(
          prompt: 'Chọn câu đúng với động từ tách "einkaufen":',
          options: [
            'Ich einkaufe heute im Supermarkt.',
            'Ich kaufe heute im Supermarkt ein.',
            'Ich ein kaufe heute im Supermarkt.',
            'Ich kaufe ein heute im Supermarkt.',
          ],
          correctIndex: 1,
          explanation: 'Phần gốc "kaufe" đứng Vị trí 2 và tiền tố "ein" bay ra tận cuối câu.',
        ),
        GermanGrammarQuizQuestion(
          prompt: 'Động từ nào sau đây KHÔNG tách?',
          options: ['ankommen', 'abfahren', 'bezahlen', 'umsteigen'],
          correctIndex: 2,
          explanation: 'Tiền tố "be-" nằm trong nhóm 8 tiền tố không tách → "Ich bezahle die Rechnung".',
        ),
        GermanGrammarQuizQuestion(
          prompt: 'Khi đi cùng Modalverb "müssen", câu nào đúng?',
          options: [
            'Ich muss um 6 Uhr stehe auf.',
            'Ich muss um 6 Uhr aufstehen.',
            'Ich aufstehen muss um 6 Uhr.',
            'Ich muss auf um 6 Uhr stehen.',
          ],
          correctIndex: 1,
          explanation: 'Khi có Modalverb, động từ tách giữ nguyên dạng nguyên mẫu dính liền ở cuối câu ("aufstehen").',
        ),
      ],
    ),

    // =========================================================================
    // A2 — BÀI 7: CÁCH 3 (DATIV) & ĐỘNG TỪ ĐI VỚI DATIV
    // =========================================================================
    GermanGrammarLesson(
      id: 'gram_a2_07_dativ',
      cefrLevel: GermanCefrLevel.a2,
      order: 7,
      title: 'Cách 3 (Dativ) & Động từ đi với Dativ',
      germanTitle: 'Dativ & Verben mit Dativ',
      summary:
          'Bảng mạo từ Dativ (dem/der/dem/den+n), các động từ bắt buộc dùng Dativ (helfen, gefallen, gehören, danken) và giới từ Dativ.',
      readMinutes: 7,
      iconKey: 'award',
      colorHex: '#0284C7',
      sections: [
        GermanGrammarSection(
          heading: '1. Bảng mạo từ & Đại từ nhân xưng ở Dativ',
          body:
              'Dativ thường chỉ NGƯỜI NHẬN hành động (cho ai? giúp ai?) hoặc vị trí đứng yên. Chú ý ở số nhiều, bản thân danh từ cũng thêm đuôi "-n" (nếu chưa có -n hoặc -s)!',
          tableHeaders: ['Giống', 'Xác định', 'Bất định', 'Ví dụ (mit + Dativ)'],
          tableRows: [
            ['Đực (der → dem)', 'dem', 'einem', 'mit dem Bus / einem Freund'],
            ['Cái (die → der)', 'der', 'einer', 'mit der U-Bahn / einer Freundin'],
            ['Trung (das → dem)', 'dem', 'einem', 'mit dem Auto / einem Kind'],
            ['Số nhiều (die → den +n)', 'den (+n)', '—', 'mit den Kindern'],
          ],
          examples: [
            StudyExampleSentence(
              sentence: 'Kannst du deinem Bruder bei den Hausaufgaben helfen?',
              translation: 'Bạn có thể giúp em trai làm bài tập về nhà không?',
            ),
            StudyExampleSentence(
              sentence: 'Diese Stadt gefällt mir wirklich sehr gut.',
              translation: 'Thành phố này tôi thật sự rất thích.',
            ),
          ],
          tip:
              'Nhóm giới từ LUÔN kéo theo Dativ (mẹo nhớ: "aus, bei, mit, nach, seit, von, zu" — 7 giới từ thần thánh!). Đại từ Dativ: mir, dir, ihm, ihr, uns, euch, ihnen, Ihnen.',
        ),
      ],
      quiz: [
        GermanGrammarQuizQuestion(
          prompt: 'Chọn đáp án đúng (die U-Bahn): "Ich fahre mit ___ U-Bahn."',
          options: ['die', 'der', 'dem', 'den'],
          correctIndex: 1,
          explanation: '"mit" luôn đi với Dativ; giống cái "die" đổi thành "der" ở Dativ.',
        ),
        GermanGrammarQuizQuestion(
          prompt: 'Điền đại từ đúng sau "helfen": "Können Sie ___ bitte helfen?" (giúp tôi)',
          options: ['mich', 'ich', 'mir', 'mein'],
          correctIndex: 2,
          explanation: 'Động từ "helfen" luôn đi với Dativ → "ich" chuyển thành "mir".',
        ),
        GermanGrammarQuizQuestion(
          prompt: 'Số nhiều ở Dativ đúng của "die Kinder" là gì?',
          options: ['mit die Kinder', 'mit den Kinder', 'mit den Kindern', 'mit dem Kindern'],
          correctIndex: 2,
          explanation: 'Dativ số nhiều dùng mạo từ "den" và thêm đuôi "-n" vào danh từ → "den Kindern".',
        ),
      ],
    ),

    // =========================================================================
    // A2 — BÀI 8: THÌ QUÁ KHỨ HOÀN THÀNH (PERFEKT)
    // =========================================================================
    GermanGrammarLesson(
      id: 'gram_a2_08_perfekt',
      cefrLevel: GermanCefrLevel.a2,
      order: 8,
      title: 'Thì Quá khứ hoàn thành (Perfekt)',
      germanTitle: 'Perfekt: haben vs. sein + Partizip II',
      summary:
          'Thì quá khứ quan trọng nhất trong giao tiếp tiếng Đức! Phân biệt khi nào dùng haben vs. sein và quy tắc tạo Partizip II.',
      readMinutes: 7,
      iconKey: 'clock',
      colorHex: '#0369A1',
      sections: [
        GermanGrammarSection(
          heading: '1. Công thức Perfekt & Chọn trợ động từ haben hay sein',
          body:
              'Cấu trúc: [Chủ ngữ] + [haben / sein chia ở Vị trí 2] + ... + [Partizip II ở cuối câu].\n• Dùng SEIN khi động từ chỉ sự DI CHUYỂN đổi vị trí (gehen, fahren, fliegen, kommen, wandern), sự THAY ĐỔI TRẠNG THÁI (aufstehen, einschlafen) và 3 động từ: sein, bleiben, passieren.\n• Mọi động từ còn lại (~90%) dùng HABEN!',
          tableHeaders: ['Loại động từ', 'Quy tắc Partizip II', 'Ví dụ Perfekt'],
          tableRows: [
            ['Có quy tắc', 'ge + gốc + t', 'kaufen → hat gekauft'],
            ['Bất quy tắc (mạnh)', 'ge + gốc (đổi) + en', 'trinken → hat getrunken'],
            ['Động từ tách', 'tiền tố + ge + gốc', 'ankommen → ist angekommen'],
            ['Không tách / -ieren', 'KHÔNG thêm ge-!', 'bezahlen → hat bezahlt / studiert'],
          ],
          examples: [
            StudyExampleSentence(
              sentence: 'Gestern bin ich mit dem Zug nach Köln gefahren.',
              translation: 'Hôm qua tôi đã đi tàu đến Köln.',
            ),
            StudyExampleSentence(
              sentence: 'Hast du heute schon Deutsch gelernt?',
              translation: 'Hôm nay bạn đã học tiếng Đức chưa?',
            ),
          ],
        ),
      ],
      quiz: [
        GermanGrammarQuizQuestion(
          prompt: 'Chọn trợ động từ đúng: "Letztes Jahr ___ wir nach Berlin geflogen."',
          options: ['haben', 'sind', 'waren', 'werden'],
          correctIndex: 1,
          explanation: '"fliegen" chỉ sự di chuyển từ điểm A đến điểm B nên chia với "sein" → "sind geflogen".',
        ),
        GermanGrammarQuizQuestion(
          prompt: 'Partizip II đúng của động từ "studieren" là gì?',
          options: ['gestudiert', 'studiert', 'gestudieren', 'studierte'],
          correctIndex: 1,
          explanation: 'Mọi động từ kết thúc bằng "-ieren" không bao giờ thêm "ge-" → "hat studiert".',
        ),
        GermanGrammarQuizQuestion(
          prompt: 'Partizip II đúng của động từ tách "aufstehen" là gì?',
          options: ['geaufstanden', 'aufgestanden', 'aufstanden', 'aufgesteht'],
          correctIndex: 1,
          explanation: 'Với động từ tách, "ge-" luôn kẹp vào giữa tiền tố và gốc động từ → "ist aufgestanden".',
        ),
      ],
    ),

    // =========================================================================
    // A2 — BÀI 9: GIỚI TỪ HAI CHIỀU (WECHSELPRÄPOSITIONEN)
    // =========================================================================
    GermanGrammarLesson(
      id: 'gram_a2_09_two_way_preps',
      cefrLevel: GermanCefrLevel.a2,
      order: 9,
      title: 'Giới từ 2 chiều (Wo? Dativ vs. Wohin? Akkusativ)',
      germanTitle: 'Wechselpräpositionen',
      summary:
          'Làm chủ 9 giới từ không gian (in, an, auf, unter, über, vor, hinter, neben, zwischen) — bí quyết phân biệt tĩnh và động.',
      readMinutes: 6,
      iconKey: 'map',
      colorHex: '#10B981',
      sections: [
        GermanGrammarSection(
          heading: '1. Nguyên tắc vàng: WO (ở đâu) → Dativ | WOHIN (đi/đặt vào đâu) → Akkusativ',
          body:
              '9 giới từ 2 chiều: in (trong), an (sát cạnh), auf (trên bề mặt), über (phía trên), unter (phía dưới), vor (trước), hinter (sau), neben (bên cạnh), zwischen (ở giữa).',
          tableHeaders: ['Câu hỏi', 'Cách (Kasus)', 'Động từ hay đi kèm', 'Ví dụ (der Tisch)'],
          tableRows: [
            ['Wo? (Tĩnh tại chỗ)', 'Dativ', 'sein, stehen, liegen, sitzen, hängen', 'Das Buch liegt auf dem Tisch.'],
            ['Wohin? (Chuyển hướng)', 'Akkusativ', 'gehen, fahren, stellen, legen, setzen', 'Ich lege das Buch auf den Tisch.'],
          ],
          examples: [
            StudyExampleSentence(
              sentence: 'Ich gehe in den Supermarkt. (Wohin? → Akkusativ)',
              translation: 'Tôi đang đi vào trong siêu thị.',
            ),
            StudyExampleSentence(
              sentence: 'Ich bin schon im Supermarkt. (Wo? → Dativ)',
              translation: 'Tôi đang ở sẵn trong siêu thị rồi.',
            ),
          ],
          tip:
              'Các dạng viết gộp chuẩn: in + dem = im, in + das = ins, an + dem = am, an + das = ans, auf + das = aufs.',
        ),
      ],
      quiz: [
        GermanGrammarQuizQuestion(
          prompt: '"Das Handy liegt auf ___ Tisch." (der Tisch — vị trí tĩnh)',
          options: ['den', 'dem', 'der', 'das'],
          correctIndex: 1,
          explanation: 'Động từ "liegen" trả lời cho "Wo?" (ở đâu, tĩnh) → Dativ của "der Tisch" là "dem Tisch".',
        ),
        GermanGrammarQuizQuestion(
          prompt: '"Ich lege das Handy auf ___ Tisch." (hành động đặt lên)',
          options: ['dem', 'den', 'der', 'des'],
          correctIndex: 1,
          explanation: 'Động từ "legen" trả lời cho "Wohin?" (đặt đi đâu) → Akkusativ là "den Tisch".',
        ),
        GermanGrammarQuizQuestion(
          prompt: 'Viết gộp đúng của "in + das" là gì?',
          options: ['im', 'ins', 'inm', 'am'],
          correctIndex: 1,
          explanation: 'in + das = ins (ví dụ: Ich gehe ins Bett); in + dem = im (Ich bin im Bett).',
        ),
      ],
    ),

    // =========================================================================
    // A2 — BÀI 10: CÂU PHỤ VỚI WEIL, DASS, WENN (NEBENSÄTZE)
    // =========================================================================
    GermanGrammarLesson(
      id: 'gram_a2_10_subordinate_clauses',
      cefrLevel: GermanCefrLevel.a2,
      order: 10,
      title: 'Câu phụ với weil, dass, wenn (Động từ cuối câu)',
      germanTitle: 'Nebensätze mit weil, dass, wenn, obwohl',
      summary:
          'Cách nối 2 mệnh đề chuyên nghiệp — quy tắc dấu phẩy bắt buộc và đẩy động từ chia xuống cuối mệnh đề phụ.',
      readMinutes: 6,
      iconKey: 'link',
      colorHex: '#F59E0B',
      sections: [
        GermanGrammarSection(
          heading: '1. Luật thép mệnh đề phụ (Nebensatz)',
          body:
              'Sau các liên từ phụ thuộc như weil (bởi vì), dass (rằng), wenn (nếu/khi), obwohl (mặc dù), luôn có DẤU PHẨY ngăn cách và ĐỘNG TỪ CHIA bị đẩy xuống tận CUỐI MỆNH ĐỀ!',
          tableHeaders: ['Liên từ', 'Ý nghĩa', 'Ví dụ chuẩn'],
          tableRows: [
            ['weil', 'bởi vì', 'Ich lerne Deutsch, weil ich in Deutschland arbeiten möchte.'],
            ['dass', 'rằng', 'Ich hoffe, dass du die Prüfung bestehst.'],
            ['wenn', 'nếu / mỗi khi', 'Wenn es regnet, bleibe ich zu Hause.'],
            ['obwohl', 'mặc dù (B1)', 'Er geht spazieren, obwohl es kalt ist.'],
          ],
          examples: [
            StudyExampleSentence(
              sentence: 'Ich bin müde, weil ich heute wenig geschlafen habe.',
              translation: 'Tôi mệt vì hôm nay tôi ngủ ít.',
            ),
            StudyExampleSentence(
              sentence: 'Wenn du Zeit hast, können wir zusammen Kaffee trinken.',
              translation: 'Nếu bạn có thời gian thì chúng ta đi uống cà phê cùng nhau nhé.',
            ),
          ],
          tip:
              'Mẹo nhớ thứ tự "Verb-Verb": Nếu đảo mệnh đề phụ lên ĐẦU câu ("Wenn es regnet, ..."), thì ngay sau dấu phẩy phải lập tức là ĐỘNG TỪ của mệnh đề chính ("... bleibe ich zu Hause")!',
        ),
      ],
      quiz: [
        GermanGrammarQuizQuestion(
          prompt: 'Chọn câu nối đúng với "weil":',
          options: [
            'Ich bleibe zu Hause, weil ich bin krank.',
            'Ich bleibe zu Hause, weil ich krank bin.',
            'Ich bleibe zu Hause weil bin ich krank.',
            'Ich bleibe zu Hause, weil krank ich bin.',
          ],
          correctIndex: 1,
          explanation: 'Sau "weil", động từ chia ("bin") bắt buộc đứng cuối mệnh đề phụ.',
        ),
        GermanGrammarQuizQuestion(
          prompt: 'Chọn phần tiếp nối đúng: "Wenn das Wetter schön ist, ___."',
          options: [
            'wir machen einen Ausflug',
            'machen wir einen Ausflug',
            'einen Ausflug wir machen',
            'wir einen Ausflug machen',
          ],
          correctIndex: 1,
          explanation: 'Cả mệnh đề phụ "Wenn..." chiếm Vị trí 1, nên sau dấu phẩy động từ "machen" phải đứng ngay Vị trí 2!',
        ),
        GermanGrammarQuizQuestion(
          prompt: 'Liên từ nào sau đây KHÔNG đẩy động từ xuống cuối câu (vị trí 0)?',
          options: ['weil', 'dass', 'denn', 'obwohl'],
          correctIndex: 2,
          explanation: 'Nhóm A-D-U-S-O (aber, denn, und, sondern, oder) là liên từ vị trí 0 — trật tự câu giữ bình thường ("... denn ich bin krank").',
        ),
      ],
    ),

    // =========================================================================
    // A2 — BÀI 11: SO SÁNH HƠN & SO SÁNH NHẤT
    // =========================================================================
    GermanGrammarLesson(
      id: 'gram_a2_11_comparison',
      cefrLevel: GermanCefrLevel.a2,
      order: 11,
      title: 'So sánh hơn & So sánh nhất (Komparativ & Superlativ)',
      germanTitle: 'Komparativ & Superlativ',
      summary:
          'Cấu trúc so sánh bằng (so...wie), so sánh hơn (-er + als), so sánh nhất (am ...-sten) và các dạng bất quy tắc kinh điển.',
      readMinutes: 5,
      iconKey: 'chart',
      colorHex: '#E11D48',
      sections: [
        GermanGrammarSection(
          heading: '1. Công thức 3 bậc so sánh & Những từ bất quy tắc bắt buộc thuộc',
          body:
              '• So sánh bằng: so + tính từ + wie (Mein Zimmer ist so groß wie deins).\n• So sánh hơn: tính từ + "-er" + als (Berlin ist größer als München).\n• So sánh nhất: am + tính từ + "-(e)sten" (Im Sommer ist es am wärmsten).',
          tableHeaders: ['Nguyên thể', 'So sánh hơn (Komparativ)', 'So sánh nhất (Superlativ)'],
          tableRows: [
            ['schnell (có quy tắc)', 'schneller', 'am schnellsten'],
            ['alt / groß / jung (Umlaut)', 'älter / größer / jünger', 'am ältesten / größten / jüngsten'],
            ['gut (tốt) ★', 'besser', 'am besten'],
            ['viel (nhiều) ★', 'mehr', 'am meisten'],
            ['gern (thích) ★', 'lieber', 'am liebsten'],
            ['hoch (cao) ★', 'höher', 'am höchsten'],
          ],
          examples: [
            StudyExampleSentence(
              sentence: 'Der Zug ist schneller als der Bus.',
              translation: 'Tàu hỏa nhanh hơn xe buýt.',
            ),
            StudyExampleSentence(
              sentence: 'Ich trinke gern Tee, aber Kaffee trinke ich noch lieber.',
              translation: 'Tôi thích uống trà, nhưng cà phê tôi còn thích hơn nữa.',
            ),
          ],
        ),
      ],
      quiz: [
        GermanGrammarQuizQuestion(
          prompt: 'Chọn từ nối đúng cho so sánh hơn: "Heute ist es wärmer ___ gestern."',
          options: ['wie', 'als', 'dann', 'so'],
          correctIndex: 1,
          explanation: 'So sánh bằng dùng "wie", còn so sánh hơn LUÔN dùng "als"!',
        ),
        GermanGrammarQuizQuestion(
          prompt: 'Dạng so sánh hơn và nhất của "gut" là gì?',
          options: [
            'guter · am gutsten',
            'besser · am besten',
            'lieber · am liebsten',
            'mehr · am meisten',
          ],
          correctIndex: 1,
          explanation: '"gut" bất quy tắc thành "besser – am besten".',
        ),
        GermanGrammarQuizQuestion(
          prompt: 'Hoàn thành câu: "Am ___ lerne ich morgens." (thích nhất)',
          options: ['gernsten', 'besten', 'liebsten', 'meisten'],
          correctIndex: 2,
          explanation: 'So sánh nhất của "gern" (thích) là "am liebsten".',
        ),
      ],
    ),

    // =========================================================================
    // B1 — BÀI 12: ĐUÔI TÍNH TỪ (ADJEKTIVDEKLINATION)
    // =========================================================================
    GermanGrammarLesson(
      id: 'gram_b1_12_adjective_endings',
      cefrLevel: GermanCefrLevel.b1,
      order: 12,
      title: 'Chia đuôi tính từ (Adjektivdeklination)',
      germanTitle: 'Adjektivdeklination (A2–B1)',
      summary:
          'Giải mã dễ hiểu nhất nỗi sợ lớn của người học tiếng Đức: chỉ cần nhớ quy tắc "dấu hiệu giống" sau der/ein!',
      readMinutes: 8,
      iconKey: 'study',
      colorHex: '#0284C7',
      sections: [
        GermanGrammarSection(
          heading: '1. Sau mạo từ xác định (der/die/das): CHỈ CÓ "-e" và "-en"!',
          body:
              'Khi tính từ đứng TRƯỚC danh từ (ví dụ "der neue Tisch"), ta phải thêm đuôi. Nếu đứng sau mạo từ xác định (der/die/das/dieser), siêu dễ: Nominativ số ít + Akkusativ cái/trung thêm "-e", TẤT CẢ CÁC Ô CÒN LẠI (kể cả mọi Dativ và mọi Plural) thêm "-en"!',
          tableHeaders: ['Cách', 'Đực (der)', 'Cái (die)', 'Trung (das)', 'Số nhiều (die)'],
          tableRows: [
            ['Nominativ', 'der alte Mann', 'die alte Frau', 'das alte Haus', 'die alten Häuser'],
            ['Akkusativ', 'den alten Mann', 'die alte Frau', 'das alte Haus', 'die alten Häuser'],
            ['Dativ', 'dem alten Mann', 'der alten Frau', 'dem alten Haus', 'den alten Häusern'],
          ],
        ),
        GermanGrammarSection(
          heading: '2. Sau mạo từ bất định (ein/eine/kein/mein)',
          body:
              'Vì "ein" ở giống đực và giống trung chưa lộ rõ giới tính, nên TÍNH TỪ gánh giúp đuôi giống: Đực Nom → "-er" (ein alter Mann), Trung Nom/Akk → "-es" (ein altes Haus), Cái Nom/Akk → "-e" (eine alte Frau), còn lại tất cả thêm "-en"!',
          examples: [
            StudyExampleSentence(
              sentence: 'Wir wohnen in einer kleinen, ruhigen Wohnung.',
              translation: 'Chúng tôi sống trong một căn hộ nhỏ yên tĩnh.',
            ),
            StudyExampleSentence(
              sentence: 'Er hat sich ein neues Fahrrad gekauft.',
              translation: 'Anh ấy đã mua cho mình một chiếc xe đạp mới.',
            ),
          ],
        ),
      ],
      quiz: [
        GermanGrammarQuizQuestion(
          prompt: 'Điền đuôi tính từ đúng: "Ich trinke gern ein kalt___ Wasser." (das Wasser, Akk)',
          options: ['-e', '-er', '-es', '-en'],
          correctIndex: 2,
          explanation: 'Sau "ein" (chưa hiện rõ giống trung), tính từ gánh đuôi "-es" của "das" → "ein kaltes Wasser".',
        ),
        GermanGrammarQuizQuestion(
          prompt: 'Điền đuôi tính từ đúng: "Ich spreche mit dem nett___ Lehrer." (Dativ)',
          options: ['-e', '-en', '-er', '-em'],
          correctIndex: 1,
          explanation: 'Ở Dativ sau mạo từ xác định/bất định, đuôi tính từ LUÔN là "-en"!',
        ),
        GermanGrammarQuizQuestion(
          prompt: 'Điền đuôi tính từ đúng: "Das ist ein gut___ Freund von mir." (der Freund, Nom)',
          options: ['-er', '-e', '-en', '-es'],
          correctIndex: 0,
          explanation: 'Giống đực Nominativ sau "ein" → tính từ gánh đuôi "-er" → "ein guter Freund".',
        ),
      ],
    ),

    // =========================================================================
    // B1 — BÀI 13: PRÄTERITUM & KONJUNKTIV II (LỊCH SỰ & ĐIỀU KIỆN)
    // =========================================================================
    GermanGrammarLesson(
      id: 'gram_b1_13_konjunktiv2',
      cefrLevel: GermanCefrLevel.b1,
      order: 13,
      title: 'Quá khứ Präteritum & Câu điều kiện Konjunktiv II',
      germanTitle: 'Präteritum & Konjunktiv II',
      summary:
          'Cách dùng Präteritum cho sein/haben/Modalverben và dùng Konjunktiv II (würde, hätte, wäre, könnte) để nói lịch sự và đặt giả thiết.',
      readMinutes: 7,
      iconKey: 'star',
      colorHex: '#D97706',
      sections: [
        GermanGrammarSection(
          heading: '1. Präteritum trong giao tiếp hằng ngày',
          body:
              'Trong văn nói, người Đức chuộng Perfekt cho đa số động từ, nhưng với sein (war), haben (hatte) và Modalverben (konnte, musste, wollte, durfte, sollte) họ gần như LUÔN dùng Präteritum cho gọn!',
          tableHeaders: ['Nguyên mẫu', 'Präteritum (ich / er)', 'Konjunktiv II (ước/lịch sự)'],
          tableRows: [
            ['sein', 'war', 'wäre (giá mà là / sẽ là)'],
            ['haben', 'hatte', 'hätte (giá mà có / tôi muốn có)'],
            ['können', 'konnte', 'könnte (có thể vui lòng...?)'],
            ['müssen', 'musste', 'müsste (lẽ ra phải)'],
            ['Động từ khác', '—', 'würde + Nguyên mẫu'],
          ],
          examples: [
            StudyExampleSentence(
              sentence: 'Könnten Sie mir bitte den Weg zum Bahnhof zeigen?',
              translation: 'Ông/bà có thể vui lòng chỉ giúp tôi đường ra nhà ga không ạ?',
            ),
            StudyExampleSentence(
              sentence: 'Wenn ich mehr Zeit hätte, würde ich noch eine Sprache lernen.',
              translation: 'Nếu tôi có nhiều thời gian hơn, tôi sẽ học thêm một ngoại ngữ nữa.',
            ),
          ],
        ),
      ],
      quiz: [
        GermanGrammarQuizQuestion(
          prompt: 'Câu yêu cầu lịch sự nhất bằng Konjunktiv II là câu nào?',
          options: [
            'Gib mir das Wasser!',
            'Könnten Sie mir bitte das Fenster öffnen?',
            'Du öffnest das Fenster.',
            'Ich öffne das Fenster gestern.',
          ],
          correctIndex: 1,
          explanation: 'Dùng "Könnten Sie..." (Konjunktiv II của können) là chuẩn mực giao tiếp lịch sự tại Đức.',
        ),
        GermanGrammarQuizQuestion(
          prompt: 'Điền đúng câu giả định không có thật ở hiện tại: "Wenn ich reich ___, würde ich viel reisen."',
          options: ['bin', 'war', 'wäre', 'werde'],
          correctIndex: 2,
          explanation: 'Konjunktiv II của "sein" là "wäre" (giá mà tôi giàu...).',
        ),
        GermanGrammarQuizQuestion(
          prompt: 'Präteritum của "können" ở ngôi "ich" là gì?',
          options: ['kann', 'konnte', 'könnte', 'gekonnt'],
          correctIndex: 1,
          explanation: '"konnte" (không Umlaut) là quá khứ Präteritum; "könnte" (có Umlaut) là Konjunktiv II.',
        ),
      ],
    ),

    // =========================================================================
    // B1 — BÀI 14: MỆNH ĐỀ QUAN HỆ (RELATIVSÄTZE)
    // =========================================================================
    GermanGrammarLesson(
      id: 'gram_b1_14_relative_clauses',
      cefrLevel: GermanCefrLevel.b1,
      order: 14,
      title: 'Mệnh đề quan hệ (Relativsätze)',
      germanTitle: 'Relativsätze & Relativpronomen',
      summary:
          'Cách mô tả chi tiết người và vật bằng đại từ quan hệ der/die/das/den/dem/denen để câu văn đạt chuẩn B1 tự nhiên.',
      readMinutes: 7,
      iconKey: 'book',
      colorHex: '#0EA5E9',
      sections: [
        GermanGrammarSection(
          heading: '1. Nguyên tắc chọn Đại từ quan hệ trong 2 bước',
          body:
              'Bước 1: Lấy GIỐNG và SỐ ÍT/NHIỀU theo danh từ đứng trước ở mệnh đề chính.\nBước 2: Chọn CÁCH (Nom/Akk/Dat) theo vai trò ngữ pháp của nó bên trong mệnh đề quan hệ. Và nhớ: mệnh đề quan hệ là câu phụ nên ĐỘNG TỪ CHIA ĐỨNG CUỐI!',
          tableHeaders: ['Cách', 'Đực', 'Cái', 'Trung', 'Số nhiều'],
          tableRows: [
            ['Nominativ', 'der', 'die', 'das', 'die'],
            ['Akkusativ', 'den', 'die', 'das', 'die'],
            ['Dativ', 'dem', 'der', 'dem', 'denen ★'],
          ],
          examples: [
            StudyExampleSentence(
              sentence: 'Das ist der Kollege, der mir gestern geholfen hat.',
              translation: 'Đây là người đồng nghiệp đã giúp tôi hôm qua.',
            ),
            StudyExampleSentence(
              sentence: 'Die Wohnung, die wir gemietet haben, ist sehr hell.',
              translation: 'Căn hộ mà chúng tôi đã thuê rất sáng sủa.',
            ),
          ],
          tip:
              'Chú ý ngoại lệ duy nhất khác mạo từ thường ở bảng trên: Dativ số nhiều là "denen" (không phải "den")! Ví dụ: "Die Freunde, mit denen ich reise...".',
        ),
      ],
      quiz: [
        GermanGrammarQuizQuestion(
          prompt: 'Điền đại từ quan hệ đúng: "Das ist der Film, ___ ich gestern gesehen habe."',
          options: ['der', 'den', 'dem', 'das'],
          correctIndex: 1,
          explanation: '"der Film" giống đực; trong mệnh đề phụ nó là tân ngữ trực tiếp của "sehen" (Akkusativ) → "den".',
        ),
        GermanGrammarQuizQuestion(
          prompt: 'Điền đúng: "Die Nachbarin, ___ ich oft helfe, ist sehr freundlich."',
          options: ['die', 'der', 'dem', 'denen'],
          correctIndex: 1,
          explanation: '"die Nachbarin" giống cái; động từ "helfen" đòi hỏi Dativ → giống cái Dativ là "der".',
        ),
        GermanGrammarQuizQuestion(
          prompt: 'Dativ số nhiều của đại từ quan hệ là từ nào?',
          options: ['den', 'die', 'denen', 'deren'],
          correctIndex: 2,
          explanation: 'Đại từ quan hệ Dativ số nhiều luôn là "denen" (ví dụ: die Leute, mit denen ich arbeite).',
        ),
      ],
    ),

    // =========================================================================
    // B1 — BÀI 15: THỂ BỊ ĐỘNG (PASSIV) & CÂU MỤC ĐÍCH (UM...ZU / DAMIT)
    // =========================================================================
    GermanGrammarLesson(
      id: 'gram_b1_15_passiv_purpose',
      cefrLevel: GermanCefrLevel.b1,
      order: 15,
      title: 'Thể Bị động (Passiv) & Mục đích (um...zu / damit)',
      germanTitle: 'Vorgangspassiv & Finalsätze',
      summary:
          'Hai cấu trúc ăn điểm tuyệt đối trong bài viết & thuyết trình Goethe B1: nhấn mạnh hành động với werden + Partizip II và diễn đạt mục đích.',
      readMinutes: 7,
      iconKey: 'shield',
      colorHex: '#14B8A6',
      sections: [
        GermanGrammarSection(
          heading: '1. Thể Bị động (Vorgangspassiv)',
          body:
              'Dùng khi nhấn mạnh HÀNH ĐỘNG quan trọng hơn người thực hiện.\n• Hiện tại: werden (chia) + ... + Partizip II.\n• Quá khứ (Präteritum): wurden (chia) + ... + Partizip II.',
          tableHeaders: ['Thì', 'Công thức', 'Ví dụ'],
          tableRows: [
            ['Passiv Hiện tại', 'wird / werden + Partizip II', 'In Deutschland wird der Müll getrennt.'],
            ['Passiv Quá khứ', 'wurde / wurden + Partizip II', 'Das Haus wurde 1990 gebaut.'],
            ['Passiv + Modal', 'Modal + Partizip II + werden', 'Die Datei muss gespeichert werden.'],
          ],
          examples: [
            StudyExampleSentence(
              sentence: 'Hier wird jeden Morgen frisches Brot gebacken.',
              translation: 'Ở đây mỗi sáng đều nướng bánh mì mới.',
            ),
          ],
        ),
        GermanGrammarSection(
          heading: '2. Câu mục đích: "um ... zu" hay "damit"?',
          body:
              '• Dùng "um ... zu + Infinitiv" khi CÙNG 1 CHỦ NGỮ ở hai vế (rất gọn đẹp!).\n• Dùng "damit + câu phụ (động từ cuối)" khi KHÁC CHỦ NGỮ ở hai vế.',
          examples: [
            StudyExampleSentence(
              sentence: 'Ich lerne jeden Tag Deutsch, um die B1-Prüfung zu bestehen.',
              translation: 'Tôi học tiếng Đức mỗi ngày để thi đậu chứng chỉ B1.',
            ),
            StudyExampleSentence(
              sentence: 'Ich spreche langsam, damit du alles gut verstehst.',
              translation: 'Tôi nói chậm lại để bạn hiểu rõ mọi thứ.',
            ),
          ],
        ),
      ],
      quiz: [
        GermanGrammarQuizQuestion(
          prompt: 'Chọn câu Passiv Hiện tại đúng: "Cửa hàng được mở lúc 8 giờ."',
          options: [
            'Das Geschäft ist um 8 Uhr öffnen.',
            'Das Geschäft wird um 8 Uhr geöffnet.',
            'Das Geschäft hat um 8 Uhr geöffnet.',
            'Das Geschäft wurde um 8 Uhr öffnen.',
          ],
          correctIndex: 1,
          explanation: 'Passiv hiện tại dùng "wird + Partizip II" → "wird ... geöffnet".',
        ),
        GermanGrammarQuizQuestion(
          prompt: 'Khi hai vế CÓ CÙNG CHỦ NGỮ ("Tôi tiết kiệm tiền để mua xe đạp"), dùng cấu trúc nào tự nhiên nhất?',
          options: [
            'um ein Fahrrad zu kaufen',
            'damit ein Fahrrad zu kaufen',
            'weil ein Fahrrad kaufen',
            'um kaufe ich ein Fahrrad',
          ],
          correctIndex: 0,
          explanation: 'Cùng chủ ngữ dùng "um ... zu + Infinitiv" (không nhắc lại chủ ngữ).',
        ),
        GermanGrammarQuizQuestion(
          prompt: 'Khi hai vế KHÁC CHỦ NGỮ ("Tôi giải thích chậm để các bạn hiểu"), phải dùng liên từ nào?',
          options: ['um...zu', 'damit', 'als', 'ob'],
          correctIndex: 1,
          explanation: 'Khác chủ ngữ (ich vs. ihr) bắt buộc dùng "damit" kèm động từ chia ở cuối câu.',
        ),
      ],
    ),
  ];

  static final List<GermanGrammarLesson> lessons =
      List<GermanGrammarLesson>.unmodifiable(
    <GermanGrammarLesson>[
      ..._a1ToB1Lessons,
      ...kGermanGrammarLessonsB2C1,
      ...kGermanGrammarLessonsC2,
    ],
  );

  static List<GermanGrammarLesson> lessonsForLevel(GermanCefrLevel? level) {
    if (level == null) return lessons;
    return lessons.where((l) => l.cefrLevel == level).toList();
  }

  static GermanGrammarLesson? byId(String id) {
    for (final l in lessons) {
      if (l.id == id) return l;
    }
    return null;
  }
}
