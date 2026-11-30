import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Một mẫu biểu tượng nhiều màu sắc dành cho Hoạt động, Đếm ngày & Ghi chú Vĩnh viễn.
class VisualIconPreset {
  const VisualIconPreset({
    required this.key,
    required this.label,
    required this.icon,
    required this.primaryHex,
    required this.secondaryHex,
  });

  final String key;
  final String label;
  final IconData icon;
  final String primaryHex;
  final String secondaryHex;

  Color get primaryColor => _parseHex(primaryHex);
  Color get secondaryColor => _parseHex(secondaryHex);

  static Color _parseHex(String hex) {
    final cleaned = hex.replaceAll('#', '').trim();
    final value = int.tryParse(cleaned, radix: 16);
    if (value == null) return AppTheme.primaryBrand;
    return Color(cleaned.length <= 6 ? (0xFF000000 | value) : value);
  }
}

/// Thư viện 24 biểu tượng nhiều màu sắc để giao diện Hoạt động, Đếm ngày & Ghi chú sinh động hơn.
class VisualIcons {
  VisualIcons._();

  static const List<VisualIconPreset> presets = [
    VisualIconPreset(
      key: 'run',
      label: 'Chạy bộ',
      icon: Icons.directions_run_rounded,
      primaryHex: '#10B981',
      secondaryHex: '#34D399',
    ),
    VisualIconPreset(
      key: 'gym',
      label: 'Tập gym',
      icon: Icons.fitness_center_rounded,
      primaryHex: '#F43F5E',
      secondaryHex: '#FB7185',
    ),
    VisualIconPreset(
      key: 'book',
      label: 'Đọc sách',
      icon: Icons.menu_book_rounded,
      primaryHex: '#38BDF8',
      secondaryHex: '#60A5FA',
    ),
    VisualIconPreset(
      key: 'code',
      label: 'Lập trình',
      icon: Icons.code_rounded,
      primaryHex: '#8B5CF6',
      secondaryHex: '#A78BFA',
    ),
    VisualIconPreset(
      key: 'water',
      label: 'Uống nước',
      icon: Icons.water_drop_rounded,
      primaryHex: '#0EA5E9',
      secondaryHex: '#38BDF8',
    ),
    VisualIconPreset(
      key: 'meditate',
      label: 'Thiền định',
      icon: Icons.self_improvement_rounded,
      primaryHex: '#14B8A6',
      secondaryHex: '#2DD4BF',
    ),
    VisualIconPreset(
      key: 'study',
      label: 'Học tập',
      icon: Icons.school_rounded,
      primaryHex: '#6366F1',
      secondaryHex: '#818CF8',
    ),
    VisualIconPreset(
      key: 'flame',
      label: 'Năng lượng',
      icon: Icons.local_fire_department_rounded,
      primaryHex: '#F97316',
      secondaryHex: '#FBBF24',
    ),
    VisualIconPreset(
      key: 'heart',
      label: 'Tình yêu',
      icon: Icons.favorite_rounded,
      primaryHex: '#EC4899',
      secondaryHex: '#F472B6',
    ),
    VisualIconPreset(
      key: 'star',
      label: 'Ngôi sao',
      icon: Icons.auto_awesome_rounded,
      primaryHex: '#F59E0B',
      secondaryHex: '#FCD34D',
    ),
    VisualIconPreset(
      key: 'trophy',
      label: 'Thành tựu',
      icon: Icons.emoji_events_rounded,
      primaryHex: '#D97706',
      secondaryHex: '#FBBF24',
    ),
    VisualIconPreset(
      key: 'rocket',
      label: 'Khởi hành',
      icon: Icons.rocket_launch_rounded,
      primaryHex: '#0284C7',
      secondaryHex: '#38BDF8',
    ),
    VisualIconPreset(
      key: 'plane',
      label: 'Du lịch',
      icon: Icons.flight_takeoff_rounded,
      primaryHex: '#06B6D4',
      secondaryHex: '#38BDF8',
    ),
    VisualIconPreset(
      key: 'cake',
      label: 'Sinh nhật',
      icon: Icons.cake_rounded,
      primaryHex: '#F43F5E',
      secondaryHex: '#F9A8D4',
    ),
    VisualIconPreset(
      key: 'money',
      label: 'Tài chính',
      icon: Icons.savings_rounded,
      primaryHex: '#059669',
      secondaryHex: '#34D399',
    ),
    VisualIconPreset(
      key: 'music',
      label: 'Âm nhạc',
      icon: Icons.music_note_rounded,
      primaryHex: '#A855F7',
      secondaryHex: '#EC4899',
    ),
    VisualIconPreset(
      key: 'coffee',
      label: 'Cà phê',
      icon: Icons.coffee_rounded,
      primaryHex: '#B45309',
      secondaryHex: '#F59E0B',
    ),
    VisualIconPreset(
      key: 'sleep',
      label: 'Giấc ngủ',
      icon: Icons.bedtime_rounded,
      primaryHex: '#4F46E5',
      secondaryHex: '#60A5FA',
    ),
    VisualIconPreset(
      key: 'camera',
      label: 'Nhiếp ảnh',
      icon: Icons.photo_camera_rounded,
      primaryHex: '#E11D48',
      secondaryHex: '#FB7185',
    ),
    VisualIconPreset(
      key: 'bike',
      label: 'Đạp xe',
      icon: Icons.pedal_bike_rounded,
      primaryHex: '#16A34A',
      secondaryHex: '#4ADE80',
    ),
    VisualIconPreset(
      key: 'leaf',
      label: 'Thiên nhiên',
      icon: Icons.eco_rounded,
      primaryHex: '#22C55E',
      secondaryHex: '#86EFAC',
    ),
    VisualIconPreset(
      key: 'flag',
      label: 'Cột mốc',
      icon: Icons.flag_rounded,
      primaryHex: '#2563EB',
      secondaryHex: '#60A5FA',
    ),
    VisualIconPreset(
      key: 'bulb',
      label: 'Ý tưởng',
      icon: Icons.lightbulb_rounded,
      primaryHex: '#EAB308',
      secondaryHex: '#FDE047',
    ),
    VisualIconPreset(
      key: 'pin',
      label: 'Ghi chú',
      icon: Icons.push_pin_rounded,
      primaryHex: '#F97316',
      secondaryHex: '#FB7185',
    ),
  ];

