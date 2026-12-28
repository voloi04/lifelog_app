import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import 'activity_model.dart';
import 'daily_todo_model.dart';
import 'eisenhower_goal_model.dart';
import 'future_letter_model.dart';
import 'gamification_model.dart';
import 'journal_entry_model.dart';
import 'life_goal_model.dart';
import 'metric_model.dart';
import 'moment_model.dart';
import 'permanent_note_model.dart';
import 'social_model.dart';

/// Độ hiếm của Huy hiệu Thành tựu (quyết định màu sắc khung trưng bày trên Card Level).
enum AchievementRarity {
  common(
    label: 'Phổ thông',
    color: AppTheme.aquaSplashDeep,
    glowColor: AppTheme.aquaSplash,
    badgeColors: [Color(0xFF1A8D95), Color(0xFF85CED1)],
  ),
  rare(
    label: 'Hiếm',
    color: Color(0xFF059669),
    glowColor: Color(0xFF34D399),
    badgeColors: [Color(0xFF047857), Color(0xFF10B981)],
  ),
  epic(
    label: 'Sử thi',
    color: Color(0xFFDB2777),
    glowColor: Color(0xFFF472B6),
    badgeColors: [Color(0xFFBE185D), Color(0xFFEC4899)],
  ),
  legendary(
    label: 'Huyền thoại',
    color: Color(0xFF7C3AED),
    glowColor: Color(0xFFFDE047),
    badgeColors: [Color(0xFF5B21B6), Color(0xFF9333EA), Color(0xFFF59E0B)],
  );

  const AchievementRarity({
    required this.label,
    required this.color,
    required this.glowColor,
    required this.badgeColors,
  });

  final String label;
  final Color color;
  final Color glowColor;
  final List<Color> badgeColors;
}

/// Phân nhóm Huy hiệu trong Kho Thành Tựu để người dùng lọc & khám phá dễ dàng.
enum AchievementCategory {
  all('Tất cả', Icons.apps_rounded),
  unlocked('Đã mở', Icons.verified_rounded),
  secret('Huy hiệu Ẩn', Icons.lock_rounded),
  levelAndStreak('Cấp & Streak', Icons.military_tech_rounded),
  discipline('Kỷ luật', Icons.checklist_rounded),
  journalAndMood('Nhật ký', Icons.menu_book_rounded),
  memories('Ký ức', Icons.photo_library_rounded),
  social('Bạn bè', Icons.people_rounded);

  const AchievementCategory(this.label, this.icon);

  final String label;
  final IconData icon;
}

class AchievementDefinition {
  const AchievementDefinition({
    required this.id,
    required this.title,
    required this.description,
    required this.unlockGuide,
    required this.icon,
    required this.rarity,
    required this.category,
    required this.targetCount,
    this.isSecret = false,
  });

  final String id;
  final String title;
  final String description;
  final String unlockGuide;
  final IconData icon;
  final AchievementRarity rarity;
  final AchievementCategory category;
  final int targetCount;
  final bool isSecret;
}

class AchievementStatus {
  const AchievementStatus({
    required this.definition,
    required this.currentProgress,
  });

  final AchievementDefinition definition;
  final int currentProgress;

  int get targetCount => definition.targetCount;
  bool get isUnlocked => currentProgress >= targetCount;
  double get progressRatio =>
      targetCount <= 0 ? 1.0 : (currentProgress / targetCount).clamp(0.0, 1.0);
}

/// Kho **44 Huy hiệu Thành tựu & 10 Huy hiệu Ẩn siêu hiếm** của LifeLog — tự động tính toán
/// theo dữ liệu thật của người dùng và cho phép chọn 1 huy hiệu đã mở gắn hiệu ứng lên khung Level!
class AchievementCatalog {
  AchievementCatalog._();

