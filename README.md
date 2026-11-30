# LifeLog — Ứng dụng Kỷ luật Cá nhân, Nhật ký & Kết nối Bạn bè

> **LifeLog** là ứng dụng đa nền tảng (**Android & Web**) xây dựng bằng **Flutter + Firebase**, giúp bạn theo dõi thói quen hằng ngày, quản lý công việc theo Ma trận Eisenhower, viết nhật ký cuốn tập, gửi thư cho tương lai, lưu giữ khoảnh khắc ảnh gốc HD, kết bạn lập **Nhóm Thử thách Kỷ luật** và theo dõi hành trình trưởng thành theo hệ thống **100 Cấp độ RPG**.

---

## Tính năng nổi bật

### 1. Tổng quan (Dashboard)
- **Hệ thống RPG 100 Cấp độ & 8 Bậc Danh hiệu** (*Tân binh Khởi hành* → *Đấng Sáng Tạo Kỷ Nguyên* ở Cấp 100, sau Cấp 100 vẫn tiếp tục tích lũy XP).
- **Chuỗi Streak 5 ô** & thanh kinh nghiệm cầu vồng cập nhật tức thì từ **7 nguồn kỷ luật**:
  - Hoàn thành Việc cần làm (`+10 XP`)
  - Ghi nhận `+1` Hoạt động (`+8 XP`)
  - Hoàn thành Mục tiêu Ma trận (`+15 XP`)
  - Cập nhật Hồ sơ Chỉ số (`+5 XP`)
  - Viết dòng Nhật ký (`+12 XP`)
  - Đăng Khoảnh khắc ảnh (`+20 XP`)
  - Chinh phục Mục tiêu Cuộc đời (`+50 XP`)
- **Khung Chào ngày mới & Kho Câu truyền cảm hứng** cá nhân.
- **Việc cần làm hôm nay**: Chạm vòng tròn để hoàn thành, chạm nội dung để xem chi tiết / hoàn thành / xóa.
- **Hoạt động (`+1`)**: Bấm `+1` ghi nhận nhanh, chạm vào nội dung để xem 4 bộ đếm chi tiết (Tuần, Tháng, Năm, Tổng), ghi nhận kèm giờ & ghi chú, sửa/lịch sử/lưu trữ/xóa.
- **Đếm ngày**: Mặc định tự tạo mốc **`Số ngày đã sống`** dựa theo ngày tháng năm sinh lúc đăng ký; hỗ trợ cả đếm xuôi (`SINCE`) và đếm ngược (`UNTIL`).

### 2. Ma trận Eisenhower
- Chia công việc/mục tiêu theo 4 ô ưu tiên màu sắc riêng (**Q1 Làm ngay**, **Q2 Lên lịch**, **Q3 Ủy quyền**, **Q4 Loại bỏ**), hỗ trợ ngày hạn chót và hoàn thành trực tiếp trong xem chi tiết.

### 3. Nhật ký, Thư gửi Tương lai, Ghi chú Vĩnh viễn & Mục tiêu Cuộc đời
- **Nhật ký mỗi ngày**: Trang giấy cuốn tập có đường lề & kẻ ngang, tách trang theo từng ngày, hỗ trợ **Xem nhiều ngày** kèm tìm kiếm & lọc 7/30 ngày.
- **Thư gửi Tương lai**: Chọn ngày tháng năm tương lai, niêm phong ẩn nội dung cho tới đúng ngày nhận với quy tắc khóa chặt (`>1 năm`: sửa 30 ngày đầu; `7 ngày–1 năm`: sửa 7 ngày đầu; `<7 ngày`: khóa ngay; cấm rút ngắn ngày nhận).
- **Ghi chú Vĩnh viễn**: Chia thành nhiều **Phần / Chủ đề tách biệt** (VD: *Java Language*, *Tiếng Anh*, *Ý tưởng*...) và đính kèm **Ảnh thư viện, Chụp ảnh & Video** (lưu 100% cục bộ trên máy, hỗ trợ phóng to ảnh & phát video trực tiếp).
- **Mục tiêu Cuộc đời**: Phân loại theo **Của năm**, **1–3 năm**, **Cả đời** kết hợp **Phần tùy chỉnh riêng**, kèm **Checklist các chặng thực hiện** tính tiến độ `%`.

### 4. Hồ sơ Chỉ số
- Theo dõi các chỉ số sức khỏe, tài chính & mục tiêu định lượng (mặc định có chỉ số mẫu vui vẻ *Số dư tài khoản: 0 VND*), tự tính **BMI** chuẩn cho cả `cm` và `m`, vẽ biểu đồ đường cong mượt.

### 5. Khoảnh khắc (Photo Diary)
- Đăng nhiều ảnh gốc **100% HD** lưu trực tiếp trên bộ nhớ thiết bị (không tốn dung lượng Cloud, tốc độ mở tức thì), hỗ trợ chế độ xem **Bình thường** (vuốt ngang từng ảnh) và **Ô lưới** (3 / 4 / 5 ô), lọc Mới nhất / Cũ nhất và phóng to ảnh toàn màn hình.

### 6. Lịch LifeLog
- Lịch **Âm–Dương Việt Nam** tính toán động chính xác giai đoạn 1900–2100+, chọn ngày nhanh, đánh dấu ngày sao ⭐, xem việc & hoạt động theo ngày, hỗ trợ Admin chỉnh sửa ngày lễ hệ thống.