  static final Map<String, VisualIconPreset> _map = {
    for (final p in presets) p.key: p,
  };

  /// Trả về preset theo key; trả null nếu không khớp.
  static VisualIconPreset? findByKey(String? key) {
    if (key == null || key.trim().isEmpty) return null;
    return _map[key.trim()];
  }

  /// Tự động chọn biểu tượng màu sắc hợp ngữ cảnh cho dữ liệu cũ chưa chọn icon.
  static VisualIconPreset resolve({
    String? iconKey,
    String? fallbackText,
    String defaultKey = 'star',
  }) {
    final direct = findByKey(iconKey);
    if (direct != null) return direct;

    final lower = (fallbackText ?? '').toLowerCase();
    if (lower.contains('chạy') || lower.contains('run') || lower.contains('đi bộ')) {
      return _map['run']!;
    }
    if (lower.contains('gym') || lower.contains('tập') || lower.contains('thể dục')) {
      return _map['gym']!;
    }
    if (lower.contains('sách') || lower.contains('đọc') || lower.contains('book')) {
      return _map['book']!;
    }
    if (lower.contains('code') || lower.contains('lập trình') || lower.contains('dev')) {
      return _map['code']!;
    }
    if (lower.contains('nước') || lower.contains('water')) {
      return _map['water']!;
    }
    if (lower.contains('thiền') || lower.contains('yoga')) {
      return _map['meditate']!;
    }
    if (lower.contains('học') || lower.contains('thi') || lower.contains('tốt nghiệp') || lower.contains('ielts') || lower.contains('tiếng anh')) {
      return _map['study']!;
    }
    if (lower.contains('yêu') || lower.contains('kỷ niệm') || lower.contains('cưới')) {
      return _map['heart']!;
    }
    if (lower.contains('du lịch') || lower.contains('bay') || lower.contains('biển') || lower.contains('chuyến')) {
      return _map['plane']!;
    }
    if (lower.contains('sinh nhật') || lower.contains('birthday') || lower.contains('tết')) {
      return _map['cake']!;
    }
    if (lower.contains('tiền') || lower.contains('tiết kiệm') || lower.contains('tài chính')) {
      return _map['money']!;
    }
    if (lower.contains('nhạc') || lower.contains('đàn') || lower.contains('hát')) {
      return _map['music']!;
    }
    if (lower.contains('ngủ') || lower.contains('dậy sớm')) {
      return _map['sleep']!;
    }
    if (lower.contains('cà phê') || lower.contains('coffee')) {
      return _map['coffee']!;
    }
    if (lower.contains('ảnh') || lower.contains('chụp')) {
      return _map['camera']!;
    }
    if (lower.contains('xe') || lower.contains('đạp')) {
      return _map['bike']!;
    }
    if (lower.contains('công việc') || lower.contains('dự án') || lower.contains('ra mắt')) {
      return _map['rocket']!;
    }
    return _map[defaultKey] ?? presets.first;
  }
}

