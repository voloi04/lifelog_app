<a id="top"></a>

<div align="center">

# 🌿 LifeLog v1.6.0

### Ứng dụng Kỷ luật Cá nhân, Nhật ký Cảm xúc, Học tập Từ vựng & Thống kê Toàn diện

<p>
  <img alt="Phiên bản 1.6.0" src="https://img.shields.io/badge/version-1.6.0-85CED1?style=for-the-badge">
  <img alt="Android và Web" src="https://img.shields.io/badge/Android_%26_Web-3DDC84?style=for-the-badge">
  <img alt="Flutter" src="https://img.shields.io/badge/Flutter-02569B?style=for-the-badge">
  <img alt="Firebase" src="https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge">
</p>

<p><a href="#highlights">✨ Điểm nổi bật</a> &nbsp;•&nbsp; <a href="#features">🧩 Phân khu</a> &nbsp;•&nbsp; <a href="#install">📥 Cài đặt</a> &nbsp;•&nbsp; <a href="#docs">📖 Tài liệu</a></p>

</div>

> **LifeLog** là ứng dụng đa nền tảng (**Android & Web**) xây dựng bằng **Flutter + Firebase**, sử dụng font mặc định **Quicksand** cùng **7 bộ Font chữ tiếng Việt offline** (*Quicksand, Nunito Sans, JetBrains Mono, Plus Jakarta Sans, Lora, Lexend, Be Vietnam Pro*) kết hợp bảng màu **Baby Blue · PANTONE 2027 Aqua Splash (`#85CED1`) · Cute Pink**, giúp bạn xây dựng kỷ luật mỗi ngày, sưu tầm **44 Huy hiệu Thành tựu & 10 Huy hiệu Ẩn**, viết nhật ký/ghi chú/thư với **trình định dạng kiểu Word (20 màu + 16 triệu màu)**, nghe giọng nói TTS, xuất **LifeLog Wrapped** (Sáng & Tối) và đồng hành cùng bạn bè qua **Nhóm Thử thách Kỷ luật**.

---

<a id="highlights"></a>

## ✨ Điểm nổi bật trên phiên bản v1.6.0

<details>
<summary><b>Nâng cấp toàn diện trang Học tập & Album Từ vựng (Chủ đề Lá cờ nước Đức Đen · Đỏ · Vàng kim, Tiếng Đức + Đa chủ đề)</b></summary>
<br>

- **Chọn số lượng thẻ mỗi phiên (`10 / 20 / 30 / Tất cả`)**: Xáo trộn ngẫu nhiên nhưng tự ưu tiên rút thẻ **Chưa nhớ → Hơi quên → Mới / Đến hạn → Đã thuộc**, biến Album 100–200 từ thành các phiên học ngắn 3–5 phút.
- **Chế độ thứ 4 — `Gõ từ` (Typing Recall + Mạo từ `der / die / das`)**: Nhìn nghĩa Tiếng Việt (+ gợi ý EN / Từ loại / chữ cái đầu) → chọn mạo từ `der / die / das` cho danh từ tiếng Đức + gõ từ với phím tắt `ä ö ü ß Ä Ö Ü`, chấm lỗi thông minh, giải thích kèm câu ví dụ + nghĩa ví dụ và nhắc lại các từ gõ sai cuối phiên.
- **Tự đọc TTS trên Flashcard & Chế độ `Nghe rảnh tay`**: Công tắc **Tự đọc** tự động phát âm khi mở thẻ mới / lật xem ví dụ; chế độ **Nghe rảnh tay** phát nối tiếp tự động `Từ gốc (DE) → Nghĩa Việt (VI) → Câu ví dụ (DE)` với điều khiển Phát/Tạm dừng, Lặp, Trộn & chỉnh nhịp nghỉ (`Nhanh / Vừa / Chậm`).
- **Chống trùng từ thông minh & Xuất văn bản `|` + Sao lưu Học tập riêng (`.json`)**: Cảnh báo tức thì khi thêm từ trùng (cho phép *Cập nhật thẻ cũ* hoặc *Vẫn thêm mới*), lọc & gộp từ trùng khi *Dán loạt*, sao chép 1 chạm toàn bộ Album sang chuẩn 7 cột `|` và Xuất/Nhập riêng tệp `.json` Học tập siêu nhẹ.
- **Tối ưu dữ liệu Firestore & Hiệu năng toàn App**: Tối ưu hóa document `study_decks` & `study_cards` bằng cách bỏ hoàn toàn các trường `null`/rỗng mặc định khi tạo và dùng `FieldValue.delete()` khi xóa trắng hoặc reset tiến độ (tiết kiệm ~50% dung lượng Firestore); xác nhận xóa triệt để cả Album lẫn toàn bộ thẻ con trên Firestore theo lô 400 doc; chuyển `HomeShell` sang cơ chế **Lazy-build từng tab** giúp khởi động app nhanh hơn và giảm RAM rõ rệt.

</details>

<details>
<summary><b>3 chế độ ôn tập nền tảng kế thừa & tinh chỉnh</b></summary>
<br>

