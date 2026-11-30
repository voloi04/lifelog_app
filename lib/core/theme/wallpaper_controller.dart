import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/local_media_store.dart';
import '../../widgets/premium_ui.dart';

/// Các chủ đề hình nền nghệ thuật tích hợp sẵn + ảnh nền cá nhân từ thư viện.
class WallpaperPreset {
  const WallpaperPreset({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.previewColors,
    required this.icon,
  });

  final String id;
  final String name;
  final String subtitle;
  final List<Color> previewColors;
  final IconData icon;
}

class WallpaperController extends ChangeNotifier {
  static const String _prefKeyId = 'lifelog_wallpaper_id_v1';
  static const String _mediaNamespace = 'wallpaper';
  static const String _mediaKey = 'custom_bg';
  static const String customImageId = 'custom_image';

  static const List<WallpaperPreset> builtInPresets = [
    WallpaperPreset(
      id: 'default',
      name: 'Baby Blue',
      subtitle: 'Cực quang dịu mát mặc định',
      previewColors: [Color(0xFFE0F2FE), Color(0xFFBAE6FD), Color(0xFFFDE68A)],
      icon: Icons.wb_sunny_rounded,
    ),
    WallpaperPreset(
      id: 'pastel_clouds',
      name: 'Mây Pastel',
      subtitle: 'Bầu trời mây trắng bồng bềnh',
      previewColors: [Color(0xFFBAE6FD), Color(0xFFE0F2FE), Color(0xFFFCE7F3)],
      icon: Icons.cloud_rounded,
    ),
    WallpaperPreset(
      id: 'sunset_peach',
      name: 'Hoàng hôn Đào',
      subtitle: 'Ánh chiều ấm áp & dịu mắt',
      previewColors: [Color(0xFFFED7AA), Color(0xFFFECDD3), Color(0xFFFEF08A)],
      icon: Icons.wb_twilight_rounded,
    ),
    WallpaperPreset(
      id: 'mint_breeze',
      name: 'Thảo nguyên',
      subtitle: 'Gió xanh bạc hà thanh khiết',
      previewColors: [Color(0xFFD1FAE5), Color(0xFFA7F3D0), Color(0xFFE0F2FE)],
      icon: Icons.eco_rounded,
    ),
    WallpaperPreset(
      id: 'lavender_dream',
      name: 'Oải hương',
      subtitle: 'Sắc tím hồng mơ màng nhẹ nhàng',
      previewColors: [Color(0xFFEDE9FE), Color(0xFFFCE7F3), Color(0xFFDBEAFE)],
      icon: Icons.auto_awesome_rounded,
    ),
    WallpaperPreset(
      id: 'starry_sky',
      name: 'Sao lấp lánh',
      subtitle: 'Ánh sao trong trẻo & mộng mơ',
      previewColors: [Color(0xFFDBEAFE), Color(0xFFC7D2FE), Color(0xFFFEF3C7)],
      icon: Icons.nights_stay_rounded,
    ),
  ];

  String _wallpaperId = 'default';
  Uint8List? _customImageBytes;

  String get wallpaperId => _wallpaperId;
  Uint8List? get customImageBytes => _customImageBytes;
  bool get hasCustomImage =>
      _wallpaperId == customImageId && _customImageBytes != null;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _wallpaperId = prefs.getString(_prefKeyId) ?? 'default';
      _customImageBytes = await LocalMediaStore.instance.readBytes(
        _mediaNamespace,
        _mediaKey,
      );
      if (_customImageBytes == null && _wallpaperId == customImageId) {
        _wallpaperId = 'default';
      }
      notifyListeners();
    } catch (_) {
      // Giữ mặc định nếu chạy môi trường test chưa có storage
    }
  }

  Future<void> selectPreset(String id) async {
    _wallpaperId = id;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefKeyId, id);
    } catch (_) {}
  }

  Future<void> setCustomImageBytes(Uint8List bytes) async {
    _customImageBytes = bytes;
    _wallpaperId = customImageId;
    notifyListeners();
    try {
      await LocalMediaStore.instance.writeBytes(
        _mediaNamespace,
        _mediaKey,
        bytes,
      );
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefKeyId, customImageId);
    } catch (_) {}
  }

  Future<void> clearCustomImage() async {
    _customImageBytes = null;
    if (_wallpaperId == customImageId) {
      _wallpaperId = 'default';
    }
    notifyListeners();
    try {
      await LocalMediaStore.instance.deleteBytes(_mediaNamespace, _mediaKey);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefKeyId, _wallpaperId);
    } catch (_) {}
  }
}

