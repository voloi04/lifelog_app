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
    summary: 'Tự động tích XP từ 7 nguồn kỷ luật, 44 huy hiệu sưu tầm & Khiên băng cứu chuỗi.',
    howToUse: [
      'Mỗi khi bạn tick Việc cần làm (+10 XP), bấm +1 Hoạt động (+8 XP), hoàn thành Ma Trận (+15 XP), cập nhật Chỉ số (+5 XP), viết Nhật ký (+12 XP), đăng Khoảnh khắc (+20 XP) hoặc chinh phục Mục tiêu (+50 XP), điểm XP & Cấp độ sẽ tăng tức thì (Admin có thể tùy chỉnh lại mức XP từng nguồn).',
      'Quy tắc trừ & bảo lưu XP công bằng: Nếu bạn hủy/bỏ tick hoàn thành hoặc xóa Nhật ký, lượt Hoạt động (+1), mốc Chỉ số hay Khoảnh khắc thì điểm XP tương ứng sẽ bị trừ lại. Riêng Nhiệm vụ hằng ngày, Mục tiêu Ma trận và Mục tiêu cuộc đời: nếu đã đánh dấu hoàn thành rồi xóa đi để dọn gọn danh sách thì vẫn giữ nguyên XP đã đạt.',
      'Có 100 Cấp độ chia thành 8 Bậc Danh hiệu (từ Tân binh Khởi hành tới Huyền thoại Kỷ luật màu Tím Hoàng Gia ở LV.90 và Đấng Sáng Tạo Kỷ Nguyên ở LV.100). Chạm vào khung Level để xem trọn bộ 8 bậc.',
      'Kho 44 Huy hiệu (10 Huy hiệu Ẩn hiếm): Bấm biểu tượng Ổ khóa cạnh thẻ Level để khám phá cách mở khóa và gắn 1 huy hiệu đã sở hữu lên khung Level kèm hiệu ứng tia sáng & sao lấp lánh.',
      'Khiên băng bảo vệ & Lịch Streak kiểu Duolingo: Cứ đạt mỗi 7 ngày liên tiếp hoạt động, app tự tặng +1 Khiên băng (giữ tối đa 2 khiên) để tự cứu 1 ngày lỡ quên. Chạm trực tiếp vào biểu tượng ngọn lửa / hàng Streak trên thẻ Level để mở Lịch Streak chi tiết theo tháng: xem rõ chuỗi Streak liên tục (biểu tượng ngọn lửa cam–vàng), tổng Ngày hoạt động trong tháng, ngày đóng băng (Khiên băng), ngày bỏ lỡ và chạm từng ngày để xem trạng thái.',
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
      'Ghi chú Vĩnh viễn: Chia theo từng Phần/Thư mục riêng (tạo mới hiện đầu, giữ & kéo đổi vị trí cả Phần mặc định lẫn Phần tùy chỉnh). Dùng biểu tượng con mắt trên thanh tiêu đề để Ẩn/Hiện từng phần khỏi chế độ "Mọi phần" (chỉ thấy khi ấn trực tiếp vào phần), hỗ trợ bật tự do dấu tick hoàn thành (Done) trong cửa sổ Chi tiết khi cần, tìm kiếm cụm chính xác, sắp xếp, đánh dấu sao, lọc (Tất cả / Đánh sao / Mọi phần / Tick Done / Ảnh-Video / Có bổ sung), trình định dạng WYSIWYG (20.000 ký tự + ô Bổ sung 10.000 ký tự) và ảnh/video gốc 100% HD lưu trên máy.',
      'Thư gửi Tương lai: Trình soạn thảo WYSIWYG trực tiếp cho cả Tiêu đề & Nội dung bức thư (tới 20.000 ký tự), chọn ngày mở để niêm phong kín đáo; ảnh & video đính kèm gốc 100% HD lưu riêng tư trên Cloud Firestore (binary Blob tối ưu kèm cache trên máy) để đổi máy vẫn giữ trọn. Tới đúng 08:00 ngày hẹn app báo mở thư trong Hộp thư trên thanh tiêu đề; khi xóa ảnh/xóa thư sẽ tự xóa hẳn cả trên Cloud.',
      'Mục tiêu: Chia thành Trong năm, 1–3 năm, Cả đời hoặc các Phần tùy chỉnh (phần mới tạo hiện đầu, giữ & kéo đổi vị trí cả 4 phần mặc định lẫn phần tùy chỉnh, tên dài tự rút gọn "..."). Hỗ trợ Tìm kiếm cụm chính xác, Sắp xếp (Mặc định: chưa xong viết trước hiện trước, mục đã xong ưu tiên xuống dưới cùng / Mới nhất / Sao ưu tiên / Tiến độ cao / Tên A → Z), Đánh dấu sao, Lọc và Checklist chặng tự tính % tiến độ.',
    ],
    dailyExamples: [
      'Nhật ký: "Hôm nay chốt được hợp đồng mới, hơi mệt nhưng cực kỳ tự hào. Tối ăn cơm nhà rất ấm áp." (chọn cảm xúc Tự hào hoặc Biết ơn).',
      'Ghi chú Vĩnh viễn: Mục "Học Tiếng Anh" lưu từ vựng hay; mục "Tài chính" lưu quy tắc chia lương 50/30/20; mục "Sách hay" lưu trích dẫn tâm đắc.',
      'Thư tương lai: Viết gửi bản thân đúng ngày sinh nhật năm sau hoặc tròn 1 năm nữa kể lại điều mình đang mong ước.',
    ],
  ),
  _GuideSectionSpec(
    icon: Icons.school_rounded,
    color: AppTheme.primaryDeep,
    title: '5. Học tập & Album Từ vựng (Tiếng Đức + Đa chủ đề)',
    summary: 'Tự tạo cuốn Album từ vựng tiếng Đức, ngoại ngữ khác hoặc mọi chủ đề — ôn bằng Flashcard, Trắc nghiệm 4 đáp án, Nối từ, Gõ từ & Nghe rảnh tay.',
    howToUse: [
      'Tạo Album linh hoạt theo 3 loại: Tiếng Đức (mặc định — chủ đề lá cờ Đức, màu mạo từ der/die/das, phím tắt ä ö ü ß, số nhiều/chia động từ, nghĩa Việt + Anh, câu ví dụ + nghĩa tiếng Việt câu ví dụ), Ngoại ngữ khác (Anh, Nhật, Hàn, Pháp...) và Đa chủ đề (IT, Lịch sử, Công thức, Q&A). Hỗ trợ kéo-thả sắp xếp Album, hiển thị từ từ theo đợt và Ôn gộp nhiều Album.',
      'Thêm thẻ siêu tốc & Chống trùng thông minh: Nhập chi tiết từng từ (tự cảnh báo nếu từ đã có trong Album để cập nhật hoặc bỏ qua) hoặc bấm "Dán loạt" dán hàng chục dòng dạng "der Apfel | Quả táo | Apple | Danh từ | die Äpfel | Ví dụ | Nghĩa ví dụ" với tùy chọn bỏ qua hoặc gộp từ trùng.',
      'Chọn số thẻ mỗi phiên (10 / 20 / 30 / Tất cả — ưu tiên từ Chưa nhớ & Hơi quên) và ôn theo 4 chế độ ngẫu nhiên: Flashcard 3D (có nút Tự đọc TTS), Trắc nghiệm 4 đáp án thông minh (+ đố mạo từ der/die/das), Nối từ theo vòng, và Gõ từ (luyện chính tả + chọn der/die/das + phím nhanh ä ö ü ß).',
      'Nghe rảnh tay & Xuất/Nhập dữ liệu nhẹ: Bấm "Nghe" để tự động phát âm nối tiếp Từ gốc → Nghĩa Việt → Ví dụ; bấm nút Xuất/Nhập trên đầu trang Học tập để sao chép văn bản dạng "|" hoặc xuất/nhập riêng phần Học tập ra tệp .json siêu nhẹ.',
    ],
    dailyExamples: [
      'Chọn phiên 20 thẻ ở Album "Tiếng Đức A1", ôn nhanh 5 phút Flashcard (bật Tự đọc) + Gõ từ mỗi tối, hoặc bật Nghe rảnh tay khi đang đi bộ.',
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
    icon: Icons.folder_special_rounded,
    color: Color(0xFFD97706),
    title: '7. Kho Lưu Trữ Cá Nhân (Video, Ghi âm, Ảnh & Đa định dạng HD)',
    summary: 'Hiển thị trực tiếp kiểu Khoảnh khắc, thanh Phần & Mục nhỏ kéo thả trên đầu, 100% gốc HD trên máy.',
    howToUse: [
      'Thanh Phần & Mục nhỏ dạng Header/Taskbar kéo thả: Chạm để chuyển nhanh từng Phần (VD: Tất cả, Meme, Mẹo vặt, Ghi âm, Tài liệu) hoặc chọn Mục nhỏ bên trong (VD: Meme › Meme Mèo) ngay trên thanh đầu trang; nhấn giữ & kéo ngang để tự do sắp xếp thứ tự các Phần và Mục nhỏ.',
      'Hiển thị trực tiếp kiểu Khoảnh khắc (không giấu dưới dạng file): Ảnh/GIF hiện sắc nét toàn khung không cắt chữ meme, Video phát trực tiếp ngay trong dòng lướt, Ghi âm có trình phát sóng âm + tua -10s/+10s, tệp văn bản (TXT/MD/JSON) đọc ngay tại chỗ — có nút chuyển nhanh giữa chế độ Feed và Ô lưới (2/3 ô).',
      'Tải lên đa định dạng 100% gốc không nén & Ghi âm trực tiếp: Chọn nhiều Video, Ảnh/GIF, Ghi âm/Âm thanh hoặc Mọi định dạng tệp (PDF, Word, ZIP...) hoặc bấm Micro thu âm AAC 192kbps lưu thẳng vào bộ nhớ máy (0 tốn Cloud), hỗ trợ phóng to Ảnh 5x, Lưu về Thư viện/Downloads và Chia sẻ.',
      'Quản lý khoa học: Đánh dấu sao, tìm kiếm chính xác trong mục hoặc toàn bộ kho, lọc theo loại tệp, sắp xếp, di chuyển giữa các phần và xóa giải phóng dung lượng máy tức thì.',
    ],
    dailyExamples: [
      'Tạo Phần "Meme" rồi tạo mục nhỏ "Meme Mèo" & "Meme Game" để cất các video hài sắc nét; tạo Phần "Mẹo vặt" cất video nấu ăn, sửa đồ & ghi chú ngắn để tìm lại trong 1 giây.',
    ],
  ),
  _GuideSectionSpec(
    icon: Icons.monitor_weight_rounded,
    color: AppTheme.accentTeal,
    title: '8. Hồ sơ Chỉ số & Lịch LifeLog',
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
    title: '9. Bạn bè & Nhóm Thử thách Kỷ luật',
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
    title: '10. Thống kê All, Lịch nhiệt Cảm xúc & LifeLog Wrapped',
    summary: 'Nhìn lại bức tranh tổng thể theo tháng, năm, nhịp điệu tuần & xuất thẻ khoe đẹp.',
    howToUse: [
      'Biểu đồ 12 tháng đa nguồn & Nhịp điệu Tuần (T2–CN): Chuyển đổi giữa "Hoạt động (+1)" và "Toàn app (7 nguồn)" kèm chi tiết từng tháng khi chạm vào cột, xem tỷ lệ hoàn thành & ngày chăm chỉ nhất trong tuần.',
      'Lịch nhiệt Cảm xúc (30 ngày): Mỗi ô đại diện cho 1 ngày trong 30 ngày qua. Nếu ngày đó bạn viết nhiều dòng nhật ký với cảm xúc khác nhau, ô ngày sẽ tự hiển thị cảm xúc xuất hiện NHIỀU NHẤT trong ngày đó (chạm vào ô để xem chi tiết phân bố cảm xúc).',
      'LifeLog Wrapped: Chạm thẻ "LifeLog Wrapped" ở đầu trang Thống kê để xem tổng kết theo Tháng hoặc Cả Năm với 2 giao diện Sáng / Tối kèm hiệu ứng ánh sáng, rồi bấm "Lưu ảnh Wrapped" hoặc "Chia sẻ".',
    ],
    dailyExamples: [
      'Cuối mỗi tháng mở LifeLog Wrapped xem lại Tổng ngày hoạt động (khớp đủ 7 nguồn dữ liệu với Thống kê), hoạt động chăm chỉ nhất và cảm xúc chủ đạo của tháng đó!',
    ],
  ),
  _GuideSectionSpec(
    icon: Icons.settings_rounded,
    color: AppTheme.primaryDeep,
    title: '11. Tìm kiếm nhanh, Giờ nhắc, Khóa PIN & Sao lưu JSON',
    summary: 'Tìm mọi dữ liệu trong 1 giây & bảo vệ trọn vẹn ký ức khi đổi máy.',
    howToUse: [
      'Kính lúp trên thanh tiêu đề & toàn bộ ô tìm kiếm: Tìm kiếm chính xác theo đúng cụm từ liên tiếp người dùng nhập (có dấu khớp đúng có dấu, không dấu khớp đúng cụm không dấu) xuyên suốt Nhật ký, Ghi chú, Kho Lưu Trữ Cá Nhân, Kho câu nói, Khoảnh khắc, Việc làm, Ma trận, Mục tiêu, Chỉ số & Lịch.',
      'Cài đặt → Giờ nhắc & Âm thanh: Chỉnh riêng giờ nhắc Việc cần làm và giờ nhắc giữ chuỗi Streak; bật/tắt âm thanh ting/bụp (phát qua kênh Media nên chế độ Rung vẫn nghe rõ bình thường, chỉ tự im khi máy ở chế độ Im lặng hoàn toàn).',
      'Khóa ứng dụng: Đặt mã PIN 4 số + mở khóa Vân tay để bảo vệ nhật ký & thư riêng tư.',
      '7 Font chữ offline & Cỡ chữ: Mặc định dùng Quicksand bo tròn dễ chịu; tùy chỉnh sang 6 font khác (có JetBrains Mono, Nunito Sans, Plus Jakarta Sans, Lora, Lexend, Be Vietnam Pro) và phóng to/thu nhỏ kích thước chữ (80% – 120%) trong Cài đặt.',
      'Phân tách lưu trữ HD (Máy vs Cloud): Nội dung chỉ của riêng bạn (Khoảnh khắc, ảnh/video Ghi chú vĩnh viễn, Avatar gốc HD) lưu trực tiếp 100% trên bộ nhớ điện thoại. Riêng ảnh/video Thư gửi Tương lai và dữ liệu có liên kết nhau (Thư bạn bè, Minh chứng nhóm kỷ luật, Thư Admin, Avatar công khai cho bạn bè) được lưu tối ưu dạng nhị phân Blob (giữ nguyên gốc HD, tự dọn trên Cloud khi xóa).',
      'Sao lưu JSON & Theo dõi dung lượng Cloud: Xuất toàn bộ dữ liệu (gồm quỹ XP bảo lưu) + ảnh gốc HD (Khoảnh khắc, Ghi chú & Thư) ra 1 file .json lưu thẳng vào Downloads/LifeLog; app hiển thị thanh dung lượng Cloud ước tính (MB / 1.024 MB) trong Cài đặt & Kho Media và nhắc nhẹ sao lưu mỗi 30 ngày (có nút tạm ẩn 7 ngày).',
    ],
    dailyExamples: [
      'Mỗi tháng xuất 1 file sao lưu JSON vào Downloads/LifeLog rồi tải lên Google Drive để yên tâm tuyệt đối khi đổi điện thoại.',
    ],
  ),
  _GuideSectionSpec(
    icon: Icons.admin_panel_settings_rounded,
    color: Color(0xFFDC2626),
    title: '12. Quản trị Quy tắc Hệ thống Toàn App (Admin)',
    summary: 'Admin tự chỉnh XP 7 nguồn, Khiên băng, Nhắc sao lưu, Thông báo đỏ & Phân quyền.',
    howToUse: [
      'Quy tắc Hệ thống Toàn App: Admin tự chỉnh điểm XP của cả 7 nguồn kỷ luật (Việc làm, Hoạt động, Ma trận, Nhật ký, Khoảnh khắc, Chỉ số, Mục tiêu lớn), nhịp tặng Khiên băng, số Khiên tối đa, chu kỳ nhắc sao lưu JSON, email liên hệ & khẩu hiệu ngay trong trang Admin.',
      'Thông báo Hệ thống màu đỏ & Hộp thư Hỗ trợ: Phát thông báo đỏ tức thì tới mọi tài khoản và đọc/tick Done các thư góp ý từ người dùng.',
      'Quản lý tài khoản & Ngày lễ Lịch: Phân quyền 3 cấp và tự chỉnh/thêm/ẩn ngày lễ hệ thống ngay trên Lịch LifeLog.',
    ],
    dailyExamples: [
      'Muốn tăng động lực viết Nhật ký hoặc hoàn thành Mục tiêu lớn → vào Admin mở Quy tắc Hệ thống Toàn App để tăng điểm XP ngay lập tức.',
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
                        'Hướng dẫn dùng LifeLog v1.6.0',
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