- **Flashcard lật 3D** (nút `Lật thẻ` gọn gàng, không cắt chữ Từ loại, hiển thị nghĩa Việt cho câu ví dụ), **Trắc nghiệm 4 đáp án thông minh** (4 tầng ưu tiên cùng từ loại / mượn Album cùng chủ đề + chế độ đố **Mạo từ `der/die/das`**), và **Nối từ theo vòng** (4–5 cặp cân bằng, đếm giờ & độ chính xác).
- Tích hợp sẵn vào **Tìm kiếm toàn app** và **Sao lưu JSON**.

</details>

<details>
<summary><b>Ẩn/Hiện phần Ghi chú Vĩnh viễn & Tick Done gọn gàng</b></summary>
<br>

- **Nút con mắt trên thanh tiêu đề Ghi chú Vĩnh viễn**: Bật/tắt ẩn bất kỳ phần ghi chú nào khỏi chế độ tổng hợp *Mọi phần* (chỉ hiển thị khi bấm trực tiếp vào đúng phần đó, đồng bộ trên Cloud & gói Sao lưu JSON).
- **Dấu tick hoàn thành (`Done`) tùy chọn trong Chi tiết**: Bật tự do công tắc *Thêm dấu tick hoàn thành (Done)* trong trình Chi tiết khi tạo/sửa ghi chú để đánh dấu hoàn thành trực tiếp ngoài thẻ ghi chú khi cần mà vẫn giữ giao diện bên ngoài gọn đẹp.

</details>

<details>
<summary><b>Kho Lưu Trữ Cá Nhân 100% cục bộ không nén (<code>Kho</code>)</b></summary>
<br>

- Trang chuyên biệt hiển thị trực tiếp **kiểu Khoảnh khắc** (Ảnh/GIF hiện sắc nét không cắt chữ meme, Video phát trực tiếp ngay trong dòng Feed, Ghi âm có trình phát sóng âm `-10s/+10s` & tốc độ, tệp TXT/MD/JSON đọc nhanh tại chỗ, có nút chuyển Feed ↔ Ô lưới 2/3 ô).
- Thanh **Phần** (VD: *Tất cả*, *Meme*, *Mẹo vặt*, *Ghi âm*) và thanh **Mục nhỏ** lồng nhiều cấp (`Meme › Meme Mèo`) nằm ngay dạng **Header/Taskbar ngang chạm chuyển & nhấn giữ kéo thả sắp xếp vị trí**.
- Lưu **100% nguyên gốc HD trên bộ nhớ điện thoại** (`0 tốn Cloud`), hỗ trợ streaming copy nhiều tệp, **Ghi âm trực tiếp AAC 192kbps**, lưu ra Thư viện/Downloads, chia sẻ & tìm kiếm toàn app.

</details>

<details>
<summary><b>Sửa lỗi Trung tâm tính năng (<code>Module Hub</code>)</b></summary>
<br>

Ánh xạ an toàn theo định danh phân khu cho toàn bộ các phân khu, khắc phục triệt để lỗi lệch nhãn thông số và ô xám.

</details>

<details>
<summary><b>Bảng Quy tắc Hệ thống Toàn App cho Admin (<code>AppSystemRulesConfig</code>) đồng bộ tức thì 100%</b></summary>
<br>

Admin tự chỉnh điểm XP của cả **7 nguồn kỷ luật** (*Việc cần làm, Hoạt động, Ma trận, Nhật ký, Khoảnh khắc, Chỉ số, Mục tiêu lớn*), nhịp tặng **Khiên băng** (`3–30` ngày) & **trần Khiên băng tối đa (`1–5` khiên)**, chu kỳ **nhắc sao lưu JSON**, email liên hệ Admin & khẩu hiệu hiển thị trong Cài đặt — cập nhật tức thì và đồng nhất trên Trang tổng quan (`Khiên băng: X/max`), Lịch Streak, Thông báo nhắc giữ chuỗi, Nghi thức cuối ngày, Cài đặt & chống ghi đè dữ liệu cũ theo `updatedAt`.

</details>

<details>
<summary><b>Quy tắc trừ & bảo lưu XP công bằng</b></summary>
<br>

- Hủy/bỏ tick hoàn thành hoặc xóa **Nhật ký**, lượt **Hoạt động (+1)**, mốc **Chỉ số** hay **Khoảnh khắc** sẽ tự động trừ lại XP tương ứng.
- Riêng **Nhiệm vụ hằng ngày**, **Mục tiêu Ma trận** và **Mục tiêu Cuộc đời**: nếu đã đánh dấu hoàn thành rồi xóa đi vẫn tự động bảo lưu toàn bộ XP đã đạt (`bankedXp`).

</details>

<details>
<summary><b>Lịch Streak kiểu Duolingo nâng cấp</b></summary>
<br>

Thay vòng tròn đỏ bằng **biểu tượng Ngọn lửa vector 2 tầng cam–vàng** có lõi phát sáng, dải nối chuỗi vàng cam bo tròn hai đầu và ngọn lửa viền cho ngày hôm nay chưa tick.

