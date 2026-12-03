# LifeLog v1.2.0 — Ứng dụng Kỷ luật Cá nhân, Nhật ký Cảm xúc & Kết nối Bạn bè

> **LifeLog** là ứng dụng đa nền tảng (**Android & Web**) xây dựng bằng **Flutter + Firebase**, tích hợp **7 bộ Font chữ tiếng Việt offline** (*Nunito Sans, JetBrains Mono, Plus Jakarta Sans, Quicksand, Lora, Lexend, Be Vietnam Pro*) kết hợp bảng màu **Baby Blue · PANTONE 2027 Aqua Splash (`#85CED1`) · Cute Pink**, giúp bạn xây dựng kỷ luật mỗi ngày, tự động hóa thói quen lặp, sưu tầm **44 Huy hiệu Thành tựu & 10 Huy hiệu Ẩn**, ghi chép nhật ký 10 cảm xúc, xuất **LifeLog Wrapped** (Sáng & Tối) và đồng hành cùng bạn bè qua **Nhóm Thử thách Kỷ luật**.

---

## Điểm nổi bật trên phiên bản v1.2.0

- **Thói quen lặp tự động (Recurring Todos)**: Tạo việc cần làm lặp theo **Mỗi ngày / Thứ 2–6 / Cuối tuần / Hằng tuần (T2–CN) / Hằng tháng (ngày 1–31)** để app tự sinh việc đúng ngày, kèm popup bật/tạm dừng/xóa quy tắc.
- **Kho 44 Huy hiệu Thành tựu & 10 Huy hiệu Ẩn siêu hiếm + Hiệu ứng trên thẻ Level**: Biểu tượng Ổ khóa riêng mở kho sưu tầm (*LV.100 Đấng Sáng Tạo*, *Tình bạn Bền Vững 30 ngày*, *Bất Tử Nhờ Khiên Băng — 10 lần cứu chuỗi*, *Cú Đêm Chăm Chỉ*, *Người Dậy Sớm*, *Chiến Thần Toàn Năng*...); chạm huy hiệu ẩn để giải mã cách mở và **gắn 1 huy hiệu đã sở hữu lên thẻ Level kèm hiệu ứng tia sáng quét chéo, hào quang & sao lấp lánh**.
- **Bộ chọn 7 Font chữ tiếng Việt đẹp (có JetBrains Mono)**: Tùy chọn trực tiếp trong Cài đặt kèm bảng xem mẫu (*Nunito Sans, JetBrains Mono, Plus Jakarta Sans, Quicksand, Lora, Lexend, Be Vietnam Pro*), hoạt động 100% offline.
- **Nâng cấp Avatar HD & Đồng bộ ảnh Google MXH cho bạn bè**: Giữ nguyên 100% ảnh gốc HD trên máy cá nhân, tự động đồng bộ bản HD `960px` sắc nét cho bạn bè và nâng độ phân giải ảnh đại diện Google MXH (`=s512-c`).
- **Hồ sơ Lý lịch 63 tỉnh thành & cuộn Tổng quan mượt mà**: Chọn nhanh quê quán / nơi ở từ danh sách 63 tỉnh thành (tìm không dấu), chip nghề nghiệp/sở thích/y tế, và tối ưu cuộn mượt tuyệt đối trên Dashboard.
- **Hệ thống RPG 100 Cấp độ · 8 Bậc Danh hiệu & Chuỗi Streak + Khiên băng**: Khung bậc cao cấp (Tím Hoàng Gia LV.90, Tím Vũ Trụ & Vàng 24K LV.100), Khiên băng bảo vệ tự thưởng mỗi 7 ngày liên tiếp, và màn hình ăn mừng pháo giấy rực rỡ theo cấp bậc.
- **Nhật ký 10 Cảm xúc, Lịch nhiệt 30 ngày & LifeLog Wrapped (Sáng / Tối)**: Hiển thị cảm xúc chủ đạo mỗi ngày, 2 phong cách Wrapped có hiệu ứng aurora & xuất ảnh 3x HD.
- **Sao lưu JSON toàn diện lưu thẳng `Downloads/LifeLog`**: Đóng gói toàn bộ dữ liệu (kể cả quy tắc việc lặp) + ảnh HD cục bộ, kết hợp khóa **PIN 4 số + Vân tay**.

