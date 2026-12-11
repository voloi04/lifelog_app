import '../../models/quote_model.dart';

/// Kho câu nói nổi tiếng của các nhân vật có thật và hư cấu (Albert Einstein,
/// Leonardo da Vinci, Iron Man, Conan, Cristiano Ronaldo, Bruce Lee, Naruto...).
const List<QuoteModel> kSystemFallbackQuotes = [
  QuoteModel(
    id: 'sys_einstein_1',
    content:
        'Trí tưởng tượng quan trọng hơn kiến thức. Kiến thức thì có giới hạn, còn trí tưởng tượng bao trùm cả thế giới.',
    author: 'Albert Einstein',
    explanation:
        'Kiến thức giúp bạn giải những bài toán đã có lời giải, còn trí tưởng tượng mở ra con đường hoàn toàn mới. Đừng tự trói mình trong những gì đã biết — hãy dám nghĩ khác và thử nghiệm ý tưởng táo bạo.',
    isSystem: true,
  ),
  QuoteModel(
    id: 'sys_einstein_2',
    content:
        'Giữa trung tâm của khó khăn luôn ẩn giấu cơ hội dành cho người biết kiên trì.',
    author: 'Albert Einstein',
    explanation:
        'Nghịch cảnh thường lọc bỏ người dễ nản lòng và tạo khoảng trống cho ai chịu ở lại tìm cách xoay xở. Mỗi trở ngại lớn đều mang theo một bài học hoặc cơ hội nâng cấp bản thân nếu bạn giữ được sự bình tĩnh.',
    isSystem: true,
  ),
  QuoteModel(
    id: 'sys_davinci_1',
    content:
        'Sự đơn giản chính là đỉnh cao của sự tinh tế.',
    author: 'Leonardo da Vinci',
    explanation:
        'Loại bỏ những thứ rườm rà mà vẫn giữ trọn giá trị cốt lõi đòi hỏi sự thấu hiểu rất sâu sắc. Trong công việc lẫn cuộc sống, biết bớt đi điều thừa thãi sẽ giúp bạn rõ ràng và hiệu quả hơn.',
    isSystem: true,
  ),
  QuoteModel(
    id: 'sys_davinci_2',
    content:
        'Học hỏi không bao giờ làm kiệt sức tâm trí; sắt gỉ vì không dùng, nước đọng sẽ hóa đục.',
    author: 'Leonardo da Vinci',
    explanation:
        'Não bộ giống như cơ bắp: càng tò mò học hỏi mỗi ngày, tư duy càng linh hoạt và sắc bén. Ngược lại, ngừng trau dồi vì nghĩ mình đã đủ sẽ khiến bạn dần trì trệ và tụt lại phía sau.',
    isSystem: true,
  ),
  QuoteModel(
    id: 'sys_ironman_1',
    content:
        'Đôi khi bạn phải biết chạy trước khi tập đi.',
    author: 'Tony Stark (Iron Man)',
    explanation:
        'Nếu đợi đến khi chuẩn bị hoàn hảo 100% mới bắt đầu, nhiều cơ hội sẽ trôi qua mất. Đôi khi hãy mạnh dạn lao vào làm thử trước rồi vừa đi vừa rút kinh nghiệm và hoàn thiện dần.',
    isSystem: true,
  ),
  QuoteModel(
    id: 'sys_ironman_2',
    content:
        'Một phần của hành trình chính là đích đến — hãy sống sao cho không phải hối tiếc.',
    author: 'Tony Stark (Iron Man)',
    explanation:
        'Mọi chặng đường đều có điểm dừng, và chính sự hữu hạn đó làm từng ngày bạn sống trở nên đáng giá. Hãy trân trọng những người bên cạnh và làm trọn vẹn điều quan trọng ngay hôm nay thay vì trì hoãn.',
    isSystem: true,
  ),
  QuoteModel(
    id: 'sys_conan_1',
    content:
        'Sự thật luôn chỉ có một — đừng bao giờ ngừng đặt câu hỏi cho tới khi tìm ra đáp án.',
    author: 'Edogawa Conan',
    explanation:
        'Cảm tính hay tin đồn dễ khiến ta nhìn lệch vấn đề, còn dữ kiện rõ ràng mới dẫn tới kết luận đúng. Thói quen đặt câu hỏi đến tận gốc sẽ giúp bạn sáng suốt hơn trước mọi quyết định.',
    isSystem: true,
  ),
  QuoteModel(
    id: 'sys_conan_2',
    content:
        'Nếu bỏ cuộc ngay từ lúc này thì mọi nỗ lực trước đó đều trở nên vô nghĩa.',
    author: 'Edogawa Conan',
    explanation:
        'Lúc muốn dừng lại nhất thường là khi bạn đã đi qua phần nặng nhọc nhất của hành trình. Nghỉ ngơi một chút để lấy lại sức thì được, nhưng đừng buông bỏ công sức mình đã kiên trì xây dựng.',
    isSystem: true,
  ),
  QuoteModel(
    id: 'sys_ronaldo_1',
    content:
        'Tài năng mà không rèn luyện chăm chỉ thì chẳng có ý nghĩa gì cả.',
    author: 'Cristiano Ronaldo',
    explanation:
        'Năng khiếu chỉ là vạch xuất phát thuận lợi hơn một chút, không phải tấm vé đảm bảo chiến thắng lâu dài. Kỷ luật rèn luyện mỗi ngày mới là thứ biến tiềm năng thành kết quả thực thụ.',
    isSystem: true,
  ),
  QuoteModel(
    id: 'sys_ronaldo_2',
    content:
        'Ước mơ không phải là thứ bạn thấy trong giấc ngủ, mà là thứ khiến bạn không thể ngủ yên cho đến khi làm được.',
    author: 'Cristiano Ronaldo',
    explanation:
        'Mơ mộng thì ai cũng làm được, nhưng khát vọng thật sự thể hiện qua việc bạn sẵn sàng hành động vì nó. Khi mục tiêu đủ lớn trong tim, chính nó sẽ tự kéo bạn ra khỏi sự lười biếng.',
    isSystem: true,
  ),
  QuoteModel(
    id: 'sys_messi_1',
    content:
        'Tôi đã mất 17 năm và 114 ngày để trở thành một thành công chỉ sau một đêm.',
    author: 'Lionel Messi',
    explanation:
        'Người ngoài thường chỉ nhìn thấy khoảnh khắc bạn tỏa sáng mà ít thấy hàng nghìn giờ tập luyện âm thầm phía sau. Thành công bền vững không đến từ phép màu qua đêm, mà là lãi kép của sự bền bỉ nhiều năm.',
    isSystem: true,
  ),
  QuoteModel(
    id: 'sys_jobs_1',
    content:
        'Hãy luôn khát khao, hãy luôn dại khờ.',
    author: 'Steve Jobs',
    explanation:
        '“Khát khao” nhắc bạn đừng sớm hài lòng với vùng an toàn, còn “dại khờ” khuyên bạn giữ tâm thế khiêm tốn, dám thử điều người khác cho là điên rồ. Đó là công thức để không ngừng trưởng thành và sáng tạo.',
    isSystem: true,
  ),
  QuoteModel(
    id: 'sys_brucelee_1',
    content:
        'Tôi không sợ người luyện 10.000 cú đá một lần, tôi chỉ sợ người luyện một cú đá 10.000 lần.',
    author: 'Lý Tiểu Long (Bruce Lee)',
    explanation:
        'Biết nhiều thứ hời hợt khó tạo ra đột phá bằng việc rèn thật sâu một kỹ năng nền tảng. Sự lặp lại có chủ đích giúp động tác, tư duy và năng lực trở thành phản xạ tự nhiên.',
    isSystem: true,
  ),
  QuoteModel(
    id: 'sys_kobe_1',
    content:
        'Khoảnh khắc bạn từ bỏ chính là khoảnh khắc bạn để người khác giành chiến thắng.',
    author: 'Kobe Bryant',
    explanation:
        'Thất bại tạm thời chưa kết thúc cuộc chơi — chỉ khi chính bạn tự đầu hàng thì cơ hội lội ngược dòng mới đóng lại. Chỉ cần còn bước tiếp và sửa sai, bạn vẫn đang nắm quyền quyết định kết quả.',
    isSystem: true,
  ),
  QuoteModel(
    id: 'sys_jordan_1',
    content:
        'Tôi có thể chấp nhận thất bại, ai cũng có lúc thất bại. Nhưng tôi không thể chấp nhận việc không dám thử.',
    author: 'Michael Jordan',
    explanation:
        'Vấp ngã là chi phí bình thường trên đường học bất kỳ điều mới nào, không phải thước đo giá trị bản thân. Điều đáng tiếc nhất về sau không phải là từng làm sai, mà là chưa từng dám bước lên thử sức.',
    isSystem: true,
  ),
  QuoteModel(
    id: 'sys_tesla_1',
    content:
        'Hiện tại là của họ; tương lai mà tôi thực sự lao động vì nó mới là của tôi.',
    author: 'Nikola Tesla',
    explanation:
        'Những người đi trước thời đại thường ít được công nhận ngay lập tức, nhưng giá trị thật sẽ đứng vững theo năm tháng. Đừng sốt ruột vì lời đánh giá ngắn hạn — hãy tập trung xây nền móng cho mục tiêu dài hơi.',
    isSystem: true,
  ),
  QuoteModel(
    id: 'sys_musk_1',
    content:
        'Khi một điều đủ quan trọng, bạn vẫn sẽ làm nó ngay cả khi tỷ lệ thành công không nghiêng về phía bạn.',
    author: 'Elon Musk',
    explanation:
        'Không phải việc nào đáng làm cũng có xác suất thắng cao ngay từ đầu. Nếu một mục tiêu thực sự có ý nghĩa với bạn, hãy cam kết hết mình vì ngay cả khi chưa đạt trọn vẹn, bạn vẫn tiến rất xa.',
    isSystem: true,
  ),
  QuoteModel(
    id: 'sys_edison_1',
    content:
        'Tôi không thất bại. Tôi chỉ vừa tìm ra 10.000 cách không hoạt động.',
    author: 'Thomas Edison',
    explanation:
        'Mỗi lần thử sai không đưa bạn về vạch số 0, mà giúp bạn gạch bớt một hướng đi không phù hợp. Đổi góc nhìn từ “mình kém” sang “mình vừa có thêm dữ liệu” sẽ giữ ngọn lửa bền bỉ rất lâu.',
    isSystem: true,
  ),
  QuoteModel(
    id: 'sys_aurelius_1',
    content:
        'Bạn có quyền kiểm soát tâm trí của mình — không phải các sự kiện bên ngoài. Nhận ra điều này, bạn sẽ tìm thấy sức mạnh.',
    author: 'Marcus Aurelius',
    explanation:
        'Bạn không thể điều khiển thời tiết, kẹt xe hay thái độ của người khác, nhưng luôn làm chủ được cách mình phản ứng. Giữ tâm trí vững vàng trước biến cố là nguồn sức mạnh bền bỉ nhất.',
    isSystem: true,
  ),
  QuoteModel(
    id: 'sys_aristotle_1',
    content:
        'Chúng ta chính là những gì ta lặp đi lặp lại mỗi ngày. Sự xuất sắc không phải là hành động, mà là thói quen.',
    author: 'Aristotle',
    explanation:
        'Con người bạn sau một năm không được tạo nên bởi một ngày bùng nổ, mà bởi những việc nhỏ bạn làm đều đặn mỗi ngày. Hãy đầu tư vào thói quen tốt — kết quả xuất sắc sẽ tự theo sau.',
    isSystem: true,
  ),
  QuoteModel(
    id: 'sys_seneca_1',
    content:
        'Không phải vì mọi việc khó mà ta không dám làm; chính vì ta không dám làm nên mọi việc mới trở nên khó.',
    author: 'Seneca',
    explanation:
        'Nỗi sợ trong đầu thường phóng đại trở ngại lớn hơn thực tế rất nhiều. Chỉ cần bắt tay vào bước đầu tiên nhỏ nhất, màn sương do dự sẽ tan dần và mọi việc trở nên dễ thở hơn.',
    isSystem: true,
  ),
  QuoteModel(
    id: 'sys_disney_1',
    content:
        'Cách tốt nhất để bắt đầu là ngừng nói và bắt tay vào làm.',
    author: 'Walt Disney',
    explanation:
        'Kế hoạch hay đến mấy cũng mãi nằm trên giấy nếu thiếu hành động đầu tiên. Bớt bàn luận, bớt trì hoãn và làm ngay một phần nhỏ trong 5 phút tới sẽ tạo đà cho cả công việc.',
    isSystem: true,
  ),
  QuoteModel(
    id: 'sys_naruto_1',
    content:
        'Tôi sẽ không bao giờ rút lại lời đã nói — đó chính là nhẫn đạo của tôi!',
    author: 'Uzumaki Naruto',
    explanation:
        'Giữ lời hứa với người khác tạo nên uy tín, còn giữ lời hứa với chính mình tạo nên sự tự tôn và tự tin. Một khi đã đặt cam kết, hãy sống và hành động xứng đáng với điều mình đã nói.',
    isSystem: true,
  ),
  QuoteModel(
    id: 'sys_luffy_1',
    content:
        'Nếu bạn không dám mạo hiểm, bạn sẽ chẳng bao giờ tạo ra được tương lai của riêng mình.',
    author: 'Monkey D. Luffy',
    explanation:
        'Ở mãi trong bến cảng thì rất an toàn, nhưng con tàu không được đóng ra để đứng yên một chỗ. Chấp nhận một mức rủi ro có tính toán là cách duy nhất để chạm tới những chân trời mới.',
    isSystem: true,
  ),
  QuoteModel(
    id: 'sys_levi_1',
    content:
        'Không ai biết trước kết quả sẽ ra sao. Hãy chọn con đường khiến bản thân ít hối hận nhất.',
    author: 'Levi Ackerman',
    explanation:
        'Cuộc sống không cho ta xem trước đáp án nên do dự mãi cũng không đảm bảo chọn đúng tuyệt đối. Hãy cân nhắc bằng tất cả hiểu biết hiện tại, dứt khoát lựa chọn và chịu trách nhiệm trọn vẹn với nó.',
    isSystem: true,
  ),
  QuoteModel(
    id: 'sys_batman_1',
    content:
        'Không phải bản chất bên trong, mà chính những gì bạn làm mới định nghĩa con người bạn.',
    author: 'Bruce Wayne (Batman)',
    explanation:
        'Ý định tốt hay suy nghĩ đẹp chưa đủ thay đổi điều gì nếu không đi kèm hành động cụ thể. Cách bạn cư xử hằng ngày, nhất là khi không ai nhìn thấy, mới nói rõ nhất bạn là ai.',
    isSystem: true,
  ),
  QuoteModel(
    id: 'sys_holmes_1',
    content:
        'Khi bạn đã loại bỏ mọi điều bất khả thi, thứ còn lại dù khó tin đến đâu cũng chính là sự thật.',
    author: 'Sherlock Holmes',
    explanation:
        'Khi đứng trước vấn đề rối rắm, phương pháp loại trừ từng giả thuyết sai sẽ dần thu hẹp đường tới đáp án. Đừng vội bác bỏ một giải pháp chỉ vì nó lạ lẫm nếu mọi lý lẽ đều chỉ về hướng đó.',
    isSystem: true,
  ),
  QuoteModel(
    id: 'sys_yoda_1',
    content:
        'Làm hoặc không làm — không có khái niệm chỉ làm thử.',
    author: 'Master Yoda',
    explanation:
        'Nói “để tôi làm thử xem sao” thường ngầm chừa sẵn một lối thoát cho sự bỏ cuộc. Khi đã quyết định bắt tay vào việc, hãy đặt trọn sự tập trung và làm với tâm thế hoàn thành đến cùng.',
    isSystem: true,
  ),
];