</details>

<details>
<summary><b>Sửa lỗi Tần suất hoạt động & Mở rộng trang <code>Thống kê All</code></b></summary>
<br>

- **Biểu đồ 12 tháng đa nguồn & Chi tiết tháng**: Bổ sung nút chuyển **`Hoạt động (+1)` ↔ `Toàn app (7 nguồn)`**, chống tràn cột ở cỡ chữ 120% (`LayoutBuilder`), và khi chạm vào bất kỳ cột tháng `T1–T12` sẽ hiện khung phân tích chi tiết số ngày tích cực + từng nhóm kỷ luật của tháng đó.
- **Sửa chuẩn mẫu số `%` Bảng tổng kết Hoạt động**: Chia đúng theo tổng lượt của các hoạt động đang theo dõi (tổng chia đúng 100%, hiển thị tách bạch lượt từ hoạt động đã lưu trữ/xóa nếu có).
- **Nhịp điệu Tuần (`T2 → CN`) & Hiệu suất Kỷ luật**: Biểu đồ 7 ngày trong tuần tìm ra ngày phong độ cao nhất, cường độ lượt/ngày tích cực và 3 thanh tỷ lệ hoàn thành (Việc cần làm, Ma trận Q1–Q4, Lộ trình Mục tiêu lớn).

</details>

### 🧱 Các tính năng cốt lõi kế thừa từ v1.4.0

<details>
<summary><b>Kho Câu truyền cảm hứng (Tìm kiếm cụm chính xác, Đánh dấu sao, Xoay vòng mỗi ngày & Giọng nói TTS)</b></summary>
<br>

- **Xoay vòng 1 câu mỗi ngày không trùng lặp**: Tự động rút 1 câu mới mỗi ngày cho tới khi xuất hiện đủ toàn bộ kho rồi mới xáo trộn chu kỳ tiếp theo (không lặp liền ngày hôm trước).
- **Giọng nói tiếng Việt (Android Text-to-Speech)**: Nút **loa** đặt gọn ở góc trên kế bên nhãn `Hệ thống / Cá nhân` (và trong từng dòng Kho câu nói / popup chi tiết), phát qua kênh `USAGE_MEDIA` nên nghe rõ cả khi máy bật chế độ Rung (bấm lại để dừng ngay).
- **Tìm kiếm cụm chính xác & Đánh dấu sao (`⭐`)**: Tìm chính xác theo đúng cụm từ liên tiếp (không tách chữ đơn lẻ, đồng bộ toàn bộ ô tìm kiếm trong app); gắn sao ngay hàng dưới thẻ trang chủ & trong kho, lọc nhanh **`Tất cả` / `Đánh sao`**.
- Vẫn giữ trọn **28 lời giải thích ẩn trong nút mắt xem**, sửa nội dung/tác giả/giải thích câu cá nhân và **xóa 2 lần** với mục **Khôi phục**.

</details>

<details>
<summary><b>Trình soạn thảo WYSIWYG chuẩn Word (Hiển thị tức thì, 0 ký tự lạ — áp dụng cho MỌI ô nhập kể cả Tiêu đề)</b></summary>
<br>

Hỗ trợ **Tiêu đề H1 / H2**, **In đậm**, *In nghiêng*, Gạch chân, Gạch ngang, **20 Màu chữ chọn nhanh + bộ chọn 16 triệu màu (2D HSV + `#HEX`) + Xóa màu**, **3 kiểu danh sách (`•` dot bullet, `◦` circle bullet, `1. 2. 3.` đánh số tự động nối tiếp Enter)** và **Trích dẫn (`>`)** ngay trực tiếp trong ô nhập cho **Nhật ký**, **Ghi chú Vĩnh viễn** (nhập nhanh, tiêu đề, nội dung chính & nội dung bổ sung) và **Thư gửi Tương lai** (tiêu đề & nội dung).

</details>

<details>
<summary><b>Chỉnh sửa Nhật ký trực tiếp & Sắc chữ chủ đạo tinh tế</b></summary>
<br>

- Bấm nút **Chỉnh sửa** trong chi tiết dòng nhật ký để cập nhật lại nội dung (tối đa `15.000` ký tự, WYSIWYG chuẩn màu tím Nhật ký) và cảm xúc bất cứ lúc nào.
- Nội dung chữ mặc định của **Nhật ký**, **Ghi chú Vĩnh viễn** và **Mục tiêu** được pha nhẹ sắc màu chủ đạo riêng (tím Nhật ký / màu thẻ Ghi chú / màu phần Mục tiêu) hài hòa trên cả Sáng & Tối.

</details>

<details>
<summary><b>Nâng cấp Mục tiêu, Lịch Streak kiểu Duolingo & Phần kéo-thả cho Ghi chú + Mục tiêu</b></summary>
<br>

