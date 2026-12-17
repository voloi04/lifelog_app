# LifeLog v1.5.0 — Tài liệu Hướng dẫn Mã nguồn & Chức năng Code (`CODE_GUIDE.md`)

Tài liệu này mô tả chi tiết cấu trúc dự án, vai trò của từng file code, luồng dữ liệu **UI ↔ Repository ↔ Cloud Firestore / LocalMediaStore**, hệ thống phân quyền **3 cấp Admin** và cách mở rộng thêm tính năng mới trong **LifeLog**.

---

## 1. Quy ước Kỹ thuật Quan trọng
1. **Flutter 3.50+ Material Import:** Toàn bộ file UI bắt buộc dùng `import 'package:material_ui/material_ui.dart';` (không dùng `package:flutter/material.dart`).
2. **Đa nền tảng Android & Web an toàn (`Zero dart:io on Web`):** Không import trực tiếp `dart:io` vào các màn hình dùng chung. Mọi thao tác đọc/ghi file cục bộ và trình phát video đều tách bằng **Conditional Import** (`*_stub.dart` / `*_io.dart` / `*_web.dart`).
3. **Không cần Composite Index thủ công trên Firebase:** Mọi truy vấn Firestore chỉ dùng tối đa 1 `where` hoặc 1 `orderBy`; việc lọc phụ và sắp xếp thời gian được thực hiện trực tiếp bằng Dart để tránh lỗi thiếu chỉ mục khi chạy thực tế.
4. **Phân tách dữ liệu theo `uid`:** Toàn bộ dữ liệu riêng tư nằm dưới `users/{uid}/...` thông qua `LifeLogRepository(uid: user.uid)`.

---

## 2. Bản đồ Thư mục & Chức năng từng File (`lib/`)

### 2.1. Khởi tạo & Cấu hình cốt lõi
| File | Chức năng chính |
| :--- | :--- |
| `lib/main.dart` | Điểm khởi chạy app: khởi tạo Firebase cho Android & Web, bật `persistenceEnabled` 100MB offline trên Android, nạp `ThemeController` & `WallpaperController`, bọc `KeyboardDismissWrapper` toàn app và tự đóng khung tỉ lệ điện thoại `440px` khi mở trên màn hình máy tính Web. |
| `lib/firebase_options.dart` | Cấu hình Firebase Project `lifelog-b0fa3` cho cả Android (`DefaultFirebaseOptions.android`) và Web (`DefaultFirebaseOptions.web`). |
| `firestore.rules` | Quy tắc bảo mật Cloud Firestore chính thức (bảo vệ dữ liệu riêng tư, phân quyền 3 cấp `user_roles`, Bạn bè, Nhóm kỷ luật, Thông báo đỏ). |

### 2.2. Thư mục `lib/core/` — Theme, Hằng số & Tiện ích
| File | Chức năng chính |
| :--- | :--- |
| `core/theme/app_theme.dart` | Bảng màu chủ đạo **Baby Blue** phối đa sắc, font mặc định **Quicksand** + 6 font tiếng Việt offline (kèm **JetBrains Mono**), cấu hình `lightTheme()` & `darkTheme()`. |
| `core/theme/theme_controller.dart` | `ChangeNotifier` quản lý chế độ Sáng/Tối, chọn 7 font chữ offline (mặc định `Quicksand`) và cỡ chữ (`0.80`–`1.20`), lưu bền vào `SharedPreferences`. |
| `core/theme/wallpaper_controller.dart` | Quản lý **6 hình nền ứng dụng** dựng sẵn + chọn ảnh nền cá nhân từ thư viện, vẽ nền mờ qua `AppWallpaperBackdrop`. |
| `core/constants/system_quotes.dart` | 28 câu truyền cảm hứng mặc định kèm lời giải thích tiếng Việt riêng (chỉ hiển thị khi mở mắt xem). |
| `core/constants/visual_icons.dart` | Thư viện 24 biểu tượng gradient đa sắc (`VisualIcons`, `VisualIconBadge`, `VisualIconPicker`) dùng cho Hoạt động, Đếm ngày, Ghi chú, Mục tiêu & Nhóm Kỷ luật. |
| `core/utils/date_utils.dart` | Chuẩn hóa ngày ISO (`YYYY-MM-DD`), định dạng Việt Nam (`dd/MM/yyyy`), giờ hiện tại (`HH:mm`), chênh lệch ngày. |
| `core/utils/lunar_calendar.dart` | Thuật toán chuyển đổi **Âm–Dương lịch Việt Nam (UTC+7)** động từ 1900–2100+, tự tính ngày lễ truyền thống (Tết, Giỗ Tổ, Trung Thu...) và ghép lớp ghi đè từ Admin. |