/// Hiển thị hình nền toàn màn hình theo lựa chọn của người dùng (mặc định, nghệ thuật hoặc ảnh cá nhân).
class AppWallpaperBackdrop extends StatelessWidget {
  const AppWallpaperBackdrop({
    super.key,
    required this.isDark,
    this.controller,
  });

  final bool isDark;
  final WallpaperController? controller;

  @override
  Widget build(BuildContext context) {
    if (controller == null) {
      return AnimatedAuroraBackdrop(isDark: isDark);
    }
    return ListenableBuilder(
      listenable: controller!,
      builder: (context, _) {
        final id = controller!.wallpaperId;
        final customBytes = controller!.customImageBytes;

        if (id == WallpaperController.customImageId && customBytes != null) {
          return IgnorePointer(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.memory(
                  customBytes,
                  fit: BoxFit.cover,
                  filterQuality: FilterQuality.high,
                  gaplessPlayback: true,
                ),
                // Lớp phủ nhẹ giúp mọi chữ & thẻ nội dung phía trên luôn rõ nét dễ đọc
                Container(
                  color: isDark
                      ? const Color(0xFF0A141E).withValues(alpha: 0.56)
                      : Colors.white.withValues(alpha: 0.42),
                ),
              ],
            ),
          );
        }

        if (id == 'default') {
          return AnimatedAuroraBackdrop(isDark: isDark);
        }

        return RepaintBoundary(
          child: IgnorePointer(
            child: CustomPaint(
              size: Size.infinite,
              painter: _ArtisticWallpaperPainter(
                presetId: id,
                isDark: isDark,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ArtisticWallpaperPainter extends CustomPainter {
  _ArtisticWallpaperPainter({
    required this.presetId,
    required this.isDark,
  });

  final String presetId;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    final rect = Offset.zero & size;

    switch (presetId) {
      case 'pastel_clouds':
        _paintPastelClouds(canvas, size, rect);
        break;
      case 'sunset_peach':
        _paintSunsetPeach(canvas, size, rect);
        break;
      case 'mint_breeze':
        _paintMintBreeze(canvas, size, rect);
        break;
      case 'lavender_dream':
        _paintLavenderDream(canvas, size, rect);
        break;
      case 'starry_sky':
        _paintStarrySky(canvas, size, rect);
        break;
      default:
        break;
    }
  }

  void _paintPastelClouds(Canvas canvas, Size size, Rect rect) {
    final bg = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: isDark
            ? const [Color(0xFF0C1C2E), Color(0xFF102438), Color(0xFF151D2E)]
            : const [Color(0xFFCDEEFF), Color(0xFFEAF7FF), Color(0xFFFFF5FA)],
      ).createShader(rect);
    canvas.drawRect(rect, bg);

    void drawCloud(Offset c, double scale) {
      final p = Paint()
        ..color = isDark
            ? Colors.white.withValues(alpha: 0.06)
            : Colors.white.withValues(alpha: 0.72);
      canvas.drawCircle(c, 36 * scale, p);
      canvas.drawCircle(c + Offset(-28 * scale, 10 * scale), 26 * scale, p);
      canvas.drawCircle(c + Offset(30 * scale, 8 * scale), 28 * scale, p);
      canvas.drawCircle(c + Offset(6 * scale, 14 * scale), 30 * scale, p);
    }

    drawCloud(Offset(size.width * 0.18, size.height * 0.12), 1.35);
    drawCloud(Offset(size.width * 0.82, size.height * 0.22), 1.15);
    drawCloud(Offset(size.width * 0.25, size.height * 0.78), 1.45);
    drawCloud(Offset(size.width * 0.80, size.height * 0.88), 1.2);
  }

  void _paintSunsetPeach(Canvas canvas, Size size, Rect rect) {
    final bg = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDark
            ? const [Color(0xFF1D1522), Color(0xFF28191D), Color(0xFF1A1624)]
            : const [Color(0xFFFFEFE3), Color(0xFFFFE4EC), Color(0xFFFFF9E2)],
      ).createShader(rect);
    canvas.drawRect(rect, bg);

    // Vầng mặt trời dịu ở góc trên phải
    final sunCenter = Offset(size.width * 0.82, size.height * 0.14);
    final sunGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFFDBA74).withValues(alpha: isDark ? 0.28 : 0.55),
          const Color(0xFFFDA4AF).withValues(alpha: isDark ? 0.10 : 0.20),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: sunCenter, radius: size.width * 0.52));
    canvas.drawCircle(sunCenter, size.width * 0.52, sunGlow);

    // Dải sóng hoàng hôn phía dưới
    final wave = Path()
      ..moveTo(0, size.height * 0.78)
      ..quadraticBezierTo(
        size.width * 0.35,
        size.height * 0.70,
        size.width * 0.65,
        size.height * 0.80,
      )
      ..quadraticBezierTo(
        size.width * 0.85,
        size.height * 0.86,
        size.width,
        size.height * 0.76,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      wave,
      Paint()
        ..color = const Color(0xFFFB7185)
            .withValues(alpha: isDark ? 0.10 : 0.14),
    );
  }

