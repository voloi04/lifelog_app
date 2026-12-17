# LifeLog v1.5.0 — Ứng dụng Kỷ luật Cá nhân, Nhật ký Cảm xúc, Học Tiếng Đức A1–C2 (Admin CMS Tự chủ) & Thống kê Toàn diện

> **LifeLog** là ứng dụng đa nền tảng (**Android & Web**) xây dựng bằng **Flutter + Firebase**, sử dụng font mặc định **Quicksand** cùng **7 bộ Font chữ tiếng Việt offline** (*Quicksand, Nunito Sans, JetBrains Mono, Plus Jakarta Sans, Lora, Lexend, Be Vietnam Pro*) kết hợp bảng màu **Baby Blue · PANTONE 2027 Aqua Splash (`#85CED1`) · Cute Pink** và **Quốc kỳ Đức (`Schwarz · Rot · Gold`)** cho không gian học tập, giúp bạn xây dựng kỷ luật mỗi ngày, học **Tiếng Đức chuyên nghiệp A1 → C2**, sưu tầm **44 Huy hiệu Thành tựu & 10 Huy hiệu Ẩn**, viết nhật ký/ghi chú/thư với **trình định dạng kiểu Word (20 màu + 16 triệu màu)**, nghe giọng nói TTS, xuất **LifeLog Wrapped** (Sáng & Tối) và đồng hành cùng bạn bè qua **Nhóm Thử thách Kỷ luật**.

---

## Điểm nổi bật trên phiên bản v1.5.0

- **Sửa lỗi Trung tâm tính năng (`Module Hub`)**: Khắc phục hoàn toàn lỗi lệch nhãn thông số và ô xám lỗi trên thẻ thứ 10 (*Thống kê All*) do thiếu nhãn của *Học Tiếng Đức*; ánh xạ an toàn theo định danh phân khu cho đủ cả 10 phân khu.
- **Hệ thống Quản trị CMS Tự chủ 100% cho Admin (Học Tiếng Đức & Toàn App — không cần lập trình lại)**:
  - **Admin chỉnh sửa & thêm ví dụ trực tiếp cho MỌI từ vựng có sẵn (`1.020+ từ`)**: Mở bất kỳ từ nào → chạm nút bút chì hoặc **`+ Thêm ví dụ`** để sửa nghĩa, giải thích, thêm không giới hạn câu ghép/ví dụ, ẩn từ hoặc khôi phục về bản gốc.
  - **Tìm & Sắp xếp nhanh Chủ đề**: Thanh **`Tìm nhanh chủ đề`** mở popup tìm tức thì qua 46+ chủ đề theo tiếng Việt/Đức/CEFR (Admin bấm bút chì sửa mọi chủ đề có sẵn ngay trong danh sách), kèm 5 kiểu sắp xếp chủ đề (*Giáo trình, A → Z, Nhiều từ nhất, Ưu tiên chưa thuộc, Đã thuộc cao nhất*).
  - **Studio CMS Tiếng Đức 5 Tab + Nhập/Xuất JSON hàng loạt**: Quản lý tập trung *Luật 6 Game*, *1.020+ Từ vựng*, *46+ Chủ đề*, *27+ Bài Ngữ pháp* (sửa toàn bộ lý thuyết + mini-quiz & **tạo thêm Bài Ngữ pháp mới Bài 28+**), *Bộ câu hỏi Thử thách* và **Sao chép / Dán JSON** để nhập nhanh hàng chục từ mới kèm ví dụ hoặc sao lưu cấu hình CMS.
  - **Bảng Quy tắc Hệ thống Toàn App (`AppSystemRulesConfig`)**: Admin tự chỉnh điểm XP của cả **8 nguồn kỷ luật**, nhịp tặng **Khiên băng** & trần khiên, chu kỳ **nhắc sao lưu JSON**, email liên hệ Admin & khẩu hiệu hiển thị trong Cài đặt.
  - **Chú giải 4 Trạng thái & 6 Cấp độ ghi nhớ (`0 → 5`)**: Nút `?` ngay bên cạnh trạng thái ghi nhớ trong chi tiết từ giải thích rõ *Chưa học*, *Cần ôn (0/5)*, *Hơi nhớ (1/5–2/5)* và *Đã thuộc (3/5 Mới thuộc → 4/5 Nhớ vững → 5/5 Thành thạo tối đa)*.