/// Huy hiệu biểu tượng đa sắc mềm mại giúp thẻ Hoạt động, Đếm ngày & Ghi chú sống động.
class VisualIconBadge extends StatelessWidget {
  const VisualIconBadge({
    super.key,
    required this.preset,
    this.size = 40,
    this.borderRadius,
    this.overrideColor,
  });

  final VisualIconPreset preset;
  final double size;
  final double? borderRadius;
  final Color? overrideColor;

  @override
  Widget build(BuildContext context) {
    final c1 = overrideColor ?? preset.primaryColor;
    final c2 = overrideColor != null
        ? Color.lerp(overrideColor, preset.secondaryColor, 0.52) ??
            preset.secondaryColor
        : preset.secondaryColor;
    final r = borderRadius ?? (size * 0.34);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(r),
        gradient: LinearGradient(
          colors: [c1, c2],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.45),
          width: 1.1,
        ),
        boxShadow: [
          BoxShadow(
            color: c1.withValues(alpha: 0.28),
            blurRadius: size * 0.28,
            offset: Offset(0, size * 0.10),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: -size * 0.16,
            left: -size * 0.14,
            child: Container(
              width: size * 0.56,
              height: size * 0.56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.22),
              ),
            ),
          ),
          Icon(
            preset.icon,
            color: Colors.white,
            size: size * 0.52,
          ),
        ],
      ),
    );
  }
}

/// Bộ chọn biểu tượng nhiều màu sắc trượt ngang gọn gàng trong các BottomSheet tạo/sửa.
class VisualIconPicker extends StatelessWidget {
  const VisualIconPicker({
    super.key,
    required this.selectedKey,
    required this.onSelected,
  });

  final String selectedKey;
  final ValueChanged<VisualIconPreset> onSelected;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      height: 68,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: VisualIcons.presets.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final preset = VisualIcons.presets[index];
          final active = preset.key == selectedKey;
          return GestureDetector(
            onTap: () => onSelected(preset),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              width: 58,
              padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 4),
              decoration: BoxDecoration(
                color: active
                    ? preset.primaryColor
                        .withValues(alpha: isDark ? 0.24 : 0.14)
                    : (isDark
                        ? AppTheme.darkSubtleSurface
                        : AppTheme.lightSubtleSurface),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: active
                      ? preset.primaryColor
                      : (isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
                  width: active ? 1.8 : 1,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  VisualIconBadge(
                    preset: preset,
                    size: 32,
                    borderRadius: 10,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    preset.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 9.2,
                      fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                      color: active
                          ? preset.primaryColor
                          : Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