### 2.3. Thư mục `lib/models/` — Mô hình Dữ liệu
| File | Lớp chính & Vai trò |
| :--- | :--- |
| `gamification_model.dart` | `AppSystemRulesConfig`, `GamificationSummary`, `ActivityAntiSpamGuard`: Quy tắc hệ thống toàn app do Admin chỉnh (XP 8 nguồn, Khiên băng, nhắc sao lưu, email/tagline); tính cấp độ **1..100**, **8 bậc Danh hiệu**, tiến độ EXP cầu vồng, chuỗi **Streak** + Khiên băng, bảo toàn XP khi xóa (`computeLiveXp`, `computeDeletedXpDelta` + `bankedXp`) và bộ lọc chống spam Hoạt động `+1`. |
| `quote_model.dart` | `QuoteModel`: Câu truyền cảm hứng cá nhân/hệ thống có trường `explanation` (lời giải thích ẩn), `isStarred` (đánh dấu sao) và `deletedAt` / `isDeleted` (xóa mềm lần 1). |
| `daily_todo_model.dart` | `DailyTodoModel`: Việc cần làm theo từng ngày `targetDate`. |
| `activity_model.dart` | `ActivityModel`, `ActivityLogModel`, `ActivityWithStats`: Hoạt động `+1` và bộ đếm Tuần / Tháng / Năm / Tổng. |
| `eisenhower_goal_model.dart` | `EisenhowerGoalModel`, `EisenhowerQuadrant`: Ma trận ưu tiên 4 ô Q1–Q4. |
| `day_counter_model.dart` | `DayCounterModel`, `CounterMode`: Mốc đếm xuôi (`since`, VD: *Số ngày đã sống*) & đếm ngược (`until`). |
| `metric_model.dart` | `MetricModel`, `MetricLogModel`, `MetricWithLogs`, `BmiInfo`: Hồ sơ chỉ số và tính BMI tự nhận diện cả `cm` lẫn `m`. |
| `calendar_model.dart` | `CalendarEventModel`, `StarredDayModel`, `SystemHolidayOverrideModel`: Sự kiện cá nhân, ngày đánh dấu sao ⭐ và ghi đè ngày lễ hệ thống. |
| `journal_entry_model.dart` | `JournalEntryModel`: Một dòng trong trang cuốn tập Nhật ký. |
| `future_letter_model.dart` | `FutureLetterModel`: Thư gửi Tương lai kèm hàm kiểm tra quy tắc niêm phong (`canEdit`, `canRead`, `canDelete`, `isDelivered`, `remainingEditDays`). |
| `permanent_note_model.dart` | `PermanentNoteSectionModel` (hỗ trợ `sortOrder` kéo-thả & tạo mới hiện đầu), `NoteMediaAttachment`, `PermanentNoteModel` (`isStarred`, `extraContent` & ảnh/video đính kèm). |
| `life_goal_model.dart` | `LifeGoalSectionModel` (hỗ trợ `sortOrder` kéo-thả & tạo mới hiện đầu), `LifeGoalCategory` (`year`, `shortTerm`, `lifetime`), `LifeGoalStep`, `LifeGoalModel` (`isStarred` & checklist chặng thực hiện). |
| `study_model.dart` | `GermanCefrLevel` (`A1–C2`), `GermanArticle` (`der/die/das`), `StudyWordType`, `GermanTopic`, `GermanVocabWord`, `GermanWordProgress` (SRS 0–5 cấp + `recordGameAttempt` không tự đổi trạng thái thủ công), `GermanGrammarLesson`, `GermanStudyAdminConfig` (CMS toàn diện: `wordOverrides`, `hiddenWordIds`, `topicOverrides`, `hiddenTopicIds`, `grammarLessonOverrides`, `customGrammarLessons`, `hiddenGrammarLessonIds`, `resolveTopics/Words/GrammarLessons`, `toJsonMap`) + `AdminStudyQuizQuestion`, `GermanStudyProgress`, `StudyPracticeSessionModel`. |
| `moment_model.dart` | `MomentModel`: Bài đăng Khoảnh khắc đa ảnh và bộ sắp xếp mới nhất / cũ nhất. |
| `social_model.dart` | `UserRole` (3 cấp RBAC), `ManagedAccountModel`, `PublicProfileModel`, `FriendshipModel`, `FriendMessageModel` (hỗ trợ Thư hẹn ngày `deliverDate` + Gợi ý hoạt động), `DisciplineGroupModel` (Nhóm thử thách kỷ luật & tính Streak nhóm), `SystemAnnouncementModel` (Thông báo đỏ). |

