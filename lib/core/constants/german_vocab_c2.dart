import '../../models/study_model.dart';

/// Toàn bộ từ vựng tiếng Đức trình độ **C2 (Goethe-Zertifikat C2 / GDS — Thành thạo như bản ngữ)**
/// gồm 3 chủ đề chuyên sâu (66 từ chọn lọc), mỗi từ có nhiều câu ghép & ví dụ sắc nét.
const List<GermanVocabWord> kGermanVocabC2 = <GermanVocabWord>[
  // ===========================================================================
  // C2 — ĐẠO ĐỨC CÔNG NGHỆ, LƯỢNG TỬ & TƯƠNG LAI SỐ (c2_tech_ethics_future) — 22 từ
  // ===========================================================================
  GermanVocabWord(
    id: 'de_c2_tec_01',
    topicId: 'c2_tech_ethics_future',
    cefrLevel: GermanCefrLevel.c2,
    word: 'Algorithmisierung',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Algorithmisierungen',
    phonetic: '/alɡoʁɪtmiˈziːʁʊŋ/',
    meanings: ['Sự thuật toán hóa mọi quy trình xã hội'],
    explanation:
        'Thuộc chuẩn C2 / GDS. Chỉ xu hướng giao phó quyết định con người cho hệ thống thuật toán tự động.',
    examples: [
      StudyExampleSentence(
        sentence:
            'Die fortschreitende Algorithmisierung von Kreditentscheidungen wirft gravierende ethische Fragen auf.',
        translation:
            'Quá trình thuật toán hóa ngày càng sâu các quyết định tín dụng đặt ra những câu hỏi đạo đức nghiêm trọng.',
      ),
      StudyExampleSentence(
        sentence:
            'Obwohl die Algorithmisierung Prozesse beschleunigt, darf sie menschliche Verantwortung nicht verdrängen.',
        translation:
            'Mặc dù thuật toán hóa giúp tăng tốc quy trình, nó không được phép gạt bỏ trách nhiệm của con người.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_tec_02',
    topicId: 'c2_tech_ethics_future',
    cefrLevel: GermanCefrLevel.c2,
    word: 'Quantenüberlegenheit',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Singular (không đếm được)',
    phonetic: '/ˈkvantn̩ʔyːbɐleːɡn̩haɪ̯t/',
    meanings: ['Ưu thế tính toán lượng tử (Quantum Supremacy)'],
    explanation:
        'Thuộc chuẩn C2 Công nghệ. Ngưỡng khi máy tính lượng tử giải quyết bài toán mà siêu máy tính cổ điển bất lực.',
    examples: [
      StudyExampleSentence(
        sentence:
            'Mit dem Erreichen der Quantenüberlegenheit geraten bisherige Verschlüsselungsverfahren unter Druck.',
        translation:
            'Khi đạt tới ưu thế lượng tử, các phương pháp mã hóa hiện tại sẽ đứng trước áp lực lớn.',
      ),
      StudyExampleSentence(
        sentence:
            'Forscher diskutieren kontrovers, wann praktische Quantenüberlegenheit im Alltag nutzbar sein wird.',
        translation:
            'Các nhà nghiên cứu tranh luận sôi nổi khi nào ưu thế lượng tử thực tiễn mới ứng dụng được trong đời sống.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_tec_03',
    topicId: 'c2_tech_ethics_future',
    cefrLevel: GermanCefrLevel.c2,
    word: 'Datenhoheit',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Singular',
    phonetic: '/ˈdaːtn̩hoːhaɪ̯t/',
    meanings: ['Chủ quyền dữ liệu', 'Quyền làm chủ tuyệt đối dữ liệu'],
    explanation:
        'Thuộc chuẩn C2. Từ khóa cốt lõi trong chính sách số châu Âu (DSGVO / Gaia-X).',
    examples: [
      StudyExampleSentence(
        sentence:
            'Unternehmen fordern volle Datenhoheit, bevor sie sensible Produktionsdaten in fremde Clouds auslagern.',
        translation:
            'Doanh nghiệp đòi hỏi chủ quyền dữ liệu tuyệt đối trước khi chuyển dữ liệu sản xuất nhạy cảm lên đám mây bên thứ ba.',
      ),
      StudyExampleSentence(
        sentence:
            'Digitale Souveränität setzt voraus, dass Bürger die Datenhoheit über ihre eigenen Profile behalten.',
        translation:
            'Chủ quyền số đòi hỏi công dân giữ quyền làm chủ dữ liệu đối với chính hồ sơ của mình.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_tec_04',
    topicId: 'c2_tech_ethics_future',
    cefrLevel: GermanCefrLevel.c2,
    word: 'Erklärbarkeit',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Singular (Explainable AI)',
    phonetic: '/ɛɐ̯ˈklɛːɐ̯baːɐ̯kaɪ̯t/',
    meanings: ['Tính có thể giải thích được (của mô hình AI)'],
    explanation:
        'Thuộc chuẩn C2 AI. Khả năng con người hiểu vì sao một mạng nơ-ron đưa ra quyết định cụ thể.',
    examples: [
      StudyExampleSentence(
        sentence:
            'In der medizinischen Diagnostik ist die Erklärbarkeit von KI-Systemen unverzichtbar, weil Ärzte jede Diagnose rechtfertigen müssen.',
        translation:
            'Trong chẩn đoán y khoa, tính giải thích được của hệ thống AI là bất khả thiếu vì bác sĩ phải giải trình mọi chẩn đoán.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_tec_05',
    topicId: 'c2_tech_ethics_future',
    cefrLevel: GermanCefrLevel.c2,
    word: 'Fehlschluss',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Fehlschlüsse',
    phonetic: '/ˈfeːlʃlʊs/',
    meanings: ['Ngụy biện logic', 'Suy luận sai lầm'],
    explanation:
        'Thuộc chuẩn C2. Thường dùng khi phân tích sai lệch dữ liệu (Bias) hoặc lập luận học thuật.',
    examples: [
      StudyExampleSentence(
        sentence:
            'Wer Korrelation mit Kausalität verwechselt, begeht einen klassischen logischen Fehlschluss.',
        translation:
            'Ai nhầm lẫn giữa tương quan và nhân quả thì đang mắc một sai lầm suy luận kinh điển.',
      ),
      StudyExampleSentence(
        sentence:
            'Verzerrte Trainingsdaten können dazu führen, dass ein Modell systematische Fehlschlüsse zieht.',
        translation:
            'Dữ liệu huấn luyện bị lệch có thể dẫn tới việc mô hình rút ra các suy luận sai lầm có hệ thống.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_tec_06',
    topicId: 'c2_tech_ethics_future',
    cefrLevel: GermanCefrLevel.c2,
    word: 'Entmenschlichung',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Singular',
    phonetic: '/ɛntˈmɛnʃlɪçʊŋ/',
    meanings: ['Sự phi nhân hóa', 'Mất đi tính người trong quy trình tự động'],
    explanation:
        'Thuộc chuẩn C2 Đạo đức công nghệ. Danh từ hóa từ động từ "entmenschlichen".',
    examples: [
      StudyExampleSentence(
        sentence:
            'Kritiker warnen vor einer schleichenden Entmenschlichung der Pflege, falls Roboter menschliche Nähe ersetzen.',
        translation:
            'Giới phê bình cảnh báo về sự phi nhân hóa âm thầm trong ngành chăm sóc nếu robot thay thế sự gần gũi của con người.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_tec_07',
    topicId: 'c2_tech_ethics_future',
    cefrLevel: GermanCefrLevel.c2,
    word: 'Disruption',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Disruptionen',
    phonetic: '/dɪsʁʊpˈtsi̯oːn/',
    meanings: ['Sự đột phá đảo lộn thị trường', 'Đứt gãy sáng tạo'],
    explanation:
        'Thuộc chuẩn C2 Kinh tế số & Công nghệ. Tính từ tương ứng: "disruptiv".',
    examples: [
      StudyExampleSentence(
        sentence:
            'Generative KI löst eine tiefgreifende Disruption in der Softwareentwicklung und im Journalismus aus.',
        translation:
            'AI tạo sinh đang châm ngòi cho một cuộc đảo lộn sâu sắc trong phát triển phần mềm và báo chí.',
      ),
      StudyExampleSentence(
        sentence:
            'Unternehmen, die technologische Disruptionen verschlafen, verlieren oft binnen weniger Jahre ihre Marktstellung.',
        translation:
            'Những doanh nghiệp ngủ quên trước các đột phá công nghệ thường đánh mất vị thế thị trường chỉ trong vài năm.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_tec_08',
    topicId: 'c2_tech_ethics_future',
    cefrLevel: GermanCefrLevel.c2,
    word: 'Überwachungsstaat',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Überwachungsstaaten',
    phonetic: '/yːbɐˈvaxʊŋsʃtaːt/',
    meanings: ['Nhà nước giám sát toàn diện'],
    explanation:
        'Thuộc chuẩn C2 Chính sách số & Quyền riêng tư.',
    examples: [
      StudyExampleSentence(
        sentence:
            'Flächendeckende Gesichtserkennung weckt bei Datenschützern die Sorge vor einem gläsernen Überwachungsstaat.',
        translation:
            'Nhận diện khuôn mặt diện rộng khiến các nhà bảo vệ dữ liệu lo ngại về một nhà nước giám sát trong suốt.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_tec_09',
    topicId: 'c2_tech_ethics_future',
    cefrLevel: GermanCefrLevel.c2,
    word: 'Interoperabilität',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Singular',
    phonetic: '/ɪntɐʔopeʁabiliˈtɛːt/',
    meanings: ['Khả năng tương tác liên thông giữa các hệ thống'],
    explanation:
        'Thuộc chuẩn C2 Kiến trúc hệ thống & Luật số EU (DMA).',
    examples: [
      StudyExampleSentence(
        sentence:
            'Offene Schnittstellen fördern die Interoperabilität, sodass Nutzer problemlos zwischen Plattformen wechseln können.',
        translation:
            'Các giao diện mở thúc đẩy tính liên thông để người dùng có thể dễ dàng chuyển đổi giữa các nền tảng.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_tec_10',
    topicId: 'c2_tech_ethics_future',
    cefrLevel: GermanCefrLevel.c2,
    word: 'Skalierbarkeit',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Singular',
    phonetic: '/skaˈliːɐ̯baːɐ̯kaɪ̯t/',
    meanings: ['Khả năng mở rộng quy mô linh hoạt (Scalability)'],
    explanation:
        'Thuộc chuẩn C2 Công nghệ & Khởi nghiệp. Đánh giá hệ thống khi tải tăng gấp nhiều lần.',
    examples: [
      StudyExampleSentence(
        sentence:
            'Die horizontale Skalierbarkeit der Cloud-Architektur entscheidet darüber, ob eine App Millionen Anfragen standhält.',
        translation:
            'Khả năng mở rộng theo chiều ngang của kiến trúc đám mây quyết định việc một ứng dụng có chịu nổi hàng triệu yêu cầu hay không.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_tec_11',
    topicId: 'c2_tech_ethics_future',
    cefrLevel: GermanCefrLevel.c2,
    word: 'Resilienz',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Singular',
    phonetic: '/ʁeziˈli̯ɛnts/',
    meanings: ['Khả năng chống chịu & phục hồi nhanh trước khủng hoảng/sự cố'],
    explanation:
        'Thuộc chuẩn C2 (dùng trong cả hạ tầng mạng CNTT lẫn tâm lý học).',
    examples: [
      StudyExampleSentence(
        sentence:
            'Um die digitale Resilienz kritischer Infrastrukturen zu stärken, werden regelmäßige Stresstests durchgeführt.',
        translation:
            'Để tăng cường khả năng chống chịu số của các hạ tầng thiết yếu, các bài kiểm tra tải cực hạn được tiến hành định kỳ.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_tec_12',
    topicId: 'c2_tech_ethics_future',
    cefrLevel: GermanCefrLevel.c2,
    word: 'Kryptografie',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Singular',
    phonetic: '/kʁʏptoɡʁaˈfiː/',
    meanings: ['Mật mã học'],
    explanation:
        'Thuộc chuẩn C2 An toàn thông tin. Post-Quanten-Kryptografie = mật mã hậu lượng tử.',
    examples: [
      StudyExampleSentence(
        sentence:
            'Ohne moderne Kryptografie wären weder sicheres Online-Banking noch vertrauliche Kommunikation denkbar.',
        translation:
            'Nếu không có mật mã học hiện đại thì cả ngân hàng trực tuyến an toàn lẫn liên lạc bảo mật đều không thể tưởng tượng nổi.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_tec_13',
    topicId: 'c2_tech_ethics_future',
    cefrLevel: GermanCefrLevel.c2,
    word: 'Autonomie',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Singular',
    phonetic: '/aʊ̯tonoˈmiː/',
    meanings: ['Tính tự chủ', 'Mức độ tự vận hành độc lập'],
    explanation:
        'Thuộc chuẩn C2. Dùng cho xe tự lái, hệ thống tác tử AI và đạo đức học.',
    examples: [
      StudyExampleSentence(
        sentence:
            'Je höher der Grad an technischer Autonomie ist, desto präziser muss die rechtliche Haftung geregelt werden.',
        translation:
            'Mức độ tự vận hành kỹ thuật càng cao thì trách nhiệm pháp lý càng phải được quy định chính xác hơn.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_tec_14',
    topicId: 'c2_tech_ethics_future',
    cefrLevel: GermanCefrLevel.c2,
    word: 'Technokratie',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Technokratien',
    phonetic: '/tɛçnokʁaˈtiː/',
    meanings: ['Chế độ kỹ trị (đặt kỹ thuật thuần túy lên trên giá trị nhân văn)'],
    explanation:
        'Thuộc chuẩn C2 Xã hội & Công nghệ.',
    examples: [
      StudyExampleSentence(
        sentence:
            'Eine rein zahlengetriebene Technokratie übersieht leicht die sozialen Bedürfnisse benachteiligter Gruppen.',
        translation:
            'Một nền kỹ trị thuần túy chạy theo con số rất dễ bỏ sót nhu cầu xã hội của các nhóm yếu thế.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_tec_15',
    topicId: 'c2_tech_ethics_future',
    cefrLevel: GermanCefrLevel.c2,
    word: 'Singularität',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Singularitäten',
    phonetic: '/zɪŋɡulaʁiˈtɛːt/',
    meanings: ['Điểm kỳ dị công nghệ / vật lý'],
    explanation:
        'Thuộc chuẩn C2 Khoa học tương lai. Điểm giả định khi AI vượt xa trí tuệ tổng hợp của loài người.',
    examples: [
      StudyExampleSentence(
        sentence:
            'Während einige Zukunftsforscher vor der technologischen Singularität warnen, halten andere sie für reine Fiktion.',
        translation:
            'Trong khi một số nhà tương lai học cảnh báo về điểm kỳ dị công nghệ, số khác lại xem đó chỉ là viễn tưởng thuần túy.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_tec_16',
    topicId: 'c2_tech_ethics_future',
    cefrLevel: GermanCefrLevel.c2,
    word: 'Desinformation',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Desinformationen',
    phonetic: '/dɛsʔɪnfɔʁmaˈtsi̯oːn/',
    meanings: ['Thông tin sai lệch có chủ đích (khác Fehlinformation vô tình)'],
    explanation:
        'Thuộc chuẩn C2 Truyền thông số & AI tạo sinh.',
    examples: [
      StudyExampleSentence(
        sentence:
            'Täuschend echte Deepfakes erleichtern die gezielte Verbreitung von Desinformation in Wahlkämpfen.',
        translation:
            'Các video deepfake chân thực đến đánh lừa thị giác tạo điều kiện cho việc phát tán thông tin sai lệch có chủ đích trong bầu cử.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_tec_17',
    topicId: 'c2_tech_ethics_future',
    cefrLevel: GermanCefrLevel.c2,
    word: 'Rechenschaftspflicht',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Rechenschaftspflichten',
    phonetic: '/ˈʁɛçn̩ʃaftspflɪçt/',
    meanings: ['Nghĩa vụ giải trình minh bạch (Accountability)'],
    explanation:
        'Thuộc chuẩn C2 Quản trị & Pháp chế công nghệ.',
    examples: [
      StudyExampleSentence(
        sentence:
            'Der europäische AI Act unterwirft Hochrisiko-Systeme einer strengen Rechenschaftspflicht.',
        translation:
            'Đạo luật AI của châu Âu đặt các hệ thống rủi ro cao dưới nghĩa vụ giải trình nghiêm ngặt.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_tec_18',
    topicId: 'c2_tech_ethics_future',
    cefrLevel: GermanCefrLevel.c2,
    word: 'entkoppeln',
    wordType: StudyWordType.verb,
    grammarForm: 'entkoppelt · entkoppelte · hat entkoppelt',
    phonetic: '/ɛntˈkɔpl̩n/',
    meanings: ['Tách rời sự phụ thuộc', 'Giảm kết dính (Decouple)'],
    explanation:
        'Thuộc chuẩn C2 (dùng trong kiến trúc Microservices và cả kinh tế/năng lượng).',
    examples: [
      StudyExampleSentence(
        sentence:
            'Durch Microservices lassen sich einzelne Dienste sauber voneinander entkoppeln und unabhängig aktualisieren.',
        translation:
            'Nhờ kiến trúc microservices, từng dịch vụ có thể được tách rời gọn gàng khỏi nhau và cập nhật độc lập.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_tec_19',
    topicId: 'c2_tech_ethics_future',
    cefrLevel: GermanCefrLevel.c2,
    word: 'verifizieren',
    wordType: StudyWordType.verb,
    grammarForm: 'verifiziert · verifizierte · hat verifiziert',
    phonetic: '/veʁifiˈtsiːʁən/',
    meanings: ['Xác minh tính chân thực', 'Kiểm chứng chính thức'],
    explanation:
        'Thuộc chuẩn C2 Khoa học & An ninh mạng. Trái nghĩa: "falsifizieren" (chứng minh sai).',
    examples: [
      StudyExampleSentence(
        sentence:
            'Kryptografische Signaturen helfen dabei, die Herkunft digitaler Bilder zweifelsfrei zu verifizieren.',
        translation:
            'Chữ ký mật mã giúp xác minh nguồn gốc của hình ảnh kỹ thuật số một cách không còn nghi ngờ.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_tec_20',
    topicId: 'c2_tech_ethics_future',
    cefrLevel: GermanCefrLevel.c2,
    word: 'ausschöpfen',
    wordType: StudyWordType.verb,
    grammarForm: 'schöpft aus · schöpfte aus · hat ausgeschöpft',
    phonetic: '/ˈaʊ̯sʃœpfn̩/',
    meanings: ['Khai thác triệt để hết tiềm năng / công suất'],
    explanation:
        'Thuộc chuẩn C2. Động từ tách, cụm kinh điển: "das Potenzial voll ausschöpfen".',
    examples: [
      StudyExampleSentence(
        sentence:
            'Viele Betriebe schöpfen das Potenzial moderner Automatisierung bei Weitem noch nicht aus.',
        translation:
            'Nhiều doanh nghiệp vẫn chưa hề khai thác hết tiềm năng của tự động hóa hiện đại.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_tec_21',
    topicId: 'c2_tech_ethics_future',
    cefrLevel: GermanCefrLevel.c2,
    word: 'zukunftsweisend',
    wordType: StudyWordType.adjective,
    grammarForm: 'zukunftsweisender · am zukunftsweisendsten',
    phonetic: '/ˈtsuːkʊnftsvaɪ̯zn̩t/',
    meanings: ['Định hướng tương lai', 'Mang tính tiên phong mở đường'],
    explanation:
        'Thuộc chuẩn C2. Rất đắt giá trong bài luận đánh giá công nghệ hoặc chiến lược.',
    examples: [
      StudyExampleSentence(
        sentence:
            'Eine zukunftsweisende Energiepolitik verbindet erneuerbare Quellen mit intelligenten Stromnetzen.',
        translation:
            'Một chính sách năng lượng định hướng tương lai kết hợp nguồn tái tạo với lưới điện thông minh.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_tec_22',
    topicId: 'c2_tech_ethics_future',
    cefrLevel: GermanCefrLevel.c2,
    word: 'unabdingbar',
    wordType: StudyWordType.adjective,
    grammarForm: 'không so sánh (tuyệt đối)',
    phonetic: '/ʊnʔapˈdɪŋbaːɐ̯/',
    meanings: ['Bất khả thiếu', 'Điều kiện tiên quyết không thể thương lượng'],
    explanation:
        'Thuộc chuẩn C2 Học thuật & Văn bản chính thức (trang trọng hơn "notwendig" / "unverzichtbar").',
    examples: [
      StudyExampleSentence(
        sentence:
            'Lebenslange Weiterbildung ist im Zeitalter der KI eine unabdingbare Voraussetzung für beruflichen Erfolg.',
        translation:
            'Học tập nâng cao suốt đời trong kỷ nguyên AI là điều kiện tiên quyết không thể thiếu cho thành công nghề nghiệp.',
      ),
    ],
  ),

  // ===========================================================================
  // C2 — THÀNH NGỮ, SẮC THÁI BẢN NGỮ & HÙNG BIỆN C2 (c2_rhetoric_idioms) — 22 từ
  // ===========================================================================
  GermanVocabWord(
    id: 'de_c2_rhe_01',
    topicId: 'c2_rhetoric_idioms',
    cefrLevel: GermanCefrLevel.c2,
    word: 'auf den Punkt bringen',
    wordType: StudyWordType.phrase,
    grammarForm: 'bringt auf den Punkt · hat auf den Punkt gebracht',
    phonetic: '/aʊ̯f deːn pʊŋkt ˈbʁɪŋən/',
    meanings: ['Nói trúng trọng tâm', 'Tóm gọn súc tích bản chất vấn đề'],
    explanation:
        'Thành ngữ C2 cực phổ biến trong họp hành, phỏng vấn và tranh luận học thuật ở Đức.',
    examples: [
      StudyExampleSentence(
        sentence:
            'Mit nur einem Satz brachte die Referentin das Kernproblem der Debatte präzise auf den Punkt.',
        translation:
            'Chỉ bằng một câu duy nhất, diễn giả đã tóm trúng phóc vấn đề cốt lõi của cuộc tranh luận.',
      ),
      StudyExampleSentence(
        sentence:
            'Um es auf den Punkt zu bringen: Ohne klare Prioritäten scheitert selbst das beste Konzept.',
        translation:
            'Nói ngắn gọn vào trọng tâm: không có ưu tiên rõ ràng thì ngay cả ý tưởng hay nhất cũng thất bại.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_rhe_02',
    topicId: 'c2_rhetoric_idioms',
    cefrLevel: GermanCefrLevel.c2,
    word: 'in Kauf nehmen',
    wordType: StudyWordType.phrase,
    grammarForm: 'nimmt in Kauf · hat in Kauf genommen',
    phonetic: '/ɪn kaʊ̯f ˈneːmən/',
    meanings: ['Chấp nhận đánh đổi rủi ro/bất lợi để đạt mục tiêu'],
    explanation:
        'Cụm động từ C2 kinh điển trong phân tích lợi–hại (Abwägung).',
    examples: [
      StudyExampleSentence(
        sentence:
            'Wer rasches Wachstum anstrebt, muss mitunter kurzfristige Rückschläge in Kauf nehmen.',
        translation:
            'Ai hướng tới tăng trưởng nhanh đôi khi phải chấp nhận đánh đổi những bước lùi ngắn hạn.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_rhe_03',
    topicId: 'c2_rhetoric_idioms',
    cefrLevel: GermanCefrLevel.c2,
    word: 'außer Frage stehen',
    wordType: StudyWordType.phrase,
    grammarForm: 'steht außer Frage · hat außer Frage gestanden',
    phonetic: '/ˈaʊ̯sɐ ˈfʁaːɡə ˈʃteːən/',
    meanings: ['Không còn gì phải bàn cãi', 'Hoàn toàn chắc chắn'],
    explanation:
        'Cụm hùng biện C2 giúp mở đầu đoạn lập luận đầy thuyết phục.',
    examples: [
      StudyExampleSentence(
        sentence:
            'Es steht außer Frage, dass Bildung der wichtigste Schlüssel zu sozialer Gerechtigkeit bleibt.',
        translation:
            'Không còn gì phải bàn cãi rằng giáo dục vẫn là chiếc chìa khóa quan trọng nhất cho công bằng xã hội.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_rhe_04',
    topicId: 'c2_rhetoric_idioms',
    cefrLevel: GermanCefrLevel.c2,
    word: 'über den Tellerrand schauen',
    wordType: StudyWordType.phrase,
    grammarForm: 'schaut über den Tellerrand',
    phonetic: '/ˈyːbɐ deːn ˈtɛlɐʁant ˈʃaʊ̯ən/',
    meanings: ['Nhìn rộng vượt ra ngoài khuôn khổ quen thuộc', 'Tư duy mở'],
    explanation:
        'Thành ngữ bản ngữ Đức rất được ưa chuộng trong môi trường đại học và doanh nghiệp.',
    examples: [
      StudyExampleSentence(
        sentence:
            'Interdisziplinäre Teams sind erfolgreicher, weil ihre Mitglieder regelmäßig über den Tellerrand schauen.',
        translation:
            'Các nhóm liên ngành thành công hơn vì thành viên của họ thường xuyên nhìn vượt ra ngoài giới hạn chuyên môn quen thuộc.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_rhe_05',
    topicId: 'c2_rhetoric_idioms',
    cefrLevel: GermanCefrLevel.c2,
    word: 'ins Gewicht fallen',
    wordType: StudyWordType.phrase,
    grammarForm: 'fällt ins Gewicht · ist ins Gewicht gefallen',
    phonetic: '/ɪns ɡəˈvɪçt ˈfalən/',
    meanings: ['Có sức nặng đáng kể', 'Đóng vai trò quyết định'],
    explanation:
        'Cụm C2 diễn đạt mức độ quan trọng rất tự nhiên và giàu hình ảnh.',
    examples: [
      StudyExampleSentence(
        sentence:
            'Bei der Wahl des Studienorts fallen nicht nur die Gebühren, sondern auch die Lebenshaltungskosten stark ins Gewicht.',
        translation:
            'Khi chọn nơi học đại học, không chỉ học phí mà cả chi phí sinh hoạt cũng có sức nặng đáng kể.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_rhe_06',
    topicId: 'c2_rhetoric_idioms',
    cefrLevel: GermanCefrLevel.c2,
    word: 'ein zweischneidiges Schwert',
    article: GermanArticle.das,
    wordType: StudyWordType.phrase,
    grammarForm: 'Cụm danh từ ẩn dụ',
    phonetic: '/aɪ̯n ˈtsvaɪ̯ʃnaɪ̯dɪɡəs ʃveːɐ̯t/',
    meanings: ['Con dao hai lưỡi (vừa lợi lớn vừa tiềm ẩn nguy cơ)'],
    explanation:
        'Cụm C2 tuyệt vời cho bài nghị luận cân bằng hai mặt của vấn đề.',
    examples: [
      StudyExampleSentence(
        sentence:
            'Ständige Erreichbarkeit per Smartphone erweist sich für viele Berufstätige als zweischneidiges Schwert.',
        translation:
            'Việc luôn liên lạc được qua điện thoại thông minh tỏ ra là con dao hai lưỡi đối với nhiều người đi làm.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_rhe_07',
    topicId: 'c2_rhetoric_idioms',
    cefrLevel: GermanCefrLevel.c2,
    word: 'den Rahmen sprengen',
    wordType: StudyWordType.phrase,
    grammarForm: 'sprengt den Rahmen',
    phonetic: '/deːn ˈʁaːmən ˈʃpʁɛŋən/',
    meanings: ['Vượt quá khuôn khổ cho phép (thời gian / ngân sách / phạm vi bài)'],
    explanation:
        'Cụm C2 cực chuẩn khi thuyết trình hoặc giới hạn phạm vi luận văn.',
    examples: [
      StudyExampleSentence(
        sentence:
            'Auf jedes historische Detail einzugehen, würde den Rahmen dieses Vortrags bei Weitem sprengen.',
        translation:
            'Đi sâu vào từng chi tiết lịch sử sẽ vượt xa khuôn khổ của bài thuyết trình này.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_rhe_08',
    topicId: 'c2_rhetoric_idioms',
    cefrLevel: GermanCefrLevel.c2,
    word: 'zur Debatte stehen',
    wordType: StudyWordType.phrase,
    grammarForm: 'steht zur Debatte',
    phonetic: '/tsuːɐ̯ deˈbatə ˈʃteːən/',
    meanings: ['Đang được đem ra bàn thảo / xem xét (hoặc: không phải chuyện để bàn)'],
    explanation:
        'Phủ định: "Das steht überhaupt nicht zur Debatte!" = Chuyện đó hoàn toàn không cần bàn cãi/không thể chấp nhận!',
    examples: [
      StudyExampleSentence(
        sentence:
            'Derzeit stehen mehrere Reformvorschläge zur Rentenversicherung im Bundestag zur Debatte.',
        translation:
            'Hiện tại nhiều đề xuất cải cách bảo hiểm hưu trí đang được đưa ra thảo luận tại Quốc hội Đức.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_rhe_09',
    topicId: 'c2_rhetoric_idioms',
    cefrLevel: GermanCefrLevel.c2,
    word: 'Fingerspitzengefühl',
    article: GermanArticle.das,
    wordType: StudyWordType.noun,
    grammarForm: 'Singular (không đếm được)',
    phonetic: '/ˈfɪŋɐʃpɪtsn̩ɡəfyːl/',
    meanings: ['Sự tinh tế khéo léo trong ứng xử nhạy cảm'],
    explanation:
        'Một trong những từ tiếng Đức nổi tiếng nhất không có từ đơn tương đương hoàn hảo ở nhiều ngôn ngữ khác!',
    examples: [
      StudyExampleSentence(
        sentence:
            'Die Vermittlung in einem festgefahrenen Konflikt erfordert viel Geduld und diplomatisches Fingerspitzengefühl.',
        translation:
            'Việc hòa giải trong một xung đột bế tắc đòi hỏi rất nhiều kiên nhẫn và sự tinh tế ngoại giao.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_rhe_10',
    topicId: 'c2_rhetoric_idioms',
    cefrLevel: GermanCefrLevel.c2,
    word: 'Zeitgeist',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'Singular',
    phonetic: '/ˈtsaɪ̯tɡaɪ̯st/',
    meanings: ['Tinh thần thời đại', 'Xu thế tư tưởng đặc trưng của một kỷ nguyên'],
    explanation:
        'Từ gốc Đức được mượn trên toàn cầu; rất hay gặp trong bài đọc văn hóa – xã hội C2.',
    examples: [
      StudyExampleSentence(
        sentence:
            'Nachhaltiges Design trifft genau den Zeitgeist einer umweltbewussten Generation.',
        translation:
            'Thiết kế bền vững đánh trúng tinh thần thời đại của một thế hệ có ý thức bảo vệ môi trường.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_rhe_11',
    topicId: 'c2_rhetoric_idioms',
    cefrLevel: GermanCefrLevel.c2,
    word: 'Nuance',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Nuancen',
    phonetic: '/nyˈɑ̃ːsə/',
    meanings: ['Sắc thái tinh vi', 'Khác biệt tế nhị'],
    explanation:
        'Thuộc chuẩn C2. Tính từ: "nuanciert" (tinh tế, đa chiều, không cực đoan).',
    examples: [
      StudyExampleSentence(
        sentence:
            'Auf C2-Niveau kommt es darauf an, selbst feinste sprachliche Nuancen treffsicher wiederzugeben.',
        translation:
            'Ở trình độ C2, điều cốt lõi là truyền tải chính xác ngay cả những sắc thái ngôn ngữ tinh tế nhất.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_rhe_12',
    topicId: 'c2_rhetoric_idioms',
    cefrLevel: GermanCefrLevel.c2,
    word: 'Pointe',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Pointen',
    phonetic: '/poˈɛ̃ːtə/',
    meanings: ['Điểm nhấn bất ngờ / cú chốt đắt giá của câu chuyện hay bài nói'],
    explanation:
        'Thuộc chuẩn C2 Văn chương & Diễn thuyết. Tính từ: "pointiert" (sắc sảo, ngắn gọn đầy hàm ý).',
    examples: [
      StudyExampleSentence(
        sentence:
            'Der Kabarettist baute die Spannung geschickt auf, bevor er mit einer geistreichen Pointe schloss.',
        translation:
            'Nghệ sĩ hài châm biếm khéo léo đẩy cao kịch tính trước khi khép lại bằng một cú chốt dí dỏm đầy trí tuệ.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_rhe_13',
    topicId: 'c2_rhetoric_idioms',
    cefrLevel: GermanCefrLevel.c2,
    word: 'untergraben',
    wordType: StudyWordType.verb,
    grammarForm: 'untergräbt · untergrub · hat untergraben',
    phonetic: '/ʊntɐˈɡʁaːbn̩/',
    meanings: ['Làm xói mòn ngầm', 'Phá hoại nền tảng (niềm tin / uy tín)'],
    explanation:
        'Động từ KHÔNG tách (trọng âm rơi vào "gra") mang nghĩa bóng C2 cực đắt giá!',
    examples: [
      StudyExampleSentence(
        sentence:
            'Widersprüchliche Aussagen können das Vertrauen der Öffentlichkeit nachhaltig untergraben.',
        translation:
            'Những phát ngôn mâu thuẫn có thể làm xói mòn bền vững niềm tin của công chúng.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_rhe_14',
    topicId: 'c2_rhetoric_idioms',
    cefrLevel: GermanCefrLevel.c2,
    word: 'anmaßen (sich)',
    wordType: StudyWordType.verb,
    grammarForm: 'maßt sich an · hat sich angemaßt (+ Dativ)',
    phonetic: '/ˈanmaːsn̩/',
    meanings: ['Tự cho mình cái quyền (một cách ngạo mạn không chính đáng)'],
    explanation:
        'Động từ phản thân với Dativ chuẩn C2 ("Ich maße mir nicht an, darüber zu urteilen").',
    examples: [
      StudyExampleSentence(
        sentence:
            'Niemand sollte sich anmaßen, ohne Kenntnis der Fakten ein endgültiges Urteil zu fällen.',
        translation:
            'Không ai nên tự cho mình quyền đưa ra phán quyết cuối cùng khi chưa nắm rõ sự thật.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_rhe_15',
    topicId: 'c2_rhetoric_idioms',
    cefrLevel: GermanCefrLevel.c2,
    word: 'relativieren',
    wordType: StudyWordType.verb,
    grammarForm: 'relativiert · relativierte · hat relativiert',
    phonetic: '/ʁelativiˈziːʁən/',
    meanings: ['Tương đối hóa', 'Làm giảm nhẹ mức độ nghiêm trọng của nhận định'],
    explanation:
        'Thuộc chuẩn C2 Phản biện & Báo chí.',
    examples: [
      StudyExampleSentence(
        sentence:
            'Man darf historische Verbrechen keinesfalls durch unpassende Vergleiche relativieren.',
        translation:
            'Tuyệt đối không được phép xem nhẹ các tội ác lịch sử thông qua những phép so sánh khập khiễng.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_rhe_16',
    topicId: 'c2_rhetoric_idioms',
    cefrLevel: GermanCefrLevel.c2,
    word: 'untermauern',
    wordType: StudyWordType.verb,
    grammarForm: 'untermauert · untermauerte · hat untermauert',
    phonetic: '/ʊntɐˈmaʊ̯ɐn/',
    meanings: ['Củng cố vững chắc lập luận bằng bằng chứng / số liệu'],
    explanation:
        'Thuộc chuẩn C2 Viết luận (mạnh và học thuật hơn "belegen").',
    examples: [
      StudyExampleSentence(
        sentence:
            'Die Wissenschaftlerin untermauerte ihre These mit einer zehnjährigen Langzeitstudie.',
        translation:
            'Nữ nhà khoa học đã củng cố vững chắc luận điểm của mình bằng một nghiên cứu kéo dài mười năm.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_rhe_17',
    topicId: 'c2_rhetoric_idioms',
    cefrLevel: GermanCefrLevel.c2,
    word: 'prägnant',
    wordType: StudyWordType.adjective,
    grammarForm: 'prägnanter · am prägnantesten',
    phonetic: '/pʁɛɡˈnant/',
    meanings: ['Cô đọng, súc tích và sắc bén'],
    explanation:
        'Cẩn thận False Friend! Trong tiếng Đức "prägnant" KHÔNG có nghĩa là mang thai (schwanger), mà nghĩa là cực kỳ súc tích đắt giá!',
    examples: [
      StudyExampleSentence(
        sentence:
            'Eine prägnante Zusammenfassung spart Entscheidern wertvolle Lesezeit.',
        translation:
            'Một bản tóm tắt súc tích và sắc bén giúp người ra quyết định tiết kiệm thời gian đọc quý giá.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_rhe_18',
    topicId: 'c2_rhetoric_idioms',
    cefrLevel: GermanCefrLevel.c2,
    word: 'eloquent',
    wordType: StudyWordType.adjective,
    grammarForm: 'eloquenter · am eloquentesten',
    phonetic: '/eloˈkvɛnt/',
    meanings: ['Hoạt ngôn', 'Diễn đạt lưu loát và đầy sức thuyết phục'],
    explanation:
        'Thuộc chuẩn C2 Hùng biện. Danh từ: "die Eloquenz".',
    examples: [
      StudyExampleSentence(
        sentence:
            'Dank ihrer eloquenten Argumentation überzeugte sie selbst die skeptischsten Zuhörer im Saal.',
        translation:
            'Nhờ lối lập luận lưu loát đầy thuyết phục, cô đã chinh phục cả những khán giả hoài nghi nhất trong khán phòng.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_rhe_19',
    topicId: 'c2_rhetoric_idioms',
    cefrLevel: GermanCefrLevel.c2,
    word: 'fadenscheinig',
    wordType: StudyWordType.adjective,
    grammarForm: 'fadenscheiniger · am fadenscheinigsten',
    phonetic: '/ˈfaːdn̩ʃaɪ̯nɪç/',
    meanings: ['Gượng gạo, thiếu thuyết phục, dễ bị nhìn thấu (lý do / cái cớ)'],
    explanation:
        'Nghĩa đen: vải sờn rách nhìn xuyên sợi chỉ; nghĩa bóng C2: lý lẽ mỏng manh ngụy biện.',
    examples: [
      StudyExampleSentence(
        sentence:
            'Die fadenscheinige Ausrede für die monatelange Verzögerung stieß auf allgemeine Empörung.',
        translation:
            'Cái cớ gượng gạo cho sự chậm trễ kéo dài nhiều tháng đã vấp phải sự phẫn nộ rộng rãi.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_rhe_20',
    topicId: 'c2_rhetoric_idioms',
    cefrLevel: GermanCefrLevel.c2,
    word: 'mitnichten',
    wordType: StudyWordType.adverb,
    grammarForm: 'Trạng từ phủ định trang trọng',
    phonetic: '/mɪtˈnɪçtn̩/',
    meanings: ['Tuyệt nhiên không hề', 'Hoàn toàn không phải như vậy'],
    explanation:
        'Trạng từ C2 cực sang trọng thay thế cho "überhaupt nicht / keineswegs".',
    examples: [
      StudyExampleSentence(
        sentence:
            'Die Krise ist mitnichten überwunden, auch wenn die Börsenkurse vorübergehend steigen.',
        translation:
            'Cuộc khủng hoảng tuyệt nhiên chưa hề qua đi, ngay cả khi chỉ số chứng khoán tạm thời tăng trở lại.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_rhe_21',
    topicId: 'c2_rhetoric_idioms',
    cefrLevel: GermanCefrLevel.c2,
    word: 'gewissermaßen',
    wordType: StudyWordType.adverb,
    grammarForm: 'Trạng từ hạn định sắc thái',
    phonetic: '/ɡəˈvɪsɐmaːsn̩/',
    meanings: ['Ở một chừng mực nào đó', 'Có thể nói như là'],
    explanation:
        'Trạng từ C2 giúp câu văn học thuật uyển chuyển khi dùng phép ẩn dụ.',
    examples: [
      StudyExampleSentence(
        sentence:
            'Das Betriebssystem bildet gewissermaßen das Nervensystem eines modernen Computers.',
        translation:
            'Hệ điều hành ở một chừng mực nào đó đóng vai trò như hệ thần kinh của một chiếc máy tính hiện đại.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_rhe_22',
    topicId: 'c2_rhetoric_idioms',
    cefrLevel: GermanCefrLevel.c2,
    word: 'nichtsdestoweniger',
    wordType: StudyWordType.adverb,
    grammarForm: 'Liên trạng từ nhượng bộ (vị trí 1 → đảo động từ)',
    phonetic: '/nɪçtsdɛstoˈveːnɪɡɐ/',
    meanings: ['Tuy nhiên / Bất chấp tất cả những điều đó vẫn'],
    explanation:
        'Liên từ C2 cao cấp tương đương "trotzdem / dennoch" trong văn viết học thuật và báo chí lớn.',
    examples: [
      StudyExampleSentence(
        sentence:
            'Der Aufwand war enorm; nichtsdestoweniger hat sich jede einzelne Stunde gelohnt.',
        translation:
            'Công sức bỏ ra vô cùng lớn; tuy nhiên từng giờ một đều hoàn toàn xứng đáng.',
      ),
    ],
  ),

  // ===========================================================================
  // C2 — TƯ DUY PHẢN BIỆN, LUẬT PHÁP & HỌC THUẬT C2 (c2_philosophy_critique) — 22 từ
  // ===========================================================================
  GermanVocabWord(
    id: 'de_c2_phi_01',
    topicId: 'c2_philosophy_critique',
    cefrLevel: GermanCefrLevel.c2,
    word: 'Paradigmenwechsel',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Paradigmenwechsel',
    phonetic: '/paʁaˈdɪɡmənˌvɛksl̩/',
    meanings: ['Bước ngoặt thay đổi hệ hình tư duy'],
    explanation:
        'Thuộc chuẩn C2 Khoa học & Triết học (từ khái niệm của Thomas Kuhn).',
    examples: [
      StudyExampleSentence(
        sentence:
            'Die Entwicklung großer Sprachmodelle markiert einen historischen Paradigmenwechsel in der Mensch-Maschine-Interaktion.',
        translation:
            'Sự ra đời của các mô hình ngôn ngữ lớn đánh dấu một bước ngoặt hệ hình lịch sử trong tương tác người–máy.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_phi_02',
    topicId: 'c2_philosophy_critique',
    cefrLevel: GermanCefrLevel.c2,
    word: 'Plausibilität',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Singular',
    phonetic: '/plaʊ̯zibiliˈtɛːt/',
    meanings: ['Tính hợp lý, sức thuyết phục logic'],
    explanation:
        'Thuộc chuẩn C2. Cụm chuẩn: "eine Plausibilitätsprüfung durchführen" (kiểm tra độ hợp lý).',
    examples: [
      StudyExampleSentence(
        sentence:
            'Vor der Veröffentlichung müssen sämtliche Messwerte auf ihre Plausibilität hin überprüft werden.',
        translation:
            'Trước khi công bố, toàn bộ số đo phải được kiểm tra kỹ về độ hợp lý.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_phi_03',
    topicId: 'c2_philosophy_critique',
    cefrLevel: GermanCefrLevel.c2,
    word: 'Dialektik',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Singular',
    phonetic: '/di̯aˈlɛktɪk/',
    meanings: ['Phép biện chứng', 'Nghệ thuật đối thoại tìm chân lý qua mâu thuẫn'],
    explanation:
        'Thuộc chuẩn C2 Triết học cổ điển Đức (Kant, Hegel).',
    examples: [
      StudyExampleSentence(
        sentence:
            'In der Dialektik entsteht neuer Erkenntnisfortschritt gerade aus der Spannung zwischen These und Antithese.',
        translation:
            'Trong phép biện chứng, bước tiến nhận thức mới nảy sinh chính từ sức căng giữa chính đề và phản đề.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_phi_04',
    topicId: 'c2_philosophy_critique',
    cefrLevel: GermanCefrLevel.c2,
    word: 'Prämisse',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Prämissen',
    phonetic: '/pʁɛˈmɪsə/',
    meanings: ['Tiền đề xuất phát của một lập luận'],
    explanation:
        'Thuộc chuẩn C2 Logic & Học thuật. Cụm: "unter der Prämisse, dass..." (với tiền đề rằng...).',
    examples: [
      StudyExampleSentence(
        sentence:
            'Die gesamte Studie beruht auf der Prämisse, dass die Befragten wahrheitsgemäß geantwortet haben.',
        translation:
            'Toàn bộ nghiên cứu dựa trên tiền đề rằng những người được hỏi đã trả lời trung thực.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_phi_05',
    topicId: 'c2_philosophy_critique',
    cefrLevel: GermanCefrLevel.c2,
    word: 'Ambiguität',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Ambiguitäten',
    phonetic: '/ambiɡuiˈtɛːt/',
    meanings: ['Tính đa nghĩa / Mơ hồ nước đôi'],
    explanation:
        'Thuộc chuẩn C2 Ngôn ngữ học & Tâm lý ("Ambiguitätstoleranz" = khả năng chịu đựng sự không chắc chắn).',
    examples: [
      StudyExampleSentence(
        sentence:
            'In einer komplexen Welt gewinnt Ambiguitätstoleranz als Schlüsselkompetenz für Führungskräfte an Bedeutung.',
        translation:
            'Trong một thế giới phức tạp, năng lực chấp nhận sự bất định ngày càng quan trọng đối với lãnh đạo.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_phi_06',
    topicId: 'c2_philosophy_critique',
    cefrLevel: GermanCefrLevel.c2,
    word: 'Verhältnismäßigkeit',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Singular',
    phonetic: '/fɛɐ̯ˈhɛltnɪsmɛːsɪçkaɪ̯t/',
    meanings: ['Nguyên tắc tương xứng (trong luật hiến pháp & hành chính Đức)'],
    explanation:
        'Từ khóa vàng C2 trong luật pháp Đức (Verhältnismäßigkeitsgrundsatz): biện pháp phải phù hợp, cần thiết và tương xứng.',
    examples: [
      StudyExampleSentence(
        sentence:
            'Das Bundesverfassungsgericht prüft stets die Verhältnismäßigkeit staatlicher Eingriffe in Grundrechte.',
        translation:
            'Tòa án Hiến pháp Liên bang Đức luôn xem xét tính tương xứng của mọi sự can thiệp nhà nước vào quyền cơ bản.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_phi_07',
    topicId: 'c2_philosophy_critique',
    cefrLevel: GermanCefrLevel.c2,
    word: 'Präzedenzfall',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Präzedenzfälle',
    phonetic: '/pʁɛtseˈdɛntsfal/',
    meanings: ['Án lệ', 'Tiền lệ làm chuẩn cho các vụ việc tương lai'],
    explanation:
        'Thuộc chuẩn C2 Luật & Quản trị. Cụm: "einen Präzedenzfall schaffen" (tạo ra tiền lệ).',
    examples: [
      StudyExampleSentence(
        sentence:
            'Dieses wegweisende Urteil zum Urheberrecht bei KI-Bildern könnte einen internationalen Präzedenzfall schaffen.',
        translation:
            'Phán quyết mang tính mở đường này về bản quyền ảnh AI có thể tạo nên một án lệ quốc tế.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_phi_08',
    topicId: 'c2_philosophy_critique',
    cefrLevel: GermanCefrLevel.c2,
    word: 'Rechtsstaatlichkeit',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Singular',
    phonetic: '/ˈʁɛçtsʃtaːtlɪçkaɪ̯t/',
    meanings: ['Nguyên tắc nhà nước pháp quyền'],
    explanation:
        'Thuộc chuẩn C2 Chính trị & Pháp luật châu Âu.',
    examples: [
      StudyExampleSentence(
        sentence:
            'Unabhängige Gerichte bilden das unerschütterliche Fundament der Rechtsstaatlichkeit.',
        translation:
            'Hệ thống tòa án độc lập tạo nên nền móng bất di bất dịch của nhà nước pháp quyền.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_phi_09',
    topicId: 'c2_philosophy_critique',
    cefrLevel: GermanCefrLevel.c2,
    word: 'Befangenheit',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Singular',
    phonetic: '/bəˈfaŋənhaɪ̯t/',
    meanings: ['Sự thiên vị / Xung đột lợi ích làm mất khách quan'],
    explanation:
        'Thuộc chuẩn C2 Luật pháp & Đánh giá khoa học ("wegen Befangenheit ablehnen").',
    examples: [
      StudyExampleSentence(
        sentence:
            'Um jeden Anschein von Befangenheit auszuschließen, legte der Gutachter das Mandat nieder.',
        translation:
            'Để loại trừ mọi nghi ngờ về sự thiên vị, chuyên gia thẩm định đã rút lui khỏi nhiệm vụ.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_phi_10',
    topicId: 'c2_philosophy_critique',
    cefrLevel: GermanCefrLevel.c2,
    word: 'Erkenntnistheorie',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'die Erkenntnistheorien',
    phonetic: '/ɛɐ̯ˈkɛntnɪsteoˌʁiː/',
    meanings: ['Nhận thức luận (Epistemology)'],
    explanation:
        'Thuộc chuẩn C2 Triết học. Nghiên cứu nguồn gốc, giới hạn và độ tin cậy của tri thức.',
    examples: [
      StudyExampleSentence(
        sentence:
            'Die Erkenntnistheorie fragt danach, wie wir sicheres Wissen von bloßer Meinung unterscheiden können.',
        translation:
            'Nhận thức luận đặt câu hỏi làm thế nào chúng ta có thể phân biệt tri thức chắc chắn với ý kiến đơn thuần.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_phi_11',
    topicId: 'c2_philosophy_critique',
    cefrLevel: GermanCefrLevel.c2,
    word: 'Kausalzusammenhang',
    article: GermanArticle.der,
    wordType: StudyWordType.noun,
    grammarForm: 'die Kausalzusammenhänge',
    phonetic: '/kaʊ̯ˈzaːltsuˌzamənhaŋ/',
    meanings: ['Mối liên hệ nhân quả trực tiếp'],
    explanation:
        'Thuộc chuẩn C2 Nghiên cứu thực nghiệm & Tư pháp.',
    examples: [
      StudyExampleSentence(
        sentence:
            'Trotz auffälliger statistischer Parallelen ließ sich bislang kein direkter Kausalzusammenhang nachweisen.',
        translation:
            'Dù có nhiều điểm song song thống kê nổi bật, tới nay vẫn chưa thể chứng minh mối liên hệ nhân quả trực tiếp.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_phi_12',
    topicId: 'c2_philosophy_critique',
    cefrLevel: GermanCefrLevel.c2,
    word: 'Mündigkeit',
    article: GermanArticle.die,
    wordType: StudyWordType.noun,
    grammarForm: 'Singular',
    phonetic: '/ˈmʏndɪçkaɪ̯t/',
    meanings: ['Sự trưởng thành tự chủ về tư duy & trách nhiệm công dân'],
    explanation:
        'Khái niệm kinh điển của triết gia Immanuel Kant ("Aufklärung ist der Ausgang des Menschen aus seiner selbstverschuldeten Unmündigkeit").',
    examples: [
      StudyExampleSentence(
        sentence:
            'Medienkompetenz stärkt die demokratische Mündigkeit junger Menschen im digitalen Zeitalter.',
        translation:
            'Năng lực hiểu biết truyền thông củng cố sự tự chủ dân chủ của giới trẻ trong kỷ nguyên số.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_phi_13',
    topicId: 'c2_philosophy_critique',
    cefrLevel: GermanCefrLevel.c2,
    word: 'abwägen',
    wordType: StudyWordType.verb,
    grammarForm: 'wägt ab · wog ab · hat abgewogen',
    phonetic: '/ˈapvɛːɡn̩/',
    meanings: ['Cân đo đong đếm kỹ lưỡng mọi khía cạnh trước khi quyết định'],
    explanation:
        'Động từ tách C2 rất chuẩn mực; danh từ: "die Abwägung".',
    examples: [
      StudyExampleSentence(
        sentence:
            'Bei ethischen Dilemmata gilt es, Freiheit und Sicherheit äußerst sorgfältig gegeneinander abzuwägen.',
        translation:
            'Trước những tình thế tiến thoái lưỡng nan về đạo đức, cần cân nhắc cực kỳ thận trọng giữa tự do và an ninh.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_phi_14',
    topicId: 'c2_philosophy_critique',
    cefrLevel: GermanCefrLevel.c2,
    word: 'hinterfragen',
    wordType: StudyWordType.verb,
    grammarForm: 'hinterfragt · hinterfragte · hat hinterfragt',
    phonetic: '/hɪntɐˈfʁaːɡn̩/',
    meanings: ['Đặt câu hỏi phản biện sâu sắc (không tin mù quáng)'],
    explanation:
        'Động từ KHÔNG tách cực kỳ phổ biến từ C1–C2.',
    examples: [
      StudyExampleSentence(
        sentence:
            'Kritisches Denken beginnt dort, wo man scheinbar selbstverständliche Gewissheiten mutig hinterfragt.',
        translation:
            'Tư duy phản biện bắt đầu ở nơi ta dũng cảm đặt câu hỏi ngược lại những điều tưởng chừng hiển nhiên.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_phi_15',
    topicId: 'c2_philosophy_critique',
    cefrLevel: GermanCefrLevel.c2,
    word: 'implizieren',
    wordType: StudyWordType.verb,
    grammarForm: 'impliziert · implizierte · hat impliziert',
    phonetic: '/ɪmpliˈtsiːʁən/',
    meanings: ['Hàm ý', 'Bao hàm hệ quả tất yếu bên trong'],
    explanation:
        'Thuộc chuẩn C2 Học thuật. Tính từ: "implizit" (ngầm hiểu) ↔ "explizit" (tường minh).',
    examples: [
      StudyExampleSentence(
        sentence:
            'Jede wissenschaftliche Entscheidung impliziert zugleich bestimmte methodische Annahmen.',
        translation:
            'Mọi quyết định khoa học đồng thời hàm chứa những giả định phương pháp luận nhất định.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_phi_16',
    topicId: 'c2_philosophy_critique',
    cefrLevel: GermanCefrLevel.c2,
    word: 'einräumen',
    wordType: StudyWordType.verb,
    grammarForm: 'räumt ein · räumte ein · hat eingeräumt',
    phonetic: '/ˈaɪ̯nʁɔɪ̯mən/',
    meanings: ['Thừa nhận một điểm yếu/sai sót (hoặc trao quyền cho ai)'],
    explanation:
        'Động từ tách C2 trang trọng hơn "zugeben", cực hay dùng khi phản biện lịch sự.',
    examples: [
      StudyExampleSentence(
        sentence:
            'Die Autoren räumen offen ein, dass die Stichprobe für allgemeingültige Aussagen noch zu klein ist.',
        translation:
            'Các tác giả thẳng thắn thừa nhận rằng cỡ mẫu vẫn còn quá nhỏ cho các kết luận phổ quát.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_phi_17',
    topicId: 'c2_philosophy_critique',
    cefrLevel: GermanCefrLevel.c2,
    word: 'differenziert',
    wordType: StudyWordType.adjective,
    grammarForm: 'differenzierter · am differenziertesten',
    phonetic: '/dɪfəʁɛnˈtsiːɐ̯t/',
    meanings: ['Đa chiều, phân tích tinh tế (không quy chụp trắng đen)'],
    explanation:
        'Từ khóa vàng cho bài viết C2 đạt điểm tối đa!',
    examples: [
      StudyExampleSentence(
        sentence:
            'Anstatt vorschnell zu urteilen, bedarf das Thema einer sachlichen und differenzierten Betrachtung.',
        translation:
            'Thay vì vội vàng phán xét, chủ đề này đòi hỏi một cái nhìn khách quan và đa chiều tinh tế.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_phi_18',
    topicId: 'c2_philosophy_critique',
    cefrLevel: GermanCefrLevel.c2,
    word: 'stichhaltig',
    wordType: StudyWordType.adjective,
    grammarForm: 'stichhaltiger · am stichhaltigsten',
    phonetic: '/ˈʃtɪçhaltɪç/',
    meanings: ['Vững chắc, đứng vững trước phản biện (bằng chứng / luận cứ)'],
    explanation:
        'Thuộc chuẩn C2 Luật & Khoa học ("ein stichhaltiges Argument").',
    examples: [
      StudyExampleSentence(
        sentence:
            'Nur wenn stichhaltige Beweise vorliegen, kann das Gericht eine Verurteilung aussprechen.',
        translation:
            'Chỉ khi có bằng chứng vững chắc, tòa án mới có thể tuyên bản án kết tội.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_phi_19',
    topicId: 'c2_philosophy_critique',
    cefrLevel: GermanCefrLevel.c2,
    word: 'stringent',
    wordType: StudyWordType.adjective,
    grammarForm: 'stringenter · am stringentesten',
    phonetic: '/ʃtʁɪŋˈɡɛnt/',
    meanings: ['Chặt chẽ, nhất quán logic từ đầu tới cuối'],
    explanation:
        'Thuộc chuẩn C2 Luận văn & Phản biện.',
    examples: [
      StudyExampleSentence(
        sentence:
            'Der Gutachter lobte den klaren Aufbau und die stringente Gedankenführung der Dissertation.',
        translation:
            'Hội đồng thẩm định khen ngợi bố cục mạch lạc và mạch lập luận chặt chẽ của bản luận án tiến sĩ.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_phi_20',
    topicId: 'c2_philosophy_critique',
    cefrLevel: GermanCefrLevel.c2,
    word: 'ambivalent',
    wordType: StudyWordType.adjective,
    grammarForm: 'ambivalenter · am ambivalentesten',
    phonetic: '/ambivaˈlɛnt/',
    meanings: ['Mang hai mặt đối lập song song', 'Vừa tích cực vừa tiêu cực'],
    explanation:
        'Thuộc chuẩn C2. Danh từ: "die Ambivalenz".',
    examples: [
      StudyExampleSentence(
        sentence:
            'Der rasante technische Fortschritt bleibt ambivalent: Er schafft Komfort, erzeugt aber auch neue Abhängigkeiten.',
        translation:
            'Tiến bộ công nghệ chóng mặt vẫn mang tính hai mặt: nó tạo ra tiện nghi nhưng cũng sinh ra những sự phụ thuộc mới.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_phi_21',
    topicId: 'c2_philosophy_critique',
    cefrLevel: GermanCefrLevel.c2,
    word: 'ungeachtet',
    wordType: StudyWordType.preposition,
    grammarForm: 'Giới từ đi với Genitiv (đứng trước hoặc sau danh từ)',
    phonetic: '/ˈʊnɡəʔaxtət/',
    meanings: ['Bất chấp, không màng đến (trang trọng hơn trotz)'],
    explanation:
        'Giới từ Genitiv C2 đỉnh cao ("ungeachtet aller Hindernisse" hoặc "aller Hindernisse ungeachtet").',
    examples: [
      StudyExampleSentence(
        sentence:
            'Ungeachtet erheblicher Anfangsschwierigkeiten hielt das Forschungsteam unbeirrt an seinem Ziel fest.',
        translation:
            'Bất chấp những khó khăn đáng kể ban đầu, nhóm nghiên cứu vẫn kiên định không lay chuyển với mục tiêu của mình.',
      ),
    ],
  ),
  GermanVocabWord(
    id: 'de_c2_phi_22',
    topicId: 'c2_philosophy_critique',
    cefrLevel: GermanCefrLevel.c2,
    word: 'insofern',
    wordType: StudyWordType.conjunction,
    grammarForm: 'insofern (als) — Liên từ / Trạng từ giới hạn phạm vi',
    phonetic: '/ɪnˈzoːfɛʁn/',
    meanings: ['Xét trên phương diện đó', 'Trong chừng mực mà'],
    explanation:
        'Từ nối C2 tinh tế giúp giới hạn độ chính xác của nhận định học thuật.',
    examples: [
      StudyExampleSentence(
        sentence:
            'Die Kritik ist insofern berechtigt, als wichtige Langzeitfolgen bislang kaum untersucht wurden.',
        translation:
            'Lời phê bình là có cơ sở xét trên phương diện rằng các hệ quả dài hạn quan trọng tới nay hầu như chưa được khảo sát.',
      ),
    ],
  ),
];
