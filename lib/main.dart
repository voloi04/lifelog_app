import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';
import 'core/theme/wallpaper_controller.dart';
import 'firebase_options.dart';
import 'screens/auth/auth_screen.dart';
import 'screens/home/home_shell.dart';
import 'services/auth_service.dart';
import 'services/notification_service.dart';
import 'widgets/app_lock_gate.dart';
import 'widgets/premium_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Khởi tạo Firebase từ file cấu hình sinh bởi FlutterFire CLI
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // 2. Bật lưu bộ nhớ đệm offline của Cloud Firestore (Android/Desktop 100MB; Web mặc định an toàn)
  if (!kIsWeb) {
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: true,
      cacheSizeBytes: 100 * 1024 * 1024,
    );
  }

  // 3. Khởi tạo GoogleSignIn v7 & Dịch vụ Thông báo an toàn
  try {
    await AuthService.instance.initGoogleSignIn();
  } catch (_) {}
  try {
    await NotificationService.instance.init();
  } catch (_) {}

  // 4. Nạp tùy chọn Light/Dark mode (mặc định Light Mode) & Hình nền ứng dụng
  final themeController = ThemeController();
  await themeController.load();
  final wallpaperController = WallpaperController();
  await wallpaperController.load();

  runApp(
    LifeLogApp(
      themeController: themeController,
      wallpaperController: wallpaperController,
    ),
  );
}

class LifeLogApp extends StatelessWidget {
  const LifeLogApp({
    super.key,
    required this.themeController,
    required this.wallpaperController,
  });

  final ThemeController themeController;
  final WallpaperController wallpaperController;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: themeController,
      builder: (context, _) {
        return MaterialApp(
          title: 'LifeLog',
          debugShowCheckedModeBanner: false,
          themeMode: themeController.themeMode,
          theme: AppTheme.lightTheme(fontFamily: themeController.fontFamily),
          darkTheme: AppTheme.darkTheme(fontFamily: themeController.fontFamily),
          // Chạm khoảng trống ngoài ô nhập ở bất kỳ màn hình / BottomSheet / Dialog nào
          // đều lập tức mất con trỏ & đóng bàn phím mượt mà!
          // Trên trình duyệt máy tính màn hình rộng (> 580px), tự đóng khung tỉ lệ điện thoại
          // gọn gàng ở giữa màn hình để xem & trải nghiệm chuẩn xác như máy thật.
          builder: (context, child) {
            final mq = MediaQuery.of(context);
            Widget content = MediaQuery(
              data: mq.copyWith(
                textScaler: TextScaler.linear(themeController.fontScale),
              ),
              child: KeyboardDismissWrapper(
                child: child ?? const SizedBox.shrink(),
              ),
            );
            if (kIsWeb) {
              if (mq.size.width > 580) {
                final isDark = themeController.isDark;
                content = ColoredBox(
                  color: isDark
                      ? const Color(0xFF070E16)
                      : const Color(0xFFDFF2FE),
                  child: Center(
                    child: Container(
                      width: 440,
                      margin: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(
                              alpha: isDark ? 0.50 : 0.14,
                            ),
                            blurRadius: 36,
                            offset: const Offset(0, 14),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(30),
                        child: content,
                      ),
                    ),
                  ),
                );
              }
            }
            return content;
          },
          home: StreamBuilder<User?>(
            stream: AuthService.instance.authStateChanges,
            builder: (context, snapshot) {
              Widget child;
              if (snapshot.connectionState == ConnectionState.waiting) {
                final isDark = themeController.isDark;
                child = Scaffold(
                  key: const ValueKey('splash_loading'),
                  body: Stack(
                    children: [
                      Positioned.fill(
                        child: AnimatedAuroraBackdrop(isDark: isDark),
                      ),
                      const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            LifeLogBrandLogo(size: 68),
                            SizedBox(height: 18),
                            SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              } else {
                final user = snapshot.data;
                if (user == null) {
                  child = const AuthScreen(key: ValueKey('auth_screen'));
                } else {
                  final greetingName = (user.displayName ?? '').trim().isNotEmpty
                      ? user.displayName!.trim()
                      : (user.email?.split('@').first ?? 'LifeLog User');
                  child = AppLockGate(
                    key: ValueKey('lock_${user.uid}'),
                    uid: user.uid,
                    displayName: greetingName,
                    email: user.email,
                    child: HomeShell(
                      key: ValueKey('home_${user.uid}'),
                      user: user,
                      themeController: themeController,
                      wallpaperController: wallpaperController,
                    ),
                  );
                }
              }

              return AnimatedSwitcher(
                duration: const Duration(milliseconds: 340),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                child: child,
              );
            },
          ),
        );
      },
    );
  }
}
