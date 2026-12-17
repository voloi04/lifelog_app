import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';

class _GuideSectionSpec {
  const _GuideSectionSpec({
    required this.icon,
    required this.color,
    required this.title,
    required this.summary,
    required this.howToUse,
    required this.dailyExamples,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String summary;
  final List<String> howToUse;
  final List<String> dailyExamples;
}

const List<_GuideSectionSpec> _kLifeLogGuideSections = <_GuideSectionSpec>[
  _GuideSectionSpec(
    icon: Icons.military_tech_rounded,
    color: Color(0xFF7C3AED),
    title: '1. Cấp độ RPG, Huy hiệu Ẩn, Streak & Khiên băng',
    summary: 'Tự động tích XP từ 8 nguồn kỷ luật (gồm cả Học Tiếng Đức), 44 huy hiệu sưu tầm & Khiên băng cứu chuỗi.',
    howToUse: [
      'Mỗi khi bạn tick Việc cần làm (+10 XP), bấm +1 Hoạt động (+8 XP), hoàn thành Ma Trận (+15 XP), cập nhật Chỉ số (+5 XP), viết Nhật ký (+12 XP), luyện Tiếng Đức (+10 XP/phiên, tối đa 3 phiên/ngày), đăng Khoảnh khắc (+20 XP) hoặc chinh phục Mục tiêu (+50 XP), điểm XP & Cấp độ sẽ tăng tức thì.',
      'Bảo toàn XP vĩnh viễn khi xóa: Khi bạn xóa các mục tiêu, việc cần làm, nhật ký, hoạt động hay khoảnh khắc đã kiếm XP, app tự động bảo lưu toàn bộ XP đã đạt vào quỹ tài khoản — Cấp độ chỉ tăng chứ không bao giờ bị tụt về cấp thấp hơn (trừ khi bạn chủ động chọn Đặt lại toàn bộ dữ liệu).',
      'Có 100 Cấp độ chia thành 8 Bậc Danh hiệu (từ Tân binh Khởi hành tới Huyền thoại Kỷ luật màu Tím Hoàng Gia ở LV.90 và Đấng Sáng Tạo Kỷ Nguyên ở LV.100). Chạm vào khung Level để xem trọn bộ 8 bậc.',
      'Kho 44 Huy hiệu (10 Huy hiệu Ẩn hiếm): Bấm biểu tượng Ổ khóa cạnh thẻ Level để khám phá cách mở khóa và gắn 1 huy hiệu đã sở hữu lên khung Level kèm hiệu ứng tia sáng & sao lấp lánh.',
      'Khiên băng bảo vệ & Lịch Streak kiểu Duolingo: Cứ đạt mỗi 7 ngày liên tiếp hoạt động, app tự tặng +1 Khiên băng (giữ tối đa 2 khiên) để tự cứu 1 ngày lỡ quên. Chạm trực tiếp vào biểu tượng ngọn lửa / hàng Streak trên thẻ Level để mở Lịch Streak chi tiết theo tháng: xem rõ chuỗi Streak liên tục, tổng Ngày hoạt động trong tháng, ngày đóng băng (Khiên băng), ngày bỏ lỡ và chạm từng ngày để xem trạng thái.',
      'Mỗi khi lên Cấp, mở khóa Bậc mới hoặc chạm mốc Streak (3, 7, 14, 30, 60, 100, 365 ngày), màn hình ăn mừng pháo giấy sẽ hiện ra cho bạn lưu ảnh khoe bạn bè.',
    ],
    dailyExamples: [
      'Chỉ cần hoàn thành 1 việc nhỏ hoặc viết 1 dòng nhật ký mỗi ngày là ngọn lửa Streak đã được thắp sáng!',
    ],
  ),
  _GuideSectionSpec(
    icon: Icons.wb_sunny_rounded,
    color: AppTheme.aquaSplashDeep,
    title: '2. Trang Tổng quan, Nghi thức 30s & Ngày này năm xưa',
    summary: 'Trung tâm thao tác nhanh đầu ngày, trong ngày và khép ngày.',
    howToUse: [
      'Nghi thức 30 giây: Buổi sáng (khi chưa có việc nào) gợi ý bạn nhập 1 ưu tiên số 1; buổi tối từ 17:00 (khi chưa viết nhật ký) gợi ý chạm nhanh 1 biểu tượng cảm xúc & ghi 1 câu khép ngày.',
      'Kho Câu truyền cảm hứng: Tự động xoay vòng 1 câu mỗi ngày cho đến hết trọn bộ kho rồi mới lặp lại chu kỳ mới (không lặp liền ngày hôm trước). Nút loa đọc giọng nói tiếng Việt đặt gọn ở góc trên kế bên nhãn Hệ thống/Cá nhân (nghe rõ cả ở chế độ Rung), ngôi sao đánh dấu yêu thích nằm ở hàng dưới (lọc Tất cả / Đánh sao), hỗ trợ tìm kiếm chính xác theo cụm từ, chạm biểu tượng con mắt để xem/sửa giải thích và xóa 2 lần vào mục Khôi phục.',
      'Thói quen lặp tự động (Recurring Todos): Khi thêm Việc cần làm, bạn có thể đặt lặp Mỗi ngày / Thứ 2–6 / Cuối tuần / Hằng tuần / Hằng tháng để app tự sinh việc vào đúng ngày.',
      'Chuyển việc chưa xong hôm qua: Nếu hôm qua còn việc chưa tick, 1 thanh gợi ý sẽ hiện ngay trong thẻ Việc cần làm để bạn bấm 1 chạm chuyển sang hôm nay.',
      'Ngày này năm xưa: Tự khơi gợi lại Nhật ký hoặc Khoảnh khắc của đúng ngày này các năm trước (hoặc 1 tháng trước) để bạn nhìn lại hành trình trưởng thành.',
      'Hoạt động (+1) & Chống spam: Bấm nút +1 để ghi nhận thói quen tức thì; chạm vào tên hoạt động để xem thống kê Tuần / Tháng / Năm / Tổng & lịch sử từng lần. App tích hợp chống spam: giãn cách 60 giây giữa 2 lần +1 cùng hoạt động, tối đa 10 lần/ngày/hoạt động và trần cộng XP là 3 lần/hoạt động/ngày (tối đa 12 lần hoạt động/ngày toàn app; các lần thêm vẫn được đếm lịch sử bình thường).',
      'Đếm ngày: Theo dõi số ngày đã sống, ngày yêu nhau, hoặc đếm ngược tới kỳ thi / chuyến đi quan trọng.',
    ],
    dailyExamples: [
      'Việc cần làm: "Nộp báo cáo trước 16h", "Gọi điện cho gia đình", "Đọc 15 trang sách".',
      'Hoạt động (+1): Uống đủ 2L nước, Tập gym/chạy bộ, Học tiếng Anh 30 phút, Ngủ trước 23h.',
    ],
  ),
  _GuideSectionSpec(
    icon: Icons.grid_view_rounded,
    color: AppTheme.accentCoral,
    title: '3. Ma Trận Eisenhower (Q1 – Q4)',
    summary: 'Phân loại việc theo độ Quan trọng & Khẩn cấp kèm hẹn giờ nhắc.',
    howToUse: [
      'Q1 (Làm ngay): Việc vừa gấp vừa quan trọng (deadline hôm nay, việc không thể trì hoãn).',
      'Q2 (Lên lịch): Việc quan trọng dài hạn (học kỹ năng, sức khỏe, dự án cá nhân) — nơi quyết định bước nhảy vọt của bạn.',
      'Q3 (Ủy quyền / Xử lý nhanh): Việc gấp nhưng ít giá trị cốt lõi.',
      'Q4 (Loại bỏ / Giải trí sau): Việc không gấp cũng không quan trọng.',
      'Bạn có thể đặt hạn ngày + giờ cụ thể và nhập số phút nhắc trước tùy ý (VD: 15 phút, 45 phút) để máy tự báo kể cả khi đã tắt app.',
      'Gia hạn & thu gọn gọn gàng: Khi việc sắp hạn hoặc quá hạn, bấm nút Gia hạn để dời nhanh +1 / +2 / +3 / +7 / +14 / +30 ngày, nhập số ngày bất kỳ hoặc chọn ngày giờ mới (giữ nguyên giờ gốc khi quá hạn). Các ô có trên 4 mục tự thu gọn kèm nút Xem thêm.',
    ],
    dailyExamples: [
      'Q1: Nộp hồ sơ trước 17:00 thứ Sáu (nhắc trước 60 phút).',
      'Q2: Ôn thi TOEIC 4 buổi/tuần, khám sức khỏe định kỳ.',
    ],
  ),
  _GuideSectionSpec(
    icon: Icons.menu_book_rounded,
    color: AppTheme.accentLavender,
    title: '4. Nhật ký Cảm xúc, Ghi chú Vĩnh viễn, Thư Tương lai & Mục tiêu',
    summary: 'Lưu giữ nội tâm, kho kiến thức dài hạn và ước mơ cuộc đời.',
    howToUse: [
      'Nhật ký mỗi ngày & Chỉnh sửa: Chọn 1 trong 10 biểu tượng cảm xúc, định dạng văn bản WYSIWYG trực tiếp kiểu Word (thấy ngay kết quả không hiện ký tự lạ: H1/H2, In đậm, In nghiêng, Gạch chân, Gạch ngang, 20 Màu chữ chọn nhanh + bộ chọn 16 triệu màu, 3 kiểu danh sách • / ◦ / 1., Trích dẫn) rồi viết tới 15.000 ký tự/dòng. Chạm dòng nhật ký để xem đồng bộ màu tím Nhật ký và bấm "Chỉnh sửa" bất cứ lúc nào.',
      'Ghi chú Vĩnh viễn: Chia theo từng Phần/Thư mục riêng (phần mới tạo tự hiện lên đầu, giữ & kéo đổi vị trí cả Phần mặc định lẫn Phần tùy chỉnh với tốc độ cuộn đầm tay, tên phần dài tự rút gọn "..."; dễ dàng đổi Phần ngay khi chỉnh sửa), hỗ trợ tìm kiếm theo cụm chính xác, sắp xếp (Mới cập nhật / Cũ nhất / Tên A → Z / Sao ưu tiên), đánh dấu sao & lọc (Tất cả / Đánh sao / Ảnh-Video / Có bổ sung / Mọi phần). Định dạng WYSIWYG áp dụng cho mọi ô nhập kể cả Tiêu đề, Nội dung chính (20.000 ký tự) & ô Nội dung bổ sung tùy chọn (10.000 ký tự), kèm ảnh/video gốc 100% HD lưu trên máy.',
      'Thư gửi Tương lai: Trình soạn thảo WYSIWYG trực tiếp cho cả Tiêu đề & Nội dung bức thư (tới 20.000 ký tự), chọn ngày mở để niêm phong kín đáo; ảnh & video đính kèm gốc 100% HD lưu riêng tư trên Cloud Firestore (binary Blob tối ưu kèm cache trên máy) để đổi máy vẫn giữ trọn. Tới đúng 08:00 ngày hẹn app báo mở thư trong Hộp thư trên thanh tiêu đề; khi xóa ảnh/xóa thư sẽ tự xóa hẳn cả trên Cloud.',
      'Mục tiêu: Chia thành Trong năm, 1–3 năm, Cả đời hoặc các Phần tùy chỉnh (phần mới tạo hiện đầu, giữ & kéo đổi vị trí cả 4 phần mặc định lẫn phần tùy chỉnh, tên dài tự rút gọn "..."), kèm thanh Tìm kiếm cụm chính xác, Sắp xếp (Mặc định: chưa xong viết trước hiện trước, mục đã xong ưu tiên xuống dưới cùng / Mới nhất / Sao ưu tiên / Tiến độ cao / Tên A → Z), Đánh dấu sao, Lọc (Tất cả / Đánh sao / Đang làm / Đã xong / Có lộ trình) và Checklist chặng tự tính % tiến độ.',
    ],
    dailyExamples: [
      'Nhật ký: "Hôm nay chốt được hợp đồng mới, hơi mệt nhưng cực kỳ tự hào. Tối ăn cơm nhà rất ấm áp." (chọn cảm xúc Tự hào hoặc Biết ơn).',
      'Ghi chú Vĩnh viễn: Mục "Học Tiếng Anh" lưu từ vựng hay; mục "Tài chính" lưu quy tắc chia lương 50/30/20; mục "Sách hay" lưu trích dẫn tâm đắc.',
      'Thư tương lai: Viết gửi bản thân đúng ngày sinh nhật năm sau hoặc tròn 1 năm nữa kể lại điều mình đang mong ước.',
    ],
  ),
  _GuideSectionSpec(
    icon: Icons.school_rounded,
    color: Color(0xFFDC2626),
    title: '5. Trang Học tập — Tiếng Đức Chuyên Nghiệp (A1 → C2)',
    summary:
        'Phong cách Quốc kỳ Đức Schwarz · Rot · Gold với 46 chủ đề · 1.020+ từ vựng (ưu tiên Đời sống & Công nghệ), thêm thủ công, 6 chế độ chơi & 27 bài Ngữ pháp.',
    howToUse: [
      'Từ vựng chuẩn Goethe A1 → C2 (46 chủ đề · 1.020 từ sẵn + Thêm thủ công): Học ngay đủ 6 trình độ (A1: 318 · A2: 276 · B1: 124 · B2: 140 · C1: 96 · C2: 66) gồm 6 chuyên đề Đời sống A1–A2 mới & 5 chuyên đề Công nghệ / Lập trình / AI / Bảo mật / Lượng tử. Bấm "Thêm chủ đề" hoặc "Thêm từ & ví dụ" để tự bổ sung từ vựng kèm nhiều nghĩa & không giới hạn câu ví dụ có nút nghe thử de-DE.',
      'Sắp xếp & Lọc chuyên sâu cho cả Từ vựng lẫn Ngữ pháp: Sắp xếp 6 kiểu (Giáo trình A1 → C2, Chữ cái A → Z / Z → A, Trình độ C2 → A1, Ưu tiên Cần ôn SRS, Ưu tiên Đánh sao) kết hợp 14 bộ lọc & tìm kiếm theo cụm chính xác.',
      'Đấu trường 6 chế độ Chơi & 8 Phạm vi ôn tập + Vòng xoay độc lập: (1) Săn mạo từ der/die/das (tự bù đủ 15 câu cùng trình độ), (2) Điền từ vào câu (4 đáp án hoặc Tự gõ kèm phím ä ö ü ß), (3) Ghép cặp tốc độ, (4) Flashcard 3D (có nút Giữ nguyên trạng thái), (5) Xem nghĩa gõ chữ Đức và (6) Trắc nghiệm + Chế độ Nghe. Trạng thái Đã thuộc & Cần ôn luôn giữ nguyên khi chơi (chỉ đổi khi bạn tự thao tác); mỗi chế độ tính vòng không lặp riêng và tự mở vòng mới khi hoàn thành hết phạm vi.',
      '27 bài Ngữ pháp Tiếng Đức A1 → C2 (162 câu hỏi logic không lộ đáp án): Mỗi bài có đủ 6 câu bài tập chấm điểm ngay kèm bảng chia trực quan & ví dụ phát âm.',
      'Thưởng XP & Streak: Hoàn thành phiên luyện đạt ngưỡng mục tự cộng +10 XP (tối đa 3 phiên XP/ngày chống spam) & tính Streak hằng ngày.',
    ],
    dailyExamples: [
      'Mỗi ngày chọn 1 chủ đề Công nghệ hoặc Đời sống (A1–C2), bấm "Thêm từ & ví dụ" để lưu thêm các câu ghép bạn vừa gặp, chơi 1 ván Săn mạo từ / Ghép cặp rồi làm 1 bài Ngữ pháp 5 phút.',
    ],
  ),
  _GuideSectionSpec(
    icon: Icons.photo_library_rounded,
    color: AppTheme.cutePinkDeep,
    title: '6. Khoảnh khắc (Nhật ký Ảnh & Video HD)',
    summary: 'Album kỷ niệm riêng tư lưu 100% HD ngay trên thiết bị.',
    howToUse: [
      'Bấm "Đăng mới" để chọn tối đa 10 ảnh/video cho một kỷ niệm kèm ngày giờ và câu chuyện ngắn.',
      'Chuyển đổi nhanh giữa chế độ Bình thường (lướt dọc như nhật ký ảnh) và Ô lưới (3 / 4 / 5 ô ngang).',
      'Dùng hàng lọc theo Năm (2026, 2027...) hoặc nút "Tìm" ngay đầu trang để tìm lại kỷ niệm cũ trong tích tắc.',
    ],
    dailyExamples: [
      'Bữa ăn ngon tự nấu, một buổi chiều hoàng hôn đẹp, chuyến du lịch với bạn bè, tờ giấy khen, hay góc bàn làm việc ngày hôm đó.',
    ],
  ),
  _GuideSectionSpec(
    icon: Icons.monitor_weight_rounded,
    color: AppTheme.accentTeal,
    title: '7. Hồ sơ Chỉ số & Lịch LifeLog',
    summary: 'Theo dõi đường cong Sức khỏe / Tài chính & Lịch Âm–Dương VN.',
    howToUse: [
      'Hồ sơ Chỉ số: Tạo chỉ số như Cân nặng (kg), Chiều cao (cm hoặc m -> tự tính BMI), Quỹ tiết kiệm (VND), Thời gian ngủ (giờ)... rồi cập nhật định kỳ để xem biểu đồ biến thiên.',
      'Lịch LifeLog: Hiển thị song song Dương lịch & Âm lịch Việt Nam (1900–2100+) cùng đầy đủ ngày lễ Việt Nam & Quốc tế; gắn dấu sao các ngày đặc biệt và tự thu gọn gọn gàng khi 1 ngày có trên 3 mục.',
    ],
    dailyExamples: [
      'Mỗi Chủ nhật cập nhật Cân nặng + Quỹ tiết kiệm; đánh dấu sinh nhật người thân với chế độ "Lặp lại hằng năm" trên Lịch.',
    ],
  ),
  _GuideSectionSpec(
    icon: Icons.people_rounded,
    color: Color(0xFF6366F1),
    title: '8. Bạn bè & Nhóm Thử thách Kỷ luật',
    summary: 'Đồng hành cùng bạn bè, gửi thư hẹn ngày & check-in nhóm.',
    howToUse: [
      'Tìm kết bạn bằng @username hoặc kết nối nhanh ở mục Đề xuất kết bạn. Danh sách bạn bè hiển thị trực tiếp Level, khung bậc danh hiệu, chuỗi Streak và ảnh đại diện mới nhất.',
      'Tạo Nhóm Thử thách Kỷ luật (VD: Chạy bộ 30 ngày) để cả nhóm cùng bấm Check-in mỗi ngày và gửi minh chứng ảnh/video gốc 100% HD.',
      'Gửi Thư hẹn ngày mở kèm ảnh/video gốc 100% HD hoặc Gợi ý Hoạt động để bạn bè thêm vào danh sách chỉ với 1 chạm. Mọi ảnh/video chia sẻ đều tối ưu bằng binary Blob (giảm ~25% dung lượng Firestore so với base64 mà không giảm nét) và tự động xóa hẳn trên Cloud khi cả 2 bên xóa thư, khi gỡ minh chứng hoặc khi xóa nhóm.',
    ],
    dailyExamples: [
      'Rủ 2–3 người bạn thân lập nhóm "Đọc sách 21 ngày" hoặc "Đi ngủ trước 23h" để tạo động lực cùng nhau.',
    ],
  ),
  _GuideSectionSpec(
    icon: Icons.bar_chart_rounded,
    color: AppTheme.accentEmerald,
    title: '9. Thống kê All, Lịch nhiệt Cảm xúc & LifeLog Wrapped',
    summary: 'Nhìn lại bức tranh tổng thể theo tháng, năm & xuất thẻ khoe đẹp.',
    howToUse: [
      'Lịch nhiệt Cảm xúc (30 ngày): Mỗi ô đại diện cho 1 ngày trong 30 ngày qua. Nếu ngày đó bạn viết nhiều dòng nhật ký với cảm xúc khác nhau, ô ngày sẽ tự hiển thị cảm xúc xuất hiện NHIỀU NHẤT trong ngày đó (chạm vào ô để xem chi tiết phân bố cảm xúc).',
      'LifeLog Wrapped: Chạm thẻ "LifeLog Wrapped" ở đầu trang Thống kê để xem tổng kết theo Tháng hoặc Cả Năm với 2 giao diện Sáng / Tối kèm hiệu ứng ánh sáng, rồi bấm "Lưu ảnh Wrapped" hoặc "Chia sẻ".',
    ],
    dailyExamples: [
      'Cuối mỗi tháng mở LifeLog Wrapped xem lại Tổng ngày hoạt động (khớp đủ 8 nguồn dữ liệu với Thống kê), hoạt động chăm chỉ nhất và cảm xúc chủ đạo của tháng đó!',
    ],
  ),
  _GuideSectionSpec(
    icon: Icons.settings_rounded,
    color: AppTheme.primaryDeep,
    title: '10. Tìm kiếm nhanh, Giờ nhắc, Khóa PIN & Sao lưu JSON',
    summary: 'Tìm mọi dữ liệu trong 1 giây & bảo vệ trọn vẹn ký ức khi đổi máy.',
    howToUse: [
      'Kính lúp trên thanh tiêu đề & toàn bộ ô tìm kiếm: Tìm kiếm chính xác theo đúng cụm từ liên tiếp người dùng nhập (có dấu khớp đúng có dấu, không dấu khớp đúng cụm không dấu) xuyên suốt Nhật ký, Ghi chú, Tiếng Đức (1.020+ từ A1–C2 kèm bản Admin đã tùy chỉnh, từ tự tạo & 27+ bài Ngữ pháp), Kho câu nói, Khoảnh khắc, Việc làm, Ma trận, Mục tiêu & Lịch.',
      'Cài đặt → Giờ nhắc & Âm thanh: Chỉnh riêng giờ nhắc Việc cần làm và giờ nhắc giữ chuỗi Streak; bật/tắt âm thanh ting/bụp (phát qua kênh Media nên chế độ Rung vẫn nghe rõ bình thường, chỉ tự im khi máy ở chế độ Im lặng hoàn toàn).',
      'Khóa ứng dụng: Đặt mã PIN 4 số + mở khóa Vân tay để bảo vệ nhật ký & thư riêng tư.',
      '7 Font chữ offline & Cỡ chữ: Mặc định dùng Quicksand bo tròn dễ chịu; tùy chỉnh sang 6 font khác (có JetBrains Mono, Nunito Sans, Plus Jakarta Sans, Lora, Lexend, Be Vietnam Pro) và phóng to/thu nhỏ kích thước chữ (80% – 120%) trong Cài đặt.',
      'Phân tách lưu trữ HD (Máy vs Cloud): Nội dung chỉ của riêng bạn (Khoảnh khắc, ảnh/video Ghi chú vĩnh viễn, Avatar gốc HD) lưu trực tiếp 100% trên bộ nhớ điện thoại. Riêng ảnh/video Thư gửi Tương lai và dữ liệu có liên kết nhau (Thư bạn bè, Minh chứng nhóm kỷ luật, Thư Admin, Avatar công khai cho bạn bè) được lưu tối ưu dạng nhị phân Blob (giữ nguyên gốc HD, tự dọn trên Cloud khi xóa).',
      'Sao lưu JSON & Theo dõi dung lượng Cloud: Xuất toàn bộ dữ liệu (gồm cả Chủ đề & Từ vựng Tiếng Đức tự tạo, quỹ XP bảo lưu) + ảnh gốc HD (Khoảnh khắc, Ghi chú & Thư) ra 1 file .json lưu thẳng vào Downloads/LifeLog; app hiển thị thanh dung lượng Cloud ước tính (MB / 1.024 MB) trong Cài đặt & Kho Media và nhắc nhẹ sao lưu mỗi 30 ngày (có nút tạm ẩn 7 ngày).',
    ],
    dailyExamples: [
      'Mỗi tháng xuất 1 file sao lưu JSON vào Downloads/LifeLog rồi tải lên Google Drive để yên tâm tuyệt đối khi đổi điện thoại.',
    ],
  ),
  _GuideSectionSpec(
    icon: Icons.admin_panel_settings_rounded,
    color: Color(0xFFDC2626),
    title: '11. Studio CMS Tự chủ (Admin) & Thống kê Học tập (v1.5.0)',
    summary: 'Tự sửa toàn bộ giáo trình Tiếng Đức, thêm ví dụ, nhập JSON & chỉnh XP toàn app không cần sửa code.',
    howToUse: [
      'Admin sửa trực tiếp mọi Từ vựng & Ví dụ: Mở bất kỳ từ nào trong 1.020+ từ có sẵn → bấm bút chì hoặc nút "+ Thêm ví dụ" để chỉnh nghĩa, giải thích, thêm nhiều câu ghép mới hoặc ẩn/khôi phục bản gốc.',
      'Tìm & Sắp xếp nhanh Chủ đề: Bấm thanh "Tìm nhanh chủ đề" phía trên danh sách chủ đề để tìm theo tiếng Việt/Đức hoặc nhảy 1 chạm; hỗ trợ sắp xếp theo giáo trình, A→Z, nhiều từ nhất hoặc tiến độ thuộc.',
      'Studio CMS 5 tab & Nhập/Xuất JSON: Trong trang Admin (hoặc nút cấu hình trên trang Học Tiếng Đức), quản lý tập trung Luật 6 Game, 1.020+ Từ vựng, 46+ Chủ đề, 27+ Bài Ngữ pháp (tạo thêm Bài 28+), Bộ câu hỏi thử thách & Sao chép/Dán JSON hàng loạt.',
      'Quy tắc Hệ thống Toàn App: Admin tự chỉnh điểm XP của cả 8 nguồn kỷ luật, nhịp tặng Khiên băng, chu kỳ nhắc sao lưu JSON, email liên hệ & khẩu hiệu ngay trong trang Admin.',
      'Thống kê All mở rộng: Chuyển đổi biểu đồ 12 tháng giữa "Hoạt động (+1)" và "Toàn app (8 nguồn)" kèm chi tiết từng tháng khi chạm, xem tiến độ Học Tiếng Đức A1–C2 (kỷ lục 6 game) & biểu đồ Nhịp điệu Tuần (T2–CN).',
    ],
    dailyExamples: [
      'Gặp 1 từ tiếng Đức hay cần ghi thêm câu ví dụ đời thực → mở từ đó bấm "+ Thêm ví dụ", lưu ngay lập tức.',
      'Chạm vào biểu tượng (?) cạnh dòng Trạng thái ghi nhớ trong chi tiết từ để xem bảng giải thích 4 trạng thái & 6 cấp độ (0 → 5).',
    ],
  ),
];

/// Mở hộp thoại Hướng dẫn sử dụng chi tiết từng chức năng của LifeLog ngay trong Cài đặt.
Future<void> showAppGuideSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => const _AppGuideSheetBody(),
  );
}