### 2.4. Thư mục `lib/services/` — Nghiệp vụ, Xác thực & Lưu trữ
| File | Chức năng chính |
| :--- | :--- |
| `auth_service.dart` | Đăng ký kèm `username` & `birthDate`, đăng nhập bằng `Username + Mật khẩu` hoặc Google (Android v7 / Web Popup), khóa đổi `username` 7 ngày (`remainingUsernameCooldownDays`), xác thực Email, đổi/tạo mật khẩu và kiểm tra bắt buộc email đã xác thực trước khi Quên mật khẩu. |
| `lifelog_repository.dart` | Lớp Repository trung tâm cho Cloud Firestore & Local Media: quản lý 21+ collection cá nhân (`backupCollectionNames`), `future_letter_media` + `future_letter_media_chunks` (`Blob` gốc HD 750 KB/mảnh cho Thư tương lai), `shared_media` (`Blob` gốc HD 750 KB/mảnh kèm `participantUids` & **tự xóa hẳn** qua `deleteSharedMedia` khi cả 2 bên xóa thư / gỡ minh chứng / xóa nhóm / xóa thư Admin), `public_profiles.avatarBlob` (không lưu trùng trên `users/{uid}`), hỗ trợ tương thích ngược giải mã `base64` cũ và Xuất/Nhập sao lưu JSON. |
| `local_media_store*.dart` | Kho lưu trữ tệp gốc 100% HD đa nền tảng: trên Android ghi trực tiếp file vào bộ nhớ máy qua `path_provider` (`moments_{uid}`, `note_media_{uid}`, `avatar_{uid}` lưu thuần cục bộ; `future_letter_media_{uid}` & `shared_media_cache` đóng vai trò cache offline cho dữ liệu `Blob` trên Firestore); trên Web lưu bộ đệm an toàn không gọi `dart:io`. |
| `moment_photo_cache.dart` | Bộ đệm ảnh LRU tối đa 90 ảnh trong RAM giúp cuộn danh sách Khoảnh khắc mượt 60fps không nhấp nháy. |
| `backup_service.dart` | Đóng gói dữ liệu Firestore (kèm `bankedXp`) + ảnh gốc HD thành file `.json` (lưu `Downloads/LifeLog` + chia sẻ Google Drive / tải về máy) và nhập khôi phục gộp an toàn `merge: true`. |