  void _paintMintBreeze(Canvas canvas, Size size, Rect rect) {
    final bg = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDark
            ? const [Color(0xFF0A1D1B), Color(0xFF0D2528), Color(0xFF0C1822)]
            : const [Color(0xFFECFDF5), Color(0xFFE0F7FA), Color(0xFFF0FDF4)],
      ).createShader(rect);
    canvas.drawRect(rect, bg);

    void drawWave(double yFactor, double amp, Color color) {
      final path = Path()..moveTo(0, size.height * yFactor);
      for (double x = 0; x <= size.width; x += 24) {
        final y = size.height * yFactor +
            math.sin((x / size.width) * math.pi * 2) * amp;
        path.lineTo(x, y);
      }
      path
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close();
      canvas.drawPath(path, Paint()..color = color);
    }

    drawWave(
      0.74,
      26,
      const Color(0xFF34D399).withValues(alpha: isDark ? 0.10 : 0.16),
    );
    drawWave(
      0.84,
      18,
      const Color(0xFF38BDF8).withValues(alpha: isDark ? 0.08 : 0.14),
    );
  }

  void _paintLavenderDream(Canvas canvas, Size size, Rect rect) {
    final bg = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDark
            ? const [Color(0xFF171329), Color(0xFF1F162D), Color(0xFF121C2B)]
            : const [Color(0xFFF5F3FF), Color(0xFFFDF2F8), Color(0xFFEFF6FF)],
      ).createShader(rect);
    canvas.drawRect(rect, bg);

    final bubbles = [
      (0.16, 0.14, 0.34, const Color(0xFFC4B5FD)),
      (0.84, 0.24, 0.28, const Color(0xFFF9A8D4)),
      (0.24, 0.76, 0.32, const Color(0xFF93C5FD)),
      (0.78, 0.84, 0.30, const Color(0xFFDDD6FE)),
    ];
    for (final (xf, yf, rf, color) in bubbles) {
      final c = Offset(size.width * xf, size.height * yf);
      final r = size.width * rf;
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..shader = RadialGradient(
            colors: [
              color.withValues(alpha: isDark ? 0.18 : 0.34),
              color.withValues(alpha: 0.0),
            ],
          ).createShader(Rect.fromCircle(center: c, radius: r)),
      );
    }
  }

  void _paintStarrySky(Canvas canvas, Size size, Rect rect) {
    final bg = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: isDark
            ? const [Color(0xFF0A1124), Color(0xFF121C38), Color(0xFF18223D)]
            : const [Color(0xFFE0ECFF), Color(0xFFEDF2FF), Color(0xFFFFF8EB)],
      ).createShader(rect);
    canvas.drawRect(rect, bg);

    // Các đốm sao lấp lánh cố định (deterministic seed để vẽ 60fps không giật)
    final rng = math.Random(2026);
    final starPaint = Paint()..style = PaintingStyle.fill;
    for (int i = 0; i < 42; i++) {
      final x = rng.nextDouble() * size.width;
      final y = rng.nextDouble() * size.height;
      final r = 1.2 + rng.nextDouble() * 2.4;
      starPaint.color = (i % 3 == 0
              ? const Color(0xFFFBBF24)
              : (isDark ? Colors.white : const Color(0xFF60A5FA)))
          .withValues(alpha: isDark ? 0.55 : 0.42);
      canvas.drawCircle(Offset(x, y), r, starPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ArtisticWallpaperPainter oldDelegate) {
    return oldDelegate.presetId != presetId || oldDelegate.isDark != isDark;
  }
}
