# LifeLog Mobile (`lifelog_app`) — AI Context & Architecture Map

> **Mục đích file này:** Giúp mọi phiên AI sau hiểu nhanh toàn bộ kiến trúc Flutter + Firebase, hệ thống Design System & Motion 60fps, cấu trúc Firestore, Security Rules và 5 module hoàn chỉnh chỉ trong **1 lần đọc**.

## 1. Stack & Project Identity
- **App:** LifeLog Android Native-quality app (`com.lifelog.lifelog_app`, tên hiển thị `LifeLog`) xây bằng **Flutter 3.50+ (Dart ^3.14) + Firebase**.
- **Firebase Project:** `lifelog-b0fa3` (`firebase_core ^5.2`, `firebase_auth ^7.1`, `cloud_firestore ^7.2`, `google_sign_in ^7.2`, `image_picker ^1.2`, `video_player ^2.14`, `path_provider ^2.1`, `share_plus ^13.3`, `file_picker ^13.4`). Hỗ trợ đầy đủ cả **Android** lẫn **Flutter Web** (`DefaultFirebaseOptions.web`).
- **UI/Theme, Motion & Fonts:** Material 3 mặc định **Light Mode** (lưu Dark/Light qua `SharedPreferences`), bảng màu **Baby Blue chủ đạo phối đa sắc** (Baby Blue `#29B6F6` / `#0284C7` là màu thương hiệu chủ đạo, kết hợp San hô `#E11D48` cho Việc làm/Q1, Ngọc lục bảo `#10B981` cho Hoạt động/Thống kê, Vàng nắng `#F59E0B` cho Quote/Đếm ngày/Lịch, Tím oải hương `#8B5CF6` cho Nhật ký, Hồng `#EC4899` cho Thư tương lai, Ngọc lam `#14B8A6` cho Chỉ số).
  - Bọc `KeyboardDismissWrapper` toàn app trong `MaterialApp.builder` để chạm khoảng trống ngoài ô nhập (`TextField`) lập tức tắt con trỏ & đóng bàn phím, đồng thời bảo vệ hoàn toàn `TextFieldTapRegion` / `SelectableText` để Copy/Cut/Paste gốc hoạt động mượt mà (đã bỏ nút Copy thừa trên popup chi tiết).
  - **Triết lý giao diện tối giản rõ nội dung:** Mặt thẻ của Việc cần làm, Hoạt động, Đếm ngày, Ma trận, Thư gửi Tương lai và Mục tiêu Cuộc đời ẩn toàn bộ nút phụ (Sửa/Lịch sử/Lưu trữ/Xóa/Con mắt); chạm vào nội dung mở popup xem chi tiết rồi thao tác trực tiếp bên trong (bấm nút thao tác trong Hoạt động tự đóng popup xem để mở popup Sửa/Lịch sử/Xóa).
  - Logo vector riêng `LifeLogBrandLogo` tông Baby Blue, hiệu ứng 60fps (`RepaintBoundary`, `DepthCard`, `StaggeredFadeSlide`, `BouncyTap`, `PlusOneBurstButton`, `AnimatedCheckToggle`, `AnimatedCountText`, `XpCelebrationOverlay`, `showDetailInfoSheet`).
  - Đóng gói **offline** cặp font **Be Vietnam Pro** (Regular–ExtraBold) + **JetBrains Mono** (Medium–Bold) trong `assets/fonts/`.
- **Flutter binary trên máy dev:** `C:\Users\17vov\Downloads\flutter\bin\flutter.bat`.

## 2. Folder Map (`lib/` & `assets/`)
```text
lifelog_app/
├── AI_CONTEXT.md                  # Đọc file này đầu tiên
├── LifeLog.apk                    # Bản cài đặt Android Release sẵn sàng cài lên điện thoại thật
├── web/                           # Bản Flutter Web chạy mượt trên trình duyệt Chrome/Edge
├── firestore.rules                # Rules bảo mật đã deploy: `users/{userId}`, `usernames/{username}` (`get`), `email_status/{emailKey}` (`get`)
├── assets/fonts/                  # BeVietnamPro (400..800) + JetBrainsMono (500,700) offline
└── lib/
    ├── main.dart                  # Init Firebase (Android & Web) + Framing di động trên Web Desktop + WallpaperController + KeyboardDismissWrapper
    ├── firebase_options.dart      # Cấu hình chính thức cho cả Android & Web (`lifelog-b0fa3`)
    ├── core/
    │   ├── theme/{app_theme.dart,theme_controller.dart,wallpaper_controller.dart}
    │   ├── constants/{system_quotes.dart,visual_icons.dart}
    │   └── utils/{date_utils.dart,lunar_calendar.dart}
    ├── models/
    │   └── {quote,daily_todo,gamification,activity,eisenhower_goal,day_counter,metric,calendar,journal_entry,future_letter,permanent_note,life_goal,moment}_model.dart
    ├── services/{auth_service,lifelog_repository,local_media_store*,backup_service,moment_photo_cache}.dart
    ├── screens/
    │   ├── auth/auth_screen.dart              # Username + Pass, Đăng ký tự gửi thư xác thực, Quên MK bắt buộc email đã xác thực, Google Sign-In (Android & Web Popup)
    │   ├── settings/settings_screen.dart      # Trang Cài đặt đầy đủ: Chỉnh Avatar, Sửa Tên/@Username, Gửi/Kiểm tra xác thực Email, Đổi/Đặt/Quên MK, Hình nền App, Dark Mode, Xuất/Nhập sao lưu JSON (+ ảnh HD)
    │   ├── home/home_shell.dart               # AppBar (LV, Ngày, Hộp thư, Avatar tùy chỉnh mở Settings) + Midnight auto-rollover + Hình nền toàn màn hình + Dock 7 tab
    │   ├── dashboard/dashboard_tab.dart       # Tab 1: Thanh EXP đa sắc + 5 ô Streak + Khung chào (Kho câu nói real-time stream) + Việc hôm nay + Hoạt động (icon đa sắc) + Đếm ngày (icon đa sắc)
    │   ├── eisenhower/eisenhower_tab.dart     # Tab 2: Ma Trận Eisenhower 4 màu (bấm tròn = done, bấm chữ = Xem chi tiết + Hoàn thành + Chỉnh sửa + Xóa + Đóng)
    │   ├── journal/{journal_tab,future_mailbox_sheet}.dart # Tab 3: Nhật ký kẻ ngang, Thư gửi Tương lai (cấm rút ngắn ngày nhận khi sửa), Ghi chú Vĩnh viễn, Mục tiêu Cuộc đời
    │   ├── metrics/metrics_tab.dart           # Tab 4: Hồ sơ Chỉ số (BMI tự nhận diện cả cm & m, biểu đồ Bezier vẽ mượt, Xem chi tiết)
    │   ├── moments/moments_tab.dart           # Tab 5: Khoảnh khắc (lưu ảnh gốc 100% HD trực tiếp trên local máy qua LocalMediaStore, +20 XP, Feed vs Ô lưới 5/4/3 ô)
    │   ├── calendar/calendar_tab.dart         # Tab 6: Lịch LifeLog (đồng bộ đổi ngày với Header, Âm–Dương VN 1900–2100+, Admin ngày lễ, Sao ⭐)
    │   └── stats/stats_tab.dart               # Tab 7: Thống kê All (đồng bộ đủ 7 nguồn kỷ luật gồm cả Nhật ký, Khoảnh khắc & Mục tiêu Cuộc đời)
    └── widgets/
        └── {premium_ui,xp_streak_card,quote_banner_card,today_todos_card,activities_card,day_counters_card,color_picker_row}.dart
```

