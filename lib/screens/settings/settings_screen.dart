import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/theme_controller.dart';
import '../../core/theme/wallpaper_controller.dart';
import '../../core/utils/date_utils.dart';
import '../../models/gamification_model.dart';
import '../../models/personal_bio_model.dart';
import '../../services/app_lock_service.dart';
import '../../services/auth_service.dart';
import '../../services/backup_service.dart';
import '../../services/device_bridge_service.dart';
import '../../services/lifelog_repository.dart';
import '../../services/local_media_store.dart';
import '../../services/notification_service.dart';
import '../../services/sound_feedback_service.dart';
import '../../widgets/cute_date_time_picker.dart';
import '../../widgets/premium_ui.dart';
import 'app_guide_sheet.dart';
import 'local_media_vault_sheet.dart';
import 'personal_bio_sheet.dart';

/// Trang Cài đặt & Tài khoản hoàn chỉnh:
/// - Chỉnh sửa Avatar, Tên hiển thị, Đặt/Đổi Username
/// - Gửi thư xác thực Email & Kiểm tra trạng thái xác thực (điều kiện bắt buộc để Quên mật khẩu)
/// - Đổi mật khẩu / Tạo mật khẩu / Gửi thư Quên mật khẩu (chỉ mở khi Email đã xác thực)
/// - Chọn Hình nền ứng dụng (6 chủ đề + ảnh từ thư viện) & Dark Mode
/// - Thống kê bộ nhớ Ảnh HD Local + Xuất / Nhập sao lưu dữ liệu (.json — lưu máy / Google Drive)
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.user,
    required this.repo,
    required this.gamification,
    required this.isAdmin,
    required this.themeController,
    this.wallpaperController,
    this.initialUsername,
    this.initialAvatarBytes,
    this.appSystemRules = AppSystemRulesConfig.defaults,
    this.onReminderSettingsChanged,
  });

  final User user;
  final LifeLogRepository repo;
  final GamificationSummary gamification;
  final bool isAdmin;
  final ThemeController themeController;
  final WallpaperController? wallpaperController;
  final String? initialUsername;
  final Uint8List? initialAvatarBytes;
  final AppSystemRulesConfig appSystemRules;
  final VoidCallback? onReminderSettingsChanged;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late String _displayName;
  String? _username;
  Uint8List? _avatarBytes;
  late bool _emailVerified;
  late bool _hasPassword;

  LocalMediaStats? _localPhotoStats;
  LocalMediaStats? _allMediaStats;
  CloudMediaUsageStats? _cloudMediaStats;
  bool _loadingCloudMedia = true;
  BackupReminderStatus? _backupReminder;
  String _mediaRootLocation = '';
  PersonalBioModel _personalBio = const PersonalBioModel();
  bool _loadingBio = true;
  bool _appLockEnabled = false;
  bool _appLockOnResume = true;
  bool _biometricAvailable = false;
  bool _biometricEnabled = false;
  int _usernameCooldownDays = 0;
  bool _includePhotosInBackup = true;
  bool _notificationsEnabled = false;
  bool _soundEnabled = true;
  bool _todoReminderEnabled = true;
  TimeOfDay _todoReminderTime = const TimeOfDay(hour: 20, minute: 0);
  bool _streakReminderEnabled = true;
  TimeOfDay _streakReminderTime = const TimeOfDay(hour: 23, minute: 0);
  bool _busyAvatar = false;
  bool _busyVerify = false;
  bool _busyBackup = false;

  @override
  void initState() {
    super.initState();
    final cur = AuthService.instance.currentUser ?? widget.user;
    _displayName = (cur.displayName ?? '').trim().isNotEmpty
        ? cur.displayName!.trim()
        : 'LifeLog Builder';
    _username = widget.initialUsername;
    _avatarBytes = widget.initialAvatarBytes;
    _emailVerified = cur.emailVerified;
    _hasPassword = AuthService.hasPasswordProvider(cur);
    _loadLocalPhotoStats();
    _loadPersonalBio();
    _loadAppLockState();
    _loadUsernameCooldown();
    _loadNotificationStatus();
    _silentRefreshVerification();
  }

  @override
  void didUpdateWidget(covariant SettingsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.appSystemRules.backupReminderDays !=
        widget.appSystemRules.backupReminderDays) {
      _loadLocalPhotoStats();
    }
  }

  Future<void> _loadPersonalBio() async {
    try {
      final bio = await widget.repo.loadPersonalBio();
      if (mounted) {
        setState(() {
          _personalBio = bio;
          _loadingBio = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingBio = false);
    }
  }

  Future<void> _loadAppLockState() async {
    final enabled = await AppLockService.instance.isEnabled(widget.user.uid);
    final resume =
        await AppLockService.instance.isLockOnResume(widget.user.uid);
    final bioEnabled =
        await AppLockService.instance.isBiometricEnabled(widget.user.uid);
    final bioAvail =
        await DeviceBridgeService.instance.canAuthenticateBiometrics();
    if (mounted) {
      setState(() {
        _appLockEnabled = enabled;
        _appLockOnResume = resume;
        _biometricEnabled = bioEnabled;
        _biometricAvailable = bioAvail;
      });
    }
  }

  String _formatHm(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  Future<void> _loadNotificationStatus() async {
    final granted = await NotificationService.instance.isPermissionGranted();
    await NotificationService.instance.loadReminderPreferences();
    await SoundFeedbackService.instance.init();
    if (mounted) {
      setState(() {
        _notificationsEnabled = granted;
        _soundEnabled = SoundFeedbackService.instance.isEnabled;
        _todoReminderEnabled = NotificationService.instance.todoReminderEnabled;
        _todoReminderTime = NotificationService.instance.todoReminderTime;
        _streakReminderEnabled =
            NotificationService.instance.streakReminderEnabled;
        _streakReminderTime = NotificationService.instance.streakReminderTime;
      });
    }
  }

  Future<void> _pickTodoReminderTime() async {
    HapticFeedback.selectionClick();
    final picked = await showCuteTimePicker(
      context: context,
      initialTime: _todoReminderTime,
      helpText: 'Chọn giờ nhắc Việc cần làm hằng ngày',
    );
    if (picked == null) return;
    await NotificationService.instance.saveReminderPreferences(
      todoTime: picked,
      todoEnabled: true,
    );
    if (mounted) {
      setState(() {
        _todoReminderTime = picked;
        _todoReminderEnabled = true;
      });
    }
    widget.onReminderSettingsChanged?.call();
    _toast(
      'Đã đặt giờ nhắc Việc cần làm lúc ${_formatHm(picked)}',
      color: AppTheme.aquaSplashDeep,
    );
  }

  Future<void> _pickStreakReminderTime() async {
    HapticFeedback.selectionClick();
    final picked = await showCuteTimePicker(
      context: context,
      initialTime: _streakReminderTime,
      helpText: 'Chọn giờ nhắc giữ chuỗi Streak hằng ngày',
    );
    if (picked == null) return;
    await NotificationService.instance.saveReminderPreferences(
      streakTime: picked,
      streakEnabled: true,
    );
    if (mounted) {
      setState(() {
        _streakReminderTime = picked;
        _streakReminderEnabled = true;
      });
    }
    widget.onReminderSettingsChanged?.call();
    _toast(
      'Đã đặt giờ nhắc giữ Streak lúc ${_formatHm(picked)}',
      color: AppTheme.streakDuoOrange,
    );
  }

  Future<void> _loadUsernameCooldown() async {
    final lastChanged = await AuthService.instance.getUsernameLastChangedAt();
    final remaining = AuthService.remainingUsernameCooldownDays(lastChanged);
    if (mounted) setState(() => _usernameCooldownDays = remaining);
  }

  ImageProvider? get _currentAvatarProvider {
    if (_avatarBytes != null && _avatarBytes!.isNotEmpty) {
      return MemoryImage(_avatarBytes!);
    }
    final photoUrl = AuthService.resolveBestPhotoUrl(
      AuthService.instance.currentUser ?? widget.user,
    );
    if (photoUrl != null && photoUrl.isNotEmpty) {
      return NetworkImage(photoUrl);
    }
    return null;
  }

  Future<void> _loadLocalPhotoStats() async {
    final stats = await widget.repo.getLocalMomentsMediaStats();
    final allStats = await widget.repo.getAllLocalMediaStats();
    final rootLoc = await widget.repo.getLocalMediaRootLocation();
    final reminder = await BackupService.loadReminderStatus(
      widget.user.uid,
      reminderIntervalDays: widget.appSystemRules.backupReminderDays,
    );
    if (mounted) {
      setState(() {
        _localPhotoStats = stats;
        _allMediaStats = allStats;
        _mediaRootLocation = rootLoc;
        _backupReminder = reminder;
      });
    }
    await _refreshCloudMediaStats();
  }

  Future<void> _refreshCloudMediaStats() async {
    if (mounted) setState(() => _loadingCloudMedia = true);
    final cloudStats = await widget.repo.getCloudMediaUsageStats();
    if (mounted) {
      setState(() {
        _cloudMediaStats = cloudStats;
        _loadingCloudMedia = false;
      });
    }
  }

  Future<void> _silentRefreshVerification() async {
    try {
      final verified = await AuthService.instance.reloadAndSyncVerification();
      final cur = AuthService.instance.currentUser;
      if (mounted) {
        setState(() {
          _emailVerified = verified;
          if (cur != null) {
            _hasPassword = AuthService.hasPasswordProvider(cur);
            if ((cur.displayName ?? '').trim().isNotEmpty) {
              _displayName = cur.displayName!.trim();
            }
          }
        });
      }
    } catch (_) {}
  }

  Future<void> _openFontPickerSheet() async {
    HapticFeedback.selectionClick();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return ListenableBuilder(
          listenable: widget.themeController,
          builder: (sheetCtx, _) {
            final dark = Theme.of(sheetCtx).brightness == Brightness.dark;
            final activeFamily = widget.themeController.fontFamily;
            return FractionallySizedBox(
              heightFactor: 0.78,
              child: Material(
                color: Theme.of(sheetCtx).colorScheme.surface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(28),
                ),
                clipBehavior: Clip.antiAlias,
                child: SafeArea(
                  top: false,
                  child: Column(
                    children: [
                      const SizedBox(height: 10),
                      Container(
                        width: 42,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 12, 10, 8),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppTheme.aquaSplash.withValues(
                                  alpha: dark ? 0.24 : 0.26,
                                ),
                              ),
                              child: const Icon(
                                Icons.font_download_rounded,
                                size: 20,
                                color: AppTheme.aquaSplashDeep,
                              ),
                            ),
                            const SizedBox(width: 11),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Chọn Font chữ ứng dụng',
                                    style: TextStyle(
                                      fontSize: 16.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    '${ThemeController.availableFonts.length} bộ font tiếng Việt offline · áp dụng toàn app',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: Colors.grey.shade500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () => Navigator.of(sheetCtx).pop(),
                              icon: const Icon(Icons.close_rounded),
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                          decoration: BoxDecoration(
                            color: dark
                                ? AppTheme.darkSubtleSurface
                                : AppTheme.lightSubtleSurface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: dark
                                  ? AppTheme.darkBorder
                                  : AppTheme.lightBorder,
                            ),
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.format_size_rounded,
                                    size: 16,
                                    color: AppTheme.aquaSplashDeep,
                                  ),
                                  const SizedBox(width: 6),
                                  const Text(
                                    'Kích thước chữ',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    widget.themeController.fontScalePercentLabel,
                                    style: AppTheme.monoStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppTheme.aquaSplashDeep,
                                    ),
                                  ),
                                ],
                              ),
                              Row(
                                children: [
                                  const Text(
                                    'A',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Expanded(
                                    child: Slider(
                                      value: widget.themeController.fontScale,
                                      min: ThemeController.minFontScale,
                                      max: ThemeController.maxFontScale,
                                      divisions: 16,
                                      activeColor: AppTheme.aquaSplashDeep,
                                      onChanged: (v) {
                                        widget.themeController.setFontScale(v);
                                      },
                                    ),
                                  ),
                                  const Text(
                                    'A',
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                          itemCount: ThemeController.availableFonts.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (_, index) {
                            final opt = ThemeController.availableFonts[index];
                            final selected = opt.family == activeFamily;
                            return InkWell(
                              borderRadius: BorderRadius.circular(18),
                              onTap: () async {
                                HapticFeedback.selectionClick();
                                await widget.themeController.selectFont(opt.id);
                                if (mounted) {
                                  _toast(
                                    'Đã chuyển sang font ${opt.name}!',
                                    color: AppTheme.aquaSplashDeep,
                                  );
                                }
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? AppTheme.aquaSplash.withValues(
                                          alpha: dark ? 0.18 : 0.16,
                                        )
                                      : (dark
                                          ? AppTheme.darkSubtleSurface
                                          : AppTheme.lightSubtleSurface),
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: selected
                                        ? AppTheme.aquaSplashDeep
                                        : (dark
                                            ? AppTheme.darkBorder
                                            : AppTheme.lightBorder),
                                    width: selected ? 1.8 : 1.0,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Flexible(
                                                child: Text(
                                                  opt.name,
                                                  style: TextStyle(
                                                    fontFamily: opt.family,
                                                    fontFamilyFallback:
                                                        AppTheme.fontFallbackFor(
                                                      opt.family,
                                                    ),
                                                    fontSize: 15,
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 7),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 7.5,
                                                  vertical: 2,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: selected
                                                      ? AppTheme.aquaSplashDeep
                                                      : Colors.grey.withValues(
                                                          alpha: 0.16,
                                                        ),
                                                  borderRadius:
                                                      BorderRadius.circular(99),
                                                ),
                                                child: Text(
                                                  opt.tagline,
                                                  style: TextStyle(
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w700,
                                                    color: selected
                                                        ? Colors.white
                                                        : (dark
                                                            ? Colors
                                                                .grey.shade300
                                                            : Colors
                                                                .grey.shade700),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 5),
                                          Text(
                                            opt.sampleText,
                                            style: TextStyle(
                                              fontFamily: opt.family,
                                              fontFamilyFallback:
                                                  AppTheme.fontFallbackFor(
                                                opt.family,
                                              ),
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                              color: dark
                                                  ? Colors.grey.shade300
                                                  : const Color(0xFF334155),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Icon(
                                      selected
                                          ? Icons.check_circle_rounded
                                          : Icons.radio_button_unchecked_rounded,
                                      color: selected
                                          ? AppTheme.aquaSplashDeep
                                          : Colors.grey.shade400,
                                      size: 22,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _toast(String msg, {Color color = AppTheme.primaryDeep}) {
    if (!mounted) return;
    XpCelebrationOverlay.show(context, message: msg, accent: color);
  }

  // ===========================================================================
  // 1. CHỈNH AVATAR, TÊN HIỂN THỊ & USERNAME
  // ===========================================================================

  Future<void> _pickAvatar(ImageSource source) async {
    setState(() => _busyAvatar = true);
    try {
      // Giữ nguyên 100% ảnh gốc HD từ thư viện/camera (không hạ độ phân giải 512px)
      final file = await ImagePicker().pickImage(source: source);
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (bytes.isEmpty) return;
      await widget.repo.updateAvatarBytes(bytes);
      if (mounted) {
        setState(() => _avatarBytes = bytes);
        _toast(
          'Đã cập nhật ảnh đại diện HD mới!',
          color: AppTheme.accentEmerald,
        );
      }
    } catch (_) {
      _toast(
        'Không thể cập nhật ảnh đại diện. Vui lòng thử lại.',
        color: AppTheme.accentCoral,
      );
    } finally {
      if (mounted) setState(() => _busyAvatar = false);
    }
  }

  void _openAvatarFullScreenViewer(ImageProvider provider) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.94),
      builder: (ctx) => Stack(
        children: [
          Positioned.fill(
            child: InteractiveViewer(
              minScale: 1.0,
              maxScale: 4.5,
              child: Center(
                child: Image(
                  image: provider,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
          Positioned(
            top: MediaQuery.of(ctx).padding.top + 10,
            left: 16,
            right: 12,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          decoration: TextDecoration.none,
                        ),
                      ),
                      if (_username != null && _username!.isNotEmpty)
                        Text(
                          '@$_username',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            decoration: TextDecoration.none,
                          ),
                        ),
                    ],
                  ),
                ),
                Material(
                  color: Colors.black54,
                  shape: const CircleBorder(),
                  child: IconButton(
                    onPressed: () => Navigator.pop(ctx),
                    icon: const Icon(Icons.close_rounded, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openAvatarOptionsSheet() {
    FocusManager.instance.primaryFocus?.unfocus();
    final avatarProvider = _currentAvatarProvider;
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        decoration: BoxDecoration(
          color: Theme.of(ctx).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade400.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Ảnh đại diện (Avatar)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            if (avatarProvider != null)
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                leading: const Icon(
                  Icons.visibility_rounded,
                  color: AppTheme.accentLavender,
                ),
                title: const Text(
                  'Xem ảnh đại diện',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _openAvatarFullScreenViewer(avatarProvider);
                },
              ),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              leading: const Icon(
                Icons.photo_library_rounded,
                color: AppTheme.primaryDeep,
              ),
              title: const Text(
                'Chọn ảnh từ thư viện',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              onTap: () {
                Navigator.pop(ctx);
                _pickAvatar(ImageSource.gallery);
              },
            ),
            if (!kIsWeb)
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                leading: const Icon(
                  Icons.camera_alt_rounded,
                  color: AppTheme.accentEmerald,
                ),
                title: const Text(
                  'Chụp ảnh mới bằng máy ảnh',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickAvatar(ImageSource.camera);
                },
              ),
            if (_avatarBytes != null)
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                leading: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppTheme.accentCoral,
                ),
                title: const Text(
                  'Xóa ảnh đại diện tùy chỉnh',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppTheme.accentCoral,
                  ),
                ),
                onTap: () async {
                  Navigator.pop(ctx);
                  await widget.repo.updateAvatarBytes(null);
                  if (mounted) {
                    setState(() => _avatarBytes = null);
                    _toast('Đã đặt lại ảnh đại diện mặc định');
                  }
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _openEditProfileDialog() async {
    await _loadUsernameCooldown();
    if (!mounted) return;
    final nameCtrl = TextEditingController(text: _displayName);
    final usernameCtrl = TextEditingController(text: _username ?? '');
    final usernameLocked = _usernameCooldownDays > 0;
    String? errMsg;
    bool saving = false;

    final updated = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
          title: const Text(
            'Chỉnh sửa Hồ sơ',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: nameCtrl,
                maxLength: 50,
                decoration: const InputDecoration(
                  labelText: 'Tên hiển thị *',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: usernameCtrl,
                enabled: !usernameLocked,
                maxLength: 30,
                autocorrect: false,
                decoration: InputDecoration(
                  labelText: 'Username (đăng nhập nhanh)',
                  hintText: 'vd: minhanh.09',
                  prefixIcon: Icon(
                    usernameLocked
                        ? Icons.lock_clock_rounded
                        : Icons.alternate_email_rounded,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: (usernameLocked
                          ? AppTheme.accentWarm
                          : AppTheme.primaryDeep)
                      .withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: (usernameLocked
                            ? AppTheme.accentWarm
                            : AppTheme.primaryDeep)
                        .withValues(alpha: 0.28),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      usernameLocked
                          ? Icons.lock_clock_rounded
                          : Icons.info_outline_rounded,
                      size: 15,
                      color: usernameLocked
                          ? AppTheme.accentWarm
                          : AppTheme.primaryDeep,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        usernameLocked
                            ? 'Username đang khóa sau lần chỉnh gần nhất · Còn $_usernameCooldownDays ngày nữa mới được đổi lại.'
                            : 'Sau khi chỉnh username, hệ thống sẽ khóa ${AuthService.kUsernameCooldownDays} ngày không thể đổi lại.',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          height: 1.35,
                          color: usernameLocked
                              ? AppTheme.accentWarm
                              : AppTheme.primaryDeep,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (errMsg != null) ...[
                const SizedBox(height: 8),
                Text(
                  errMsg!,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.accentCoral,
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.pop(ctx, false),
              child: const Text('Hủy'),
            ),
            FilledButton(
              onPressed: saving
                  ? null
                  : () async {
                      final newName = nameCtrl.text.trim();
                      final newUser = usernameCtrl.text.trim();
                      final wantsUsernameChange = !usernameLocked &&
                          newUser.isNotEmpty &&
                          AuthService.normalizeUsername(newUser) !=
                              AuthService.normalizeUsername(_username ?? '');
                      if (newName.isEmpty) {
                        setDialogState(
                          () => errMsg = 'Vui lòng nhập tên hiển thị.',
                        );
                        return;
                      }
                      if (wantsUsernameChange) {
                        final uErr = AuthService.validateUsername(newUser);
                        if (uErr != null) {
                          setDialogState(() => errMsg = uErr);
                          return;
                        }
                      }
                      setDialogState(() {
                        saving = true;
                        errMsg = null;
                      });
                      try {
                        await AuthService.instance.updateDisplayName(newName);
                        String? savedUsername = _username;
                        int nextCooldown = _usernameCooldownDays;
                        if (wantsUsernameChange) {
                          savedUsername =
                              await AuthService.instance.updateUsername(
                            newUsername: newUser,
                            oldUsername: _username,
                          );
                          nextCooldown = AuthService.kUsernameCooldownDays;
                        }
                        if (mounted) {
                          setState(() {
                            _displayName = newName;
                            _username = savedUsername;
                            _usernameCooldownDays = nextCooldown;
                          });
                        }
                        if (ctx.mounted) Navigator.pop(ctx, true);
                      } on AuthFailure catch (e) {
                        if (ctx.mounted) {
                          setDialogState(() => errMsg = e.message);
                        }
                      } finally {
                        if (ctx.mounted) {
                          setDialogState(() => saving = false);
                        }
                      }
                    },
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.primaryDeep,
              ),
              child: Text(
                saving ? 'Đang lưu...' : 'Lưu thay đổi',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
    nameCtrl.dispose();
    usernameCtrl.dispose();

    if (updated == true) {
      _toast('Đã cập nhật hồ sơ cá nhân!', color: AppTheme.accentEmerald);
    }
  }

  // ===========================================================================
  // 2. XÁC THỰC EMAIL & ĐỔI / ĐẶT / QUÊN MẬT KHẨU
  // ===========================================================================

  Future<void> _sendVerificationEmail() async {
    setState(() => _busyVerify = true);
    try {
      await AuthService.instance.sendEmailVerification();
      _toast(
        'Đã gửi thư xác nhận tới ${widget.user.email}! Hãy kiểm tra hộp thư (kể cả Spam).',
        color: AppTheme.accentEmerald,
      );
    } on AuthFailure catch (e) {
      _toast(e.message, color: AppTheme.accentWarm);
    } finally {
      if (mounted) setState(() => _busyVerify = false);
    }
  }

  Future<void> _checkEmailVerifiedNow() async {
    setState(() => _busyVerify = true);
    try {
      final verified = await AuthService.instance.reloadAndSyncVerification();
      if (mounted) {
        setState(() => _emailVerified = verified);
        _toast(
          verified
              ? 'Email đã được xác thực thành công!'
              : 'Email vẫn chưa được xác nhận. Hãy mở liên kết trong hộp thư rồi kiểm tra lại.',
          color: verified ? AppTheme.accentEmerald : AppTheme.accentWarm,
        );
      }
    } finally {
      if (mounted) setState(() => _busyVerify = false);
    }
  }

  Future<void> _sendForgotPasswordFromSettings() async {
    final email = (widget.user.email ?? '').trim();
    if (email.isEmpty) {
      _toast('Tài khoản chưa có địa chỉ email.', color: AppTheme.accentCoral);
      return;
    }
    setState(() => _busyVerify = true);
    try {
      final sentTo = await AuthService.instance.sendPasswordReset(email);
      _toast(
        'Đã gửi thư đặt lại mật khẩu tới $sentTo!',
        color: AppTheme.accentEmerald,
      );
    } on AuthFailure catch (e) {
      _toast(e.message, color: AppTheme.accentCoral);
    } finally {
      if (mounted) setState(() => _busyVerify = false);
    }
  }

  Future<void> _openPasswordDialog() async {
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    bool obscure = true;
    bool saving = false;
    String? errMsg;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
          title: Text(
            _hasPassword ? 'Đổi mật khẩu' : 'Đặt mật khẩu đăng nhập',
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!_hasPassword)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(
                      'Bạn đang đăng nhập bằng Google. Đặt thêm mật khẩu giúp bạn đăng nhập nhanh bằng Username + Mật khẩu.',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Colors.grey.shade600,
                        height: 1.4,
                      ),
                    ),
                  ),
                if (_hasPassword) ...[
                  TextField(
                    controller: currentCtrl,
                    obscureText: obscure,
                    maxLength: 64,
                    decoration: const InputDecoration(
                      labelText: 'Mật khẩu hiện tại *',
                      prefixIcon: Icon(Icons.lock_outline_rounded),
                      counterText: '',
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                TextField(
                  controller: newCtrl,
                  obscureText: obscure,
                  maxLength: 64,
                  decoration: InputDecoration(
                    labelText: 'Mật khẩu mới * (>= 6 ký tự)',
                    prefixIcon: const Icon(Icons.vpn_key_outlined),
                    counterText: '',
                    suffixIcon: IconButton(
                      onPressed: () =>
                          setDialogState(() => obscure = !obscure),
                      icon: Icon(
                        obscure
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: confirmCtrl,
                  obscureText: obscure,
                  maxLength: 64,
                  decoration: const InputDecoration(
                    labelText: 'Nhập lại mật khẩu mới *',
                    prefixIcon: Icon(Icons.check_circle_outline_rounded),
                    counterText: '',
                  ),
                ),
                if (errMsg != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    errMsg!,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.accentCoral,
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.pop(ctx, false),
              child: const Text('Hủy'),
            ),
            FilledButton(
              onPressed: saving
                  ? null
                  : () async {
                      if (_hasPassword && currentCtrl.text.isEmpty) {
                        setDialogState(
                          () => errMsg = 'Vui lòng nhập mật khẩu hiện tại.',
                        );
                        return;
                      }
                      if (newCtrl.text.length < 6) {
                        setDialogState(
                          () => errMsg = 'Mật khẩu mới cần tối thiểu 6 ký tự.',
                        );
                        return;
                      }
                      if (newCtrl.text != confirmCtrl.text) {
                        setDialogState(
                          () => errMsg = 'Xác nhận mật khẩu chưa khớp.',
                        );
                        return;
                      }
                      setDialogState(() {
                        saving = true;
                        errMsg = null;
                      });
                      try {
                        if (_hasPassword) {
                          await AuthService.instance.changePassword(
                            currentPassword: currentCtrl.text,
                            newPassword: newCtrl.text,
                          );
                        } else {
                          await AuthService.instance.setPasswordForGoogleAccount(
                            newPassword: newCtrl.text,
                          );
                          if (mounted) setState(() => _hasPassword = true);
                        }
                        if (ctx.mounted) Navigator.pop(ctx, true);
                      } on AuthFailure catch (e) {
                        if (ctx.mounted) {
                          setDialogState(() => errMsg = e.message);
                        }
                      } finally {
                        if (ctx.mounted) {
                          setDialogState(() => saving = false);
                        }
                      }
                    },
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.primaryDeep,
              ),
              child: Text(
                saving ? 'Đang lưu...' : 'Xác nhận',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
    currentCtrl.dispose();
    newCtrl.dispose();
    confirmCtrl.dispose();

    if (ok == true) {
      _toast(
        _hasPassword
            ? 'Đã cập nhật mật khẩu thành công!'
            : 'Đã thiết lập mật khẩu cho tài khoản!',
        color: AppTheme.accentEmerald,
      );
    }
  }

  // ===========================================================================
  // 3. XUẤT / NHẬP SAO LƯU DỮ LIỆU & ẢNH LOCAL
  // ===========================================================================

  Future<void> _exportBackup() async {
    setState(() => _busyBackup = true);
    try {
      final summary = await BackupService.exportAndShare(
        repo: widget.repo,
        includePhotos: _includePhotosInBackup,
      );
      final updatedReminder =
          await BackupService.loadReminderStatus(
            widget.user.uid,
            reminderIntervalDays: widget.appSystemRules.backupReminderDays,
          );
      if (mounted) {
        setState(() => _backupReminder = updatedReminder);
      }
      final locNote = (summary.savedLocation ?? '').isNotEmpty
          ? ' · Đã lưu tại ${summary.savedLocation}'
          : '';
      _toast(
        'Đã xuất ${summary.docCount} mục${summary.photoCount > 0 ? ' + ${summary.photoCount} ảnh HD' : ''} (${summary.formattedSize})$locNote',
        color: AppTheme.accentEmerald,
      );
    } catch (e) {
      _toast(
        'Xuất sao lưu thất bại: ${e.toString().replaceFirst('Exception: ', '')}',
        color: AppTheme.accentCoral,
      );
    } finally {
      if (mounted) setState(() => _busyBackup = false);
    }
  }

  Future<void> _importBackup() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Nhập khôi phục dữ liệu?',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        content: const Text(
          'Chọn file sao lưu `.json` của LifeLog từ máy hoặc Google Drive. Dữ liệu và ảnh sẽ được gộp an toàn vào tài khoản hiện tại mà không xóa các mục sẵn có.',
          style: TextStyle(fontSize: 13.5, height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: AppTheme.primaryDeep),
            child: const Text(
              'Chọn file .json',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    setState(() => _busyBackup = true);
    try {
      final res = await BackupService.pickAndImport(repo: widget.repo);
      if (res == null) return;
      await _loadLocalPhotoStats();
      _toast(
        'Khôi phục thành công ${res.importedDocs} mục${res.importedPhotos > 0 ? ' & ${res.importedPhotos} ảnh HD' : ''}!',
        color: AppTheme.accentEmerald,
      );
    } catch (e) {
      _toast(
        'Không thể nhập file sao lưu: ${e.toString().replaceFirst('FormatException: ', '')}',
        color: AppTheme.accentCoral,
      );
    } finally {
      if (mounted) setState(() => _busyBackup = false);
    }
  }

  Future<void> _confirmAndResetAllData() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final confirmCtrl = TextEditingController();

    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final isDark = Theme.of(ctx).brightness == Brightness.dark;
          final isReady = confirmCtrl.text.trim().toUpperCase() == 'RESET';
          final bottomInset = MediaQuery.of(ctx).viewInsets.bottom;

          return Padding(
            padding: EdgeInsets.only(bottom: bottomInset),
            child: Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height * 0.85,
              ),
              decoration: BoxDecoration(
                color: Theme.of(ctx).colorScheme.surface,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade400.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: AppTheme.accentCoral.withValues(alpha: 0.14),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.restart_alt_rounded,
                            color: AppTheme.accentCoral,
                            size: 21,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text(
                            'Đặt lại dữ liệu để bắt đầu từ đầu?',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          icon: const Icon(Icons.close_rounded, size: 20),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppTheme.darkSubtleSurface
                            : AppTheme.lightSubtleSurface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppTheme.accentCoral.withValues(alpha: 0.28),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Thao tác này sẽ xóa sạch toàn bộ dữ liệu thử nghiệm: Việc cần làm, Hoạt động (+1), Ma Trận, Đếm ngày, Chỉ số, Sự kiện Lịch, Nhật ký, Ghi chú Vĩnh viễn, Mục tiêu, Khoảnh khắc, Thư tương lai và ảnh/video local để đưa bạn về Cấp 1 · 0 XP · 0 Streak.',
                            style: TextStyle(fontSize: 12.5, height: 1.45),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Giữ nguyên: Tài khoản, @username, Avatar, Lý lịch cá nhân, Quyền Admin và Danh sách bạn bè.',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: isDark
                                  ? AppTheme.aquaSplash
                                  : AppTheme.aquaSplashDeep,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: confirmCtrl,
                      scrollPadding: const EdgeInsets.only(bottom: 120),
                      textCapitalization: TextCapitalization.characters,
                      onChanged: (_) => setSheetState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Nhập chữ RESET để xác nhận',
                        hintText: 'RESET',
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: const Text(
                              'Hủy',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: FilledButton(
                            onPressed:
                                !isReady ? null : () => Navigator.pop(ctx, true),
                            style: FilledButton.styleFrom(
                              backgroundColor: AppTheme.accentCoral,
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: const Text(
                              'Xóa & Bắt đầu mới',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
    confirmCtrl.dispose();
    if (confirmed != true) return;

    setState(() => _busyBackup = true);
    try {
      final deleted = await widget.repo.resetAllPersonalData();
      await _loadLocalPhotoStats();
      _toast(
        'Đã đặt lại sạch $deleted mục dữ liệu! Chúc bạn khởi đầu mới thật rực rỡ từ Cấp 1!',
        color: AppTheme.accentEmerald,
      );
    } catch (e) {
      _toast(
        'Không thể đặt lại dữ liệu: $e',
        color: AppTheme.accentCoral,
      );
    } finally {
      if (mounted) setState(() => _busyBackup = false);
    }
  }

  // ===========================================================================
  // 4. HỒ SƠ LÝ LỊCH CÁ NHÂN & KHÓA BẢO MẬT MỞ APP
  // ===========================================================================

  Future<void> _saveBioAndRefresh(PersonalBioModel updated) async {
    await widget.repo.savePersonalBio(updated);
    if (mounted) {
      setState(() => _personalBio = updated);
      _toast('Đã lưu Hồ sơ Lý lịch cá nhân!', color: AppTheme.accentEmerald);
    }
  }

  Future<void> _openEditBio() {
    return showEditPersonalBioSheet(
      context,
      initial: _personalBio,
      onSave: _saveBioAndRefresh,
    );
  }

  Future<void> _openCustomBioField({CustomBioField? existing}) {
    return showCustomBioFieldSheet(
      context,
      existing: existing,
      onSave: (field) async {
        final next = List<CustomBioField>.from(_personalBio.customFields);
        final idx = next.indexWhere((f) => f.id == field.id);
        if (idx >= 0) {
          next[idx] = field;
        } else {
          next.add(field);
        }
        await _saveBioAndRefresh(_personalBio.copyWith(customFields: next));
      },
      onDelete: existing == null
          ? null
          : (id) async {
              final next = _personalBio.customFields
                  .where((f) => f.id != id)
                  .toList();
              await _saveBioAndRefresh(
                _personalBio.copyWith(customFields: next),
              );
            },
    );
  }

  Future<void> _openSetAppLockSheet() async {
    final pinCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    bool obscure1 = true;
    bool obscure2 = true;
    bool enableBioToo = _biometricAvailable;
    bool saving = false;
    String? error;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          return Padding(
            padding:
                EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              decoration: BoxDecoration(
                color: Theme.of(ctx).colorScheme.surface,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade400.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Đặt mã PIN 4 số khóa App',
                    style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Mỗi lần mở LifeLog hoặc vào tài khoản, ứng dụng sẽ yêu cầu nhập đúng 4 chữ số PIN (hoặc chạm vân tay).',
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.4,
                      color: Colors.grey.shade500,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: pinCtrl,
                    obscureText: obscure1,
                    keyboardType: TextInputType.number,
                    maxLength: AppLockService.pinLength,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(AppLockService.pinLength),
                    ],
                    decoration: InputDecoration(
                      labelText: 'Mã PIN 4 số *',
                      hintText: 'VD: 2468',
                      prefixIcon: const Icon(Icons.pin_outlined),
                      suffixIcon: IconButton(
                        onPressed: () =>
                            setModalState(() => obscure1 = !obscure1),
                        icon: Icon(
                          obscure1
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: confirmCtrl,
                    obscureText: obscure2,
                    keyboardType: TextInputType.number,
                    maxLength: AppLockService.pinLength,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(AppLockService.pinLength),
                    ],
                    decoration: InputDecoration(
                      labelText: 'Nhập lại mã PIN 4 số *',
                      prefixIcon: const Icon(Icons.verified_user_outlined),
                      suffixIcon: IconButton(
                        onPressed: () =>
                            setModalState(() => obscure2 = !obscure2),
                        icon: Icon(
                          obscure2
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                    ),
                  ),
                  if (_biometricAvailable)
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      secondary: const Icon(
                        Icons.fingerprint_rounded,
                        color: AppTheme.primaryDeep,
                      ),
                      title: const Text(
                        'Cho phép mở khóa bằng vân tay',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      value: enableBioToo,
                      activeThumbColor: AppTheme.accentEmerald,
                      onChanged: (v) => setModalState(() => enableBioToo = v),
                    ),
                  if (error != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      error!,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.accentCoral,
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    onPressed: saving
                        ? null
                        : () async {
                            final p1 = pinCtrl.text.trim();
                            final p2 = confirmCtrl.text.trim();
                            if (!AppLockService.isValidPin(p1)) {
                              setModalState(
                                () => error =
                                    'Mã PIN phải gồm đúng 4 chữ số (0–9).',
                              );
                              return;
                            }
                            if (p1 != p2) {
                              setModalState(
                                () => error = 'Mã PIN nhập lại không khớp.',
                              );
                              return;
                            }
                            setModalState(() {
                              saving = true;
                              error = null;
                            });
                            bool finalBio = false;
                            if (_biometricAvailable && enableBioToo) {
                              finalBio = await DeviceBridgeService.instance
                                  .authenticateBiometrics(
                                title: 'Kích hoạt mở khóa vân tay',
                                subtitle:
                                    'Chạm cảm biến vân tay để xác nhận bật cho LifeLog',
                                negativeButton: 'Chỉ dùng mã PIN',
                              );
                            }
                            await AppLockService.instance.enableWithPin(
                              widget.user.uid,
                              p1,
                              lockOnResume: _appLockOnResume,
                              biometricEnabled: finalBio,
                            );
                            if (mounted) {
                              setState(() {
                                _appLockEnabled = true;
                                _biometricEnabled = finalBio;
                              });
                              _toast(
                                finalBio
                                    ? 'Đã bật khóa mã PIN 4 số & Vân tay!'
                                    : 'Đã bật khóa mã PIN 4 số khi mở App!',
                                color: AppTheme.accentEmerald,
                              );
                            }
                            if (ctx.mounted) Navigator.pop(ctx);
                          },
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.primaryDeep,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(
                      Icons.shield_rounded,
                      size: 18,
                      color: Colors.white,
                    ),
                    label: Text(
                      saving ? 'Đang kích hoạt...' : 'Bật khóa mã PIN 4 số',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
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

  Future<void> _openDisableAppLockDialog() async {
    final pinCtrl = TextEditingController();
    bool obscure = true;
    bool checking = false;
    String? error;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Text(
            'Tắt khóa mã PIN 4 số?',
            style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Nhập mã PIN 4 số hiện tại để xác nhận tắt khóa mở App.',
                style: TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: pinCtrl,
                obscureText: obscure,
                autofocus: true,
                keyboardType: TextInputType.number,
                maxLength: AppLockService.pinLength,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(AppLockService.pinLength),
                ],
                decoration: InputDecoration(
                  labelText: 'Mã PIN 4 số hiện tại',
                  suffixIcon: IconButton(
                    onPressed: () =>
                        setDialogState(() => obscure = !obscure),
                    icon: Icon(
                      obscure
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),
                ),
              ),
              if (_biometricAvailable && _biometricEnabled) ...[
                const SizedBox(height: 6),
                OutlinedButton.icon(
                  onPressed: checking
                      ? null
                      : () async {
                          setDialogState(() {
                            checking = true;
                            error = null;
                          });
                          final ok = await DeviceBridgeService.instance
                              .authenticateBiometrics(
                            title: 'Tắt khóa LifeLog',
                            subtitle: 'Xác thực vân tay để tắt khóa mở App',
                            negativeButton: 'Nhập mã PIN',
                          );
                          if (!ok) {
                            setDialogState(() => checking = false);
                            return;
                          }
                          await AppLockService.instance
                              .resetForUid(widget.user.uid);
                          if (mounted) {
                            setState(() {
                              _appLockEnabled = false;
                              _biometricEnabled = false;
                            });
                            _toast(
                              'Đã tắt khóa bảo mật mở App',
                              color: AppTheme.accentWarm,
                            );
                          }
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                  icon: const Icon(Icons.fingerprint_rounded, size: 18),
                  label: const Text(
                    'Xác nhận bằng vân tay',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
              if (error != null) ...[
                const SizedBox(height: 8),
                Text(
                  error!,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.accentCoral,
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Hủy'),
            ),
            FilledButton(
              onPressed: checking
                  ? null
                  : () async {
                      setDialogState(() {
                        checking = true;
                        error = null;
                      });
                      final ok = await AppLockService.instance
                          .disableWithVerification(
                        widget.user.uid,
                        pinCtrl.text.trim(),
                      );
                      if (!ok) {
                        setDialogState(() {
                          checking = false;
                          error = 'Mã PIN 4 số không đúng.';
                        });
                        return;
                      }
                      if (mounted) {
                        setState(() {
                          _appLockEnabled = false;
                          _biometricEnabled = false;
                        });
                        _toast(
                          'Đã tắt khóa bảo mật mở App',
                          color: AppTheme.accentWarm,
                        );
                      }
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.accentCoral,
              ),
              child: const Text(
                'Xác nhận tắt',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openChangeAppLockSheet() async {
    final oldCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    bool saving = false;
    String? error;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding:
              EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            decoration: BoxDecoration(
              color: Theme.of(ctx).colorScheme.surface,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade400.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Đổi mã PIN 4 số mở App',
                  style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: oldCtrl,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  maxLength: AppLockService.pinLength,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(AppLockService.pinLength),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Mã PIN 4 số hiện tại *',
                    prefixIcon: Icon(Icons.lock_outline_rounded),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: newCtrl,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  maxLength: AppLockService.pinLength,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(AppLockService.pinLength),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Mã PIN 4 số mới *',
                    prefixIcon: Icon(Icons.pin_outlined),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: confirmCtrl,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  maxLength: AppLockService.pinLength,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(AppLockService.pinLength),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Nhập lại mã PIN 4 số mới *',
                    prefixIcon: Icon(Icons.verified_user_outlined),
                  ),
                ),
                if (error != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    error!,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.accentCoral,
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: saving
                      ? null
                      : () async {
                          final next = newCtrl.text.trim();
                          if (!AppLockService.isValidPin(next)) {
                            setModalState(
                              () => error =
                                  'Mã PIN mới phải gồm đúng 4 chữ số (0–9).',
                            );
                            return;
                          }
                          if (next != confirmCtrl.text.trim()) {
                            setModalState(
                              () => error = 'Mã PIN mới nhập lại không khớp.',
                            );
                            return;
                          }
                          setModalState(() {
                            saving = true;
                            error = null;
                          });
                          final ok = await AppLockService.instance.changePin(
                            widget.user.uid,
                            currentPin: oldCtrl.text.trim(),
                            newPin: next,
                          );
                          if (!ok) {
                            setModalState(() {
                              saving = false;
                              error = 'Mã PIN hiện tại không đúng.';
                            });
                            return;
                          }
                          if (mounted) {
                            _toast(
                              'Đã đổi mã PIN 4 số mở App!',
                              color: AppTheme.accentEmerald,
                            );
                          }
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.primaryDeep,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.save_rounded,
                      size: 18, color: Colors.white),
                  label: Text(
                    saving ? 'Đang lưu...' : 'Lưu mã PIN 4 số mới',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final user = widget.user;
    final avatarProvider = _currentAvatarProvider;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Cài đặt & Tài khoản',
          style: TextStyle(fontSize: 17.5, fontWeight: FontWeight.w800),
        ),
        centerTitle: false,
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: AppWallpaperBackdrop(
              isDark: isDark,
              controller: widget.wallpaperController,
            ),
          ),
          CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                sliver: SliverList.list(
                  children: [
              // ---------------------------------------------------------------
              // 1. HỒ SƠ CÁ NHÂN & CHỈNH AVATAR
              // ---------------------------------------------------------------
              DepthCard(
                accentGlow: AppTheme.primaryBrand,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        GestureDetector(
                          onTap: _busyAvatar ? null : _openAvatarOptionsSheet,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(3),
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: AppTheme.brandButtonGradient,
                                ),
                                child: SizedBox(
                                  width: 68,
                                  height: 68,
                                  child: ClipOval(
                                    child: Container(
                                      color: isDark
                                          ? AppTheme.darkSubtleSurface
                                          : Colors.white,
                                      child: avatarProvider != null
                                          ? Image(
                                              image: avatarProvider,
                                              fit: BoxFit.cover,
                                              filterQuality: FilterQuality.high,
                                              gaplessPlayback: true,
                                              errorBuilder: (_, _, _) => Center(
                                                child: Text(
                                                  _displayName[0].toUpperCase(),
                                                  style: const TextStyle(
                                                    fontSize: 24,
                                                    fontWeight: FontWeight.w800,
                                                    color: AppTheme.primaryDeep,
                                                  ),
                                                ),
                                              ),
                                            )
                                          : Center(
                                              child: Text(
                                                _displayName[0].toUpperCase(),
                                                style: const TextStyle(
                                                  fontSize: 24,
                                                  fontWeight: FontWeight.w800,
                                                  color: AppTheme.primaryDeep,
                                                ),
                                              ),
                                            ),
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                right: -2,
                                bottom: -2,
                                child: Container(
                                  width: 26,
                                  height: 26,
                                  decoration: BoxDecoration(
                                    color: AppTheme.primaryDeep,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isDark
                                          ? AppTheme.darkCardSurface
                                          : Colors.white,
                                      width: 2,
                                    ),
                                  ),
                                  child: _busyAvatar
                                      ? const Padding(
                                          padding: EdgeInsets.all(5),
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : const Icon(
                                          Icons.camera_alt_rounded,
                                          size: 13,
                                          color: Colors.white,
                                        ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      _displayName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 16.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  if (widget.isAdmin)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppTheme.primaryDeep
                                            .withValues(alpha: 0.14),
                                        borderRadius: BorderRadius.circular(99),
                                      ),
                                      child: Text(
                                        'ADMIN',
                                        style: AppTheme.monoStyle(
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w800,
                                          color: isDark
                                              ? AppTheme.babyBlueMid
                                              : AppTheme.primaryDeep,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _username != null && _username!.isNotEmpty
                                    ? '@$_username'
                                    : 'Chưa đặt username',
                                style: AppTheme.monoStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: _username != null
                                      ? AppTheme.primaryDeep
                                      : Colors.grey.shade500,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                user.email ?? '',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            gradient: AppTheme.brandButtonGradient,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            'Cấp ${widget.gamification.level}/${widget.gamification.maxLevel} · ${widget.gamification.rankTitle}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.accentAmber.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.local_fire_department_rounded,
                                size: 13,
                                color: AppTheme.accentWarm,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                '${widget.gamification.currentStreak} ngày · ${widget.gamification.totalXp} XP',
                                style: AppTheme.monoStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.accentWarm,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _openAvatarOptionsSheet,
                            icon: const Icon(Icons.face_retouching_natural_rounded,
                                size: 17),
                            label: const Text(
                              'Ảnh đại diện',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 11),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: _openEditProfileDialog,
                            style: FilledButton.styleFrom(
                              backgroundColor: AppTheme.primaryDeep,
                              padding: const EdgeInsets.symmetric(vertical: 11),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            icon: const Icon(
                              Icons.edit_rounded,
                              size: 16,
                              color: Colors.white,
                            ),
                            label: const Text(
                              'Sửa Tên / @User',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // ---------------------------------------------------------------
              // 1B. HỒ SƠ LÝ LỊCH CÁ NHÂN (QUÊ QUÁN, NHÓM MÁU, MỤC TỰ THÊM...)
              // ---------------------------------------------------------------
              DepthCard(
                accentGlow: AppTheme.primaryBrand,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            gradient: AppTheme.cutePinkGradient,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.badge_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Hồ sơ Lý lịch Cá nhân',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                _loadingBio
                                    ? 'Đang tải lý lịch...'
                                    : (_personalBio.isEmpty
                                        ? 'Ghi quê quán, nhóm máu, nghề nghiệp & mục riêng'
                                        : 'Đã lưu ${_personalBio.totalFilledCount} thông tin cá nhân'),
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (!_loadingBio && _personalBio.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppTheme.darkSubtleSurface
                              : AppTheme.lightSubtleSurface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isDark
                                ? AppTheme.darkBorder
                                : AppTheme.lightBorder,
                          ),
                        ),
                        child: Text(
                          'Chưa có thông tin lý lịch nào. Bạn có thể ghi Quê quán, Nơi ở, Nhóm máu, SĐT, Nghề nghiệp, Lưu ý y tế hoặc tự thêm bất kỳ mục riêng nào (MBTI, Biển số xe, Cỡ áo...).',
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.4,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      )
                    else if (!_loadingBio) ...[
                      for (final entry in _personalBio.filledBuiltInEntries)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 7),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppTheme.darkSubtleSurface
                                  : AppTheme.lightSubtleSurface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isDark
                                    ? AppTheme.darkBorder
                                    : AppTheme.lightBorder,
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  entry.icon,
                                  size: 16,
                                  color: AppTheme.primaryDeep,
                                ),
                                const SizedBox(width: 8),
                                SizedBox(
                                  width: 116,
                                  child: Text(
                                    entry.label,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.grey.shade500,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: SelectableText(
                                    entry.value,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      height: 1.35,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      if (_personalBio.customFields.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.only(top: 4, bottom: 6),
                          child: Text(
                            'MỤC TỰ THÊM',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.4,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ),
                        for (final cf in _personalBio.customFields)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 7),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () => _openCustomBioField(existing: cf),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 11,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryBrand.withValues(
                                    alpha: isDark ? 0.14 : 0.07,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: AppTheme.primaryBrand
                                        .withValues(alpha: 0.30),
                                  ),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(
                                      Icons.label_important_outline_rounded,
                                      size: 16,
                                      color: AppTheme.primaryDeep,
                                    ),
                                    const SizedBox(width: 8),
                                    SizedBox(
                                      width: 112,
                                      child: Text(
                                        cf.label,
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w800,
                                          color: AppTheme.primaryDeep,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Text(
                                        cf.value,
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                          height: 1.35,
                                        ),
                                      ),
                                    ),
                                    Icon(
                                      Icons.edit_outlined,
                                      size: 14,
                                      color: Colors.grey.shade500,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                      ],
                    ],
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: _openEditBio,
                            style: FilledButton.styleFrom(
                              backgroundColor: AppTheme.primaryDeep,
                              padding: const EdgeInsets.symmetric(vertical: 11),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            icon: const Icon(
                              Icons.edit_note_rounded,
                              size: 17,
                              color: Colors.white,
                            ),
                            label: const Text(
                              'Chỉnh sửa lý lịch',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _openCustomBioField(),
                            icon: const Icon(
                              Icons.add_circle_outline_rounded,
                              size: 17,
                            ),
                            label: const Text(
                              'Thêm mục riêng',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 11),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // ---------------------------------------------------------------
              // 2. XÁC THỰC EMAIL & BẢO MẬT MẬT KHẨU
              // ---------------------------------------------------------------
              DepthCard(
                accentGlow: _emailVerified
                    ? AppTheme.accentEmerald
                    : AppTheme.accentWarm,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: (_emailVerified
                                    ? AppTheme.accentEmerald
                                    : AppTheme.accentWarm)
                                .withValues(alpha: 0.14),
                          ),
                          child: Icon(
                            _emailVerified
                                ? Icons.verified_user_rounded
                                : Icons.mark_email_unread_rounded,
                            color: _emailVerified
                                ? AppTheme.accentEmerald
                                : AppTheme.accentWarm,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Xác thực Email & Mật khẩu',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                _emailVerified
                                    ? 'Email đã xác thực · Đủ điều kiện Quên mật khẩu'
                                    : 'Chưa xác thực Email · Chưa dùng được Quên mật khẩu',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: _emailVerified
                                      ? AppTheme.accentEmerald
                                      : AppTheme.accentWarm,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    if (!_emailVerified) ...[
                      Container(
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(
                          color: AppTheme.accentWarm.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppTheme.accentWarm.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Text(
                          'Hãy bấm gửi thư xác nhận tài khoản và nhấp vào đường link trong email "${user.email ?? ''}" để kích hoạt bảo vệ Quên mật khẩu.',
                          style: const TextStyle(fontSize: 12, height: 1.4),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton.icon(
                              onPressed:
                                  _busyVerify ? null : _sendVerificationEmail,
                              style: FilledButton.styleFrom(
                                backgroundColor: AppTheme.accentWarm,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 11),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              icon: const Icon(
                                Icons.send_rounded,
                                size: 16,
                                color: Colors.white,
                              ),
                              label: const Text(
                                'Gửi thư xác nhận',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton.icon(
                            onPressed:
                                _busyVerify ? null : _checkEmailVerifiedNow,
                            icon: const Icon(Icons.refresh_rounded, size: 17),
                            label: const Text(
                              'Kiểm tra',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 11,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                    ],

                    // Đổi mật khẩu / Đặt mật khẩu mới
                    OutlinedButton.icon(
                      onPressed: _openPasswordDialog,
                      icon: Icon(
                        _hasPassword
                            ? Icons.password_rounded
                            : Icons.add_moderator_outlined,
                        size: 18,
                      ),
                      label: Text(
                        _hasPassword
                            ? 'Đổi mật khẩu trực tiếp'
                            : 'Tạo mật khẩu đăng nhập bằng Username',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Gửi thư Quên mật khẩu (khóa nếu chưa xác thực email)
                    OutlinedButton.icon(
                      onPressed: _busyVerify
                          ? null
                          : _sendForgotPasswordFromSettings,
                      icon: Icon(
                        Icons.lock_reset_rounded,
                        size: 18,
                        color: _emailVerified
                            ? AppTheme.primaryDeep
                            : Colors.grey.shade500,
                      ),
                      label: Text(
                        _emailVerified
                            ? 'Gửi thư đặt lại mật khẩu qua Email'
                            : 'Quên mật khẩu (cần xác thực Email trước)',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: _emailVerified
                              ? (isDark
                                  ? AppTheme.babyBlueMid
                                  : AppTheme.primaryDeep)
                              : Colors.grey.shade500,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // ---------------------------------------------------------------
              // 2B. KHÓA BẢO MẬT KHI MỞ APP / VÀO TÀI KHOẢN (BẬT / TẮT)
              // ---------------------------------------------------------------
              DepthCard(
                accentGlow: _appLockEnabled
                    ? AppTheme.accentEmerald
                    : AppTheme.primaryBrand,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: (_appLockEnabled
                                    ? AppTheme.accentEmerald
                                    : AppTheme.primaryDeep)
                                .withValues(alpha: 0.14),
                          ),
                          child: Icon(
                            _appLockEnabled
                                ? Icons.enhanced_encryption_rounded
                                : Icons.lock_open_rounded,
                            color: _appLockEnabled
                                ? AppTheme.accentEmerald
                                : AppTheme.primaryDeep,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Khóa mã PIN 4 số & Vân tay',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                _appLockEnabled
                                    ? (_biometricEnabled && _biometricAvailable
                                        ? 'Đang bật · Mã PIN 4 số & mở khóa vân tay'
                                        : 'Đang bật · Yêu cầu mã PIN 4 số khi mở app')
                                    : 'Đang tắt · Bật để bảo vệ nhật ký và dữ liệu riêng tư',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: _appLockEnabled
                                      ? AppTheme.accentEmerald
                                      : Colors.grey.shade500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Khóa mã PIN 4 số khi mở app / vào acc',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      value: _appLockEnabled,
                      activeThumbColor: AppTheme.accentEmerald,
                      onChanged: (next) async {
                        HapticFeedback.selectionClick();
                        if (next) {
                          await _openSetAppLockSheet();
                        } else {
                          await _openDisableAppLockDialog();
                        }
                      },
                    ),
                    if (_appLockEnabled) ...[
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        secondary: Icon(
                          Icons.fingerprint_rounded,
                          color: _biometricAvailable
                              ? AppTheme.primaryDeep
                              : Colors.grey.shade400,
                        ),
                        title: const Text(
                          'Mở khóa bằng vân tay / sinh trắc học',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        subtitle: !_biometricAvailable
                            ? Text(
                                'Thiết bị hiện tại chưa đăng ký hoặc chưa hỗ trợ vân tay',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey.shade500,
                                ),
                              )
                            : null,
                        value: _biometricAvailable && _biometricEnabled,
                        activeThumbColor: AppTheme.accentEmerald,
                        onChanged: !_biometricAvailable
                            ? null
                            : (v) async {
                                HapticFeedback.selectionClick();
                                if (v) {
                                  final ok = await DeviceBridgeService.instance
                                      .authenticateBiometrics(
                                    title: 'Bật mở khóa vân tay',
                                    subtitle:
                                        'Chạm cảm biến vân tay để xác nhận bật cho LifeLog',
                                    negativeButton: 'Hủy',
                                  );
                                  if (!ok) return;
                                }
                                await AppLockService.instance
                                    .setBiometricEnabled(widget.user.uid, v);
                                if (mounted) {
                                  setState(() => _biometricEnabled = v);
                                  _toast(
                                    v
                                        ? 'Đã bật mở khóa bằng vân tay!'
                                        : 'Đã tắt mở khóa vân tay (vẫn giữ mã PIN 4 số)',
                                    color: v
                                        ? AppTheme.accentEmerald
                                        : AppTheme.accentWarm,
                                  );
                                }
                              },
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'Tự động khóa lại khi rời app sang nền (> 5 giây)',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        value: _appLockOnResume,
                        activeThumbColor: AppTheme.primaryBrand,
                        onChanged: (v) async {
                          await AppLockService.instance
                              .setLockOnResume(widget.user.uid, v);
                          if (mounted) {
                            setState(() => _appLockOnResume = v);
                          }
                        },
                      ),
                      const SizedBox(height: 4),
                      OutlinedButton.icon(
                        onPressed: _openChangeAppLockSheet,
                        icon: const Icon(Icons.pin_outlined, size: 17),
                        label: const Text(
                          'Đổi mã PIN 4 số',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // ---------------------------------------------------------------
              // 3. GIAO DIỆN & HÌNH NỀN ỨNG DỤNG
              // ---------------------------------------------------------------
              DepthCard(
                accentGlow: AppTheme.accentLavender,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (widget.wallpaperController != null) ...[
                      ListenableBuilder(
                        listenable: widget.wallpaperController!,
                        builder: (ctx, _) {
                          final wc = widget.wallpaperController!;
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.wallpaper_rounded,
                                    size: 19,
                                    color: AppTheme.primaryDeep,
                                  ),
                                  const SizedBox(width: 8),
                                  const Expanded(
                                    child: Text(
                                      'Hình nền ứng dụng',
                                      style: TextStyle(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  if (wc.customImageBytes != null)
                                    TextButton(
                                      onPressed: () {
                                        wc.clearCustomImage();
                                        _toast('Đã xóa ảnh nền tùy chỉnh');
                                      },
                                      style: TextButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                        ),
                                        minimumSize: Size.zero,
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      child: const Text(
                                        'Bỏ ảnh',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          color: AppTheme.accentCoral,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  TextButton.icon(
                                    onPressed: () async {
                                      HapticFeedback.selectionClick();
                                      try {
                                        final file = await ImagePicker()
                                            .pickImage(
                                          source: ImageSource.gallery,
                                        );
                                        if (file != null) {
                                          final bytes =
                                              await file.readAsBytes();
                                          if (bytes.isNotEmpty) {
                                            await wc.setCustomImageBytes(bytes);
                                            _toast(
                                              'Đã áp dụng hình nền từ thư viện!',
                                              color: AppTheme.accentEmerald,
                                            );
                                          }
                                        }
                                      } catch (_) {}
                                    },
                                    style: TextButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      minimumSize: Size.zero,
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    icon: const Icon(
                                      Icons.add_photo_alternate_rounded,
                                      size: 16,
                                    ),
                                    label: const Text(
                                      'Chọn ảnh',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              SizedBox(
                                height: 78,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: WallpaperController
                                          .builtInPresets.length +
                                      (wc.customImageBytes != null ? 1 : 0),
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(width: 8),
                                  itemBuilder: (ctx, i) {
                                    if (wc.customImageBytes != null && i == 0) {
                                      final active = wc.wallpaperId ==
                                          WallpaperController.customImageId;
                                      return GestureDetector(
                                        onTap: () => wc.selectPreset(
                                          WallpaperController.customImageId,
                                        ),
                                        child: Column(
                                          children: [
                                            Container(
                                              width: 56,
                                              height: 56,
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                                border: Border.all(
                                                  color: active
                                                      ? AppTheme.primaryDeep
                                                      : Colors.grey.shade300,
                                                  width: active ? 2.4 : 1,
                                                ),
                                              ),
                                              child: ClipRRect(
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                                child: Stack(
                                                  fit: StackFit.expand,
                                                  children: [
                                                    Image.memory(
                                                      wc.customImageBytes!,
                                                      fit: BoxFit.cover,
                                                    ),
                                                    if (active)
                                                      Container(
                                                        color: Colors.black
                                                            .withValues(
                                                          alpha: 0.25,
                                                        ),
                                                        child: const Icon(
                                                          Icons.check_rounded,
                                                          color: Colors.white,
                                                          size: 20,
                                                        ),
                                                      ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            const Text(
                                              'Ảnh riêng',
                                              style: TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    }
                                    final presetIndex =
                                        wc.customImageBytes != null ? i - 1 : i;
                                    final preset = WallpaperController
                                        .builtInPresets[presetIndex];
                                    final active = wc.wallpaperId == preset.id;
                                    return GestureDetector(
                                      onTap: () => wc.selectPreset(preset.id),
                                      child: Column(
                                        children: [
                                          AnimatedContainer(
                                            duration: const Duration(
                                              milliseconds: 180,
                                            ),
                                            width: 56,
                                            height: 56,
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                              gradient: LinearGradient(
                                                colors: preset.previewColors,
                                                begin: Alignment.topLeft,
                                                end: Alignment.bottomRight,
                                              ),
                                              border: Border.all(
                                                color: active
                                                    ? AppTheme.primaryDeep
                                                    : Colors.white
                                                        .withValues(alpha: 0.8),
                                                width: active ? 2.4 : 1.2,
                                              ),
                                            ),
                                            child: Icon(
                                              active
                                                  ? Icons.check_rounded
                                                  : preset.icon,
                                              size: 20,
                                              color: active
                                                  ? AppTheme.primaryDeep
                                                  : const Color(0xFF334155),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            preset.name,
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: active
                                                  ? FontWeight.w800
                                                  : FontWeight.w600,
                                              color: active
                                                  ? AppTheme.primaryDeep
                                                  : Colors.grey.shade600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ),
                              const Divider(height: 22),
                            ],
                          );
                        },
                      ),
                    ],
                    ListenableBuilder(
                      listenable: widget.themeController,
                      builder: (ctx, _) {
                        final darkNow = widget.themeController.isDark;
                        final curFont = widget.themeController.currentFontOption;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              secondary: Icon(
                                darkNow
                                    ? Icons.dark_mode_rounded
                                    : Icons.light_mode_rounded,
                                color: darkNow
                                    ? AppTheme.accentAmber
                                    : AppTheme.primaryDeep,
                              ),
                              title: const Text(
                                'Giao diện tối (Dark Mode)',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              value: darkNow,
                              activeThumbColor: AppTheme.primaryBrand,
                              onChanged: (_) async {
                                HapticFeedback.selectionClick();
                                await widget.themeController.toggle();
                              },
                            ),
                            const Divider(height: 16),
                            // Bộ chọn 7 Font chữ đẹp (có JetBrains Mono)
                            Row(
                              children: [
                                const Icon(
                                  Icons.font_download_rounded,
                                  size: 20,
                                  color: AppTheme.aquaSplashDeep,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Font chữ ứng dụng',
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        'Đang dùng: ${curFont.name} (${curFont.tagline})',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey.shade500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                TextButton(
                                  onPressed: _openFontPickerSheet,
                                  style: TextButton.styleFrom(
                                    visualDensity: VisualDensity.compact,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                    ),
                                  ),
                                  child: const Text(
                                    'Xem mẫu',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: AppTheme.aquaSplashDeep,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              height: 36,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount:
                                    ThemeController.availableFonts.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(width: 7),
                                itemBuilder: (_, idx) {
                                  final opt =
                                      ThemeController.availableFonts[idx];
                                  final selected =
                                      opt.family == curFont.family;
                                  return InkWell(
                                    borderRadius: BorderRadius.circular(99),
                                    onTap: () async {
                                      HapticFeedback.selectionClick();
                                      await widget.themeController
                                          .selectFont(opt.id);
                                      if (mounted) {
                                        _toast(
                                          'Đã đổi font sang ${opt.name}!',
                                          color: AppTheme.aquaSplashDeep,
                                        );
                                      }
                                    },
                                    child: AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 170),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 11,
                                        vertical: 7,
                                      ),
                                      decoration: BoxDecoration(
                                        color: selected
                                            ? AppTheme.aquaSplashDeep
                                            : (darkNow
                                                ? AppTheme.darkSubtleSurface
                                                : AppTheme.lightSubtleSurface),
                                        borderRadius: BorderRadius.circular(99),
                                        border: Border.all(
                                          color: selected
                                              ? AppTheme.aquaSplashDeep
                                              : (darkNow
                                                  ? AppTheme.darkBorder
                                                  : AppTheme.lightBorder),
                                        ),
                                      ),
                                      child: Text(
                                        opt.name,
                                        style: TextStyle(
                                          fontFamily: opt.family,
                                          fontFamilyFallback:
                                              AppTheme.fontFallbackFor(
                                            opt.family,
                                          ),
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w800,
                                          color: selected
                                              ? Colors.white
                                              : (darkNow
                                                  ? Colors.grey.shade200
                                                  : const Color(0xFF334155)),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const Divider(height: 20),
                            // Tùy chỉnh kích thước chữ (0.80x – 1.20x) để cân chỉnh với các bộ font to/nhỏ
                            Row(
                              children: [
                                const Icon(
                                  Icons.format_size_rounded,
                                  size: 20,
                                  color: AppTheme.primaryDeep,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Kích thước chữ',
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        'Thu nhỏ hoặc phóng to chữ cho vừa mắt với từng font',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey.shade500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8.5,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppTheme.primaryBrand.withValues(
                                      alpha: darkNow ? 0.22 : 0.14,
                                    ),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    widget.themeController.fontScalePercentLabel,
                                    style: AppTheme.monoStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w800,
                                      color: darkNow
                                          ? AppTheme.babyBlueMid
                                          : AppTheme.primaryDeep,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Text(
                                  'A',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.grey.shade500,
                                  ),
                                ),
                                Expanded(
                                  child: Slider(
                                    value: widget.themeController.fontScale,
                                    min: ThemeController.minFontScale,
                                    max: ThemeController.maxFontScale,
                                    divisions: 16,
                                    activeColor: AppTheme.primaryDeep,
                                    onChanged: (val) {
                                      widget.themeController.setFontScale(val);
                                    },
                                  ),
                                ),
                                Text(
                                  'A',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: darkNow
                                        ? Colors.grey.shade200
                                        : const Color(0xFF1E293B),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(
                              height: 32,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount:
                                    ThemeController.fontScalePresets.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(width: 6),
                                itemBuilder: (_, idx) {
                                  final preset =
                                      ThemeController.fontScalePresets[idx];
                                  final active =
                                      (widget.themeController.fontScale -
                                                  preset.scale)
                                              .abs() <
                                          0.015;
                                  return InkWell(
                                    borderRadius: BorderRadius.circular(99),
                                    onTap: () async {
                                      HapticFeedback.selectionClick();
                                      await widget.themeController
                                          .setFontScale(preset.scale);
                                    },
                                    child: AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 160),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: active
                                            ? AppTheme.primaryDeep
                                            : (darkNow
                                                ? AppTheme.darkSubtleSurface
                                                : AppTheme.lightSubtleSurface),
                                        borderRadius: BorderRadius.circular(99),
                                        border: Border.all(
                                          color: active
                                              ? AppTheme.primaryDeep
                                              : (darkNow
                                                  ? AppTheme.darkBorder
                                                  : AppTheme.lightBorder),
                                        ),
                                      ),
                                      child: Text(
                                        '${preset.label} (${(preset.scale * 100).round()}%)',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: active
                                              ? Colors.white
                                              : (darkNow
                                                  ? Colors.grey.shade300
                                                  : const Color(0xFF475569)),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    const Divider(height: 18),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        _notificationsEnabled
                            ? Icons.notifications_active_rounded
                            : Icons.notifications_off_outlined,
                        color: _notificationsEnabled
                            ? AppTheme.accentEmerald
                            : AppTheme.accentWarm,
                      ),
                      title: const Text(
                        'Thông báo & Nhắc lịch LifeLog',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      subtitle: Text(
                        _notificationsEnabled
                            ? 'Đang bật (Việc ${_formatHm(_todoReminderTime)}, Streak ${_formatHm(_streakReminderTime)}, Ma Trận, thư & bạn bè)'
                            : 'Chưa cấp quyền — chạm để bật nhận thông báo',
                        style: TextStyle(
                          fontSize: 11,
                          color: _notificationsEnabled
                              ? AppTheme.accentEmerald
                              : Colors.grey.shade500,
                        ),
                      ),
                      trailing: _notificationsEnabled
                          ? OutlinedButton(
                              onPressed: () async {
                                await NotificationService.instance
                                    .openSystemNotificationSettings();
                                await _loadNotificationStatus();
                              },
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                minimumSize: Size.zero,
                              ),
                              child: const Text(
                                'Quản lý',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            )
                          : FilledButton(
                              onPressed: () async {
                                final granted = await NotificationService
                                    .instance
                                    .requestPermissionDirect();
                                if (mounted) {
                                  setState(
                                    () => _notificationsEnabled = granted,
                                  );
                                }
                                _toast(
                                  granted
                                      ? 'Đã bật thông báo LifeLog!'
                                      : 'Bạn có thể bật lại thông báo trong Cài đặt thiết bị.',
                                  color: granted
                                      ? AppTheme.accentEmerald
                                      : AppTheme.accentWarm,
                                );
                              },
                              style: FilledButton.styleFrom(
                                backgroundColor: AppTheme.primaryDeep,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 11,
                                  vertical: 7,
                                ),
                                minimumSize: Size.zero,
                              ),
                              child: const Text(
                                'Bật ngay',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                    ),
                    // Giờ nhắc cá nhân hóa (Việc cần làm & Giữ chuỗi Streak)
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.fromLTRB(12, 8, 10, 8),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppTheme.darkSubtleSurface
                            : AppTheme.lightSubtleSurface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isDark
                              ? AppTheme.darkBorder
                              : AppTheme.lightBorder,
                        ),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.checklist_rounded,
                                size: 17,
                                color: AppTheme.aquaSplashDeep,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Nhắc Việc cần làm hôm nay',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      _todoReminderEnabled
                                          ? 'Báo khi vẫn còn việc chưa tick'
                                          : 'Đang tắt nhắc việc hằng ngày',
                                      style: TextStyle(
                                        fontSize: 10.8,
                                        color: Colors.grey.shade500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              InkWell(
                                borderRadius: BorderRadius.circular(10),
                                onTap: _pickTodoReminderTime,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppTheme.aquaSplash.withValues(
                                      alpha: isDark ? 0.22 : 0.28,
                                    ),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    _formatHm(_todoReminderTime),
                                    style: AppTheme.monoStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: isDark
                                          ? AppTheme.aquaSplash
                                          : AppTheme.aquaSplashDeep,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              Switch(
                                value: _todoReminderEnabled,
                                activeThumbColor: AppTheme.aquaSplashDeep,
                                onChanged: (v) async {
                                  HapticFeedback.selectionClick();
                                  await NotificationService.instance
                                      .saveReminderPreferences(todoEnabled: v);
                                  if (mounted) {
                                    setState(() => _todoReminderEnabled = v);
                                  }
                                  widget.onReminderSettingsChanged?.call();
                                },
                              ),
                            ],
                          ),
                          const Divider(height: 12),
                          Row(
                            children: [
                              const Icon(
                                Icons.local_fire_department_rounded,
                                size: 17,
                                color: AppTheme.streakDuoOrange,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Nhắc giữ chuỗi Streak',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      _streakReminderEnabled
                                          ? 'Báo khi hôm nay chưa ghi hoạt động'
                                          : 'Đang tắt nhắc giữ chuỗi',
                                      style: TextStyle(
                                        fontSize: 10.8,
                                        color: Colors.grey.shade500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              InkWell(
                                borderRadius: BorderRadius.circular(10),
                                onTap: _pickStreakReminderTime,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppTheme.streakDuoOrange
                                        .withValues(alpha: isDark ? 0.22 : 0.14),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    _formatHm(_streakReminderTime),
                                    style: AppTheme.monoStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: AppTheme.streakDuoOrange,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              Switch(
                                value: _streakReminderEnabled,
                                activeThumbColor: AppTheme.streakDuoOrange,
                                onChanged: (v) async {
                                  HapticFeedback.selectionClick();
                                  await NotificationService.instance
                                      .saveReminderPreferences(
                                    streakEnabled: v,
                                  );
                                  if (mounted) {
                                    setState(() => _streakReminderEnabled = v);
                                  }
                                  widget.onReminderSettingsChanged?.call();
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 20),
                    // Âm thanh phản hồi nhẹ nhàng khi tick việc / +1 / viết nhật ký / lên cấp
                    Row(
                      children: [
                        Icon(
                          _soundEnabled
                              ? Icons.volume_up_rounded
                              : Icons.volume_off_rounded,
                          color: _soundEnabled
                              ? AppTheme.cutePinkDeep
                              : Colors.grey.shade500,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Âm thanh phản hồi nhẹ',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                'Tiếng ting/bụp dịu tai khi tick việc, +1, lưu nhật ký (tự im khi máy ở chế độ Im lặng)',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            HapticFeedback.selectionClick();
                            SoundFeedbackService.instance.playLevelUp();
                          },
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            minimumSize: Size.zero,
                            foregroundColor: AppTheme.cutePinkDeep,
                          ),
                          child: const Text(
                            'Nghe thử',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Switch(
                          value: _soundEnabled,
                          activeThumbColor: AppTheme.cutePinkDeep,
                          onChanged: (v) async {
                            HapticFeedback.selectionClick();
                            await SoundFeedbackService.instance.setEnabled(v);
                            if (mounted) setState(() => _soundEnabled = v);
                            if (v) {
                              SoundFeedbackService.instance.playTing();
                            }
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // ---------------------------------------------------------------
              // 4. LƯU TRỮ ẢNH LOCAL & XUẤT / NHẬP SAO LƯU (DRIVE / MÁY)
              // ---------------------------------------------------------------
              DepthCard(
                accentGlow: AppTheme.accentTeal,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            gradient: AppTheme.tealGradient,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.backup_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Ảnh/Video Local & Sao lưu Dữ liệu',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                _allMediaStats != null
                                    ? 'Tổng ${_allMediaStats!.fileCount} tệp media (${_allMediaStats!.formattedSize})${_localPhotoStats != null ? ' · Khoảnh khắc: ${_localPhotoStats!.fileCount}' : ''}'
                                    : 'Ảnh & Video lưu cục bộ 100% HD trên thiết bị',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (_mediaRootLocation.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppTheme.accentTeal
                              .withValues(alpha: isDark ? 0.14 : 0.07),
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(
                            color: AppTheme.accentTeal.withValues(alpha: 0.28),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.folder_outlined,
                              size: 16,
                              color: AppTheme.accentTeal,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Nơi lưu Ảnh & Video trên thiết bị:',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: AppTheme.accentTeal,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  SelectableText(
                                    _mediaRootLocation,
                                    style: AppTheme.monoStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: isDark
                                          ? Colors.grey.shade200
                                          : const Color(0xFF1E293B),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Sao chép đường dẫn',
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              onPressed: () {
                                Clipboard.setData(
                                  ClipboardData(text: _mediaRootLocation),
                                );
                                _toast(
                                  'Đã sao chép đường dẫn lưu trữ',
                                  color: AppTheme.accentTeal,
                                );
                              },
                              icon: const Icon(
                                Icons.copy_rounded,
                                size: 15,
                                color: AppTheme.accentTeal,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    CloudStorageUsageBar(
                      stats: _cloudMediaStats,
                      loading: _loadingCloudMedia,
                      onRefresh: _refreshCloudMediaStats,
                    ),
                    if (_backupReminder != null) ...[
                      const SizedBox(height: 10),
                      Builder(
                        builder: (ctx) {
                          final r = _backupReminder!;
                          if (r.isOverdue) {
                            return Container(
                              padding: const EdgeInsets.all(11),
                              decoration: BoxDecoration(
                                color: AppTheme.accentAmber
                                    .withValues(alpha: isDark ? 0.16 : 0.12),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: AppTheme.accentWarm
                                      .withValues(alpha: 0.45),
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.backup_rounded,
                                    size: 18,
                                    color: AppTheme.accentWarm,
                                  ),
                                  const SizedBox(width: 9),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Đã ${r.daysSinceBackup} ngày chưa sao lưu JSON',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w800,
                                            color: AppTheme.accentWarm,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'Nên xuất 1 bản vào Downloads/LifeLog để giữ trọn ảnh Khoảnh khắc & Ghi chú trên máy.',
                                          style: TextStyle(
                                            fontSize: 10.8,
                                            height: 1.35,
                                            color: isDark
                                                ? Colors.grey.shade300
                                                : Colors.grey.shade700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  FilledButton(
                                    onPressed:
                                        _busyBackup ? null : _exportBackup,
                                    style: FilledButton.styleFrom(
                                      backgroundColor: AppTheme.accentWarm,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 7,
                                      ),
                                      minimumSize: Size.zero,
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                    child: const Text(
                                      'Sao lưu',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }
                          final remain = BackupService.kReminderIntervalDays -
                              r.daysSinceBackup;
                          final label = r.lastBackupAt != null
                              ? 'Sao lưu gần nhất: ${AppDateUtils.formatVn(AppDateUtils.toIsoDate(r.lastBackupAt!))}${r.daysSinceBackup == 0 ? ' (Hôm nay)' : ' (${r.daysSinceBackup} ngày trước)'}'
                              : 'Chưa từng xuất sao lưu JSON · Sẽ nhắc nhẹ sau ${remain > 0 ? remain : 1} ngày.';
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? Colors.white.withValues(alpha: 0.04)
                                  : const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  r.lastBackupAt != null
                                      ? Icons.verified_outlined
                                      : Icons.schedule_rounded,
                                  size: 15,
                                  color: r.lastBackupAt != null
                                      ? AppTheme.accentEmerald
                                      : Colors.grey.shade500,
                                ),
                                const SizedBox(width: 7),
                                Expanded(
                                  child: Text(
                                    label,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: isDark
                                          ? Colors.grey.shade300
                                          : Colors.grey.shade700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: () async {
                        await showLocalMediaVaultSheet(
                          context,
                          repo: widget.repo,
                        );
                        await _loadLocalPhotoStats();
                      },
                      icon: const Icon(
                        Icons.perm_media_rounded,
                        size: 17,
                        color: AppTheme.accentTeal,
                      ),
                      label: const Text(
                        'Xem kho Ảnh & Video đã tải lên',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.accentTeal,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        side: BorderSide(
                          color: AppTheme.accentTeal.withValues(alpha: 0.45),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Đóng gói kèm ảnh Khoảnh khắc, Ghi chú & Thư Tương lai',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      subtitle: Text(
                        'File xuất tự động lưu thẳng vào thư mục Downloads/LifeLog/ trên điện thoại (kèm bảng chia sẻ để đẩy lên Google Drive).',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade500,
                        ),
                      ),
                      value: _includePhotosInBackup,
                      activeThumbColor: AppTheme.accentTeal,
                      onChanged: (v) =>
                          setState(() => _includePhotosInBackup = v),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: _busyBackup ? null : _exportBackup,
                            style: FilledButton.styleFrom(
                              backgroundColor: AppTheme.accentTeal,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            icon: _busyBackup
                                ? const SizedBox(
                                    width: 15,
                                    height: 15,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(
                                    Icons.ios_share_rounded,
                                    size: 17,
                                    color: Colors.white,
                                  ),
                            label: const Text(
                              'Xuất sao lưu',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _busyBackup ? null : _importBackup,
                            icon: const Icon(
                              Icons.file_open_rounded,
                              size: 17,
                            ),
                            label: const Text(
                              'Nhập khôi phục',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ---------------------------------------------------------------
              // 4A. VỀ LIFELOG · PHIÊN BẢN & THÔNG TIN ADMIN
              // ---------------------------------------------------------------
              DepthCard(
                accentGlow: AppTheme.aquaSplashDeep,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const LifeLogBrandLogo(size: 42, showShadow: false),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Text(
                                    'LifeLog Mobile',
                                    style: TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(width: 7),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2.5,
                                    ),
                                    decoration: BoxDecoration(
                                      gradient: AppTheme.aquaSplashGradient,
                                      borderRadius: BorderRadius.circular(99),
                                    ),
                                    child: Text(
                                      'v1.5.0',
                                      style: AppTheme.monoStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                widget.appSystemRules.appTagline,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: Colors.grey.shade500,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 11),
                    Text(
                      'LifeLog giúp bạn ghi lại hành trình sống & rèn kỷ luật mỗi ngày — từ việc cần làm lặp tự động, chuỗi thói quen (+1), Ma Trận ưu tiên, Nhật ký 10 cảm xúc & Trình soạn thảo kiểu Word 20+16M màu, Kho Lưu Trữ Cá Nhân (Video, Ghi âm, Ảnh & Tệp gốc HD trên máy), Lịch Âm–Dương, Khoảnh khắc ảnh/video HD, LifeLog Wrapped đến Thư gửi Tương lai và đồng hành cùng bạn bè.',
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.45,
                        color: isDark
                            ? Colors.grey.shade300
                            : const Color(0xFF334155),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Nút Hướng dẫn sử dụng chi tiết từng chức năng
                    FilledButton.icon(
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        showAppGuideSheet(context);
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: AppTheme.aquaSplashDeep,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      icon: const Icon(
                        Icons.menu_book_rounded,
                        size: 18,
                        color: Colors.white,
                      ),
                      label: const Text(
                        'Hướng dẫn sử dụng từng chức năng',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppTheme.darkSubtleSurface
                            : AppTheme.lightSubtleSurface,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: isDark
                              ? AppTheme.darkBorder
                              : AppTheme.lightBorder,
                        ),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.admin_panel_settings_rounded,
                                size: 17,
                                color: AppTheme.aquaSplashDeep,
                              ),
                              const SizedBox(width: 8),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Phát triển & Quản trị (Admin)',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.grey,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      'Võ Văn Lợi',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 16),
                          Row(
                            children: [
                              const Icon(
                                Icons.email_outlined,
                                size: 17,
                                color: AppTheme.cutePinkDeep,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Email liên hệ & hỗ trợ',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.grey,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    SelectableText(
                                      widget.appSystemRules.adminContactEmail,
                                      style: AppTheme.monoStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        color: isDark
                                            ? AppTheme.cutePink
                                            : AppTheme.cutePinkDeep,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: 'Sao chép email Admin',
                                visualDensity: VisualDensity.compact,
                                onPressed: () {
                                  final email =
                                      widget.appSystemRules.adminContactEmail;
                                  Clipboard.setData(
                                    ClipboardData(
                                      text: email,
                                    ),
                                  );
                                  _toast(
                                    'Đã sao chép email $email',
                                    color: AppTheme.aquaSplashDeep,
                                  );
                                },
                                icon: const Icon(
                                  Icons.copy_rounded,
                                  size: 16,
                                  color: AppTheme.cutePinkDeep,
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 16),
                          Row(
                            children: [
                              const Icon(
                                Icons.link_rounded,
                                size: 17,
                                color: AppTheme.primaryDeep,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Trang dự án & bản cập nhật (GitHub)',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.grey,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    SelectableText(
                                      'https://github.com/voloi04/lifelog_app',
                                      style: AppTheme.monoStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: isDark
                                            ? AppTheme.babyBlueMid
                                            : AppTheme.primaryDeep,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: 'Sao chép link GitHub',
                                visualDensity: VisualDensity.compact,
                                onPressed: () {
                                  Clipboard.setData(
                                    const ClipboardData(
                                      text:
                                          'https://github.com/voloi04/lifelog_app',
                                    ),
                                  );
                                  _toast(
                                    'Đã sao chép link GitHub LifeLog',
                                    color: AppTheme.primaryDeep,
                                  );
                                },
                                icon: const Icon(
                                  Icons.copy_rounded,
                                  size: 16,
                                  color: AppTheme.primaryDeep,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // ---------------------------------------------------------------
              // 4B. ĐẶT LẠI DỮ LIỆU (BẮT ĐẦU LẠI TỪ ĐẦU)
              // ---------------------------------------------------------------
              OutlinedButton.icon(
                onPressed: _busyBackup ? null : _confirmAndResetAllData,
                icon: const Icon(
                  Icons.restart_alt_rounded,
                  size: 19,
                  color: AppTheme.accentWarm,
                ),
                label: const Text(
                  'Đặt lại toàn bộ dữ liệu (Bắt đầu lại từ đầu)',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppTheme.accentWarm,
                    fontSize: 13.5,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  side: BorderSide(
                    color: AppTheme.accentWarm.withValues(alpha: 0.45),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // ---------------------------------------------------------------
              // 5. ĐĂNG XUẤT
              // ---------------------------------------------------------------
              BouncyTap(
                onTap: () async {
                  Navigator.pop(context);
                  await AuthService.instance.signOut();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: AppTheme.accentCoral.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: AppTheme.accentCoral.withValues(alpha: 0.30),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.logout_rounded,
                        color: AppTheme.accentCoral,
                        size: 19,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Đăng xuất tài khoản',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppTheme.accentCoral,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