---

## Chi tiết từng phân khu

### 1. Tổng quan (Dashboard)
- **Thẻ RPG Cấp độ & Streak**: Tích lũy XP tự động từ **7 nguồn kỷ luật** (Việc cần làm `+10 XP`, Hoạt động `+8 XP`, Ma Trận `+15 XP`, Chỉ số `+5 XP`, Nhật ký `+12 XP`, Khoảnh khắc `+20 XP`, Mục tiêu Cuộc đời `+50 XP`), hiển thị số **Khiên băng** & 5 ô ngày Streak.
- **Nghi thức 30 giây**: Buổi sáng nhắc nhập nhanh 1 mục tiêu ưu tiên số 1; buổi tối từ 17:00 nhắc chạm nhanh 1 trong 10 biểu tượng cảm xúc (gọn gàng không chữ) và ghi 1 câu khép ngày.
- **Ngày này năm xưa (On This Day)**: Khơi gợi lại Nhật ký & Khoảnh khắc cùng ngày của các năm trước (hoặc 1 tháng trước).
- **Kho Câu truyền cảm hứng**: Có thể thêm câu cá nhân, xóa hoặc khôi phục lại câu nói mặc định không thích.
- **Việc cần làm hôm nay**: Tự nhắc **Chuyển việc chưa xong hôm qua sang hôm nay** chỉ với 1 chạm; chạm vòng tròn để hoàn thành, chạm nội dung xem chi tiết.
- **Hoạt động (`+1`) & Đếm ngày**: Bấm `+1` ghi nhận tức thì, xem chi tiết 4 bộ đếm (Tuần/Tháng/Năm/Tổng), tự động có mốc *Số ngày đã sống* theo ngày sinh.

### 2. Ma trận Eisenhower
- Phân loại công việc theo 4 ô ưu tiên (**Q1 Làm ngay**, **Q2 Lên lịch**, **Q3 Ủy quyền**, **Q4 Loại bỏ**) kèm bộ chọn ngày giờ cute và đặt **số phút nhắc trước tùy ý** (thông báo hoạt động ngay cả khi tắt app).

### 3. Nhật ký, Ghi chú Vĩnh viễn, Thư gửi Tương lai & Mục tiêu Cuộc đời
- **Nhật ký mỗi ngày**: Trang vở kẻ ngang tách trang theo ngày, hỗ trợ 10 cảm xúc, xem nhiều ngày & tìm kiếm nhanh.
- **Ghi chú Vĩnh viễn**: Chia theo nhiều Phần/Chủ đề tách biệt, đính kèm **Ảnh & Video HD cục bộ** (phóng to & phát video trực tiếp).
- **Thư gửi Tương lai**: Niêm phong kín cho tới đúng `08:00` ngày hẹn mở trong tương lai với quy tắc khóa chặt chống sửa gian lận.
- **Mục tiêu Cuộc đời**: Phân loại *Của năm / 1–3 năm / Cả đời* + phần tùy chỉnh & Checklist tiến độ `%`.

### 4. Hồ sơ Chỉ số
- Theo dõi chỉ số Sức khỏe & Tài chính, tự tính **BMI** cho cả `cm` và `m`, vẽ biểu đồ biến thiên trực quan.

### 5. Khoảnh khắc (Photo & Video Diary)
- Đăng tối đa **10 ảnh/video HD** mỗi kỷ niệm (lưu 100% cục bộ không tốn dung lượng Cloud), xem dạng **Bình thường** hoặc **Ô lưới (3/4/5 ô)**, lọc nhanh theo **Năm (`2026`, `2025`...)** và tìm kiếm theo chú thích/ngày.

