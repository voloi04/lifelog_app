import 'package:material_ui/material_ui.dart';

/// Hệ thống Theme Material 3 tông Baby Blue thanh thoát, trong trẻo cho LifeLog Mobile.
/// Mặc định Light Mode nền Baby Blue dịu nhẹ (#F0F9FF) kết hợp thẻ trắng tinh khôi;
/// hỗ trợ chuyển mượt sang Dark Mode bầu trời đêm dịu mắt.
class AppTheme {
  // Bảng màu chủ đạo Baby Blue (lấy cảm hứng từ sắc xanh pastel #D5F2FF → #89CFF0 → #38BDF8)
  static const Color babyBlueSoft = Color(0xFFD6F1FF); // Pastel Baby Blue nền nhẹ
  static const Color babyBlueMid = Color(0xFF7DD3FC); // Baby Blue tươi
  static const Color primaryBrand = Color(0xFF29B6F6); // Baby Blue chủ đạo sắc nét
  static const Color primaryDeep = Color(0xFF0284C7); // Sky sâu đảm bảo độ tương phản chữ
  static const Color primarySoft = Color(0xFF7DD3FC); // Sky pastel

  static const Color accentEmerald = Color(0xFF10B981); // Xanh ngọc hoàn thành / Hoạt động
  static const Color accentTeal = Color(0xFF14B8A6); // Xanh ngọc lam / Chỉ số
  static const Color accentWarm = Color(0xFFD97706); // Hổ phách ấm / Mục tiêu lớn
  static const Color accentAmber = Color(0xFFF59E0B); // Vàng nắng / Streak / Đếm ngày
  static const Color accentOrange = Color(0xFFF97316); // Cam rực rỡ / Lịch
  static const Color accentCoral = Color(0xFFE11D48); // Đỏ san hô / Việc làm / Q1
  static const Color accentPink = Color(0xFFEC4899); // Hồng pastel rực / Thư tương lai
  static const Color accentLavender = Color(0xFF8B5CF6); // Tím oải hương sáng / Nhật ký
  static const Color accentSky = Color(0xFF38BDF8); // Baby Sky

  // Giữ alias tương thích
  static const Color primaryIndigo = primaryDeep;
  static const Color accentViolet = accentLavender;
  static const Color accentRose = accentCoral;

  // Nền & bề mặt Baby Blue trong trẻo (Light) và Đêm dịu (Dark)
  static const Color lightScaffoldBg = Color(0xFFF0F9FF);
  static const Color darkScaffoldBg = Color(0xFF0A1118);

  static const Color lightCardSurface = Color(0xFFFFFFFF);
  static const Color darkCardSurface = Color(0xFF121C26);

  static const Color lightSubtleSurface = Color(0xFFF4FAFF);
  static const Color darkSubtleSurface = Color(0xFF0D151E);

  static const Color lightBorder = Color(0xFFD7ECF9);
  static const Color darkBorder = Color(0xFF1F3040);

  static const String sansFontFamily = 'BeVietnamPro';
  static const String monoFontFamily = 'JetBrainsMono';