  static const List<AchievementDefinition> all = <AchievementDefinition>[
    // -------------------------------------------------------------------------
    // 1. CẤP ĐỘ & CHUỖI STREAK (12 huy hiệu)
    // -------------------------------------------------------------------------
    AchievementDefinition(
      id: 'first_spark',
      title: 'Khởi hành Rực rỡ',
      description: 'Đặt những bước chân đầu tiên trên hành trình LifeLog.',
      unlockGuide: 'Tích lũy XP từ bất kỳ hoạt động nào để đạt Cấp độ LV.2.',
      icon: Icons.explore_rounded,
      rarity: AchievementRarity.common,
      category: AchievementCategory.levelAndStreak,
      targetCount: 2,
    ),
    AchievementDefinition(
      id: 'lv10_builder',
      title: 'Kiến trúc sư Kỷ luật',
      description: 'Vững nhịp thói quen, chính thức vượt mốc 2 chữ số.',
      unlockGuide: 'Đạt Cấp độ LV.10 trong hệ thống RPG LifeLog.',
      icon: Icons.architecture_rounded,
      rarity: AchievementRarity.common,
      category: AchievementCategory.levelAndStreak,
      targetCount: 10,
    ),
    AchievementDefinition(
      id: 'lv30_warrior',
      title: 'Chiến binh Bền bỉ',
      description: 'Kỷ luật đã trở thành một phần bản sắc của bạn.',
      unlockGuide: 'Đạt Cấp độ LV.30 trong hệ thống RPG LifeLog.',
      icon: Icons.shield_rounded,
      rarity: AchievementRarity.rare,
      category: AchievementCategory.levelAndStreak,
      targetCount: 30,
    ),
    AchievementDefinition(
      id: 'lv50_master',
      title: 'Bậc thầy LifeLog',
      description: 'Đi qua nửa chặng đường đỉnh cao 100 cấp độ.',
      unlockGuide: 'Đạt Cấp độ LV.50 để mở khóa bậc Thạch Anh Hồng.',
      icon: Icons.auto_awesome_rounded,
      rarity: AchievementRarity.epic,
      category: AchievementCategory.levelAndStreak,
      targetCount: 50,
    ),
    AchievementDefinition(
      id: 'lv70_titan',
      title: 'Chiến Thần Ngọc Lục Bảo',
      description: 'Sức mạnh kỷ luật bứt phá tiến sát hàng ngũ huyền thoại.',
      unlockGuide: 'Đạt Cấp độ LV.70 trong hệ thống RPG LifeLog.',
      icon: Icons.military_tech_rounded,
      rarity: AchievementRarity.epic,
      category: AchievementCategory.levelAndStreak,
      targetCount: 70,
    ),
    AchievementDefinition(
      id: 'lv90_legend',
      title: 'Huyền thoại Tím Hoàng Gia',
      description: 'Chạm tới khung danh hiệu Tím Huyền Thoại danh giá.',
      unlockGuide: 'Đạt Cấp độ LV.90 (Bậc VII · Huyền thoại Kỷ luật).',
      icon: Icons.workspace_premium_rounded,
      rarity: AchievementRarity.legendary,
      category: AchievementCategory.levelAndStreak,
      targetCount: 90,
    ),
    AchievementDefinition(
      id: 'lv100_creator',
      title: 'Đấng Sáng Tạo Kỷ Nguyên',
      description: 'Chinh phục cột mốc tối thượng LV.100 của LifeLog!',
      unlockGuide: 'Chạm đỉnh Cấp độ LV.100 trong hệ thống RPG LifeLog.',
      icon: Icons.emoji_events_rounded,
      rarity: AchievementRarity.legendary,
      category: AchievementCategory.levelAndStreak,
      targetCount: 100,
    ),
    AchievementDefinition(
      id: 'streak_7',
      title: 'Tuần lễ Không bỏ cuộc',
      description: 'Giữ ngọn lửa kỷ luật cháy sáng suốt 1 tuần trọn vẹn.',
      unlockGuide: 'Đạt kỷ lục chuỗi Streak từ 7 ngày liên tiếp trở lên.',
      icon: Icons.local_fire_department_rounded,
      rarity: AchievementRarity.common,
      category: AchievementCategory.levelAndStreak,
      targetCount: 7,
    ),
    AchievementDefinition(
      id: 'streak_14',
      title: 'Hai Tuần Không Nghỉ',
      description: '14 ngày liên tục — thói quen đã bắt đầu bám rễ vững vàng.',
      unlockGuide: 'Đạt kỷ lục chuỗi Streak từ 14 ngày liên tiếp trở lên.',
      icon: Icons.fireplace_rounded,
      rarity: AchievementRarity.rare,
      category: AchievementCategory.levelAndStreak,
      targetCount: 14,
    ),
    AchievementDefinition(
      id: 'streak_30',
      title: 'Ngọn lửa 30 Ngày',
      description: 'Một tháng liên tiếp không một ngày buông lơi.',
      unlockGuide: 'Đạt kỷ lục chuỗi Streak từ 30 ngày liên tiếp trở lên.',
      icon: Icons.whatshot_rounded,
      rarity: AchievementRarity.epic,
      category: AchievementCategory.levelAndStreak,
      targetCount: 30,
    ),
    AchievementDefinition(
      id: 'streak_60',
      title: 'Ý Chí Thép 60 Ngày',
      description: 'Hai tháng liền giữ lửa kỷ luật không ngừng nghỉ!',
      unlockGuide: 'Đạt kỷ lục chuỗi Streak từ 60 ngày liên tiếp trở lên.',
      icon: Icons.flare_rounded,
      rarity: AchievementRarity.epic,
      category: AchievementCategory.levelAndStreak,
      targetCount: 60,
    ),
    AchievementDefinition(
      id: 'streak_100',
      title: 'Chuỗi Lửa Bất Diệt',
      description: '100 ngày liên tiếp — bản lĩnh phi thường ít ai chạm tới!',
      unlockGuide: 'Đạt kỷ lục chuỗi Streak từ 100 ngày liên tiếp trở lên.',
      icon: Icons.bolt_rounded,
      rarity: AchievementRarity.legendary,
      category: AchievementCategory.levelAndStreak,
      targetCount: 100,
    ),

    // -------------------------------------------------------------------------
    // 2. KỶ LUẬT, VIỆC LÀM & HOẠT ĐỘNG (10 huy hiệu)
    // -------------------------------------------------------------------------
    AchievementDefinition(
      id: 'todo_10',
      title: 'Người Thực Thi',
      description: 'Nói là làm — hoàn thành 10 việc cần làm đầu tiên.',
      unlockGuide: 'Tick hoàn thành tổng cộng 10 Việc cần làm hằng ngày.',
      icon: Icons.check_circle_rounded,
      rarity: AchievementRarity.common,
      category: AchievementCategory.discipline,
      targetCount: 10,
    ),
    AchievementDefinition(
      id: 'todo_100',
      title: 'Cỗ máy Hoàn Thành',
      description: 'Xử lý gọn gàng 100 đầu việc mỗi ngày.',
      unlockGuide: 'Tick hoàn thành tổng cộng 100 Việc cần làm hằng ngày.',
      icon: Icons.task_alt_rounded,
      rarity: AchievementRarity.epic,
      category: AchievementCategory.discipline,
      targetCount: 100,
    ),
    AchievementDefinition(
      id: 'todo_500',
      title: 'Bậc Thầy Thực Thi',
      description: '500 đầu việc đã hoàn tất — hiệu suất đáng nể!',
      unlockGuide: 'Tick hoàn thành tổng cộng 500 Việc cần làm hằng ngày.',
      icon: Icons.verified_rounded,
      rarity: AchievementRarity.legendary,
      category: AchievementCategory.discipline,
      targetCount: 500,
    ),
    AchievementDefinition(
      id: 'habit_50',
      title: 'Nhịp điệu +1',
      description: '50 lần bấm +1 kiến tạo thói quen tích cực.',
      unlockGuide: 'Ghi nhận tổng cộng 50 lượt Hoạt động (+1).',
      icon: Icons.flash_on_rounded,
      rarity: AchievementRarity.rare,
      category: AchievementCategory.discipline,
      targetCount: 50,
    ),
    AchievementDefinition(
      id: 'habit_365',
      title: 'Triệu phú Thói Quen',
      description: '365 lượt tích lũy — sức mạnh của lãi kép kỷ luật!',
      unlockGuide: 'Ghi nhận tổng cộng 365 lượt Hoạt động (+1).',
      icon: Icons.diamond_rounded,
      rarity: AchievementRarity.epic,
      category: AchievementCategory.discipline,
      targetCount: 365,
    ),
    AchievementDefinition(
      id: 'habit_1000',
      title: 'Huyền Thoại +1',
      description: '1.000 lượt +1 — minh chứng sống cho sức mạnh bền bỉ!',
      unlockGuide: 'Ghi nhận tổng cộng 1.000 lượt Hoạt động (+1).',
      icon: Icons.rocket_launch_rounded,
      rarity: AchievementRarity.legendary,
      category: AchievementCategory.discipline,
      targetCount: 1000,
    ),
    AchievementDefinition(
      id: 'matrix_20',
      title: 'Bậc thầy Ma Trận',
      description: 'Ưu tiên thông minh theo 4 ô Ma trận Eisenhower.',
      unlockGuide: 'Hoàn thành tổng cộng 20 mục tiêu trong Ma Trận Eisenhower.',
      icon: Icons.grid_view_rounded,
      rarity: AchievementRarity.rare,
      category: AchievementCategory.discipline,
      targetCount: 20,
    ),
    AchievementDefinition(
      id: 'matrix_100',
      title: 'Tổng Tư Lệnh Ma Trận',
      description: 'Chinh phục 100 mục tiêu chiến lược trong Ma Trận Eisenhower.',
      unlockGuide: 'Hoàn thành tổng cộng 100 mục tiêu trong Ma Trận Eisenhower.',
      icon: Icons.hub_rounded,
      rarity: AchievementRarity.legendary,
      category: AchievementCategory.discipline,
      targetCount: 100,
    ),
    AchievementDefinition(
      id: 'recurring_architect',
      title: 'Sống Tự Động Hóa',
      description: 'Thiết lập hệ thống thói quen lặp chạy tự động.',
      unlockGuide: 'Tạo ít nhất 3 quy tắc Thói quen lặp tự động (Recurring Todos).',
      icon: Icons.repeat_rounded,
      rarity: AchievementRarity.common,
      category: AchievementCategory.discipline,
      targetCount: 3,
    ),
    AchievementDefinition(
      id: 'ice_guardian',
      title: 'Người Gác Khiên Băng',
      description: 'Sở hữu tối đa 2 Khiên băng bảo vệ chuỗi cùng lúc.',
      unlockGuide:
          'Duy trì chuỗi đều đặn để tích trữ đủ 2/2 Khiên băng bảo vệ cùng lúc.',
      icon: Icons.ac_unit_rounded,
      rarity: AchievementRarity.rare,
      category: AchievementCategory.discipline,
      targetCount: 2,
    ),

    // -------------------------------------------------------------------------
    // 3. NHẬT KÝ, CẢM XÚC & THƯ TƯƠNG LAI (5 huy hiệu)
    // -------------------------------------------------------------------------
    AchievementDefinition(
      id: 'journal_10',
      title: 'Người Kể Chuyện',
      description: 'Bắt đầu thói quen lắng nghe chính mình qua từng trang vở.',
      unlockGuide: 'Viết tổng cộng 10 dòng Nhật ký hằng ngày.',
      icon: Icons.menu_book_rounded,
      rarity: AchievementRarity.common,
      category: AchievementCategory.journalAndMood,
      targetCount: 10,
    ),
    AchievementDefinition(
      id: 'journal_100',
      title: 'Tác giả Đời Mình',
      description: '100 dòng nhật ký lưu giữ hành trình trưởng thành vô giá.',
      unlockGuide: 'Viết tổng cộng 100 dòng Nhật ký hằng ngày.',
      icon: Icons.auto_stories_rounded,
      rarity: AchievementRarity.epic,
      category: AchievementCategory.journalAndMood,
      targetCount: 100,
    ),
    AchievementDefinition(
      id: 'mood_explorer',
      title: 'Bảng màu Cảm Xúc',
      description: 'Dũng cảm gọi tên đa dạng cung bậc cảm xúc của bản thân.',
      unlockGuide:
          'Sử dụng ít nhất 6 trạng thái Cảm xúc khác nhau khi viết Nhật ký.',
      icon: Icons.mood_rounded,
      rarity: AchievementRarity.rare,
      category: AchievementCategory.journalAndMood,
      targetCount: 6,
    ),
    AchievementDefinition(
      id: 'future_postman',
      title: 'Người Gửi Thời Gian',
      description: 'Gửi gắm lời nhắn đầy ý nghĩa tới phiên bản tương lai.',
      unlockGuide: 'Viết và niêm phong ít nhất 3 Thư gửi Tương lai.',
      icon: Icons.mail_rounded,
      rarity: AchievementRarity.rare,
      category: AchievementCategory.journalAndMood,
      targetCount: 3,
    ),
    AchievementDefinition(
      id: 'life_conqueror',
      title: 'Chinh phục Ước Mơ',
      description: 'Biến 3 mục tiêu lớn của cuộc đời thành hiện thực!',
      unlockGuide: 'Đánh dấu hoàn thành 3 Mục tiêu Cuộc đời.',
      icon: Icons.flag_rounded,
      rarity: AchievementRarity.epic,
      category: AchievementCategory.journalAndMood,
      targetCount: 3,
    ),

    // -------------------------------------------------------------------------
    // 4. KHOẢNH KHẮC, GHI CHÚ & CHỈ SỐ (5 huy hiệu)
    // -------------------------------------------------------------------------
    AchievementDefinition(
      id: 'moment_10',
      title: 'Người Lưu Giữ Khoảnh Khắc',
      description: 'Bắt trọn 10 kỷ niệm đẹp bằng ảnh/video HD.',
      unlockGuide: 'Đăng 10 Khoảnh khắc trong tab Khoảnh khắc.',
      icon: Icons.photo_camera_rounded,
      rarity: AchievementRarity.common,
      category: AchievementCategory.memories,
      targetCount: 10,
    ),
    AchievementDefinition(
      id: 'moment_50',
      title: 'Nhà Sưu Tầm Ký Ức',
      description: 'Một kho tàng 50 khoảnh khắc đáng nhớ theo năm tháng.',
      unlockGuide: 'Đăng tổng cộng 50 Khoảnh khắc ảnh/video HD.',
      icon: Icons.photo_library_rounded,
      rarity: AchievementRarity.epic,
      category: AchievementCategory.memories,
      targetCount: 50,
    ),
    AchievementDefinition(
      id: 'moment_100',
      title: 'Bảo Tàng Ký Ức',
      description: '100 khoảnh khắc sống động — cuốn phim thanh xuân vô giá!',
      unlockGuide: 'Đăng tổng cộng 100 Khoảnh khắc ảnh/video HD.',
      icon: Icons.collections_rounded,
      rarity: AchievementRarity.legendary,
      category: AchievementCategory.memories,
      targetCount: 100,
    ),
    AchievementDefinition(
      id: 'note_librarian',
      title: 'Thủ thư Vĩnh Viễn',
      description: 'Xây dựng kho tri thức và ghi chú cá nhân ngăn nắp.',
      unlockGuide: 'Tạo ít nhất 10 Ghi chú Vĩnh viễn.',
      icon: Icons.push_pin_rounded,
      rarity: AchievementRarity.common,
      category: AchievementCategory.memories,
      targetCount: 10,
    ),
    AchievementDefinition(
      id: 'metric_scientist',
      title: 'Nhà Khoa Học Bản Thân',
      description: 'Đo lường sức khỏe & tài chính đều đặn bằng con số.',
      unlockGuide: 'Cập nhật tổng cộng 15 bản ghi trong Hồ sơ Chỉ số.',
      icon: Icons.monitor_weight_rounded,
      rarity: AchievementRarity.common,
      category: AchievementCategory.memories,
      targetCount: 15,
    ),

    // -------------------------------------------------------------------------
    // 5. BẠN BÈ & NHÓM THỬ THÁCH (2 huy hiệu)
    // -------------------------------------------------------------------------
    AchievementDefinition(
      id: 'social_circle',
      title: 'Vòng tròn Đồng Hành',
      description: 'Cùng nhau rèn kỷ luật luôn vui và đi xa hơn.',
      unlockGuide: 'Kết bạn thành công với ít nhất 3 người bạn trên LifeLog.',
      icon: Icons.people_rounded,
      rarity: AchievementRarity.common,
      category: AchievementCategory.social,
      targetCount: 3,
    ),
    AchievementDefinition(
      id: 'group_30_bond',
      title: 'Tình bạn Bền Vững',
      description: 'Cán mốc chuỗi 30 ngày trong 1 Nhóm Thử thách Kỷ luật!',
      unlockGuide:
          'Đạt kỷ lục chuỗi check-in 30 ngày liên tiếp trong một Nhóm Thử thách Kỷ luật.',
      icon: Icons.groups_rounded,
      rarity: AchievementRarity.legendary,
      category: AchievementCategory.social,
      targetCount: 30,
    ),

    // -------------------------------------------------------------------------
    // 6. HUY HIỆU ẨN SIÊU HIẾM (SECRET EASTER EGGS — 10 huy hiệu độ khó cao!)
    // -------------------------------------------------------------------------
    AchievementDefinition(
      id: 'secret_night_owl',
      title: 'Cú Đêm Chăm Chỉ',
      description: 'Những dòng suy tư sâu lắng nhất thường đến lúc nửa đêm.',
      unlockGuide:
          'Bí kíp mở khóa: Viết Nhật ký sau 23:00 (từ 23:00 đến 03:59 sáng) ít nhất 15 lần.',
      icon: Icons.nights_stay_rounded,
      rarity: AchievementRarity.epic,
      category: AchievementCategory.secret,
      targetCount: 15,
      isSecret: true,
    ),
    AchievementDefinition(
      id: 'secret_early_bird',
      title: 'Người Dậy Sớm',
      description: 'Chào bình minh bằng năng lượng kỷ luật trước 7 giờ sáng!',
      unlockGuide:
          'Bí kíp mở khóa: Tick việc xong, bấm +1 Hoạt động hoặc viết Nhật ký trước 07:00 sáng trong ít nhất 21 ngày khác nhau.',
      icon: Icons.wb_twilight_rounded,
      rarity: AchievementRarity.epic,
      category: AchievementCategory.secret,
      targetCount: 21,
      isSecret: true,
    ),
    AchievementDefinition(
      id: 'secret_shield_save',
      title: 'Bất Tử Nhờ Khiên Băng',
      description:
          '10 lần Khiên băng ra tay đúng lúc giữ trọn chuỗi Streak qua sóng gió!',
      unlockGuide:
          'Bí kíp mở khóa: Có tổng cộng 10 lần Khiên băng tự động kích hoạt cứu chuỗi Streak.',
      icon: Icons.verified_user_rounded,
      rarity: AchievementRarity.legendary,
      category: AchievementCategory.secret,
      targetCount: 10,
      isSecret: true,
    ),
    AchievementDefinition(
      id: 'secret_all_rounder',
      title: 'Chiến Thần Toàn Năng',
      description:
          '14 ngày huyền thoại vẹn tròn cả công việc, thói quen, nhật ký & khoảnh khắc!',
      unlockGuide:
          'Bí kíp mở khóa: Đạt ít nhất 14 ngày khác nhau mà trong cùng 1 ngày đều có: hoàn thành Việc cần làm + ghi nhận +1 Hoạt động + viết Nhật ký + đăng Khoảnh khắc.',
      icon: Icons.stars_rounded,
      rarity: AchievementRarity.legendary,
      category: AchievementCategory.secret,
      targetCount: 14,
      isSecret: true,
    ),
    AchievementDefinition(
      id: 'secret_rainbow_heart',
      title: 'Trái Tim Trọn Vẹn',
      description:
          'Trải nghiệm sâu sắc đủ trọn bộ 10 sắc thái cảm xúc (mỗi cảm xúc tối thiểu 3 trang nhật ký)!',
      unlockGuide:
          'Bí kíp mở khóa: Cả 10 loại Cảm xúc trong Nhật ký đều được ghi nhận ít nhất 3 lần trở lên.',
      icon: Icons.favorite_rounded,
      rarity: AchievementRarity.legendary,
      category: AchievementCategory.secret,
      targetCount: 10,
      isSecret: true,
    ),
    AchievementDefinition(
      id: 'secret_midnight_knight',
      title: 'Kỵ Sĩ Giao Thời',
      description: 'Đón khoảnh khắc bước sang ngày mới cùng sự tỉnh thức.',
      unlockGuide:
          'Bí kíp mở khóa: Viết Nhật ký hoặc ghi nhận +1 Hoạt động trong khung giờ 00:00 – 00:59 ít nhất 10 lần.',
      icon: Icons.bedtime_rounded,
      rarity: AchievementRarity.epic,
      category: AchievementCategory.secret,
      targetCount: 10,
      isSecret: true,
    ),
    AchievementDefinition(
      id: 'secret_deep_writer',
      title: 'Nhà Văn Tâm Hồn',
      description: 'Dành trọn trái tim viết nên những trang nhật ký giàu chiều sâu.',
      unlockGuide:
          'Bí kíp mở khóa: Viết ít nhất 20 dòng Nhật ký sâu sắc dài từ 200 ký tự trở lên.',
      icon: Icons.history_edu_rounded,
      rarity: AchievementRarity.epic,
      category: AchievementCategory.secret,
      targetCount: 20,
      isSecret: true,
    ),
    AchievementDefinition(
      id: 'secret_iron_month',
      title: 'Tháng Thép Hoàn Hảo',
      description: 'Kỷ luật kiên cường gần như không bỏ lỡ ngày nào suốt cả tháng!',
      unlockGuide:
          'Bí kíp mở khóa: Ghi nhận ít nhất 28 ngày có hoạt động (Todo xong / +1 / Nhật ký / Khoảnh khắc) trong cùng 1 tháng dương lịch.',
      icon: Icons.calendar_month_rounded,
      rarity: AchievementRarity.legendary,
      category: AchievementCategory.secret,
      targetCount: 28,
      isSecret: true,
    ),
    AchievementDefinition(
      id: 'secret_time_capsule',
      title: 'Cỗ Máy Thời Gian',
      description: 'Những bức thư xuyên thời gian đã cập bến và được mở ra.',
      unlockGuide:
          'Bí kíp mở khóa: Có ít nhất 5 Thư gửi Tương lai đã đến ngày mở và được mở đọc.',
      icon: Icons.mark_email_read_rounded,
      rarity: AchievementRarity.epic,
      category: AchievementCategory.secret,
      targetCount: 5,
      isSecret: true,
    ),
    AchievementDefinition(
      id: 'secret_squad_captain',
      title: 'Thủ Lĩnh Gắn Kết',
      description: 'Kết nối cộng đồng kỷ luật vững mạnh cùng 10 bạn bè & 3 nhóm.',
      unlockGuide:
          'Bí kíp mở khóa: Kết bạn với ít nhất 10 người bạn VÀ tham gia ít nhất 3 Nhóm Thử thách Kỷ luật (tổng mốc 10 bạn + 3 nhóm = 13).',
      icon: Icons.diversity_3_rounded,
      rarity: AchievementRarity.legendary,
      category: AchievementCategory.secret,
      targetCount: 13,
      isSecret: true,
    ),
  ];