### 6. Lịch LifeLog
- Lịch **Âm–Dương Việt Nam** động chính xác 1900–2100+, tích hợp **70+ ngày lễ Việt Nam & Quốc tế** (Ngày Văn hóa Việt Nam 24/11, Halloween 31/10, Quốc tế Nam giới 19/11...), đánh dấu sao ⭐, tự động **thu gọn** khi một ngày có quá nhiều mục (> 3 mục).

### 7. Bạn bè & Nhóm Thử thách Kỷ luật
- Kết bạn qua `@username` hoặc mục **Đề xuất kết bạn**, hiển thị đồng bộ **Level, khung bậc danh hiệu, chuỗi Streak & Avatar** mới nhất của bạn bè.
- Lập **Nhóm Thử thách Kỷ luật** check-in chung hằng ngày kèm minh chứng ảnh/video, gửi **Thư hẹn ngày** & **Gợi ý Hoạt động** 1 chạm.

### 8. Trung tâm Quản trị Admin *(chỉ hiển thị với tài khoản Admin)*
- Phân quyền **3 cấp chặt chẽ** (bảo vệ cả UI lẫn Cloud Firestore Security Rules): **Super Admin (`17vovanloi@gmail.com`)** → **Admin** → **Thành viên**. Hỗ trợ phát Thông báo Hệ thống màu đỏ và xử lý thư hỗ trợ người dùng.

### 9. Thống kê All, Hộp thư, Tìm kiếm & Cài đặt
- **Thống kê All**: Biểu đồ 12 tháng, **Lịch nhiệt Cảm xúc (30 ngày)** hiển thị cảm xúc chủ đạo mỗi ngày, và **LifeLog Wrapped** (Sáng/Tối).
- **Thanh tiêu đề**: Chọn ngày nhanh, Hộp thư thông báo, **Kính lúp Tìm kiếm toàn app** và Avatar mở Cài đặt.
- **Cài đặt**: Hồ sơ Lý lịch cá nhân, Đổi Avatar/Username, Xác thực Email & Mật khẩu, Hình nền & Dark Mode, Tùy chỉnh giờ nhắc & Âm thanh phản hồi, Khóa PIN + Vân tay, **Hướng dẫn sử dụng chi tiết**, Xuất/Nhập sao lưu JSON (`Downloads/LifeLog`), Đặt lại dữ liệu (`RESET`) và thông tin Admin (`17vovanloi@gmail.com`).

---

## Hướng dẫn cài đặt

### Cách 1: Cài trực tiếp trên Android (Khuyên dùng)
1. Tải file **`LifeLog.apk`** mới nhất tại mục **Releases** trên GitHub: `https://github.com/voloi04/lifelog_app/releases`.
2. Mở file trên điện thoại Android → cho phép cài đặt từ nguồn này → bấm **Cài đặt** (từ v1.0.0 trở đi dùng chung khóa ký `lifelog-release.jks`, có thể cài đè trực tiếp không mất dữ liệu).
3. Đăng ký tài khoản mới hoặc đăng nhập Google và xác thực email trong Cài đặt.

### Cách 2: Chạy & Build từ mã nguồn
Yêu cầu **Flutter SDK 3.50+** (Dart `^3.14`), đã đặt `lib/firebase_options.dart`, `android/app/google-services.json`, và (khi build release ký riêng) `android/key.properties` + `android/app/lifelog-release.jks`.

```bash
# 1. Cài dependencies
flutter pub get

# 2. Chạy trên Web hoặc thiết bị Android
flutter run -d chrome
flutter run

# 3. Kiểm tra phân tích tĩnh & toàn bộ 40+ bài test
dart analyze
flutter test

# 4. Build bản Android Release APK
flutter build apk --release
```

### Tài liệu kỹ thuật liên quan
- [CODE_GUIDE.md](CODE_GUIDE.md) — Kiến trúc mã nguồn & hướng dẫn mở rộng.
- [AI_CONTEXT.md](AI_CONTEXT.md) — Nhật ký kiến trúc & quy ước kỹ thuật.

---

**Phát triển & Quản trị**: Võ Văn Lợi · Liên hệ: `17vovanloi@gmail.com`