- **Tìm kiếm, Sắp xếp, Đánh dấu sao (`⭐`) & Lọc Mục tiêu**: Tìm kiếm theo cụm chính xác (cả tiêu đề, lộ trình, ghi chú, tên phần), sắp xếp với **Mặc định** (*ưu tiên mục chưa xong viết trước hiện trước, đẩy mục đã xong xuống dưới cùng*) cùng `Mới nhất / Sao ưu tiên / Tiến độ cao / Tên A → Z`, gắn sao trên từng dòng & trong chi tiết, lọc nhanh (`Tất cả / Đánh sao / Đang làm / Đã xong / Có lộ trình`).
- **Giữ & kéo sắp xếp MỌI Phần (cả Phần mặc định lẫn Phần tùy chỉnh)**: Phần mới tạo tự động xuất hiện ở vị trí đầu tiên; giữ và kéo ngang (tốc độ cuộn êm tay, lướt nhanh mới chạy nhanh) để đổi thứ tự cả `Ghi chú chung`, `Tất cả / Trong năm / 1–3 năm / Cả đời` và phần tự tạo; tên phần dài tự động rút gọn mượt mà bằng `...`.
- **Lịch Streak nâng cao kiểu Duolingo**: Chạm vào biểu tượng ngọn lửa / thanh Streak trên thẻ Level để mở lịch theo tháng hiển thị trực quan chuỗi **Streak liên tục**, **Ngày hoạt động** trong tháng (ngọn lửa 2 tầng cam–vàng & dải nối chuỗi), **Đóng băng** (Khiên băng tự cứu), **Bỏ lỡ** và chi tiết từng ngày.
- **LifeLog Wrapped đồng bộ 100% với Thống kê**: Đổi nhãn thành **`Tổng ngày hoạt động`** và đồng bộ đủ cả **7 nguồn hoạt động** (gồm thêm Ma trận, Chỉ số và Check-in Nhóm Kỷ luật) để khớp tuyệt đối với *Số ngày tích cực* trong Thống kê.

</details>

<details>
<summary><b>Quy tắc XP công bằng & Chống spam Hoạt động (<code>+1</code>)</b></summary>
<br>

- **Bảo lưu XP cho mục đã hoàn thành khi dọn dẹp & trừ XP khi hủy/xóa bản ghi**: Xóa **Việc cần làm hằng ngày**, **Mục tiêu Ma trận** hoặc **Mục tiêu Cuộc đời** đã đánh dấu hoàn thành vẫn giữ nguyên toàn bộ XP đã đạt (`bankedXp`, đồng bộ cả trong gói sao lưu JSON); ngược lại nếu hủy/bỏ tick hoàn thành hoặc xóa Nhật ký / lượt Hoạt động / mốc Chỉ số / Khoảnh khắc thì XP sẽ bị trừ lại tương ứng.
- **Chống spam Hoạt động (`+1`)**: Giãn cách tối thiểu **60 giây** giữa 2 lần `+1` cùng hoạt động (10 giây khi ghi bù ngày khác), giới hạn **10 lần/ngày/hoạt động** và trần cộng XP **3 lần/hoạt động/ngày (`+24 XP`) · tối đa 12 lần/ngày toàn app (`+96 XP`)** (các lần vượt trần vẫn ghi nhận vào thống kê lịch sử).

</details>

<details>
<summary><b>Nâng cấp Ghi chú Vĩnh viễn (Tìm kiếm, Sắp xếp, Đánh dấu sao, Lọc & Ô bổ sung)</b></summary>
<br>

Dễ dàng **đổi Phần/Thư mục** ngay khi chỉnh sửa, **tìm kiếm cụm chính xác**, **sắp xếp** (`Mới cập nhật / Cũ nhất / Tên A → Z / Sao ưu tiên`), **đánh dấu sao (`⭐`)** & **lọc** (`Tất cả / Đánh sao / Ảnh-Video / Có bổ sung / Mọi phần`), mở rộng giới hạn nhập lên **`20.000` ký tự** (nhập nhanh `5.000`) và thêm **ô Nội dung bổ sung (tùy chọn — `10.000` ký tự)**.

</details>

<details>
<summary><b>Âm thanh phản hồi nghe rõ ở chế độ Rung</b></summary>
<br>

Chuyển `AudioTrack` & `TextToSpeech` sang kênh `USAGE_MEDIA` — máy ở chế độ Rung vẫn nghe rõ âm phản hồi, chỉ tự im khi máy ở chế độ Im lặng hoàn toàn (`RINGER_MODE_SILENT`).

</details>

<details>
<summary><b>Font mặc định mới <code>Quicksand</code> + 7 Font offline & Cỡ chữ (80% – 120%)</b></summary>
<br>

Giao diện bo tròn thân thiện mặc định với **Quicksand**, hỗ trợ chuyển nhanh 7 bộ font offline (*Quicksand, Nunito Sans, JetBrains Mono, Plus Jakarta Sans, Lora, Lexend, Be Vietnam Pro*).

</details>

<details>
<summary><b>Thói quen lặp tự động (Recurring Todos)</b></summary>
<br>