- **Sửa lỗi Tần suất hoạt động & Mở rộng mạnh trang `Thống kê All`**:
  - **Biểu đồ 12 tháng đa nguồn & Chi tiết tháng**: Bổ sung nút chuyển **`Hoạt động (+1)` ↔ `Toàn app (8 nguồn)`**, chống tràn cột ở cỡ chữ 120% (`LayoutBuilder`), và khi chạm vào bất kỳ cột tháng `T1–T12` sẽ hiện khung phân tích chi tiết số ngày tích cực + từng nhóm kỷ luật của tháng đó.
  - **Sửa chuẩn mẫu số `%` Bảng tổng kết Hoạt động**: Chia đúng theo tổng lượt của các hoạt động đang theo dõi (tổng chia đúng 100%, hiển thị tách bạch lượt từ hoạt động đã lưu trữ/xóa nếu có).
  - **Thống kê Học Tiếng Đức (`A1 → C2`) chuyên sâu**: 4 KPI (Từ đã thuộc + phân bổ Cấp 3/4/5, Cần ôn & Đánh sao, Tiến độ Ngữ pháp, Số phiên & Độ chính xác `%`), 6 thanh tiến độ Goethe CEFR `A1–C2`, cùng kỷ lục & số ván của cả 6 chế độ chơi.
  - **Nhịp điệu Tuần (`T2 → CN`) & Hiệu suất Kỷ luật**: Biểu đồ 7 ngày trong tuần tìm ra ngày phong độ cao nhất, cường độ lượt/ngày tích cực và 3 thanh tỷ lệ hoàn thành (Việc cần làm, Ma trận Q1–Q4, Lộ trình Mục tiêu lớn).

### Các tính năng cốt lõi kế thừa từ v1.4.0

- **Kho Câu truyền cảm hứng (Tìm kiếm cụm chính xác, Đánh dấu sao, Xoay vòng mỗi ngày & Giọng nói TTS)**:
  - **Xoay vòng 1 câu mỗi ngày không trùng lặp**: Tự động rút 1 câu mới mỗi ngày cho tới khi xuất hiện đủ toàn bộ kho rồi mới xáo trộn chu kỳ tiếp theo (không lặp liền ngày hôm trước).
  - **Giọng nói tiếng Việt (Android Text-to-Speech)**: Nút **loa** đặt gọn ở góc trên kế bên nhãn `Hệ thống / Cá nhân` (và trong từng dòng Kho câu nói / popup chi tiết), phát qua kênh `USAGE_MEDIA` nên nghe rõ cả khi máy bật chế độ Rung (bấm lại để dừng ngay).
  - **Tìm kiếm cụm chính xác & Đánh dấu sao (`⭐`)**: Tìm chính xác theo đúng cụm từ liên tiếp (không tách chữ đơn lẻ, đồng bộ toàn bộ ô tìm kiếm trong app); gắn sao ngay hàng dưới thẻ trang chủ & trong kho, lọc nhanh **`Tất cả` / `Đánh sao`**.
  - Vẫn giữ trọn **28 lời giải thích ẩn trong nút mắt xem**, sửa nội dung/tác giả/giải thích câu cá nhân và **xóa 2 lần** với mục **Khôi phục**.