### 2.5. Thư mục `lib/screens/` — Các Màn hình Chính
| File | Vai trò |
| :--- | :--- |
| `screens/auth/auth_screen.dart` | Màn hình Đăng nhập (Username + Pass / Google), Đăng ký (kèm chọn Ngày sinh) và Quên mật khẩu (khóa nếu email chưa xác thực). |
| `screens/home/home_shell.dart` | Khung điều hướng chính: đăng ký toàn bộ real-time streams, đồng bộ qua đêm 00:00, Header (`LV`, chọn ngày, Hộp thư có badge tổng chưa đọc, Avatar), Floating Capsule Dock + Module Hub tự động **ẩn/hiện tab Admin** theo `UserRole`. |
| `screens/dashboard/dashboard_tab.dart` | Tab 1 (Tổng quan): ghép `XpStreakCard`, `QuoteBannerCard`, `TodayTodosCard`, `ActivitiesCard`, `DayCountersCard`. |
| `screens/eisenhower/eisenhower_tab.dart` | Tab 2 (Ma trận Eisenhower): lưới 4 góc phần tư, tạo/sửa/hoàn thành mục tiêu. |
| `screens/journal/journal_tab.dart` | Tab 3 (Nhật ký): Cuốn tập kẻ ngang + Xem nhiều ngày, Thư gửi Tương lai, Ghi chú Vĩnh viễn (Phần kéo-thả sắp xếp, tìm kiếm cụm chính xác, lọc, sắp xếp, sao ⭐ + ảnh/video) và Mục tiêu (Phần kéo-thả sắp xếp, tìm kiếm cụm chính xác, sắp xếp, sao ⭐, lọc + checklist chặng); nội dung chữ Nhật ký / Ghi chú / Mục tiêu được pha nhẹ sắc màu chủ đạo riêng (`_tintedSectionInk`). |
| `screens/journal/future_mailbox_sheet.dart` | Popup **Hộp thư & Thông báo** mở từ Header: 5 kênh (*Tất cả, Thư tương lai, Hệ thống đỏ, Tin nhắn bạn bè, Lưu trữ*), hỗ trợ **Đã xem hết**, tick đã xem từng thư & xóa khỏi hộp thư cá nhân. |
| `screens/study/{study_tab,study_practice_sheet,study_custom_editor_sheet,study_admin_config_sheet}.dart` | Tab 4 (Học Tiếng Đức — chủ đề Quốc kỳ Đức **Schwarz · Rot · Gold** có hiệu ứng): Giáo trình **A1→C2 (46+ chủ đề, 1.020+ từ vựng)** + tìm/sắp xếp nhanh chủ đề + thêm thủ công + Admin sửa/thêm ví dụ trực tiếp cho mọi từ/chủ đề/bài ngữ pháp có sẵn, chú giải 4 trạng thái & cấp 0–5, **Đấu trường 6 chế độ chơi** & **Studio CMS 5 tab (Luật Game, Từ vựng, Chủ đề, Ngữ pháp, Thử thách & Nhập/Xuất JSON)**. |
| `screens/metrics/metrics_tab.dart` | Tab 4 (Chỉ số): danh sách chỉ số, thẻ BMI và biểu đồ đường Bezier. |
| `screens/moments/moments_tab.dart` | Tab 5 (Khoảnh khắc): chọn/chụp nhiều ảnh gốc HD, chế độ Feed vuốt ngang & Grid 3/4/5 ô, xem phóng to toàn màn hình. |
| `screens/calendar/calendar_tab.dart` | Tab 6 (Lịch): lịch Âm–Dương VN, nhảy nhanh tới ngày bất kỳ, sao ⭐, bảng quản trị ngày lễ cho Admin. |
| `screens/friends/friends_tab.dart` | Tab 7 (Bạn bè): tìm/kết bạn `@username`, **Thử thách Nhóm Kỷ luật** (tạo nhóm, check-in `+1`, streak, nhắc nhẹ, mời thêm bạn), gửi **Thư thường / Thư Hẹn Ngày** và **Gợi ý hoạt động**. |
| `screens/admin/{admin_tab,app_cms_studio_sheet}.dart` | Tab 9 (Admin — chỉ hiện với Admin/Super Admin, đặt trước Thống kê): soạn & phát **Thông báo Hệ thống màu đỏ**, mở **Studio CMS Tiếng Đức 5 tab**, mở **Bảng Quy tắc Hệ thống Toàn App** (`AppSystemRulesConfig`), thống kê & quản lý **3 cấp phân quyền tài khoản**. |
| `screens/stats/stats_tab.dart` | Tab cuối cùng (Thống kê All): biểu đồ 12 tháng đa nguồn (**Hoạt động +1 ↔ Toàn app 8 nguồn** + chi tiết từng tháng), **Thống kê Học Tiếng Đức A1–C2**, **Nhịp điệu Tuần T2–CN & Hiệu suất Kỷ luật**, Lịch nhiệt Cảm xúc 30 ngày, Bảng tổng kết Hoạt động chuẩn 100% và LifeLog Wrapped. |
| `screens/settings/settings_screen.dart` | Trang Cài đặt: xem/đổi Avatar toàn màn hình, sửa Tên & Username (khóa 7 ngày), xác thực Email, đổi/đặt/quên mật khẩu, Hình nền app, Dark Mode và Xuất/Nhập sao lưu. |