## 3. Firestore Data Tree (Tách tuyệt đối theo `users/{uid}`)
- `usernames/{username}`: `{ username, email, uid, updatedAt }` (`allow get: if true`, cấm `list` để tra cứu đăng nhập bằng Username)
- `users/{uid}`: `{ displayName, username?, usernameUpdatedAt?, birthDate?, email, photoUrl, isAdmin (default true), seeded, bankedXp? (int >= 0 — quỹ XP vĩnh viễn bảo lưu khi xóa dữ liệu cũ, đặt lại 0 khi Reset), permanentNoteTabOrder? (List<String> — thứ tự kéo-thả cả phần mặc định & tùy chỉnh), lifeGoalTabOrder? (List<String>), createdAt, updatedAt }`
- `users/{uid}/quotes/{id}`: `{ content (<=300), author (<=80), explanation? (<=600), deletedAt? (Timestamp — xóa mềm lần 1 vào mục Khôi phục), createdAt, updatedAt? }`
- `users/{uid}/dismissed_system_quotes/{quoteId}`: `{ dismissedAt, permanent (false = ở Khôi phục, true = đã xóa vĩnh viễn lần 2), permanentlyDeletedAt? }`
- `users/{uid}/system_quote_explanations/{quoteId}`: `{ explanation (<=600), updatedAt }` (ghi đè lời giải thích cá nhân cho 28 câu mặc định; đã đăng ký trong `backupCollectionNames`)
- `users/{uid}/daily_todos/{id}`: `{ title (<=140), isCompleted, targetDate ("YYYY-MM-DD"), completedAt, createdAt }`
- `users/{uid}/activities/{id}`: `{ name (<=30), color, icon?, showWeek (false), showMonth (true), showYear (true), showTotal (true), isArchived, createdAt }`
- `users/{uid}/activity_logs/{id}`: `{ activityId, loggedDate ("YYYY-MM-DD"), loggedTime ("HH:mm"?), count, note (<=200?), createdAt }`
- `users/{uid}/goals/{id}`: `{ title (<=140), note (<=2000?), quadrant ("DO_FIRST"|"SCHEDULE"|"DELEGATE"|"ELIMINATE"), isCompleted, dueDate (Timestamp?), completedAt, createdAt }`
- `users/{uid}/journal_entries/{id}`: `{ content (<=3000), entryDate ("YYYY-MM-DD"), writtenTime ("HH:mm"), createdAt }`
- `users/{uid}/future_letters/{id}`: `{ title (<=120), content (<=5000), writtenDate ("YYYY-MM-DD"), writtenTime ("HH:mm"), deliverDate ("YYYY-MM-DD"), mediaItems ([{id, type, fileName?}]), isRead, isArchived, createdAt, updatedAt }`
- `users/{uid}/future_letter_media/{mediaId}`: `{ type, fileName?, sizeBytes, chunkCount, isHdOriginal: true, encoding: "binary_blob", inlineBlob? (Blob <= 750 KB), createdAt }` + `users/{uid}/future_letter_media_chunks/{mediaId}_{0000..}`: `{ mediaId, index, dataBlob (Blob <= 750 KB) }` (riêng tư 1 cấp dưới `users/{uid}`, kèm cache `future_letter_media_{uid}`; tự xóa khi gỡ tệp / xóa thư / reset)
- `users/{uid}/permanent_note_sections/{id}`: `{ title (<=40), color, icon?, sortOrder? (int — nhỏ hơn đứng trước, tạo mới hiện đầu, cập nhật batch khi giữ-kéo sắp xếp), createdAt, updatedAt }`
- `users/{uid}/permanent_notes/{id}`: `{ title (<=150), content (<=20000), extraContent? (<=10000), color, icon?, sectionId?, isStarred?, mediaItems ([{id, type: "image"|"video", fileName?}]), createdAt, updatedAt }` (tệp ảnh/video gốc lưu cục bộ dưới `note_media_{uid}`)
- `users/{uid}/life_goal_sections/{id}`: `{ title (<=40), color, icon?, sortOrder? (int — nhỏ hơn đứng trước, tạo mới hiện đầu, cập nhật batch khi giữ-kéo sắp xếp), createdAt, updatedAt }`
- `users/{uid}/life_goals/{id}`: `{ title (<=160), note (<=1000?), targetMilestone (<=32?), category ("YEAR"|"SHORT_TERM"|"LIFETIME"), sectionId?, isStarred?, steps ([{id, title, isDone}]), isCompleted, isArchived?, completedAt, createdAt }`
- `users/{uid}/study_decks/{id}`: `{ title (<=60), description? (<=240), deckType ("GERMAN"|"LANGUAGE"|"GENERAL"), groupName? (<=36), color, icon?, ttsLanguageTag ("de-DE"|"en-US"|"vi-VN"|...), sortOrder?, createdAt, updatedAt }`
- `users/{uid}/study_cards/{id}`: `{ deckId, front (<=240), meaningVi (<=400), meaningEn? (<=300), article? ("der"|"die"|"das"|"die (Pl.)"), partOfSpeech? (<=40), extraForms? (<=200), example? (<=500), exampleVi? (<=500), note? (<=800), customDistractors? (List<String> <=3), masteryLevel (0..3), correctStreak, wrongCount, reviewCount, lastRating? ("FORGOT"|"HARD"|"GOOD"), nextReviewAt?, lastReviewedAt?, isStarred?, createdAt, updatedAt }`
- `users/{uid}/study_state/app_rules` + `study_system_config/app_rules`: lưu **Quy tắc Hệ thống Toàn App** (`AppSystemRulesConfig`: XP 7 nguồn, nhịp Khiên băng, chu kỳ nhắc sao lưu JSON, email Admin & khẩu hiệu).
- `users/{uid}/moments/{id}`: `{ caption (<=2000), momentDate ("YYYY-MM-DD"), momentTime ("HH:mm"), photoIds (List<String>), photoCount, isHdOriginal, createdAt, updatedAt }` (ảnh & video gốc 100% HD lưu **chỉ cục bộ trên bộ nhớ máy** tại `moments_{uid}`, giữ tương thích ngược đọc ảnh `moment_photos` cũ nếu có)
- `shared_media/{mediaId}`: `{ ownerUid, participantUids, type, fileName?, sizeBytes, chunkCount, isHdOriginal: true, encoding: "binary_blob", inlineBlob? (Blob <= 750 KB), createdAt }` + `chunks/{0000..}`: `{ index, dataBlob (Blob <= 750 KB) }` (dùng cho Thư bạn bè, Minh chứng nhóm kỷ luật, Thư Admin; tương thích ngược đọc `inlineBase64`/`data` cũ; **tự xóa hẳn** khi cả 2 bên xóa thư, gỡ minh chứng, xóa/rời nhóm cuối cùng hoặc xóa thư Admin)
- `public_profiles/{uid}`: hồ sơ công khai chứa 1 bản `avatarBlob` (`Blob` tối ưu: giữ nguyên gốc HD nếu `<= 750 KB`, chỉ nén nhẹ HD khi vượt trần 1 MiB của 1 document; **không** lưu trùng trên `users/{uid}`; máy chủ tài khoản luôn giữ 100% file avatar gốc HD ở `avatar_{uid}`)
- `users/{uid}/day_counters/{id}`: `{ title (<=80), referenceDate ("YYYY-MM-DD"), mode ("SINCE"|"UNTIL"), color, icon?, isArchived, createdAt }`
- `users/{uid}/metrics/{id}`: `{ name (<=60), unit (<=20), color, isArchived, createdAt }`
- `users/{uid}/metric_logs/{id}`: `{ metricId, value (double), recordedDate ("YYYY-MM-DD"), note (<=160?), createdAt }`
- `users/{uid}/calendar_events/{id}`: `{ title (<=100), eventDate ("YYYY-MM-DD"), isRecurringYearly, note (<=300?), createdAt }`
- `users/{uid}/system_holiday_overrides/{id}`: `{ title (<=100), note (<=300), month (1..12), day (1..31), isLunar, isDeleted, isCustomSystem, updatedAt }`
- `users/{uid}/starred_days/{isoDate}`: `{ date ("YYYY-MM-DD"), createdAt }`

