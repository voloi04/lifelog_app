import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_theme.dart';

/// Đặc tả từng bộ Font chữ tiếng Việt tích hợp sẵn offline trong LifeLog.
class AppFontOption {
  const AppFontOption({
    required this.id,
    required this.family,
    required this.name,
    required this.tagline,
    required this.sampleText,
  });

  final String id;
  final String family;
  final String name;
  final String tagline;
  final String sampleText;
}

/// Quản lý chế độ Sáng / Tối (mặc định Light Mode), **Bộ chọn 7 Font chữ ứng dụng**
/// và **Kích thước chữ (`0.80x – 1.20x`)** giúp cân chỉnh vừa mắt với từng kiểu font.
class ThemeController extends ChangeNotifier {
  static const String _prefKey = 'lifelog_theme_mode';
  static const String _fontPrefKey = 'lifelog_font_family_v1';
  static const String _fontScalePrefKey = 'lifelog_font_scale_v1';

  static const double minFontScale = 0.80;
  static const double maxFontScale = 1.20;

  static const List<({double scale, String label})> fontScalePresets = [
    (scale: 0.85, label: 'Nhỏ gọn'),
    (scale: 0.92, label: 'Hơi nhỏ'),
    (scale: 1.00, label: 'Chuẩn'),
    (scale: 1.08, label: 'Hơi lớn'),
    (scale: 1.16, label: 'Lớn'),
  ];

  static const List<AppFontOption> availableFonts = <AppFontOption>[
    AppFontOption(
      id: 'Quicksand',
      family: 'Quicksand',
      name: 'Quicksand',
      tagline: 'Bo tròn · Dễ thương · Mặc định',
      sampleText: 'Mỗi khoảnh khắc đều đáng nhớ',
    ),
    AppFontOption(
      id: 'NunitoSans',
      family: 'NunitoSans',
      name: 'Nunito Sans',
      tagline: 'Hiện đại · Sắc nét',
      sampleText: 'Kỷ luật mỗi ngày · 12.345 XP',
    ),
    AppFontOption(
      id: 'JetBrainsMono',
      family: 'JetBrainsMono',
      name: 'JetBrains Mono',
      tagline: 'Tech · Lập trình viên',
      sampleText: 'LV.100 · Streak 365d · 07:00',
    ),
    AppFontOption(
      id: 'PlusJakartaSans',
      family: 'PlusJakartaSans',
      name: 'Plus Jakarta Sans',
      tagline: 'Tinh tế · Cao cấp',
      sampleText: 'Nhật ký cuộc sống & mục tiêu',
    ),
    AppFontOption(
      id: 'Lora',
      family: 'Lora',
      name: 'Lora',
      tagline: 'Cổ điển · Sổ nhật ký',
      sampleText: 'Gửi lá thư đến tôi của ngày mai',
    ),
    AppFontOption(
      id: 'Lexend',
      family: 'Lexend',
      name: 'Lexend',
      tagline: 'Dễ đọc · Êm mắt',
      sampleText: 'Tập trung tối đa, đọc lâu cực êm',
    ),
    AppFontOption(
      id: 'BeVietnamPro',
      family: 'BeVietnamPro',
      name: 'Be Vietnam Pro',
      tagline: 'Chuẩn dấu · Thanh thoát',
      sampleText: 'Tiếng Việt tròn trịa, thanh thoát',
    ),
  ];

  ThemeMode _themeMode = ThemeMode.light;
  String _fontFamily = AppTheme.sansFontFamily;
  double _fontScale = 1.0;

  ThemeMode get themeMode => _themeMode;
  bool get isDark => _themeMode == ThemeMode.dark;
  String get fontFamily => _fontFamily;
  double get fontScale => _fontScale;
  String get fontScalePercentLabel => '${(_fontScale * 100).round()}%';

  AppFontOption get currentFontOption => optionForFamily(_fontFamily);

  static AppFontOption optionForFamily(String? family) {
    final clean = (family ?? '').trim();
    for (final opt in availableFonts) {
      if (opt.family == clean || opt.id == clean) return opt;
    }
    return availableFonts.first;
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_prefKey);
    if (saved == 'dark') {
      _themeMode = ThemeMode.dark;
    } else {
      _themeMode = ThemeMode.light;
    }
    final savedFont = prefs.getString(_fontPrefKey);
    _fontFamily = optionForFamily(savedFont).family;
    AppTheme.activeFontFamily = _fontFamily;
    final savedScale = prefs.getDouble(_fontScalePrefKey);
    _fontScale = (savedScale ?? 1.0).clamp(minFontScale, maxFontScale);
    notifyListeners();
  }

  Future<void> toggle() async {
    _themeMode = isDark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, isDark ? 'dark' : 'light');
  }

  Future<void> selectFont(String fontId) async {
    final option = optionForFamily(fontId);
    if (_fontFamily == option.family) return;
    _fontFamily = option.family;
    AppTheme.activeFontFamily = _fontFamily;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_fontPrefKey, option.family);
  }

  Future<void> setFontScale(double scale) async {
    final normalized =
        (scale.clamp(minFontScale, maxFontScale) * 100).round() / 100.0;
    if ((_fontScale - normalized).abs() < 0.001) return;
    _fontScale = normalized;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_fontScalePrefKey, normalized);
  }
}