Tạo việc cần làm lặp theo **Mỗi ngày / Thứ 2–6 / Cuối tuần / Hằng tuần (T2–CN) / Hằng tháng (ngày 1–31)** để app tự sinh việc đúng ngày, kèm popup bật/tạm dừng/xóa quy tắc.

</details>

<details>
<summary><b>Kho 44 Huy hiệu Thành tựu & 10 Huy hiệu Ẩn siêu hiếm + Hiệu ứng trên thẻ Level</b></summary>
<br>

Biểu tượng Ổ khóa riêng mở kho sưu tầm (*LV.100 Đấng Sáng Tạo*, *Tình bạn Bền Vững 30 ngày*, *Bất Tử Nhờ Khiên Băng — 10 lần cứu chuỗi*, *Cú Đêm Chăm Chỉ*, *Người Dậy Sớm*, *Chiến Thần Toàn Năng*...); chạm huy hiệu ẩn để giải mã cách mở và **gắn 1 huy hiệu đã sở hữu lên thẻ Level kèm hiệu ứng tia sáng quét chéo, hào quang & sao lấp lánh**.

</details>

<details>
<summary><b>Nâng cấp Kho Câu truyền cảm hứng (Giải thích ẩn, Sửa câu cá nhân & Xóa 2 lần)</b></summary>
<br>

- Tích hợp sẵn lời giải thích tiếng Việt cho **đủ 28 câu mặc định** (ẩn hoàn toàn bên ngoài, chỉ hiện khi bấm **biểu tượng con mắt** cạnh thùng rác), cho phép chỉnh sửa **nội dung, tác giả & lời giải thích** câu cá nhân (và sửa / **Về mặc định** lời giải thích câu hệ thống).
- **Xóa 2 lần** cho cả câu cá nhân lẫn câu mặc định với hiệu ứng trượt mượt: lần 1 chuyển vào mục **Khôi phục** (đồng bộ tức thì, xem từng câu, lấy lại lẻ hoặc tất cả), lần 2 bấm **Xóa hẳn** (có xác nhận) để xóa vĩnh viễn.

</details>

<details>
<summary><b>Gia hạn Ma trận Eisenhower & Thu gọn danh sách dài</b></summary>
<br>

Gia hạn nhanh deadline quá hạn/sắp hạn (`+1/2/3/7/14/30` ngày, nhập số ngày tùy chỉnh hoặc chọn ngày giờ mới, giữ nguyên giờ gốc khi quá hạn) và tự thu gọn ô có trên 4 mục (kèm thu gọn trên trang Bạn bè).

</details>

<details>
<summary><b>Lưu trữ Ảnh/Video 100% gốc HD tối ưu (Local vs Firestore <code>Blob</code>) & Tự thu hồi dung lượng</b></summary>
<br>

- **Dữ liệu cá nhân lưu 100% gốc HD trên bộ nhớ máy (0 tốn Cloud):** Khoảnh khắc (`moments`), ảnh/video Ghi chú Vĩnh viễn (`note_media`), Avatar gốc HD (`avatar`).
- **Thư gửi Tương lai:** ảnh & video **100% gốc HD** được lưu riêng tư trên **Cloud Firestore** (`future_letter_media` + `future_letter_media_chunks`) dưới dạng **binary `Blob` tối ưu (`750 KB/mảnh`)** kèm cache cục bộ, đổi máy không mất; tự xóa sạch trên Cloud khi gỡ tệp hoặc xóa thư.
- **Dữ liệu chia sẻ liên-tài-khoản** (Thư bạn bè, Minh chứng nhóm kỷ luật, Thư gửi Admin): lưu **100% gốc HD** bằng **native binary `Blob`** (giảm ~25% dung lượng Firestore & ~40% số mảnh reads/writes so với `base64`, tương thích ngược dữ liệu cũ). **Tự động xóa hẳn `shared_media` (mọi mảnh `chunks` + document cha + cache máy)** khi **cả 2 bên cùng xóa thư**, khi gỡ minh chứng, khi xóa/rời nhóm cuối cùng hoặc khi xóa thư Admin. Avatar chỉ giữ 1 bản `Blob` duy nhất trên `public_profiles/{uid}` cho bạn bè (không lưu trùng trên `users/{uid}`).

</details>

<details>
<summary><b>Bộ chọn 7 Font chữ tiếng Việt offline & Tùy chỉnh cỡ chữ (80% – 120%)</b></summary>
<br>

Chọn trực tiếp trong Cài đặt kèm bảng xem mẫu (*Nunito Sans, JetBrains Mono, Plus Jakarta Sans, Quicksand, Lora, Lexend, Be Vietnam Pro*) và thanh chỉnh cỡ chữ toàn app, hoạt động 100% offline.

</details>

<details>
<summary><b>Hồ sơ Lý lịch 63 tỉnh thành & cuộn Tổng quan mượt mà</b></summary>
<br>

Chọn nhanh quê quán / nơi ở từ danh sách 63 tỉnh thành (tìm không dấu), chip nghề nghiệp/sở thích/y tế, và tối ưu cuộn mượt tuyệt đối trên Dashboard.