- **Trình soạn thảo WYSIWYG chuẩn Word (Hiển thị tức thì, 0 ký tự lạ — áp dụng cho MỌI ô nhập kể cả Tiêu đề)**: Hỗ trợ **Tiêu đề H1 / H2**, **In đậm**, *In nghiêng*, Gạch chân, Gạch ngang, **20 Màu chữ chọn nhanh + bộ chọn 16 triệu màu (2D HSV + `#HEX`) + Xóa màu**, **3 kiểu danh sách (`•` dot bullet, `◦` circle bullet, `1. 2. 3.` đánh số tự động nối tiếp Enter)** và **Trích dẫn (`>`)** ngay trực tiếp trong ô nhập cho **Nhật ký**, **Ghi chú Vĩnh viễn** (nhập nhanh, tiêu đề, nội dung chính & nội dung bổ sung) và **Thư gửi Tương lai** (tiêu đề & nội dung).
- **Chỉnh sửa Nhật ký trực tiếp & Sắc chữ chủ đạo tinh tế**: Bấm nút **Chỉnh sửa** trong chi tiết dòng nhật ký để cập nhật lại nội dung (tối đa `15.000` ký tự, WYSIWYG chuẩn màu tím Nhật ký) và cảm xúc bất cứ lúc nào. Nội dung chữ mặc định của **Nhật ký**, **Ghi chú Vĩnh viễn** và **Mục tiêu** được pha nhẹ sắc màu chủ đạo riêng (tím Nhật ký / màu thẻ Ghi chú / màu phần Mục tiêu) hài hòa trên cả Sáng & Tối.
- **Trang `Học tập` — Tiếng Đức Chuyên Nghiệp (`Deutsch Studio A1 → C2`, giao diện Quốc kỳ Đức Đen · Đỏ · Vàng có hiệu ứng, đặt ngay sau Nhật ký)**:
  - **Thiết kế Quốc kỳ Đức `Schwarz (#14161A) · Rot (#DC2626) · Gold (#FACC15)` có hiệu ứng ánh kim**: Thẻ tiêu đề cờ Đức có ánh sáng vàng kim lướt chéo mượt mà, dải 3 sắc cờ Đức ở đỉnh modal & Đấu trường luyện tập, phân tầng màu tương phản nổi bật trên cả chế độ Sáng lẫn Tối.
  - **Giáo trình Tiếng Đức chuẩn Goethe / GDS `A1 → C2` tích hợp sẵn + Thêm thủ công linh hoạt**: **46 chủ đề thực tế, công nghệ & học thuật · 1.020 từ vựng chọn lọc** (`A1: 318`, `A2: 276`, `B1: 124`, `B2: 140`, `C1: 96`, `C2: 66` — bổ sung thêm 6 chủ đề Đời sống A1–A2 thiết thực & 5 chuyên đề Công nghệ / Lập trình IT / AI / An ninh mạng / Lượng tử), kết hợp nút **`Thêm chủ đề`** và **`Thêm từ & ví dụ`** cho phép tự thêm không giới hạn từ vựng, nhiều nghĩa & **nhiều câu ghép / câu ví dụ** kèm nghe thử TTS `de-DE` (tự động lưu Firestore & Sao lưu JSON).
  - **Sắp xếp & Lọc đa tiêu chí cho Từ vựng và Ngữ pháp**: 6 kiểu sắp xếp từ vựng (`Giáo trình A1 → C2`, `Chữ cái A → Z`, `Z → A`, `Trình độ C2 → A1`, `Ưu tiên Cần ôn SRS`, `Ưu tiên Đánh sao`), **14 chip lọc nhanh** (`Tất cả`, `Từ tự tạo`, `der`, `die`, `das`, `Danh từ`, `Động từ`, `Tính từ`, `Trạng từ`, `Cụm / Nối`, `Cần ôn`, `Chưa học`, `Đã thuộc`, `Đánh sao`), cùng tìm kiếm cụm chính xác, lọc trạng thái (`Tất cả / Chưa học / Đã xong`) & 4 kiểu sắp xếp cho Ngữ pháp.
  - **Đấu trường 6 chế độ Chơi, 8 Phạm vi Ôn tập, Vòng xoay không lặp từ & Quản trị Admin**: **Săn mạo từ `der/die/das`** (tự động bù đủ 15 câu cùng trình độ), **Điền từ vào câu** (*đoán từ điền chỗ trống `______` trong câu ví dụ Đức kèm dịch nghĩa, chuyển mượt giữa 4 đáp án & Tự gõ `ä ö ü ß`*), **Ghép cặp tốc độ**, **Flashcard 3D SRS** (nút `Lật thẻ` gọn gàng), **Xem nghĩa gõ chữ Đức**, **Trắc nghiệm & Chế độ Nghe**, cùng **Bộ câu hỏi Thử thách của Admin**. Chọn luyện riêng **Từ đã thuộc (Ôn lại)**, **Từ hay sai / Chưa vững**, **Từ chưa học (Mới)**, **Cần ôn (SRS)**, **Đánh sao**, **Từ tự tạo** hay theo chủ đề; từ trả lời **ĐÚNG** tự động ẩn khỏi lượt sau cho đến khi hoàn thành hết toàn bộ phạm vi (từ **SAI** vẫn xuất hiện lại để ôn chắc).
  - **Giáo trình trọn bộ 27 bài Ngữ pháp Tiếng Đức `A1 → C2` (162 câu bài tập logic không lộ đáp án)**: Bao phủ trọn lộ trình từ căn bản A1 đến nâng cao **C2** (*Tiểu từ tình thái bản ngữ `Modalpartikeln`*, *Giả định quá khứ & `als ob / als`*, *Định ngữ phân từ mở rộng & Văn phong học thuật C2*), mỗi bài có bảng công thức, ví dụ đọc TTS & đủ **6 câu bài tập** chấm điểm ngay.