### 2.6. Thư mục `lib/widgets/` — Thành phần UI Tái sử dụng
| File | Chức năng chính |
| :--- | :--- |
| `premium_ui.dart` | Bộ design system chuẩn: `KeyboardDismissWrapper`, `LifeLogBrandLogo`, `DepthCard`, `StaggeredFadeSlide`, `BouncyTap`, `PlusOneBurstButton`, `AnimatedCheckToggle`, `AnimatedCountText`, `XpCelebrationOverlay`, `showDetailInfoSheet` (hỗ trợ `renderRichBody`). |
| `rich_text_editor.dart` | Trình soạn thảo & hiển thị văn bản WYSIWYG chuẩn Word (`WysiwygRichTextController`, `RichDocument`, `FormattedRichTextView`, `WysiwygFormattingToolbar`, `WysiwygRichTextField`): hiển thị trực tiếp không ký tự lạ (`H1`/`H2`, in đậm/nghiêng/gạch chân/gạch ngang, **20 màu chữ chọn nhanh + bộ chọn 16 triệu màu**, 3 kiểu danh sách `•` / `◦` / `1.`, trích dẫn) cho mọi ô nhập kể cả tiêu đề của Nhật ký, Ghi chú Vĩnh viễn và Thư gửi Tương lai. |
| `color_picker_row.dart` | `ColorPickerRow`, `showFullSpectrumColorPicker`: 18 màu chọn nhanh + hộp thoại chọn **16 triệu màu 2D HSV + thanh cầu vồng Hue 360° + ô nhập mã `#HEX`** tự vẽ bằng `CustomPainter`. |
| `note_video_player_dialog.dart` & `note_video_controller_*.dart` | Trình phát video toàn màn hình (Play/Pause, tua thanh tiến độ, tắt tiếng) chạy được trên cả Android (`VideoPlayerController.file`) và Web (`VideoPlayerController.networkUrl` data URI). |
| `xp_streak_card.dart`, `streak_calendar_sheet.dart`, `lifelog_wrapped_sheet.dart`, `quote_banner_card.dart`, `today_todos_card.dart`, `activities_card.dart`, `day_counters_card.dart` | Các thẻ Tổng quan, **Lịch Streak kiểu Duolingo** (`showStreakCalendarSheet`: ngày streak / đóng băng / bỏ lỡ), **LifeLog Wrapped** (`Tổng ngày hoạt động` đồng bộ đủ 8 nguồn) và `quote_banner_card.dart` (xoay vòng 1 câu/ngày, tìm kiếm cụm chính xác, đánh dấu sao & đọc giọng nói TTS). |

---

## 3. Luồng Bảo mật 3 Cấp Admin (RBAC)
Quyền quản trị được kiểm tra **2 lớp** (tầng UI Dart + tầng Database `firestore.rules`):
- `super_admin` (*Admin của Admin*): Cố định duy nhất cho email `17vovanloi@gmail.com` (`kSuperAdminEmail`). Có quyền nâng `user → admin` và **là người duy nhất có quyền gỡ `admin → user`**.
- `admin` (*Quản trị viên*): Xem tab `Admin`, phát Thông báo đỏ (`system_announcements`), chỉnh ngày lễ hệ thống, nâng `user → admin`, nhưng **bị chặn tuyệt đối** khi cố gỡ quyền của một `admin` khác hoặc chạm vào `super_admin`.
- `user` (*Thành viên*): Không thể tự nâng quyền trong `user_roles/{uid}`, không thấy tab `Admin` trong Dock & Module Hub.

---

## 4. Cách Mở rộng Thêm Tab / Tính năng Mới
1. Tạo model mới trong `lib/models/` và thêm phương thức `watch*` / CRUD vào `lib/services/lifelog_repository.dart`.
2. Nếu là subcollection 1 cấp dưới `users/{uid}/{subcol}` thì **không cần sửa `firestore.rules`**; nếu là collection dùng chung giữa nhiều người dùng thì khai báo rule rõ ràng trong `firestore.rules` rồi deploy bằng `firebase deploy --only firestore:rules`.
3. Tạo widget màn hình trong `lib/screens/<ten_tinh_nang>/`.
4. Đăng ký tab mới vào `_kLifeLogModules` và danh sách `screens` trong `lib/screens/home/home_shell.dart` (nhớ giữ **Thống kê** ở vị trí cuối cùng).
5. Bổ sung unit/widget test vào `test/widget_test.dart`, sau đó chạy `flutter analyze && flutter test`.