## 4. Security & Engineering Invariants
1. **Per-UID Isolation:** Mọi thao tác Firestore đều đi qua `LifeLogRepository(uid: user.uid)` dưới `users/{uid}/...` khớp `firestore.rules`.
2. **Google Sign-In v7:** Khởi tạo 1 lần bằng `GoogleSignIn.instance.initialize(serverClientId: ...)` rồi gọi `GoogleSignIn.instance.authenticate()`.
3. **Input Limits & Overflow:** Mọi ô nhập có `maxLength`, mọi danh sách/văn bản hiển thị có `maxLines` + `TextOverflow.ellipsis` **đi kèm Popup Xem chi tiết chỉ đọc (`showDetailInfoSheet`)** để không bao giờ bị mất thông tin dài.
4. **Flutter 3.50+ Material Import:** Luôn dùng `import 'package:material_ui/material_ui.dart';` (KHÔNG dùng `package:flutter/material.dart`).
5. **Expandable Navigation:** Danh sách trang tập trung tại `_kLifeLogModules` trong `home_shell.dart` — thêm trang mới tự động hiện trên **Floating Capsule Dock** cuộn ngang và lưới **Trung tâm tính năng (Module Hub)**.
6. **Gradle RAM & 60fps GPU:** `android/gradle.properties` dùng `-Xmx2G -XX:MaxMetaspaceSize=1G`.

## 5. Build Progress (100% Hoàn thiện)
- [x] **Nhịp 1–4 (Done):** Auth, Firestore 10 streams, XP/Streak RPG, Quote, Daily Todos, Activities (`+1`), Eisenhower 4 màu, Day Counters, Metrics & BMI + Trend Chart, Stats 12 tháng, Lịch Âm–Dương VN UTC+7 & Sao ⭐.
- [x] **Nhịp 5 (Done):** Hệ thống `premium_ui.dart` (`DepthCard`, `StaggeredFadeSlide`, `BouncyTap`, `PlusOneBurstButton`, `AnimatedCheckToggle`, `AnimatedCountText`, `XpCelebrationOverlay`).
- [x] **Nhịp 7 — Baby Blue Edition, Copy Fix, 50-Level RPG & Calendar Admin (Done):**
  - Đổi toàn bộ chủ đạo sang **Baby Blue** (`#D6F1FF` / `#7DD3FC` / `#29B6F6` / `#0284C7`); bỏ toàn bộ nhãn `+15 XP`, `+25 XP`, `+40 XP`, `+10 XP` khỏi UI & toast.
  - Sửa triệt để lỗi không copy được văn bản trong khung nhập (`KeyboardDismissWrapper` bảo vệ `TextFieldTapRegion` & `SelectableText`) + thêm nút **Copy 1 chạm** trong `showDetailInfoSheet`.
  - Bổ sung nút xác nhận **Hoàn thành / Bỏ hoàn thành** + **Đóng** trong popup xem chi tiết **Việc cần làm** (Tổng quan & Lịch) và **Ma trận Eisenhower** (Ma trận & Lịch).
  - **Hoạt động:** thêm chữ `lần` sau số đếm (`Tuần: 3 lần`, `2026: 11 lần`, `Tổng: 24 lần`), bỏ chữ `Năm` thừa.
  - **Lịch:** thêm nút **Chọn ngày** nhảy nhanh bất kỳ (1900–2100+, thuật toán Âm lịch động tự cập nhật 2034+), bỏ chữ *"Mặc định hệ thống"*, thêm tính năng **Admin ngày lễ** (mặc định mọi user là Admin `isAdmin: true`) để chỉnh sửa/thêm/ẩn ngày lễ Dương lịch & Âm lịch + Khôi phục gốc.
  - Đổi thứ tự Taskbar: **Tổng quan → Ma trận → Chỉ số → Lịch → Thống kê** (Thống kê đặt cuối cùng).
  - Cân bằng lại RPG: **50 Cấp độ** & **7 bậc Danh hiệu**, **chỉ tính XP từ 3 nguồn**: Todo `+5 XP`, Hoạt động `+8 XP`, Ma trận `+15 XP` (Quotes & Chỉ số `0 XP`).
- [x] **Nhịp 8 — RPG 100 Cấp Độ, Nhật Ký, Thư Gửi Tương Lai & Mục Tiêu Cuộc Đời (Done):**
  - Mở rộng lên **100 Cấp độ** & **8 bậc Danh hiệu** (*Tân binh Khởi hành* → *Đấng Sáng Tạo Kỷ Nguyên* ở Cấp 100); sau Cấp 100 giữ cấp tối đa 100 và tiếp tục tích lũy XP.
  - Công thức XP mới từ 6 nguồn: Việc cần làm `+10 XP`, Hoạt động `+8 XP`, Ma trận `+15 XP`, Chỉ số `+5 XP`, Nhật ký `+12 XP`, Mục tiêu Cuộc đời `+50 XP`.
  - Thêm tab **Nhật ký** nằm giữa **Ma trận** và **Chỉ số** (6 tab: Tổng quan → Ma trận → Nhật ký → Chỉ số → Lịch → Thống kê):
    - **Nhật ký mỗi ngày:** Giao diện cuốn tập có lề & dòng kẻ ngang, tự tách trang theo từng ngày (ngày mai sang trang mới), chạm dòng xem thời gian viết/đăng đầy đủ, hỗ trợ **Xem nhiều ngày** kèm tìm kiếm & lọc 7/30 ngày.
    - **Thư gửi Tương lai:** Chọn ngày tháng năm tương lai, niêm phong ẩn hoàn toàn nội dung tới ngày nhận; khóa quy tắc sửa nghiêm ngặt (`>1 năm`: sửa trong 30 ngày đầu; `7 ngày–1 năm`: sửa trong 7 ngày đầu; `<7 ngày`: khóa ngay không sửa); quá hạn khóa tuyệt đối không sửa/không xem/không xóa; tới ngày nhận mở khóa đọc trọn vẹn, lưu trữ, xóa; tích hợp nút **Hộp thư** có badge chưa đọc trên Header (tạm ẩn nút Dark Mode khỏi Header, giữ công tắc Dark Mode trong Hồ sơ/Cài đặt).
    - **Mục tiêu Cuộc đời:** Hiển thị mọi ngày, thiết kế Royal Sky & Vàng Kim trang trọng phân biệt rõ với việc trong ngày, hỗ trợ mốc dự kiến, tầm nhìn/ghi chú và hoàn thành `+50 XP`.