- **Nâng cấp Mục tiêu, Lịch Streak kiểu Duolingo & Phần kéo-thả cho Ghi chú + Mục tiêu**:
  - **Tìm kiếm, Sắp xếp, Đánh dấu sao (`⭐`) & Lọc Mục tiêu**: Tìm kiếm theo cụm chính xác (cả tiêu đề, lộ trình, ghi chú, tên phần), sắp xếp với **Mặc định** (*ưu tiên mục chưa xong viết trước hiện trước, đẩy mục đã xong xuống dưới cùng*) cùng `Mới nhất / Sao ưu tiên / Tiến độ cao / Tên A → Z`, gắn sao trên từng dòng & trong chi tiết, lọc nhanh (`Tất cả / Đánh sao / Đang làm / Đã xong / Có lộ trình`).
  - **Giữ & kéo sắp xếp MỌI Phần (cả Phần mặc định lẫn Phần tùy chỉnh)**: Phần mới tạo tự động xuất hiện ở vị trí đầu tiên; giữ và kéo ngang (tốc độ cuộn êm tay, lướt nhanh mới chạy nhanh) để đổi thứ tự cả `Ghi chú chung`, `Tất cả / Trong năm / 1–3 năm / Cả đời` và phần tự tạo; tên phần dài tự động rút gọn mượt mà bằng `...`.
  - **Lịch Streak nâng cao kiểu Duolingo**: Chạm vào biểu tượng ngọn lửa / thanh Streak trên thẻ Level để mở lịch theo tháng hiển thị trực quan chuỗi **Streak liên tục**, **Ngày hoạt động** trong tháng (dải lửa nối liền chuỗi), **Đóng băng** (Khiên băng tự cứu), **Bỏ lỡ** và chi tiết từng ngày.
  - **LifeLog Wrapped đồng bộ 100% với Thống kê**: Đổi nhãn thành **`Tổng ngày hoạt động`** và đồng bộ đủ cả **8 nguồn hoạt động** (gồm thêm Ma trận, Chỉ số và Check-in Nhóm Kỷ luật) để khớp tuyệt đối với *Số ngày tích cực* trong Thống kê.
- **Bảo toàn XP vĩnh viễn khi xóa & Chống spam Hoạt động (`+1`)**:
  - **Không bao giờ tụt XP / rớt Level khi xóa dữ liệu cũ**: Xóa mục tiêu đã hoàn thành, việc làm đã tick, nhật ký, chỉ số, hoạt động hay khoảnh khắc sẽ tự động bảo lưu toàn bộ XP đã đạt vào `bankedXp` (đồng bộ cả trong gói sao lưu JSON); hoàn thành mục mới tiếp tục cộng thẳng lên trên.
  - **Chống spam Hoạt động (`+1`)**: Giãn cách tối thiểu **60 giây** giữa 2 lần `+1` cùng hoạt động (10 giây khi ghi bù ngày khác), giới hạn **10 lần/ngày/hoạt động** và trần cộng XP **3 lần/hoạt động/ngày (`+24 XP`) · tối đa 12 lần/ngày toàn app (`+96 XP`)** (các lần vượt trần vẫn ghi nhận vào thống kê lịch sử).