  static AchievementDefinition? findById(String? id) {
    final clean = (id ?? '').trim();
    if (clean.isEmpty) return null;
    for (final def in all) {
      if (def.id == clean) return def;
    }
    return null;
  }

  /// Tính toán trực tiếp trạng thái mở khóa & tiến độ cho toàn bộ 44 Huy hiệu (34 chính + 10 ẩn).
  static List<AchievementStatus> evaluateAll({
    required GamificationSummary gamification,
    required List<DailyTodoModel> todos,
    List<RecurringTodoRuleModel> recurringRules =
        const <RecurringTodoRuleModel>[],
    required List<ActivityLogModel> activityLogs,
    required List<EisenhowerGoalModel> goals,
    required List<JournalEntryModel> journalEntries,
    required List<FutureLetterModel> futureLetters,
    required List<PermanentNoteModel> permanentNotes,
    required List<MomentModel> moments,
    required List<LifeGoalModel> lifeGoals,
    required List<MetricLogModel> metricLogs,
    required List<FriendshipModel> friendships,
    required List<DisciplineGroupModel> disciplineGroups,
    String? currentUid,
  }) {
    final completedTodos = todos.where((t) => t.isCompleted).toList();
    final totalActivityCount = activityLogs.fold<int>(
      0,
      (sum, l) => sum + (l.count > 0 ? l.count : 1),
    );
    final completedMatrixCount = goals.where((g) => g.isCompleted).length;
    final completedLifeGoalsCount =
        lifeGoals.where((g) => g.isCompleted).length;
    final acceptedFriendsCount =
        friendships.where((f) => f.isAccepted).length;

    int bestGroupStreak = 0;
    if (currentUid != null && currentUid.isNotEmpty) {
      for (final g in disciplineGroups) {
        final b = g.memberBestStreak(currentUid);
        if (b > bestGroupStreak) bestGroupStreak = b;
      }
    }

    final moodCounts = <JournalMood, int>{};
    for (final j in journalEntries) {
      final m = j.mood;
      if (m != null) {
        moodCounts[m] = (moodCounts[m] ?? 0) + 1;
      }
    }
    final distinctMoods = moodCounts.keys.toSet();
    final masteredMoodsCount =
        moodCounts.values.where((c) => c >= 3).length;

    // Đếm Cú đêm (23:00–03:59), Kỵ sĩ giao thời (00:00–00:59), Nhà văn tâm hồn (>= 200 ký tự)
    int nightOwlCount = 0;
    int midnightKnightCount = 0;
    int deepWriterCount = 0;
    for (final j in journalEntries) {
      final h = _parseHour(j.writtenTime);
      if (h != null && (h >= 23 || h < 4)) {
        nightOwlCount += 1;
      }
      if (h == 0) {
        midnightKnightCount += 1;
      }
      if (j.content.trim().length >= 200) {
        deepWriterCount += 1;
      }
    }
    for (final log in activityLogs) {
      final h = _parseHour(log.loggedTime ?? '');
      if (h == 0) midnightKnightCount += 1;
    }

    // Đếm Người dậy sớm (số ngày khác nhau có hoạt động/nhật ký/tick việc trước 07:00)
    final earlyBirdDays = <String>{};
    for (final j in journalEntries) {
      final h = _parseHour(j.writtenTime);
      if (h != null && h >= 4 && h < 7) earlyBirdDays.add(j.entryDate);
    }
    for (final log in activityLogs) {
      final h = _parseHour(log.loggedTime ?? '');
      if (h != null && h >= 4 && h < 7) earlyBirdDays.add(log.loggedDate);
    }
    for (final t in completedTodos) {
      final dt = t.completedAt?.toLocal();
      if (dt != null && dt.hour >= 4 && dt.hour < 7) {
        earlyBirdDays.add(t.targetDate);
      }
    }

    // Đếm ngày Chiến thần Toàn năng (cùng 1 ngày có cả Todo xong + Activity + Journal + Moment)
    final todoDoneDates = completedTodos.map((t) => t.targetDate).toSet();
    final actDates = activityLogs.map((l) => l.loggedDate).toSet();
    final journalDates = journalEntries.map((j) => j.entryDate).toSet();
    final momentDates = moments.map((m) => m.momentDate).toSet();
    int allRounderDays = 0;
    for (final d in momentDates) {
      if (todoDoneDates.contains(d) &&
          actDates.contains(d) &&
          journalDates.contains(d)) {
        allRounderDays += 1;
      }
    }

    // Đếm Tháng Thép Hoàn Hảo (số ngày hoạt động lớn nhất trong cùng 1 tháng YYYY-MM)
    final allActiveDates = <String>{
      ...todoDoneDates,
      ...actDates,
      ...journalDates,
      ...momentDates,
    };
    final daysPerMonth = <String, Set<String>>{};
    for (final d in allActiveDates) {
      if (d.length >= 10) {
        final ym = d.substring(0, 7);
        daysPerMonth.putIfAbsent(ym, () => <String>{}).add(d);
      }
    }
    int maxDaysInAnyMonth = 0;
    for (final s in daysPerMonth.values) {
      if (s.length > maxDaysInAnyMonth) maxDaysInAnyMonth = s.length;
    }

    // Cỗ Máy Thời Gian: Thư tương lai đã đến hạn và đã mở đọc
    final openedFutureLetters =
        futureLetters.where((l) => l.isDelivered() && l.isRead).length;

    // Thủ Lĩnh Gắn Kết: 10 bạn bè + 3 nhóm kỷ luật
    final squadCaptainProgress =
        (acceptedFriendsCount > 10 ? 10 : acceptedFriendsCount) +
            (disciplineGroups.length > 3 ? 3 : disciplineGroups.length);

    final progressById = <String, int>{
      'first_spark': gamification.level,
      'lv10_builder': gamification.level,
      'lv30_warrior': gamification.level,
      'lv50_master': gamification.level,
      'lv70_titan': gamification.level,
      'lv90_legend': gamification.level,
      'lv100_creator': gamification.level,
      'streak_7': gamification.bestStreak,
      'streak_14': gamification.bestStreak,
      'streak_30': gamification.bestStreak,
      'streak_60': gamification.bestStreak,
      'streak_100': gamification.bestStreak,
      'todo_10': completedTodos.length,
      'todo_100': completedTodos.length,
      'todo_500': completedTodos.length,
      'habit_50': totalActivityCount,
      'habit_365': totalActivityCount,
      'habit_1000': totalActivityCount,
      'matrix_20': completedMatrixCount,
      'matrix_100': completedMatrixCount,
      'recurring_architect': recurringRules.length,
      'ice_guardian': (gamification.maxStreakFreezes <= 1 &&
              gamification.streakFreezesAvailable >= 1)
          ? 2
          : gamification.streakFreezesAvailable,
      'journal_10': journalEntries.length,
      'journal_100': journalEntries.length,
      'mood_explorer': distinctMoods.length,
      'future_postman': futureLetters.length,
      'life_conqueror': completedLifeGoalsCount,
      'moment_10': moments.length,
      'moment_50': moments.length,
      'moment_100': moments.length,
      'note_librarian': permanentNotes.length,
      'metric_scientist': metricLogs.length,
      'social_circle': acceptedFriendsCount,
      'group_30_bond': bestGroupStreak,
      'secret_night_owl': nightOwlCount,
      'secret_early_bird': earlyBirdDays.length,
      'secret_shield_save': gamification.streakFreezesUsed,
      'secret_all_rounder': allRounderDays,
      'secret_rainbow_heart': masteredMoodsCount,
      'secret_midnight_knight': midnightKnightCount,
      'secret_deep_writer': deepWriterCount,
      'secret_iron_month': maxDaysInAnyMonth,
      'secret_time_capsule': openedFutureLetters,
      'secret_squad_captain': squadCaptainProgress,
    };

    return all
        .map(
          (def) => AchievementStatus(
            definition: def,
            currentProgress: progressById[def.id] ?? 0,
          ),
        )
        .toList();
  }

  static int? _parseHour(String hhmm) {
    final trimmed = hhmm.trim();
    if (trimmed.length < 2) return null;
    final parts = trimmed.split(':');
    if (parts.isEmpty) return null;
    return int.tryParse(parts.first);
  }
}