- [x] **Nhịp 9 — Multi-Color Polish, Minimal Card Surfaces & Universal Header Inbox (Done):**
  - Phối đa sắc hài hòa trên nền Baby Blue chủ đạo (mỗi tab & thẻ có sắc nhận diện riêng, thanh điều hướng đổi màu theo tab).
  - Bỏ nút Copy thừa trong `showDetailInfoSheet`; bỏ nút Xóa ngoài Việc cần làm (chuyển vào popup chi tiết: Hoàn thành / Xóa / Đóng); bỏ nút Xem/Lưu trữ/Xóa ngoài Đếm ngày (chuyển Lưu trữ/Xóa vào popup xem); bỏ hàng nút ngoài Hoạt động (chuyển Sửa/Lịch sử/Lưu trữ/Xóa vào popup xem, bấm tự đóng popup xem mở popup thao tác); bỏ nút con mắt trong Ma trận; bỏ nút Sửa/Xóa ngoài Thư & Mục tiêu Cuộc đời.
  - Nâng ô nhập Nhật ký lên `3.000` ký tự (tự cuộn trong khung 4 dòng không làm vỡ bố cục).
  - Thiết kế lại nút Thư trên Header thành **Trung tâm Hộp thư & Thông báo** đa kênh (Tất cả / Thư tương lai / Hệ thống / Tin nhắn / Lưu trữ), **chỉ hiện thư khi đã tới ngày nhận** kiểu thông báo.
- [x] **Nhịp 10 — Trang Khoảnh khắc (Photo Diary) trước Lịch (Done):**
  - Thêm tab **Khoảnh khắc** nằm ngay trước tab **Lịch** (7 tab: Tổng quan → Ma trận → Nhật ký → Chỉ số → Khoảnh khắc → Lịch → Thống kê).
  - Chọn nhiều ảnh từ thư viện hoặc chụp mới (tối đa 10 ảnh/lần đăng, ảnh đầu làm ảnh bìa), lưu nén mượt trên Cloud Firestore (`moments` + `moment_photos`) + `MomentPhotoCache` LRU + offline cache 100MB.
  - Chế độ **Bình thường** (nhật ký ảnh kiểu Instagram không avatar/thích/share, kéo ngang xem các ảnh tiếp theo + bộ đếm `1/N` + ngày giờ đầy đủ & câu chuyện) và chế độ **Ô lưới** (5 ô ngang hoặc tùy chỉnh 3/4/5 ô, 1 ô chứa trọn nhiều ảnh của 1 khoảnh khắc), kèm bộ lọc **Mới nhất** (mặc định) / **Cũ nhất** và trình xem ảnh phóng to toàn màn hình.

- [x] **Nhịp 11 — Username Auth, Ảnh gốc HD, Ghi chú Vĩnh viễn, Biểu tượng Đa sắc & Hình nền App (Done):**
  - **Đăng nhập / Đăng ký bằng Username:** Thêm `username` (3–30 ký tự, kiểm tra trùng) vào đăng ký; đăng nhập dùng `Username + Mật khẩu` (hỗ trợ cả email tài khoản cũ); cập nhật `firestore.rules` với collection `usernames/{username}` (`allow get: if true`, cấm `list`) kèm cache cục bộ `SharedPreferences`.
  - **Ảnh Khoảnh khắc HD nguyên bản (+20 XP):** Bỏ hoàn toàn nén/resize `1080px / 70%`, giữ 100% file ảnh gốc bằng cơ chế chia mảnh Firestore (`moment_photos` + `moment_photo_chunks`, 640KB/mảnh) kết hợp cache file gốc trên máy (`path_provider`) và `FilterQuality.high`. Bỏ logo đồng hồ & chữ `x ảnh` ngoài bài ảnh, rút gọn phụ đề `x kỷ niệm · y hình`, cộng `+20 XP` mỗi khoảnh khắc.
  - **Ghi chú Vĩnh viễn & Nhật ký / Mục tiêu Cuộc đời:** Thêm mục **Ghi chú Vĩnh viễn** (`permanent_notes`) ngay trên Mục tiêu Cuộc đời (luôn hiện mỗi ngày không biến mất trừ khi xóa); ẩn cột mốc dự kiến ngoài thẻ Mục tiêu Cuộc đời (chỉ hiện trong chi tiết); bỏ chữ `"ngày"` ở phụ đề Nhật ký để tránh mất số năm.
  - **Streak 5 ô, Thanh EXP cầu vồng, Hoạt động & Chỉ số:** Giảm xuống **5 ô Streak** chống ẩn chữ; nâng cấp thanh EXP đa sắc cầu vồng có bóng kính; ẩn 4 bộ đếm ngoài thẻ Hoạt động (chỉ hiện trong xem chi tiết); rút gọn phụ đề Hồ sơ Chỉ số thành `BMI & Chỉ số cá nhân`.
  - **Biểu tượng nhiều màu sắc & Hình nền ứng dụng:** Thêm thư viện 24 biểu tượng gradient đa sắc (`VisualIcons`, `VisualIconBadge`, `VisualIconPicker`) cho Hoạt động, Đếm ngày và Ghi chú Vĩnh viễn; thêm **Hình nền ứng dụng** (`WallpaperController`, `AppWallpaperBackdrop`) trong Hồ sơ tài khoản với 6 chủ đề nghệ thuật + chọn ảnh nền cá nhân từ thư viện.

- [x] **Nhịp 12 — Bản Flutter Web, Ảnh Khoảnh khắc Local HD, Trang Cài đặt, Hoàn thiện Tài khoản & Xuất/Nhập Sao lưu (Done):**
  - **Flutter Web hoàn chỉnh:** Đăng ký Web App chính thức trên Firebase `lifelog-b0fa3`, cấu hình `DefaultFirebaseOptions.web`, tạo `web/` và tách `LocalMediaStore` đa nền tảng (`local_media_store_io.dart` / `local_media_store_web.dart`) không gọi `dart:io` trên Web; tự đóng khung tỉ lệ di động 440px trên màn hình máy tính.
  - **Lưu ảnh Khoảnh khắc 100% HD nguyên bản trên Local thiết bị:** Lưu trực tiếp vào bộ nhớ máy qua `LocalMediaStore` (không nén, không tốn hạn mức 1 GiB Firestore Spark, giữ tương thích ngược đọc ảnh Cloud cũ).
  - **Xuất / Nhập Sao lưu dữ liệu (`BackupService`):** Xuất toàn bộ 16 collection cá nhân + tùy chọn đóng gói kèm ảnh gốc HD Local ra file `.json` (gửi thẳng lên Google Drive qua Android Share Sheet hoặc tải về máy trên Web) và nhập khôi phục an toàn (`merge: true`, chia lô 400 doc).
  - **Trang Cài đặt (`SettingsScreen`) & Hoàn thiện Tài khoản:** Chỉnh Avatar (lưu local + đồng bộ hồ sơ), sửa Tên hiển thị & đặt/đổi `@username`, tự gửi thư xác thực khi đăng ký, nút gửi lại & kiểm tra xác thực Email, đổi/tạo mật khẩu, và **Quên mật khẩu bắt buộc tài khoản Email đã xác thực** (`email_status/{emailKey}` + đã deploy `firestore.rules` trực tiếp lên `lifelog-b0fa3`).
  - **Sửa trọn bộ lỗi logic:** Cấm rút ngắn ngày nhận khi sửa Thư tương lai; đồng bộ ngày Header ↔ Lịch & tự nhảy ngày qua 00:00 đêm; sửa BMI hỗ trợ cả `m` và `cm`; Kho câu nói cập nhật real-time qua `StreamBuilder`; Thống kê All đồng bộ đủ 7 nguồn kỷ luật; chia lô xóa 400 bản ghi cho Hoạt động & Chỉ số.