- **Nâng cấp Ghi chú Vĩnh viễn (Tìm kiếm, Sắp xếp, Đánh dấu sao, Lọc & Ô bổ sung)**: Dễ dàng **đổi Phần/Thư mục** ngay khi chỉnh sửa, **tìm kiếm cụm chính xác**, **sắp xếp** (`Mới cập nhật / Cũ nhất / Tên A → Z / Sao ưu tiên`), **đánh dấu sao (`⭐`)** & **lọc** (`Tất cả / Đánh sao / Ảnh-Video / Có bổ sung / Mọi phần`), mở rộng giới hạn nhập lên **`20.000` ký tự** (nhập nhanh `5.000`) và thêm **ô Nội dung bổ sung (tùy chọn — `10.000` ký tự)**.
- **Âm thanh phản hồi nghe rõ ở chế độ Rung**: Chuyển `AudioTrack` & `TextToSpeech` sang kênh `USAGE_MEDIA` — máy ở chế độ Rung vẫn nghe rõ âm phản hồi, chỉ tự im khi máy ở chế độ Im lặng hoàn toàn (`RINGER_MODE_SILENT`).
- **Font mặc định mới `Quicksand` + 7 Font offline & Cỡ chữ (80% – 120%)**: Giao diện bo tròn thân thiện mặc định với **Quicksand**, hỗ trợ chuyển nhanh 7 bộ font offline (*Quicksand, Nunito Sans, JetBrains Mono, Plus Jakarta Sans, Lora, Lexend, Be Vietnam Pro*).

- **Thói quen lặp tự động (Recurring Todos)**: Tạo việc cần làm lặp theo **Mỗi ngày / Thứ 2–6 / Cuối tuần / Hằng tuần (T2–CN) / Hằng tháng (ngày 1–31)** để app tự sinh việc đúng ngày, kèm popup bật/tạm dừng/xóa quy tắc.
- **Kho 44 Huy hiệu Thành tựu & 10 Huy hiệu Ẩn siêu hiếm + Hiệu ứng trên thẻ Level**: Biểu tượng Ổ khóa riêng mở kho sưu tầm (*LV.100 Đấng Sáng Tạo*, *Tình bạn Bền Vững 30 ngày*, *Bất Tử Nhờ Khiên Băng — 10 lần cứu chuỗi*, *Cú Đêm Chăm Chỉ*, *Người Dậy Sớm*, *Chiến Thần Toàn Năng*...); chạm huy hiệu ẩn để giải mã cách mở và **gắn 1 huy hiệu đã sở hữu lên thẻ Level kèm hiệu ứng tia sáng quét chéo, hào quang & sao lấp lánh**.
- **Nâng cấp Kho Câu truyền cảm hứng (Giải thích ẩn, Sửa câu cá nhân & Xóa 2 lần)**: Tích hợp sẵn lời giải thích tiếng Việt cho **đủ 28 câu mặc định** (ẩn hoàn toàn bên ngoài, chỉ hiện khi bấm **biểu tượng con mắt** cạnh thùng rác), cho phép chỉnh sửa **nội dung, tác giả & lời giải thích** câu cá nhân (và sửa / **Về mặc định** lời giải thích câu hệ thống). **Xóa 2 lần** cho cả câu cá nhân lẫn câu mặc định với hiệu ứng trượt mượt: lần 1 chuyển vào mục **Khôi phục** (đồng bộ tức thì, xem từng câu, lấy lại lẻ hoặc tất cả), lần 2 bấm **Xóa hẳn** (có xác nhận) để xóa vĩnh viễn.
- **Gia hạn Ma trận Eisenhower & Thu gọn danh sách dài**: Gia hạn nhanh deadline quá hạn/sắp hạn (`+1/2/3/7/14/30` ngày, nhập số ngày tùy chỉnh hoặc chọn ngày giờ mới, giữ nguyên giờ gốc khi quá hạn) và tự thu gọn ô có trên 4 mục (kèm thu gọn trên trang Bạn bè).
- **Lưu trữ Ảnh/Video 100% gốc HD tối ưu (Local vs Firestore `Blob`) & Tự thu hồi dung lượng**:
  - **Dữ liệu cá nhân lưu 100% gốc HD trên bộ nhớ máy (0 tốn Cloud):** Khoảnh khắc (`moments`), ảnh/video Ghi chú Vĩnh viễn (`note_media`), Avatar gốc HD (`avatar`).
  - **Thư gửi Tương lai:** ảnh & video **100% gốc HD** được lưu riêng tư trên **Cloud Firestore** (`future_letter_media` + `future_letter_media_chunks`) dưới dạng **binary `Blob` tối ưu (`750 KB/mảnh`)** kèm cache cục bộ, đổi máy không mất; tự xóa sạch trên Cloud khi gỡ tệp hoặc xóa thư.
  - **Dữ liệu chia sẻ liên-tài-khoản** (Thư bạn bè, Minh chứng nhóm kỷ luật, Thư gửi Admin): lưu **100% gốc HD** bằng **native binary `Blob`** (giảm ~25% dung lượng Firestore & ~40% số mảnh reads/writes so với `base64`, tương thích ngược dữ liệu cũ). **Tự động xóa hẳn `shared_media` (mọi mảnh `chunks` + document cha + cache máy)** khi **cả 2 bên cùng xóa thư**, khi gỡ minh chứng, khi xóa/rời nhóm cuối cùng hoặc khi xóa thư Admin. Avatar chỉ giữ 1 bản `Blob` duy nhất trên `public_profiles/{uid}` cho bạn bè (không lưu trùng trên `users/{uid}`).
