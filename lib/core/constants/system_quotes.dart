import '../../models/quote_model.dart';

/// Kho câu nói nổi tiếng của các nhân vật có thật và hư cấu (Albert Einstein,
/// Leonardo da Vinci, Iron Man, Conan, Cristiano Ronaldo, Bruce Lee, Naruto...).
const List<QuoteModel> kSystemFallbackQuotes = [
  QuoteModel(
    id: 'sys_einstein_1',
    content:
        'Trí tưởng tượng quan trọng hơn kiến thức. Kiến thức thì có giới hạn, còn trí tưởng tượng bao trùm cả thế giới.',
    author: 'Albert Einstein',
    isSystem: true,
  ),
  QuoteModel(
    id: 'sys_einstein_2',
    content:
        'Giữa trung tâm của khó khăn luôn ẩn giấu cơ hội dành cho người biết kiên trì.',
    author: 'Albert Einstein',
    isSystem: true,
  ),
  QuoteModel(
    id: 'sys_davinci_1',
    content:
        'Sự đơn giản chính là đỉnh cao của sự tinh tế.',
    author: 'Leonardo da Vinci',
    isSystem: true,
  ),
  QuoteModel(
    id: 'sys_davinci_2',
    content:
        'Học hỏi không bao giờ làm kiệt sức tâm trí; sắt gỉ vì không dùng, nước đọng sẽ hóa đục.',
    author: 'Leonardo da Vinci',
    isSystem: true,
  ),
  QuoteModel(
    id: 'sys_ironman_1',
    content:
        'Đôi khi bạn phải biết chạy trước khi tập đi.',
    author: 'Tony Stark (Iron Man)',
    isSystem: true,
  ),
  QuoteModel(
    id: 'sys_ironman_2',
    content:
        'Một phần của hành trình chính là đích đến — hãy sống sao cho không phải hối tiếc.',
    author: 'Tony Stark (Iron Man)',
    isSystem: true,
  ),
  QuoteModel(
    id: 'sys_conan_1',
    content:
        'Sự thật luôn chỉ có một — đừng bao giờ ngừng đặt câu hỏi cho tới khi tìm ra đáp án.',
    author: 'Edogawa Conan',
    isSystem: true,
  ),
  QuoteModel(
    id: 'sys_conan_2',
    content:
        'Nếu bỏ cuộc ngay từ lúc này thì mọi nỗ lực trước đó đều trở nên vô nghĩa.',
    author: 'Edogawa Conan',
    isSystem: true,
  ),
  QuoteModel(
    id: 'sys_ronaldo_1',
    content:
        'Tài năng mà không rèn luyện chăm chỉ thì chẳng có ý nghĩa gì cả.',
    author: 'Cristiano Ronaldo',
    isSystem: true,
  ),
  QuoteModel(
    id: 'sys_ronaldo_2',
    content:
        'Ước mơ không phải là thứ bạn thấy trong giấc ngủ, mà là thứ khiến bạn không thể ngủ yên cho đến khi làm được.',
    author: 'Cristiano Ronaldo',
    isSystem: true,
  ),
  QuoteModel(
    id: 'sys_messi_1',
    content:
        'Tôi đã mất 17 năm và 114 ngày để trở thành một thành công chỉ sau một đêm.',
    author: 'Lionel Messi',
    isSystem: true,
  ),
  QuoteModel(
    id: 'sys_jobs_1',
    content:
        'Hãy luôn khát khao, hãy luôn dại khờ.',
    author: 'Steve Jobs',
    isSystem: true,
  ),
  QuoteModel(
    id: 'sys_brucelee_1',
    content:
        'Tôi không sợ người luyện 10.000 cú đá một lần, tôi chỉ sợ người luyện một cú đá 10.000 lần.',
    author: 'Lý Tiểu Long (Bruce Lee)',
    isSystem: true,
  ),
  QuoteModel(
    id: 'sys_kobe_1',
    content:
        'Khoảnh khắc bạn từ bỏ chính là khoảnh khắc bạn để người khác giành chiến thắng.',
    author: 'Kobe Bryant',
    isSystem: true,
  ),
  QuoteModel(
    id: 'sys_jordan_1',
    content:
        'Tôi có thể chấp nhận thất bại, ai cũng có lúc thất bại. Nhưng tôi không thể chấp nhận việc không dám thử.',
    author: 'Michael Jordan',
    isSystem: true,
  ),
  QuoteModel(
    id: 'sys_tesla_1',
    content:
        'Hiện tại là của họ; tương lai mà tôi thực sự lao động vì nó mới là của tôi.',
    author: 'Nikola Tesla',
    isSystem: true,
  ),
  QuoteModel(
    id: 'sys_musk_1',
    content:
        'Khi một điều đủ quan trọng, bạn vẫn sẽ làm nó ngay cả khi tỷ lệ thành công không nghiêng về phía bạn.',
    author: 'Elon Musk',
    isSystem: true,
  ),
  QuoteModel(
    id: 'sys_edison_1',
    content:
        'Tôi không thất bại. Tôi chỉ vừa tìm ra 10.000 cách không hoạt động.',
    author: 'Thomas Edison',
    isSystem: true,
  ),
  QuoteModel(
    id: 'sys_aurelius_1',
    content:
        'Bạn có quyền kiểm soát tâm trí của mình — không phải các sự kiện bên ngoài. Nhận ra điều này, bạn sẽ tìm thấy sức mạnh.',
    author: 'Marcus Aurelius',
    isSystem: true,
  ),
  QuoteModel(
    id: 'sys_aristotle_1',
    content:
        'Chúng ta chính là những gì ta lặp đi lặp lại mỗi ngày. Sự xuất sắc không phải là hành động, mà là thói quen.',
    author: 'Aristotle',
    isSystem: true,
  ),
  QuoteModel(
    id: 'sys_seneca_1',
    content:
        'Không phải vì mọi việc khó mà ta không dám làm; chính vì ta không dám làm nên mọi việc mới trở nên khó.',
    author: 'Seneca',
    isSystem: true,
  ),
  QuoteModel(
    id: 'sys_disney_1',
    content:
        'Cách tốt nhất để bắt đầu là ngừng nói và bắt tay vào làm.',
    author: 'Walt Disney',
    isSystem: true,
  ),
  QuoteModel(
    id: 'sys_naruto_1',
    content:
        'Tôi sẽ không bao giờ rút lại lời đã nói — đó chính là nhẫn đạo của tôi!',
    author: 'Uzumaki Naruto',
    isSystem: true,
  ),
  QuoteModel(
    id: 'sys_luffy_1',
    content:
        'Nếu bạn không dám mạo hiểm, bạn sẽ chẳng bao giờ tạo ra được tương lai của riêng mình.',
    author: 'Monkey D. Luffy',
    isSystem: true,
  ),
  QuoteModel(
    id: 'sys_levi_1',
    content:
        'Không ai biết trước kết quả sẽ ra sao. Hãy chọn con đường khiến bản thân ít hối hận nhất.',
    author: 'Levi Ackerman',
    isSystem: true,
  ),
  QuoteModel(
    id: 'sys_batman_1',
    content:
        'Không phải bản chất bên trong, mà chính những gì bạn làm mới định nghĩa con người bạn.',
    author: 'Bruce Wayne (Batman)',
    isSystem: true,
  ),
  QuoteModel(
    id: 'sys_holmes_1',
    content:
        'Khi bạn đã loại bỏ mọi điều bất khả thi, thứ còn lại dù khó tin đến đâu cũng chính là sự thật.',
    author: 'Sherlock Holmes',
    isSystem: true,
  ),
  QuoteModel(
    id: 'sys_yoda_1',
    content:
        'Làm hoặc không làm — không có khái niệm chỉ làm thử.',
    author: 'Master Yoda',
    isSystem: true,
  ),
];