- [x] **Nhịp 13 — Ngày sinh mặc định Đếm ngày, Ghi chú Chia Phần + Ảnh/Video, Mục tiêu Cuộc đời Chi tiết, Khóa Username 7 ngày & Xem Avatar (Done):**
  - **Đăng ký kèm Ngày sinh & Dữ liệu mẫu thông minh:** Bắt buộc chọn **Ngày tháng năm sinh** (`birthDate`) khi đăng ký → khi vào app mặc định tự tạo mốc Đếm ngày trôi qua `"Số ngày đã sống từ ngày sinh"` (icon bánh sinh nhật); bỏ hoàn toàn Cân nặng/Chiều cao mẫu gây nhầm lẫn, thay bằng chỉ số hài hước `"Số dư tài khoản: 0 VND"`.
  - **Ghi chú Vĩnh viễn — Chia Phần tách biệt + Đính kèm Ảnh/Chụp ảnh & Video:** Tạo/sửa/xóa các Phần ghi chú (`permanent_note_sections`, VD: *"Java Language"*, *"Tiếng Anh"*...), chọn phần nào chỉ hiển thị ghi chú riêng của phần đó; hỗ trợ đính kèm nhiều ảnh thư viện, chụp ảnh trực tiếp và chọn/quay video (lưu 100% cục bộ `note_media_{uid}`), phóng to ảnh & phát video trực tiếp (`video_player` đa nền tảng qua `note_video_player_dialog.dart`).
  - **Mục tiêu Cuộc đời chi tiết hơn:** Bỏ hoàn toàn dòng giới thiệu thừa dưới tiêu đề; phân loại theo 4 tầm thời gian (**Mục tiêu năm**, **Trước cột mốc tuổi**, **Trung hạn 1–3 năm**, **Mục tiêu cả đời**) kèm bộ lọc nhanh; cho phép chia nhỏ **Các chặng / bước thực hiện** (`LifeGoalStep`) và tick tiến độ % trực tiếp trong xem chi tiết.
  - **Rút gọn phụ đề chống cắt `...`:** Hoạt động bỏ chữ `"Ngày "` (`dd/MM/yyyy`); Thư gửi Tương lai gọn thành `x nhận · y chờ`; Ghi chú Vĩnh viễn gọn thành `x ghi chú`; Mục tiêu Cuộc đời bỏ hẳn phụ đề.
  - **Khóa đổi Username 7 ngày & Xem Ảnh đại diện:** Sau khi chỉnh username sẽ khóa 7 ngày không thể đổi lại (lưu cả Firestore `usernameUpdatedAt` & `SharedPreferences`, vẫn cho đổi Tên hiển thị bình thường); thêm mục **"Xem ảnh đại diện"** phóng to toàn màn hình (`InteractiveViewer`) trong Cài đặt.

- [x] **Nhịp 14 — Rút gọn Đếm ngày sinh, Phần Mục tiêu Cuộc đời tùy chỉnh, Chọn Mọi Màu 2D HSV & Trang Bạn bè + Thông báo Hệ thống Đỏ (Done):**
  - **Đếm ngày sinh gọn 1 dòng:** Rút gọn tiêu đề mốc đếm ngày sinh mặc định thành **`Số ngày đã sống`** (tự cập nhật cả tài khoản đã tạo trước đó).
  - **Mục tiêu Cuộc đời tùy chỉnh Phần giống Ghi chú:** Bỏ mục *Trước tuổi*, chỉ giữ 3 tầm mặc định (`Của năm`, `1–3 năm`, `Cả đời`) + hỗ trợ tạo/sửa/xóa **Phần mục tiêu tùy chỉnh** (`life_goal_sections`, VD: *Sự nghiệp*, *Tài chính*, *Du lịch*...) kèm bộ lọc & gán phần ngay trong trình soạn thảo.
  - **Chọn mọi màu tự do (Full-Spectrum HSV 2D):** Nâng cấp `ColorPickerRow` với 18 màu chọn nhanh + hộp thoại phổ màu 2D Saturation/Brightness, thanh cầu vồng Hue 360°, ô nhập mã `#HEX` trực tiếp giống Web — áp dụng tự động cho toàn bộ Hoạt động, Đếm ngày, Chỉ số, Ghi chú & Mục tiêu.
  - **Trang Bạn bè (`FriendsTab`) & Tích hợp Hộp thư Header:** Thêm tab **Bạn bè** đặt trước **Thống kê** (8 tab, Thống kê vẫn cuối cùng): tìm kiếm & kết bạn qua `@username`, duyệt lời mời, **gửi thư bạn bè**, **gửi nhắc nhở / gợi ý hoạt động** (bạn bè chạm 1 nút thêm thẳng vào danh sách Hoạt động của mình) và **khu vực Admin phát Thông báo Hệ thống màu đỏ** (`system_announcements`) hiển thị tức thì trong Hộp thư Header (`Hệ thống` & `Tin nhắn`); đã deploy live `firestore.rules` mới (`public_profiles`, `friendships`, `friend_messages`, `system_announcements`) lên `lifelog-b0fa3`.

- [x] **Nhịp 15 — Hộp thư Đã xem/Xóa, Trang Admin 3 Cấp (`17vovanloi@gmail.com` tối cao), Thử thách Nhóm Kỷ luật, Thư Hẹn Ngày Bạn bè & Tài liệu GitHub (Done):**
  - **Hộp thư Header hoàn chỉnh:** Bổ sung nút **`Đã xem hết`**, tick đã xem từng thư/tin nhắn/thông báo và **Xóa khỏi hộp thư cá nhân** (kể cả ẩn/xóa Thông báo Hệ thống đỏ riêng cho từng user qua `users/{uid}/dismissed_announcements`).
  - **Trang Admin riêng (`AdminTab`, đặt trước Thống kê — CHỈ HIỆN với Admin):** Phân quyền 3 cấp chặt cả UI & `firestore.rules` (`user_roles/{uid}`): **Admin của Admin** duy nhất `17vovanloi@gmail.com` (toàn quyền cấp & gỡ Admin khác), **Admin** (phát Thông báo Hệ thống màu đỏ & nâng User lên Admin, cấm gỡ lẫn nhau), **Thành viên** (ẩn hoàn toàn tab Admin).
  - **Thử thách Nhóm Kỷ luật (`discipline_groups`):** Tạo nhóm cùng bạn bè (mục tiêu 7–100 ngày), Check-in `+1 Hôm nay`, theo dõi thanh tiến độ nhóm & Streak từng người, bấm **Nhắc nhẹ** bạn chưa check-in và mời thêm bạn bè.
  - **Thư Hẹn Ngày cho Bạn bè:** Mở rộng `FriendMessageModel` thêm `deliverDate`; khi chọn **Hẹn ngày mở**, nội dung bị niêm phong kín cho tới đúng ngày hẹn mới mở khóa đọc và hiện trong Hộp thư Header.
  - **Tài liệu dự án chuẩn GitHub:** Tạo đầy đủ `README.md` (hướng dẫn sử dụng app), `CODE_GUIDE.md` (hướng dẫn chi tiết chức năng code từng file) và cập nhật `.gitignore`.