- **Bộ chọn 7 Font chữ tiếng Việt offline & Tùy chỉnh cỡ chữ (80% – 120%)**: Chọn trực tiếp trong Cài đặt kèm bảng xem mẫu (*Nunito Sans, JetBrains Mono, Plus Jakarta Sans, Quicksand, Lora, Lexend, Be Vietnam Pro*) và thanh chỉnh cỡ chữ toàn app, hoạt động 100% offline.
- **Hồ sơ Lý lịch 63 tỉnh thành & cuộn Tổng quan mượt mà**: Chọn nhanh quê quán / nơi ở từ danh sách 63 tỉnh thành (tìm không dấu), chip nghề nghiệp/sở thích/y tế, và tối ưu cuộn mượt tuyệt đối trên Dashboard.
- **Hệ thống RPG 100 Cấp độ · 8 Bậc Danh hiệu & Chuỗi Streak + Khiên băng**: Khung bậc cao cấp (Tím Hoàng Gia LV.90, Tím Vũ Trụ & Vàng 24K LV.100), Khiên băng bảo vệ tự thưởng mỗi 7 ngày liên tiếp, và màn hình ăn mừng pháo giấy rực rỡ theo cấp bậc.
- **Nhật ký 10 Cảm xúc, Lịch nhiệt 30 ngày & LifeLog Wrapped (Sáng / Tối)**: Hiển thị cảm xúc chủ đạo mỗi ngày, 2 phong cách Wrapped có hiệu ứng aurora & xuất ảnh 3x HD.
- **Sao lưu JSON toàn diện lưu thẳng `Downloads/LifeLog`, Nhắc sao lưu 30 ngày & Thanh dung lượng Cloud (`MB / 1.024 MB`)**: Đóng gói toàn bộ dữ liệu (kể cả quy tắc việc lặp) + ảnh HD cục bộ (tự loại bỏ video để tránh nặng file `.json`), nhắc nhẹ sao lưu mỗi 30 ngày (có tạm ẩn 7 ngày), hiển thị thanh dung lượng Cloud Firestore ước tính qua server-side `aggregate` (`future_letter_media` + `shared_media`), kết hợp khóa **PIN 4 số + Vân tay**.

---

## Chi tiết từng phân khu

### 1. Tổng quan (Dashboard)
- **Thẻ RPG Cấp độ & Streak**: Tích lũy XP tự động từ **8 nguồn kỷ luật** (Việc cần làm `+10 XP`, Hoạt động `+8 XP`, Ma Trận `+15 XP`, Chỉ số `+5 XP`, Nhật ký `+12 XP`, Học Tiếng Đức `+10 XP`/phiên ≥ 5 mục, Khoảnh khắc `+20 XP`, Mục tiêu `+50 XP`), hiển thị số **Khiên băng** & 5 ô ngày Streak (chạm mở Lịch Streak kiểu Duolingo).
- **Nghi thức 30 giây**: Buổi sáng nhắc nhập nhanh 1 mục tiêu ưu tiên số 1; buổi tối từ 17:00 nhắc chạm nhanh 1 trong 10 biểu tượng cảm xúc (gọn gàng không chữ) và ghi 1 câu khép ngày.
- **Ngày này năm xưa (On This Day)**: Khơi gợi lại Nhật ký & Khoảnh khắc cùng ngày của các năm trước (hoặc 1 tháng trước).
- **Kho Câu truyền cảm hứng**: Có sẵn 28 câu kèm lời giải thích ẩn trong nút **mắt xem**, xoay vòng **1 câu/ngày không lặp lại cho đến hết kho**, **đọc giọng nói tiếng Việt (loa TTS)**, **tìm kiếm không dấu**, **đánh dấu sao (`⭐`)** và **xóa 2 lần** (lần 1 vào **Khôi phục**, lần 2 **Xóa hẳn**).
- **Việc cần làm hôm nay**: Tự nhắc **Chuyển việc chưa xong hôm qua sang hôm nay** chỉ với 1 chạm; chạm vòng tròn để hoàn thành, chạm nội dung xem chi tiết.
- **Hoạt động (`+1`) & Đếm ngày**: Bấm `+1` ghi nhận tức thì, xem chi tiết 4 bộ đếm (Tuần/Tháng/Năm/Tổng), tự động có mốc *Số ngày đã sống* theo ngày sinh.

