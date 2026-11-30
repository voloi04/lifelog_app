import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/theme_controller.dart';
import '../../core/theme/wallpaper_controller.dart';
import '../../models/gamification_model.dart';
import '../../services/auth_service.dart';
import '../../services/backup_service.dart';
import '../../services/lifelog_repository.dart';
import '../../services/local_media_store.dart';
import '../../widgets/premium_ui.dart';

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
  });

  final User user;
  final LifeLogRepository repo;
  final GamificationSummary gamification;
  final bool isAdmin;
  final ThemeController themeController;
  final WallpaperController? wallpaperController;
  final String? initialUsername;
  final Uint8List? initialAvatarBytes;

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
  int _usernameCooldownDays = 0;
  bool _includePhotosInBackup = true;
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
    _loadUsernameCooldown();
    _silentRefreshVerification();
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
    final photoUrl = widget.user.photoURL;
    if (photoUrl != null && photoUrl.isNotEmpty) {
      return NetworkImage(photoUrl);
    }
    return null;
  }

  Future<void> _loadLocalPhotoStats() async {
    final stats = await widget.repo.getLocalMomentsMediaStats();
    if (mounted) setState(() => _localPhotoStats = stats);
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
      final file = await ImagePicker().pickImage(
        source: source,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (bytes.isEmpty) return;
      await widget.repo.updateAvatarBytes(bytes);
      if (mounted) {
        setState(() => _avatarBytes = bytes);
        _toast('Đã cập nhật ảnh đại diện mới!', color: AppTheme.accentEmerald);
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
      _toast(
        'Đã xuất ${summary.docCount} mục${summary.photoCount > 0 ? ' + ${summary.photoCount} ảnh HD' : ''} (${summary.formattedSize})',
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
          ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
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
                                child: CircleAvatar(
                                  radius: 34,
                                  backgroundColor: isDark
                                      ? AppTheme.darkSubtleSurface
                                      : Colors.white,
                                  backgroundImage: avatarProvider,
                                  child: avatarProvider == null
                                      ? Text(
                                          _displayName[0].toUpperCase(),
                                          style: const TextStyle(
                                            fontSize: 24,
                                            fontWeight: FontWeight.w800,
                                            color: AppTheme.primaryDeep,
                                          ),
                                        )
                                      : null,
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
                          child: Text(
                            '🔥 ${widget.gamification.currentStreak} ngày · ${widget.gamification.totalXp} XP',
                            style: AppTheme.monoStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.accentWarm,
                            ),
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
                            color: (_emailVerified
                                    ? AppTheme.accentEmerald
                                    : AppTheme.accentWarm)
                                .withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(12),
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
                        return SwitchListTile(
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
                        );
                      },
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
                                'Ảnh Local & Sao lưu Dữ liệu',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                _localPhotoStats == null
                                    ? 'Ảnh Khoảnh khắc lưu 100% HD gốc trên máy'
                                    : '${_localPhotoStats!.fileCount} ảnh gốc HD · ${_localPhotoStats!.formattedSize} trên máy',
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
                    const SizedBox(height: 10),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Đóng gói kèm ảnh Khoảnh khắc HD khi xuất',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      subtitle: Text(
                        'Giúp lưu trọn cả văn bản lẫn ảnh gốc lên Google Drive / máy tính để khôi phục sang máy mới.',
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
        ],
      ),
    );
  }
}