### 7. Bạn bè & Nhóm Thử thách Kỷ luật
- **Kết bạn bằng `@username`**: Tìm bạn bè, gửi/duyệt lời mời kết bạn, sao chép nhanh `@username` của mình.
- **Thử thách Nhóm Kỷ luật**: Tạo nhóm cùng bạn bè (VD: *Chạy bộ 30 ngày*, *Đọc sách 21 ngày*...), bấm `+1 Hôm nay` check-in chung, xem tiến độ & chuỗi Streak từng người và bấm **Nhắc nhẹ** người chưa hoàn thành.
- **Gửi thư & Thư Hẹn Ngày cho Bạn bè**: Gửi thư ngay lập tức hoặc chọn **Hẹn ngày mở thư** (niêm phong kín cho tới đúng ngày hẹn mới mở khóa cho bạn bè đọc).
- **Nhắc nhở & Gợi ý Hoạt động**: Gợi ý một hoạt động kèm lời cổ vũ; bạn bè bấm 1 nút **`Thêm vào Hoạt động`** để nhận luôn về danh sách của mình.

### 8. Trung tâm Quản trị Admin *(chỉ hiển thị với tài khoản Admin)*
- Đặt ngay trước tab **Thống kê**, áp dụng phân quyền **3 cấp chặt chẽ** (bảo vệ cả giao diện lẫn Cloud Firestore Security Rules):
  1. **Admin của Admin (Tối cao)**: Duy nhất 1 tài khoản (`17vovanloi@gmail.com`) — toàn quyền cấp & gỡ quyền Admin cho các tài khoản khác.
  2. **Quản trị viên (Admin)**: Mở trang Admin, gửi Thông báo Hệ thống (màu đỏ), cấp quyền Admin cho Thành viên — **không thể gỡ quyền Admin lẫn nhau**.
  3. **Thành viên (User)**: Không hiển thị trang Admin.
- **Gửi Thông báo Hệ thống (Màu đỏ)**: Phát thông báo quan trọng tới **Hộp thư & Thông báo** của mọi tài khoản.

### 9. Hộp thư & Thông báo trên Header + Thống kê All + Cài đặt
- **Hộp thư trên Header**: Tổng hợp Thư tương lai đã tới, Tin nhắn & Gợi ý từ bạn bè và Thông báo Hệ thống màu đỏ; hỗ trợ **Tick đã xem**, **Đã xem hết** và **Xóa thư khỏi hộp thư cá nhân**.
- **Thống kê All** *(luôn ở vị trí cuối cùng)*: Biểu đồ kỷ luật 12 tháng, ngày tích cực và KPI đồng bộ đủ 7 nguồn.
- **Cài đặt & Tài khoản**: Xem/đổi Ảnh đại diện, đổi Tên hiển thị, đổi `@username` (khóa 7 ngày sau mỗi lần đổi), gửi/kiểm tra xác thực Email, Đổi/Đặt mật khẩu, Quên mật khẩu (bắt buộc email đã xác thực), chọn **Hình nền ứng dụng** (6 chủ đề + ảnh cá nhân), **Chế độ Tối/Sáng**, bộ chọn **16 triệu màu 2D HSV + HEX**, và **Xuất / Nhập sao lưu `.json`** (+ ảnh HD) lưu máy hoặc Google Drive.

---

## Hướng dẫn cài đặt & sử dụng

### Cách 1: Cài trực tiếp trên điện thoại Android (APK)
1. Tải file `LifeLog.apk` từ mục **Releases** của kho lưu trữ (hoặc file `LifeLog.apk` sau khi build).
2. Mở file trên điện thoại Android → cho phép cài đặt từ nguồn này → bấm **Cài đặt**.
3. Mở app **LifeLog**, đăng ký bằng **Tên hiển thị + Username + Ngày tháng năm sinh + Email + Mật khẩu** (hoặc đăng nhập nhanh bằng **Google**).
4. Kiểm tra email để bấm liên kết **Xác thực Email** (để mở tính năng Quên mật khẩu an toàn).

### Cách 2: Chạy trực tiếp từ mã nguồn (Android Studio / VS Code)
Yêu cầu: **Flutter SDK 3.50+** (Dart `^3.14`), đã cấu hình Firebase (`lib/firebase_options.dart` & `android/app/google-services.json`).

```bash
# 1. Tải các gói phụ thuộc
flutter pub get

# 2. Chạy trên trình duyệt Chrome (Web) — hoặc chọn Chrome (web) trong Android Studio rồi bấm Run
flutter run -d chrome

# 3. Chạy trên điện thoại Android đang cắm cáp USB
flutter run

# 4. Kiểm tra phân tích tĩnh & chạy toàn bộ bài test
flutter analyze
flutter test

# 5. Đóng gói bản cài đặt Android Release APK
flutter build apk --release
```

### Đọc thêm tài liệu mã nguồn
- Xem chi tiết kiến trúc mã nguồn, chức năng từng file & cách mở rộng tính năng tại **[CODE_GUIDE.md](CODE_GUIDE.md)**.
- Xem nhật ký kiến trúc & giới hạn kỹ thuật tại **[AI_CONTEXT.md](AI_CONTEXT.md)**.