### 2. Ma trận Eisenhower
- Phân loại công việc theo 4 ô ưu tiên (**Q1 Làm ngay**, **Q2 Lên lịch**, **Q3 Ủy quyền**, **Q4 Loại bỏ**) kèm bộ chọn ngày giờ cute, đặt **số phút nhắc trước tùy ý** (thông báo hoạt động ngay cả khi tắt app), **gia hạn deadline nhanh (`+1/2/3/7/14/30` ngày / tự nhập / chọn ngày giờ)** và tự thu gọn ô khi có trên 4 mục.

### 3. Nhật ký, Ghi chú Vĩnh viễn, Thư gửi Tương lai & Mục tiêu Cuộc đời
- **Nhật ký mỗi ngày**: Trang vở kẻ ngang tách trang theo ngày, hỗ trợ 10 cảm xúc, **định dạng kiểu Word**, **chỉnh sửa nhật ký**, xem nhiều ngày & tìm kiếm nhanh.
- **Ghi chú Vĩnh viễn**: Chia theo nhiều Phần/Chủ đề tách biệt (đổi Phần ngay khi chỉnh sửa), **định dạng kiểu Word** (tối đa `20.000` ký tự), **ô Nội dung bổ sung tùy chọn (`10.000` ký tự)** và đính kèm **Ảnh & Video HD cục bộ** (phóng to & phát video trực tiếp).
- **Thư gửi Tương lai**: Hỗ trợ **định dạng kiểu Word** (tối đa `20.000` ký tự), niêm phong kín cho tới đúng `08:00` ngày hẹn mở trong tương lai với quy tắc khóa chặt chống sửa gian lận; ảnh & video đính kèm **100% gốc HD** được lưu riêng tư trên **Cloud Firestore (`binary Blob`)** kèm cache cục bộ (tự xóa trên Cloud khi gỡ tệp hoặc xóa thư).
- **Mục tiêu Cuộc đời**: Phân loại *Trong năm / 1–3 năm / Cả đời* + phần tùy chỉnh (tạo mới hiện đầu, giữ kéo sắp xếp, tên dài tự rút gọn `...`), hỗ trợ **tìm kiếm cụm chính xác, sắp xếp, đánh dấu sao (`⭐`), lọc** & Checklist tiến độ `%`.

### 4. Học Tiếng Đức (`Deutsch Studio A1 → C2` — đặt ngay sau Nhật ký)
- **Giao diện Quốc kỳ Đức Đen · Đỏ · Vàng có hiệu ứng**, tích hợp sẵn **46 chủ đề · 1.020 từ vựng A1 → C2** (nhiều chủ đề Đời sống A1–A2 & 5 chủ đề Công nghệ / Lập trình / AI / Bảo mật / Lượng tử) & **27 bài Ngữ pháp (162 câu hỏi logic)**.
- **Thêm Chủ đề & Từ vựng thủ công** hỗ trợ nhiều nghĩa tiếng Việt và **không giới hạn câu ghép / câu ví dụ** kèm nút nghe thử phát âm tiếng Đức (`de-DE`), tự động hòa nhập vào 6 chế độ chơi, Tìm kiếm toàn app & Sao lưu JSON.
- **Sắp xếp & Lọc đa tiêu chí** (6 kiểu sắp xếp + 14 bộ lọc cho từ vựng; tìm kiếm, lọc trạng thái & 4 kiểu sắp xếp cho ngữ pháp), **6 trò chơi luyện tập** (*Săn mạo từ `der/die/das` 15 câu, Điền từ vào câu, Ghép cặp tốc độ, Flashcard 3D SRS, Xem nghĩa gõ chữ `ä ö ü ß`, Trắc nghiệm & Nghe*), **8 phạm vi ôn tập** (gồm Từ đã thuộc, Từ hay sai, Từ chưa học), **vòng xoay không lặp từ đúng** và **Bảng Quản trị Admin** tùy chỉnh luật trò chơi, câu hỏi thử thách riêng & câu hỏi 27 bài ngữ pháp.