</details>

<details>
<summary><b>Hệ thống RPG 100 Cấp độ · 8 Bậc Danh hiệu & Chuỗi Streak + Khiên băng</b></summary>
<br>

Khung bậc cao cấp (Tím Hoàng Gia LV.90, Tím Vũ Trụ & Vàng 24K LV.100), Khiên băng bảo vệ tự thưởng mỗi 7 ngày liên tiếp, và màn hình ăn mừng pháo giấy rực rỡ theo cấp bậc.

</details>

<details>
<summary><b>Nhật ký 10 Cảm xúc, Lịch nhiệt 30 ngày & LifeLog Wrapped (Sáng / Tối)</b></summary>
<br>

Hiển thị cảm xúc chủ đạo mỗi ngày, 2 phong cách Wrapped có hiệu ứng aurora & xuất ảnh 3x HD.

</details>

<details>
<summary><b>Sao lưu JSON toàn diện lưu thẳng <code>Downloads/LifeLog</code>, Nhắc sao lưu 30 ngày & Thanh dung lượng Cloud (<code>MB / 1.024 MB</code>)</b></summary>
<br>

Đóng gói toàn bộ dữ liệu (kể cả quy tắc việc lặp) + ảnh HD cục bộ (tự loại bỏ video để tránh nặng file `.json`), nhắc nhẹ sao lưu mỗi 30 ngày (có tạm ẩn 7 ngày), hiển thị thanh dung lượng Cloud Firestore ước tính qua server-side `aggregate` (`future_letter_media` + `shared_media`), kết hợp khóa **PIN 4 số + Vân tay**.

</details>

<p align="right"><a href="#top">⬆️ Về đầu trang</a></p>

---

<a id="features"></a>

## 🧩 Chi tiết từng phân khu