- [x] **Nhịp 16 — v1.2.0: Recurring Todos, 44 Huy hiệu Ẩn + FX, 7 Font & Cỡ chữ, Gia hạn Ma trận, Kho câu nói Giải thích Ẩn + Xóa 2 lần, & Chính sách Media HD Binary `Blob` (Done):**
  - **Thói quen lặp tự động (`recurring_todos`), 44 Huy hiệu (10 Huy hiệu Ẩn hiếm)** kèm hiệu ứng tia sáng/sao lấp lánh trên thẻ Level, **7 bộ font offline** (có `JetBrains Mono`) & **tùy chỉnh cỡ chữ 80%–120%**.
  - **Ma trận Eisenhower:** gia hạn deadline (`+1/2/3/7/14/30` ngày, tự nhập hoặc chọn ngày giờ, giữ nguyên giờ gốc khi quá hạn) và thu gọn danh sách dài (`Xem thêm / Thu gọn bớt` trên Ma trận & Bạn bè).
  - **Kho câu nói (`QuoteBannerCard`):** bổ sung lời giải thích tiếng Việt cho **28 câu mặc định** (ẩn hoàn toàn bên ngoài, chỉ mở khi bấm biểu tượng **mắt xem** cạnh thùng rác), chỉnh sửa giải thích (lưu riêng override tại `system_quote_explanations`), và **xóa 2 lần** cho cả câu cá nhân (`deletedAt`) lẫn câu mặc định (`permanent: false → true`) trong popup **`Khôi phục câu đã xóa (X)`**.
  - **Phân tách lưu trữ Media 100% gốc HD & Tối ưu Firestore `Blob` (`cloudMediaChunkRawBytes = 750 KB`):**
    - Cá nhân hoàn toàn trên bộ nhớ máy: **Khoảnh khắc (`moments_{uid}`)**, **Ghi chú Vĩnh viễn (`note_media_{uid}`)**, **Avatar gốc HD (`avatar_{uid}`)**.
    - **Thư gửi Tương lai:** lưu **100% gốc HD** lên Firestore riêng tư `future_letter_media` + `future_letter_media_chunks` dạng binary `Blob` + cache cục bộ; tự xóa khi gỡ tệp / xóa thư / `resetAllPersonalData`.
    - **Media chia sẻ (`shared_media`):** chuyển từ `base64` (`450 KB/mảnh`) sang native binary `Blob` (`750 KB/mảnh`) — giữ 100% byte gốc HD, giảm ~25% dung lượng Firestore & ~40% số mảnh reads/writes (tương thích ngược đọc `base64` cũ). Gắn `participantUids` (đồng bộ quyền xóa trong `firestore.rules`) và **tự xóa hẳn** toàn bộ `chunks` + document cha khi **cả 2 bên xóa thư bạn bè** (xóa 1 bên chỉ dọn cache máy người xóa), khi gỡ minh chứng nhóm kỷ luật, khi xóa/rời nhóm cuối cùng hoặc khi xóa thư Admin.
    - **Avatar công khai:** bỏ lưu trùng `avatarBase64` trên `users/{uid}`, chỉ lưu 1 bản `avatarBlob` trên `public_profiles/{uid}` (giữ nguyên gốc HD nếu `<= 750 KB`).

- [x] **Nhịp 17 — v1.3.0: Font mặc định Quicksand, Kho câu nói Search + Sao + Xoay vòng ngày + Giọng nói TTS, Sửa Nhật ký, Ghi chú đổi Phần + Ô bổ sung, & Trình định dạng kiểu Word (Done):**
  - **Font mặc định `Quicksand`:** Đổi `AppTheme.sansFontFamily = 'Quicksand'` và đưa `Quicksand` lên vị trí đầu `ThemeController.availableFonts`.
  - **Giọng nói tiếng Việt (Native Android TTS) & Âm thanh chế độ Rung:** Tích hợp `android.speech.tts.TextToSpeech` (`Locale.forLanguageTag("vi-VN")`) và đặt `AudioAttributes.USAGE_MEDIA` cho cả `AudioTrack` lẫn `TextToSpeech` trong `MainActivity.kt` để chế độ Rung vẫn nghe rõ âm phản hồi & giọng đọc (chỉ tự im ở `RINGER_MODE_SILENT`).
  - **Kho Câu truyền cảm hứng (`QuoteBannerCard`):**
    - `DailyQuoteCycleState` lưu `SharedPreferences` theo `uid`: tự xoay vòng **1 câu/ngày** đi hết 100% kho trước khi xáo trộn chu kỳ mới (chống lặp liền kề ngày hôm trước).
    - Nút **loa** đặt trên hàng header cạnh badge `Hệ thống / Cá nhân`, nút **ngôi sao (`⭐`)** đặt ở hàng hành động dưới cạnh `Kho câu nói`.
    - **Tìm kiếm cụm từ chính xác (`matchesExactSearchPhrase`)** đồng bộ trên toàn bộ 7 ô tìm kiếm toàn app (Kho câu nói, Kính lúp toàn app, Ghi chú Vĩnh viễn, Nhật ký nhiều ngày, Khoảnh khắc, Hồ sơ lý lịch, Admin), **đánh dấu sao (`⭐`)** cho cả câu cá nhân (`quotes.isStarred`) lẫn câu mặc định (`users/{uid}/starred_system_quotes`, đã thêm vào `backupCollectionNames`).
  - **Trình soạn thảo WYSIWYG chuẩn Word (`lib/widgets/rich_text_editor.dart`):** `WysiwygRichTextController`, `RichDocument`, `FormattedRichTextView`, `WysiwygFormattingToolbar` (bọc `TextFieldTapRegion` + `Focus(canRequestFocus: false)` chống mất focus/selection) hỗ trợ hiển thị trực tiếp không ký tự lạ: `H1`, `H2`, **In đậm**, *In nghiêng*, Gạch chân, Gạch ngang, 8 Màu chữ + Xóa màu, **3 kiểu danh sách (`•` dot, `◦` circle, `1.` số tự nối tiếp Enter)** và Trích dẫn — áp dụng cho **MỌI ô nhập kể cả Tiêu đề** của **Thư gửi Tương lai**, **Nhật ký** (đồng bộ màu tím `accentLavender` từ editor → trang sổ → chi tiết) và **Ghi chú Vĩnh viễn** (`renderRichMainTitle` + `renderRichBody`).
  - **Chỉnh sửa Nhật ký:** Bổ sung `LifeLogRepository.updateJournalEntry` + nút **Chỉnh sửa** trong chi tiết dòng nhật ký (`_openJournalEditorSheet`) cho sửa cả 10 cảm xúc lẫn nội dung WYSIWYG (`15.000` ký tự).
  - **Ghi chú Vĩnh viễn:** Hỗ trợ **tìm kiếm cụm chính xác, sắp xếp (`Mới cập nhật / Cũ nhất / Tên A → Z / Sao ưu tiên`), đánh dấu sao (`isStarred`) & lọc (`Tất cả / Đánh sao / Ảnh-Video / Có bổ sung / Mọi phần`)**, chuyển Phần dạng `Wrap`, nâng giới hạn ký tự (`5.000` nhanh / `20.000` chính), thêm ô **`extraContent` (`10.000` ký tự, tùy chọn)** hiển thị thành khối `NỘI DUNG BỔ SUNG` trong chi tiết & lập chỉ mục Tìm kiếm toàn app.
  - **Nâng phiên bản `1.3.0+4` (`v1.3.0`):** Cập nhật đồng bộ `pubspec.yaml`, `SettingsScreen`, `AppGuideSheet`, `README.md`, `CODE_GUIDE.md` và `AI_CONTEXT.md`.