class _AppGuideSheetBody extends StatefulWidget {
  const _AppGuideSheetBody();

  @override
  State<_AppGuideSheetBody> createState() => _AppGuideSheetBodyState();
}

class _AppGuideSheetBodyState extends State<_AppGuideSheetBody> {
  final Set<int> _expanded = <int>{0, 3}; // Mở sẵn mục RPG & Nhật ký/Ghi chú

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.90,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 10),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 12, 10),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.aquaSplash.withValues(
                      alpha: isDark ? 0.24 : 0.28,
                    ),
                  ),
                  child: const Icon(
                    Icons.help_outline_rounded,
                    size: 21,
                    color: AppTheme.aquaSplashDeep,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Hướng dẫn dùng LifeLog v1.5.0',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        'Chạm từng mục để xem cách dùng & ví dụ đời thường',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: Colors.grey.shade500,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    setState(() {
                      if (_expanded.length == _kLifeLogGuideSections.length) {
                        _expanded.clear();
                      } else {
                        _expanded.addAll(
                          List.generate(_kLifeLogGuideSections.length, (i) => i),
                        );
                      }
                    });
                  },
                  child: Text(
                    _expanded.length == _kLifeLogGuideSections.length
                        ? 'Thu gọn'
                        : 'Mở hết',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.aquaSplashDeep,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.close_rounded, size: 21),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              itemCount: _kLifeLogGuideSections.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (ctx, idx) {
                final sec = _kLifeLogGuideSections[idx];
                final isOpen = _expanded.contains(idx);
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppTheme.darkSubtleSurface
                        : AppTheme.lightSubtleSurface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isOpen
                          ? sec.color.withValues(alpha: 0.48)
                          : (isDark
                              ? AppTheme.darkBorder
                              : AppTheme.lightBorder),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() {
                            if (isOpen) {
                              _expanded.remove(idx);
                            } else {
                              _expanded.add(idx);
                            }
                          });
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(13),
                          child: Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: sec.color.withValues(
                                    alpha: isDark ? 0.22 : 0.14,
                                  ),
                                ),
                                child: Icon(
                                  sec.icon,
                                  size: 19,
                                  color: sec.color,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      sec.title,
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      sec.summary,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: Colors.grey.shade500,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                isOpen
                                    ? Icons.keyboard_arrow_up_rounded
                                    : Icons.keyboard_arrow_down_rounded,
                                size: 20,
                                color: sec.color,
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (isOpen) ...[
                        Divider(
                          height: 1,
                          color: sec.color.withValues(alpha: 0.18),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(14, 10, 14, 13),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (final step in sec.howToUse)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 7),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '• ',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w900,
                                          color: sec.color,
                                        ),
                                      ),
                                      Expanded(
                                        child: Text(
                                          step,
                                          style: TextStyle(
                                            fontSize: 12.2,
                                            height: 1.45,
                                            color: isDark
                                                ? Colors.grey.shade200
                                                : const Color(0xFF334155),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              if (sec.dailyExamples.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: sec.color.withValues(
                                      alpha: isDark ? 0.14 : 0.08,
                                    ),
                                    borderRadius: BorderRadius.circular(13),
                                    border: Border.all(
                                      color: sec.color.withValues(alpha: 0.28),
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Gợi ý áp dụng hằng ngày:',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w800,
                                          color: sec.color,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      for (final ex in sec.dailyExamples)
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(bottom: 3),
                                          child: Text(
                                            '— $ex',
                                            style: TextStyle(
                                              fontSize: 11.8,
                                              height: 1.4,
                                              fontWeight: FontWeight.w600,
                                              color: isDark
                                                  ? Colors.grey.shade200
                                                  : const Color(0xFF1E293B),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