| | |
| :--- | :--- |
| 📊 [1. Tổng quan](#f1) | 🗄️ [7. Kho Lưu Trữ Cá Nhân](#f7) |
| 🎯 [2. Ma trận Eisenhower](#f2) | 🗓️ [8. Lịch LifeLog](#f8) |
| 📔 [3. Nhật ký, Ghi chú, Thư &amp; Mục tiêu](#f3) | 🤝 [9. Bạn bè &amp; Nhóm Kỷ luật](#f9) |
| 📚 [4. Học tập &amp; Từ vựng](#f4) | 🛡️ [10. Quản trị Admin](#f10) |
| 📈 [5. Hồ sơ Chỉ số](#f5) | ⚙️ [11. Thống kê, Tìm kiếm &amp; Cài đặt](#f11) |
| 📸 [6. Khoảnh khắc](#f6) |  |

<a id="f1"></a>

### 📊 1. Tổng quan (Dashboard)
- **Thẻ RPG Cấp độ & Streak**: Tích lũy XP tự động từ **7 nguồn kỷ luật** (Việc cần làm `+10 XP`, Hoạt động `+8 XP`, Ma Trận `+15 XP`, Chỉ số `+5 XP`, Nhật ký `+12 XP`, Khoảnh khắc `+20 XP`, Mục tiêu `+50 XP` — Admin có thể tùy chỉnh trong bảng Quy tắc), hiển thị số **Khiên băng** & 5 ô ngày Streak (chạm mở Lịch Streak kiểu Duolingo).
- **Nghi thức 30 giây**: Buổi sáng nhắc nhập nhanh 1 mục tiêu ưu tiên số 1; buổi tối từ 17:00 nhắc chạm nhanh 1 trong 10 biểu tượng cảm xúc (gọn gàng không chữ) và ghi 1 câu khép ngày.
- **Ngày này năm xưa (On This Day)**: Khơi gợi lại Nhật ký & Khoảnh khắc cùng ngày của các năm trước (hoặc 1 tháng trước).
- **Kho Câu truyền cảm hứng**: Có sẵn 28 câu kèm lời giải thích ẩn trong nút **mắt xem**, xoay vòng **1 câu/ngày không lặp lại cho đến hết kho**, **đọc giọng nói tiếng Việt (loa TTS)**, **tìm kiếm không dấu**, **đánh dấu sao (`⭐`)** và **xóa 2 lần** (lần 1 vào **Khôi phục**, lần 2 **Xóa hẳn**).
- **Việc cần làm hôm nay**: Tự nhắc **Chuyển việc chưa xong hôm qua sang hôm nay** chỉ với 1 chạm; chạm vòng tròn để hoàn thành, chạm nội dung xem chi tiết.
- **Hoạt động (`+1`) & Đếm ngày**: Bấm `+1` ghi nhận tức thì, xem chi tiết 4 bộ đếm (Tuần/Tháng/Năm/Tổng), tự động có mốc *Số ngày đã sống* theo ngày sinh.

<a id="f2"></a>

### 🎯 2. Ma trận Eisenhower
- Phân loại công việc theo 4 ô ưu tiên (**Q1 Làm ngay**, **Q2 Lên lịch**, **Q3 Ủy quyền**, **Q4 Loại bỏ**) kèm bộ chọn ngày giờ cute, đặt **số phút nhắc trước tùy ý** (thông báo hoạt động ngay cả khi tắt app), **gia hạn deadline nhanh (`+1/2/3/7/14/30` ngày / tự nhập / chọn ngày giờ)** và tự thu gọn ô khi có trên 4 mục.

<a id="f3"></a>

### 📔 3. Nhật ký, Ghi chú Vĩnh viễn, Thư gửi Tương lai & Mục tiêu Cuộc đời
- **Nhật ký mỗi ngày**: Trang vở kẻ ngang tách trang theo ngày, hỗ trợ 10 cảm xúc, **định dạng kiểu Word**, **chỉnh sửa nhật ký**, xem nhiều ngày & tìm kiếm nhanh.
- **Ghi chú Vĩnh viễn**: Chia theo nhiều Phần/Chủ đề tách biệt (đổi Phần ngay khi chỉnh sửa, **ẩn/hiện từng phần khỏi "Mọi phần"** bằng nút con mắt trên thanh tiêu đề), **tùy chọn bật dấu tick Done** trong cửa sổ Chi tiết khi cần, **định dạng kiểu Word** (tối đa `20.000` ký tự), **ô Nội dung bổ sung tùy chọn (`10.000` ký tự)** và đính kèm **Ảnh & Video HD cục bộ** (phóng to & phát video trực tiếp).
- **Thư gửi Tương lai**: Hỗ trợ **định dạng kiểu Word** (tối đa `20.000` ký tự), niêm phong kín cho tới đúng `08:00` ngày hẹn mở trong tương lai với quy tắc khóa chặt chống sửa gian lận; ảnh & video đính kèm **100% gốc HD** được lưu riêng tư trên **Cloud Firestore (`binary Blob`)** kèm cache cục bộ (tự xóa trên Cloud khi gỡ tệp hoặc xóa thư).
- **Mục tiêu Cuộc đời**: Phân loại *Trong năm / 1–3 năm / Cả đời* + phần tùy chỉnh (tạo mới hiện đầu, giữ kéo sắp xếp, tên dài tự rút gọn `...`), hỗ trợ **tìm kiếm cụm chính xác, sắp xếp, đánh dấu sao (`⭐`), lọc** & Checklist tiến độ `%`.

<a id="f4"></a>

### 📚 4. Học tập & Album Từ vựng (đặt ngay sau Nhật ký)
- **Tiếng Đức làm trung tâm + mở rộng mọi chủ đề**: Tạo Album theo loại *Tiếng Đức / Ngoại ngữ khác / Đa chủ đề*, gắn màu mạo từ `der/die/das`, phím tắt `ä ö ü ß`, nghĩa Việt + Anh, từ loại, dạng bổ sung, ví dụ, bẫy trắc nghiệm và **Dán nhanh hàng loạt**.
- **Ôn tập chuyên sâu**: **Flashcard lật 3D** (+ đọc TTS & SRS nhẹ), **Trắc nghiệm 4 đáp án thông minh** (+ chế độ đố mạo từ `der/die/das`), **Nối từ theo vòng** và chế độ **Ôn gộp nhiều Album**.

<a id="f5"></a>

### 📈 5. Hồ sơ Chỉ số
- Theo dõi chỉ số Sức khỏe & Tài chính, tự tính **BMI** cho cả `cm` và `m`, vẽ biểu đồ biến thiên trực quan.

<a id="f6"></a>

### 📸 6. Khoảnh khắc (Photo & Video Diary)
- Đăng tối đa **10 ảnh/video HD** mỗi kỷ niệm (lưu 100% cục bộ không tốn dung lượng Cloud), xem dạng **Bình thường** hoặc **Ô lưới (3/4/5 ô)**, lọc nhanh theo **Năm (`2026`, `2025`...)** và tìm kiếm theo chú thích/ngày.

<a id="f7"></a>

### 🗄️ 7. Kho Lưu Trữ Cá Nhân (Hiển thị kiểu Khoảnh khắc & Thanh Phần kéo thả)
- **Header / Taskbar Phần & Mục nhỏ kéo thả ngang**: Chạm để chuyển nhanh giữa *Tất cả* và từng **Phần** lớn (*Meme*, *Mẹo vặt*, *Ghi âm*, *Tài liệu*...) hoặc **Mục nhỏ** lồng nhiều cấp (`Meme › Meme Mèo`); nhấn giữ & kéo ngang để tự do sắp xếp thứ tự.
- **Hiển thị trực tiếp như Khoảnh khắc (Feed mặc định ↔ Ô lưới 2/3 ô)**: Ảnh/GIF gốc HD hiện trực tiếp không cắt chữ, Video phát ngay trên thẻ Feed (kèm tua, lặp, tắt tiếng, toàn màn hình), Ghi âm có trình phát sóng âm trực tiếp, tệp văn bản đọc tại chỗ; toàn bộ lưu **100% nguyên gốc không nén trên bộ nhớ điện thoại (0 byte Cloud)**, hỗ trợ **Ghi âm trực tiếp AAC 192kbps**, Lưu về Thư viện/Downloads & Chia sẻ.

<a id="f8"></a>

### 🗓️ 8. Lịch LifeLog
- Lịch **Âm–Dương Việt Nam** động chính xác 1900–2100+, tích hợp **70+ ngày lễ Việt Nam & Quốc tế** (Ngày Văn hóa Việt Nam 24/11, Halloween 31/10, Quốc tế Nam giới 19/11...), đánh dấu sao ⭐, tự động **thu gọn** khi một ngày có quá nhiều mục (> 3 mục).

<a id="f9"></a>

### 🤝 9. Bạn bè & Nhóm Thử thách Kỷ luật
- Kết bạn qua `@username` hoặc mục **Đề xuất kết bạn**, hiển thị đồng bộ **Level, khung bậc danh hiệu, chuỗi Streak & Avatar** mới nhất của bạn bè.
- Lập **Nhóm Thử thách Kỷ luật** check-in chung hằng ngày kèm minh chứng ảnh/video **100% gốc HD**, gửi **Thư hẹn ngày** & **Gợi ý Hoạt động** 1 chạm; `shared_media` lưu dạng binary `Blob` tối ưu và **tự xóa hẳn trên Firestore khi cả 2 bên xóa thư** hoặc khi xóa nhóm.

<a id="f10"></a>

### 🛡️ 10. Trung tâm Quản trị Admin *(chỉ hiển thị với tài khoản Admin)*
- **Trung tâm Quản trị Admin** *(chỉ hiển thị với tài khoản Admin)*: Bảo vệ 2 lớp (UI & Cloud Firestore Rules) để phát Thông báo Hệ thống màu đỏ, mở **Bảng Quy tắc Hệ thống Toàn App (XP 7 nguồn · Khiên băng · Sao lưu · Liên hệ Admin)**, quản lý vai trò tài khoản và xử lý thư hỗ trợ người dùng.

<a id="f11"></a>

### ⚙️ 11. Thống kê All, Hộp thư, Tìm kiếm & Cài đặt
- **Thống kê All**: Biểu đồ 12 tháng (**Hoạt động +1 ↔ Toàn app 7 nguồn** + chi tiết từng tháng), **Nhịp điệu Tuần T2–CN & Hiệu suất Kỷ luật**, **Lịch nhiệt Cảm xúc (30 ngày)** hiển thị cảm xúc chủ đạo mỗi ngày, bảng tổng kết Hoạt động chuẩn 100% và **LifeLog Wrapped** (Sáng/Tối).
- **Thanh tiêu đề**: Chọn ngày nhanh, Hộp thư thông báo, **Kính lúp Tìm kiếm toàn app** và Avatar mở Cài đặt.
- **Cài đặt**: Hồ sơ Lý lịch cá nhân, Đổi Avatar/Username, Xác thực Email & Mật khẩu, Hình nền & Dark Mode, Tùy chỉnh giờ nhắc & Âm thanh phản hồi, Khóa PIN + Vân tay, **Hướng dẫn sử dụng chi tiết**, Xuất/Nhập sao lưu JSON (`Downloads/LifeLog`), Đặt lại dữ liệu (`RESET`) và thông tin Admin (`17vovanloi@gmail.com`).

<p align="right"><a href="#top">⬆️ Về đầu trang</a></p>

---

<a id="install"></a>

## 📥 Hướng dẫn cài đặt

### 📱 Cách 1: Cài trực tiếp trên Android (Khuyên dùng)

1. Tải file **`LifeLog.apk`** mới nhất tại mục **Releases** trên GitHub: `https://github.com/voloi04/lifelog_app/releases`.
2. Mở file trên điện thoại Android → cho phép cài đặt từ nguồn này → bấm **Cài đặt** (từ v1.0.0 trở đi dùng chung khóa ký `lifelog-release.jks`, có thể cài đè trực tiếp không mất dữ liệu).
3. Đăng ký tài khoản mới hoặc đăng nhập Google và xác thực email trong Cài đặt.

### 🛠️ Cách 2: Chạy & Build từ mã nguồn

> [!IMPORTANT]
> Yêu cầu **Flutter SDK 3.50+** (Dart `^3.14`), đã đặt `lib/firebase_options.dart`, `android/app/google-services.json`, và (khi build release ký riêng) `android/key.properties` + `android/app/lifelog-release.jks`.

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

---

<a id="docs"></a>

## 📖 Tài liệu kỹ thuật liên quan

- [CODE_GUIDE.md](CODE_GUIDE.md) — Kiến trúc mã nguồn & hướng dẫn mở rộng.
- [AI_CONTEXT.md](AI_CONTEXT.md) — Nhật ký kiến trúc & quy ước kỹ thuật.

---

<div align="center">

**Phát triển & Quản trị**: Võ Văn Lợi · Liên hệ: `17vovanloi@gmail.com`

<a href="#top">⬆️ Về đầu trang</a>

</div>