- [x] **Nhịp 18 — v1.5.0: Gỡ bỏ hoàn toàn module Học tập / Tiếng Đức, giữ Admin Quy tắc Toàn App (XP 7 nguồn), Lịch Streak ngọn lửa Duolingo & Điều chỉnh quy tắc cộng/trừ/bảo lưu XP (Done):**
  - **Mở rộng màu chữ WYSIWYG (`lib/widgets/rich_text_editor.dart`):** Bảng **20 màu chuẩn Sáng/Tối** + nút **`16M màu`** mở `showFullSpectrumColorPicker` (2D HSV + `#HEX`), kết hợp pha sắc chủ đạo nhẹ `_tintedSectionInk` cho chữ mặc định của Nhật ký, Ghi chú Vĩnh viễn & Mục tiêu.
  - **Gỡ bỏ hoàn toàn module Học tập / Tiếng Đức:** Xóa toàn bộ 19 file `german_*.dart`, `study_model.dart`, `screens/study/*`, gỡ tab Học tập khỏi `HomeShell` & Module Hub, gỡ khỏi `GlobalSearchSheet` (đồng bộ lại chỉ số tab Chỉ số = 3, Khoảnh khắc = 4, Lịch = 5, Bạn bè = 6, Admin = 7), `StatsTab`, `LifeLogWrappedSheet`, `AdminTab`, `AppGuideSheet`, `SettingsScreen` & tài liệu; giữ nguyên **Bảng Quy tắc Hệ thống Toàn App** (`AppSystemRulesConfig` 7 nguồn XP) cho Admin.
  - **Điều chỉnh quy tắc XP công bằng:** Hủy/bỏ tick hoàn thành hoặc xóa Nhật ký / lượt Hoạt động (`+1`) / mốc Chỉ số / Khoảnh khắc sẽ tự trừ lại XP; xóa Nhiệm vụ hằng ngày, Mục tiêu Ma trận hoặc Mục tiêu Cuộc đời **đã đánh dấu hoàn thành** vẫn bảo lưu nguyên XP theo đúng mức XP Admin cấu hình (`bankedXp`).
  - **Lịch Streak ngọn lửa kiểu Duolingo (`streak_calendar_sheet.dart`) & Thống kê 7 nguồn (`stats_tab.dart`):** Biểu tượng ngọn lửa vector 2 tầng cam–vàng, biểu đồ 12 tháng đa nguồn (`Hoạt động +1 ↔ Toàn app 7 nguồn`) + Nhịp điệu tuần T2–CN.
  - **Kho Lưu Trữ Cá Nhân 100% cục bộ (`vault_model.dart`, `vault_local_service.dart`, `screens/vault/{vault_tab,vault_inline_media,vault_media_viewer}.dart`):** Trang mới tại Tab 6 (`shortLabel: 'Kho'`, ngay sau Khoảnh khắc; Lịch=6, Bạn bè=7, Admin=8) thiết kế **Feed hiển thị trực tiếp kiểu Khoảnh khắc** (Ảnh HD không cắt chữ, `VaultInlineVideoPlayer` phát trực tiếp từ bộ nhớ máy, `VaultInlineAudioPlayer` sóng âm trực quan, `VaultInlineDocumentPreview` đọc nhanh TXT/MD/JSON) kèm chuyển đổi Feed ↔ Ô lưới 2/3 ô; thanh **Header/Taskbar Phần & Mục nhỏ** kéo thả ngang (`ReorderableListView.builder` + `reorderSiblingFolders`) hỗ trợ lồng nhiều cấp (`parentId`), tải lên Video/Ảnh/Ghi âm/Mọi định dạng tệp 100% gốc không nén lưu trên bộ nhớ máy (`personal_vault_{uid}`, 0 byte Cloud) bằng streaming copy (`copyRawFileFromPath`), Ghi âm trực tiếp AAC 192kbps (`MainActivity.kt` + `RECORD_AUDIO`), trích ảnh bìa video (`MediaMetadataRetriever`), xuất tệp lớn streaming ra Thư viện/Downloads & `GlobalSearchSheet`.
  - **Đồng bộ triệt để Quy tắc Hệ thống Admin (`AppSystemRulesConfig`), Ẩn/Hiện phần Ghi chú & Tick Done tùy chọn (`gamification_model.dart`, `xp_streak_card.dart`, `streak_calendar_sheet.dart`, `notification_service.dart`, `daily_ritual_card.dart`, `permanent_note_model.dart`, `journal_tab.dart`, `backup_service.dart`):**
    - `GamificationSummary` lưu động `maxStreakFreezes` & `streakDaysPerFreeze` từ `AppSystemRulesConfig`, đồng bộ chuẩn hiển thị `Khiên băng: X/max` trên Trang tổng quan (`XpStreakCard`), Lịch Streak (`StreakCalendarSheet`), Thông báo nhắc giữ chuỗi (`NotificationService`), `daysUntilNextFreeze`, `+xpPerJournal XP` ở `DailyRitualCard`, `+xpPerLifeGoal XP` ở `JournalTab`, `SettingsScreen.didUpdateWidget` & ưu tiên timestamp `updatedAt` mới nhất trong `watchAppSystemRules`.
    - **Nút con mắt Ẩn/Hiện phần Ghi chú Vĩnh viễn trên thanh tiêu đề** (`hiddenPermanentNoteSectionIds` lưu Firestore + Backup JSON): ẩn hoàn toàn mục của phần được chọn khỏi chế độ `"Mọi phần"` — chỉ hiển thị khi người dùng ấn trực tiếp vào đúng phần đó (bỏ thanh 3 nút rườm rà `Kiểu / Ẩn khỏi Mọi phần / Kèm tick Done` và bỏ ẩn/hiện trên Mục tiêu để thanh tiêu đề gọn đẹp).
    - **Dấu tick hoàn thành (`Done`) tùy chọn trong Chi tiết**: giữ công tắc bật tự do `hasDoneCheckbox` + `isDone` trong cửa sổ Chi tiết tạo/sửa Ghi chú Vĩnh viễn và ô tick trực tiếp trên thẻ khi ghi chú có bật Done.
  - **Trang Học tập & Album Từ vựng mới — đặt ngay sau Nhật ký (Tab 3; Chỉ số=4, Khoảnh khắc=5, Kho=6, Lịch=7, Bạn bè=8, Admin=9, Thống kê cuối cùng)** (`study_model.dart`, `screens/study/{study_tab,study_session_sheet}.dart`, `lifelog_repository.dart`, `global_search_sheet.dart`, `home_shell.dart`):
    - **Tiếng Đức là trung tâm + đa chủ đề**: Quản lý Album (`study_decks`) theo 3 loại (`GERMAN` mặc định / `LANGUAGE` / `GENERAL`), nhóm chủ đề, kéo-thả sắp xếp, ôn gộp nhiều Album, và thẻ học (`study_cards`) hỗ trợ màu mạo từ `der / die / das`, phím nhanh `ä ö ü ß`, nghĩa Việt + nghĩa Anh, từ loại, dạng bổ sung (số nhiều / chia động từ / phiên âm), ví dụ, mẹo nhớ, bẫy trắc nghiệm, dán hàng loạt (Bulk Paste tự tách `der/die/das`) & phát âm TTS đa ngôn ngữ (`de-DE`, `en-US`, `vi-VN`...).
    - **3 chế độ ôn tập cốt lõi**: **Flashcard lật 3D** (SRS 1→3→7→14→30 ngày), **Trắc nghiệm 4 đáp án thông minh** (4 tầng ưu tiên chọn đáp án nhiễu: bẫy tự đặt → cùng Album cùng từ loại → cùng Album → mượn Album cùng chủ đề khi < 4 từ; cộng thêm chế độ đố **Mạo từ `der/die/das`** cho danh từ Tiếng Đức), và **Nối từ theo vòng** (tự cân bằng 4–5 cặp/vòng, đếm giờ & độ chính xác).
    - Tự động đăng ký vào `backupCollectionNames` (Sao lưu JSON + Reset) và `GlobalSearchSheet` (`SearchResultCategory.study`, nhảy đúng Tab 3 & Album).