  /// Gradient thương hiệu Baby Blue nhẹ nhàng, tươi sáng
  static const LinearGradient brandGradient = LinearGradient(
    colors: [
      Color(0xFF29B6F6),
      Color(0xFF67C9FA),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Gradient Baby Blue sâu hơn một chút khi đặt chữ trắng nổi bật trên nút lớn
  static const LinearGradient brandButtonGradient = LinearGradient(
    colors: [
      Color(0xFF0EA5E9),
      Color(0xFF38BDF8),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Bộ gradient đa sắc cho từng phân khu (hài hòa trên nền Baby Blue chủ đạo)
  static const LinearGradient coralGradient = LinearGradient(
    colors: [Color(0xFFF43F5E), Color(0xFFFB7185)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient emeraldGradient = LinearGradient(
    colors: [Color(0xFF10B981), Color(0xFF34D399)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient amberGradient = LinearGradient(
    colors: [Color(0xFFF59E0B), Color(0xFFF97316)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient pinkGradient = LinearGradient(
    colors: [Color(0xFFEC4899), Color(0xFFF43F5E)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient lavenderGradient = LinearGradient(
    colors: [Color(0xFF8B5CF6), Color(0xFF6366F1)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient tealGradient = LinearGradient(
    colors: [Color(0xFF06B6D4), Color(0xFF14B8A6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Font số hiện đại (JetBrains Mono + tabular figures) cho XP, Level, Streak, Ngày tháng
  static TextStyle monoStyle({
    double fontSize = 13,
    FontWeight fontWeight = FontWeight.w700,
    Color? color,
    double? letterSpacing,
    double? height,
  }) {
    return TextStyle(
      fontFamily: monoFontFamily,
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  /// Đổ bóng chiều sâu tinh tế cho các thẻ nội dung (60fps, trong trẻo)
  static List<BoxShadow> cardShadows({
    required bool isDark,
    Color? tint,
    double intensity = 1.0,
  }) {
    if (isDark) {
      return [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.36 * intensity),
          blurRadius: 20,
          offset: const Offset(0, 8),
          spreadRadius: -4,
        ),
        if (tint != null)
          BoxShadow(
            color: tint.withValues(alpha: 0.12 * intensity),
            blurRadius: 18,
            offset: const Offset(0, 5),
            spreadRadius: -4,
          ),
      ];
    }
    return [
      BoxShadow(
        color: (tint ?? const Color(0xFF0284C7))
            .withValues(alpha: (tint != null ? 0.09 : 0.06) * intensity),
        blurRadius: 22,
        offset: const Offset(0, 8),
        spreadRadius: -4,
      ),
      BoxShadow(
        color: const Color(0xFF0369A1).withValues(alpha: 0.025 * intensity),
        blurRadius: 6,
        offset: const Offset(0, 2),
      ),
    ];
  }

  static ThemeData lightTheme() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: sansFontFamily,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryBrand,
        brightness: Brightness.light,
        primary: primaryDeep,
        secondary: primaryBrand,
        surface: lightCardSurface,
      ),
      scaffoldBackgroundColor: lightScaffoldBg,
      splashFactory: InkSparkle.splashFactory,
    );

    final textTheme = base.textTheme.apply(
      fontFamily: sansFontFamily,
      bodyColor: const Color(0xFF0F172A),
      displayColor: const Color(0xFF0F172A),
    );

    return base.copyWith(
      textTheme: textTheme,
      dividerTheme: const DividerThemeData(
        color: Color(0xFFE0F0FA),
        thickness: 1,
        space: 1,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: lightScaffoldBg.withValues(alpha: 0.96),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w800,
          color: const Color(0xFF0F172A),
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: lightCardSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: lightBorder),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(26),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: lightSubtleSurface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: Color(0xFF94A3B8),
        ),
        labelStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Color(0xFF64748B),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: lightBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: lightBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: primaryBrand, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: accentCoral, width: 1.4),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: accentCoral, width: 1.7),
        ),
      ),
    );
  }

  static ThemeData darkTheme() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: sansFontFamily,
      colorScheme: ColorScheme.fromSeed(
        seedColor: babyBlueMid,
        brightness: Brightness.dark,
        primary: babyBlueMid,
        secondary: primaryBrand,
        surface: darkCardSurface,
      ),
      scaffoldBackgroundColor: darkScaffoldBg,
      splashFactory: InkSparkle.splashFactory,
    );

    final textTheme = base.textTheme.apply(
      fontFamily: sansFontFamily,
      bodyColor: const Color(0xFFF1F5F9),
      displayColor: const Color(0xFFF8FAFC),
    );

    return base.copyWith(
      textTheme: textTheme,
      dividerTheme: const DividerThemeData(
        color: darkBorder,
        thickness: 1,
        space: 1,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: darkScaffoldBg.withValues(alpha: 0.96),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w800,
          color: const Color(0xFFF8FAFC),
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: darkCardSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: darkBorder),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: darkCardSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(26),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkSubtleSurface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: Color(0xFF64748B),
        ),
        labelStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Color(0xFF94A3B8),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFF24374A)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFF24374A)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: babyBlueMid, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: accentCoral, width: 1.4),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: accentCoral, width: 1.7),
        ),
      ),
    );
  }
}