### 5. Hồ sơ Chỉ số
- Theo dõi chỉ số Sức khỏe & Tài chính, tự tính **BMI** cho cả `cm` và `m`, vẽ biểu đồ biến thiên trực quan.

### 6. Khoảnh khắc (Photo & Video Diary)
- Đăng tối đa **10 ảnh/video HD** mỗi kỷ niệm (lưu 100% cục bộ không tốn dung lượng Cloud), xem dạng **Bình thường** hoặc **Ô lưới (3/4/5 ô)**, lọc nhanh theo **Năm (`2026`, `2025`...)** và tìm kiếm theo chú thích/ngày.

### 7. Lịch LifeLog
- Lịch **Âm–Dương Việt Nam** động chính xác 1900–2100+, tích hợp **70+ ngày lễ Việt Nam & Quốc tế** (Ngày Văn hóa Việt Nam 24/11, Halloween 31/10, Quốc tế Nam giới 19/11...), đánh dấu sao ⭐, tự động **thu gọn** khi một ngày có quá nhiều mục (> 3 mục).

### 8. Bạn bè & Nhóm Thử thách Kỷ luật
- Kết bạn qua `@username` hoặc mục **Đề xuất kết bạn**, hiển thị đồng bộ **Level, khung bậc danh hiệu, chuỗi Streak & Avatar** mới nhất của bạn bè.
- Lập **Nhóm Thử thách Kỷ luật** check-in chung hằng ngày kèm minh chứng ảnh/video **100% gốc HD**, gửi **Thư hẹn ngày** & **Gợi ý Hoạt động** 1 chạm; `shared_media` lưu dạng binary `Blob` tối ưu và **tự xóa hẳn trên Firestore khi cả 2 bên xóa thư** hoặc khi xóa nhóm.

### 9. Trung tâm Quản trị Admin *(chỉ hiển thị với tài khoản Admin)*
- **Trung tâm Quản trị Admin** *(chỉ hiển thị với tài khoản Admin)*: Bảo vệ 2 lớp (UI & Cloud Firestore Rules) để phát Thông báo Hệ thống màu đỏ, mở **Studio CMS Tiếng Đức 5 tab** (sửa 1.020+ từ/ví dụ, 46+ chủ đề, 27+ bài ngữ pháp, luật game, Nhập/Xuất JSON), mở **Bảng Quy tắc Hệ thống Toàn App (XP · Khiên băng · Sao lưu)**, quản lý vai trò tài khoản và xử lý thư hỗ trợ người dùng.

### 10. Thống kê All, Hộp thư, Tìm kiếm & Cài đặt
- **Thống kê All**: Biểu đồ 12 tháng (**Hoạt động +1 ↔ Toàn app 8 nguồn** + chi tiết từng tháng), **Thống kê Học Tiếng Đức A1–C2**, **Nhịp điệu Tuần T2–CN & Hiệu suất Kỷ luật**, **Lịch nhiệt Cảm xúc (30 ngày)** hiển thị cảm xúc chủ đạo mỗi ngày, bảng tổng kết Hoạt động chuẩn 100% và **LifeLog Wrapped** (Sáng/Tối).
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

# 3. Kiểm tra phân tích tĩnh & toàn bộ bài test
dart analyze
flutter test

# 4. Deploy Firestore Security Rules (khi thay đổi firestore.rules)
firebase deploy --only firestore:rules

# 5. Build bản Android Release APK
flutter build apk --release
```

### Tài liệu kỹ thuật liên quan
- [CODE_GUIDE.md](CODE_GUIDE.md) — Kiến trúc mã nguồn & hướng dẫn mở rộng.
- [AI_CONTEXT.md](AI_CONTEXT.md) — Nhật ký kiến trúc & quy ước kỹ thuật.

---

**Phát triển & Quản trị**: Võ Văn Lợi · Liên hệ: `17vovanloi@gmail.com`