- [x] **Nhịp 19 — v1.6.0: Nâng cấp Học tập (Gõ từ, Phiên 10/20/30, Tự đọc TTS & Nghe rảnh tay, Chống trùng & Xuất `|` / `.json`), Tối ưu Firestore & Lazy-build Tab (Done):**
  - **Pure Study Engines (`lib/models/study_model.dart`):** `StudySessionSampler.pickCards` (10 / 20 / 30 / Tất cả, ưu tiên `Chưa nhớ → Hơi quên → Mới/Đến hạn → Đã thuộc` rồi xáo ngẫu nhiên), `StudyDuplicateFinder` (tôn trọng cặp danh từ khác giống tiếng Đức như `der See` vs `die See` + phân tách `partitionBulkDrafts`), `StudyBulkExporter.exportDeckToPipeText` (7 cột `|` tương thích 100% `StudyBulkImportParser`), `StudyTypingEvaluator` (chấm mạo từ `der/die/das` + chính tả + nhắc viết hoa danh từ Đức), `StudyJsonCodec` (`lifelog_study_v1` + fallback đọc `lifelog_backup_v1`).
  - **Phiên ôn tập & Nghe rảnh tay (`lib/screens/study/study_session_sheet.dart`):** Chế độ thứ 4 `StudySessionMode.typing` (`Gõ từ` với nút `der/die/das`, phím tắt `ä ö ü ß Ä Ö Ü`, gợi ý chữ cái đầu & ôn lại từ gõ sai cuối phiên), nút **Tự đọc TTS** trên Flashcard, và trình phát **`showStudyHandsFreeListeningSheet`** (tự đọc nối tiếp Từ gốc → Nghĩa Việt → Câu ví dụ, chọn nhịp nghỉ, lặp/trộn, tự dừng sạch khi đóng).
  - **Trang Học tập (`lib/screens/study/study_tab.dart`):** Bộ chọn số thẻ mỗi phiên (`10 / 20 / 30 / Tất cả`), nút `Nghe` rảnh tay, lưới 2×2 cho 4 chế độ ôn tập, sửa chuẩn `needsReview(now)` (bấm *Đã thuộc* rời ngay khỏi *Cần ôn* cho tới ngày hẹn SRS), thêm nhóm **Mới thêm** (`isNewlyAdded`: còn hiệu lực 3 ngày / tốt nghiệp sớm sau 3 lần đúng / luôn giữ nếu chưa ôn lần nào), bộ lọc `Cũ >30 ngày`, sắp xếp `Cũ nhất`, hộp thoại giải thích trạng thái `?`, chế độ **Chọn nhiều (`Chọn`)** để **Chuyển Album / Đổi trạng thái / Xóa hàng loạt** trực tiếp trên Firestore, cảnh báo trùng từ trực tiếp trong Card Editor & Bulk Paste, và menu `Xuất / Nhập` (Sao chép dạng `|`, Xuất/Nhập riêng `.json`).
  - **Tối ưu Firestore & Hiệu năng App (`lib/services/lifelog_repository.dart`, `lib/screens/home/home_shell.dart`):** Bỏ ghi trường `null`/rỗng/mặc định khi tạo `study_decks` & `study_cards`, dùng `FieldValue.delete()` khi xóa trắng trường hoặc `resetStudyDeckProgress` (giảm ~50% kích thước doc), nâng cấp `deleteStudyDeck(..., knownCardIds)` xóa triệt để mọi thẻ con + deck trên Firestore theo lô 400 doc, và chuyển `HomeShell` sang **Lazy-build từng tab** (`_activatedTabIndices` + `screenBuilders`) để giảm đáng kể thời gian khởi động & bộ nhớ RAM.

## 6. Bảng giới hạn ký tự đầu vào (`maxLength` — 100% ô nhập)
- **Khoảnh khắc:** Câu chuyện `2000` | tối đa `10` ảnh gốc HD/khoảnh khắc
- **Ghi chú Vĩnh viễn:** Tên phần `40` | Tiêu đề `150` | Nhập nhanh `5000` | Nội dung chính `20000` | Nội dung bổ sung `10000` | tối đa `12` ảnh/video đính kèm
- **Nhật ký:** `15000` / dòng | **Thư tương lai:** Tiêu đề `120`, Nội dung `20000`
- **Mục tiêu Cuộc đời:** Tên `160` | Cột mốc `32` | Tên chặng `100` | Tầm nhìn/Ghi chú `1000`
- **Tên hoạt động:** `30` | **Ghi chú hoạt động (+1):** `200`
- **Tên cột mốc Đếm ngày:** `80`
- **Việc cần làm (Tổng quan & Lịch):** `140`
- **Câu nói Quote:** `300` | **Tác giả Quote:** `80`
- **Ma Trận Eisenhower:** Tiêu đề `140` | Ghi chú chi tiết `2000`
- **Hồ sơ Chỉ số:** Tên `60` | Đơn vị khác `20` | Giá trị số `15` | Ghi chú `160`
- **Sự kiện Lịch tự chỉnh:** Tên `100` | Ghi chú `300`
- **Tài khoản (Auth):** Tên hiển thị `50` | Username `30` | Email `120` | Mật khẩu `64`
