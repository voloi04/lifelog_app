import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../services/auth_service.dart';
import '../../widgets/cute_date_time_picker.dart';
import '../../widgets/premium_ui.dart';

/// Màn hình Đăng nhập / Đăng ký tông Baby Blue hiện đại:
/// - Đăng nhập bằng Username & Mật khẩu (vẫn hỗ trợ nhập Email trực tiếp cho tài khoản cũ)
/// - Đăng ký gồm Tên hiển thị + Username + Email + Mật khẩu
/// - Quên mật khẩu & Đăng nhập nhanh bằng Google Sign-In v7
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _usernameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  late final AnimationController _floatCtrl;

  bool _isRegister = false;
  bool _obscurePassword = true;
  bool _busy = false;
  DateTime? _birthDate;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _floatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _floatCtrl.dispose();
    _nameCtrl.dispose();
    _usernameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickBirthDate() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final now = DateTime.now();
    final picked = await showCuteDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(now.year - 20, 1, 1),
      firstDate: DateTime(1920, 1, 1),
      lastDate: DateTime(now.year, now.month, now.day),
      helpText: 'Chọn ngày tháng năm sinh của bạn',
    );
    if (picked != null && mounted) {
      setState(() {
        _birthDate = picked;
        _errorText = null;
      });
    }
  }

  Future<void> _submitAuth() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_isRegister && _birthDate == null) {
      setState(
        () => _errorText = 'Vui lòng chọn ngày tháng năm sinh của bạn.',
      );
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    HapticFeedback.lightImpact();
    setState(() {
      _busy = true;
      _errorText = null;
    });

    try {
      if (_isRegister) {
        await AuthService.instance.registerWithUsername(
          displayName: _nameCtrl.text,
          username: _usernameCtrl.text,
          email: _emailCtrl.text,
          password: _passwordCtrl.text,
          birthDate: AppDateUtils.toIsoDate(_birthDate!),
        );
      } else {
        await AuthService.instance.signInWithUsername(
          identifier: _usernameCtrl.text,
          password: _passwordCtrl.text,
        );
      }
    } on AuthFailure catch (e) {
      if (mounted) setState(() => _errorText = e.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => _errorText =
              'Không thể kết nối máy chủ xác thực. Vui lòng thử lại.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _submitGoogle() async {
    FocusManager.instance.primaryFocus?.unfocus();
    HapticFeedback.lightImpact();
    setState(() {
      _busy = true;
      _errorText = null;
    });
    try {
      await AuthService.instance.signInWithGoogle();
    } on AuthFailure catch (e) {
      if (mounted) setState(() => _errorText = e.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => _errorText =
              'Đăng nhập Google chưa thành công. Hãy kiểm tra lại SHA-1 trên Firebase.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _showForgotPasswordDialog() async {
    final resetCtrl = TextEditingController(
      text: _emailCtrl.text.trim().isNotEmpty
          ? _emailCtrl.text.trim()
          : _usernameCtrl.text.trim(),
    );
    String? dialogError;
    bool sending = false;

    final sentEmail = await showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
          title: const Row(
            children: [
              Icon(Icons.lock_reset_rounded, color: AppTheme.primaryDeep),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Quên mật khẩu',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Nhập Username hoặc Email đã đăng ký. Chỉ tài khoản đã xác thực email mới có thể nhận liên kết đặt lại mật khẩu.',
                style: TextStyle(fontSize: 13, height: 1.45),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: resetCtrl,
                maxLength: 120,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  hintText: 'username hoặc email@example.com',
                  prefixIcon: Icon(Icons.alternate_email_rounded),
                  counterText: '',
                ),
              ),
              if (dialogError != null) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.accentCoral.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppTheme.accentCoral.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Text(
                    dialogError!,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.accentCoral,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: sending ? null : () => Navigator.pop(ctx),
              child: const Text('Đóng'),
            ),
            FilledButton(
              onPressed: sending
                  ? null
                  : () async {
                      final raw = resetCtrl.text.trim();
                      if (raw.isEmpty) {
                        setDialogState(
                          () => dialogError =
                              'Vui lòng nhập Username hoặc Email đã đăng ký.',
                        );
                        return;
                      }
                      setDialogState(() {
                        sending = true;
                        dialogError = null;
                      });
                      try {
                        final email =
                            await AuthService.instance.sendPasswordReset(raw);
                        if (ctx.mounted) Navigator.pop(ctx, email);
                      } on AuthFailure catch (e) {
                        if (ctx.mounted) {
                          setDialogState(() => dialogError = e.message);
                        }
                      } finally {
                        if (ctx.mounted) {
                          setDialogState(() => sending = false);
                        }
                      }
                    },
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.primaryDeep,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                sending ? 'Đang kiểm tra...' : 'Gửi thư đặt lại',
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
    resetCtrl.dispose();

    if (sentEmail != null && mounted) {
      XpCelebrationOverlay.show(
        context,
        message: 'Đã gửi liên kết đặt lại mật khẩu tới $sentEmail!',
        accent: AppTheme.accentEmerald,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: AnimatedAuroraBackdrop(
              isDark: isDark,
              intensity: 1.15,
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      StaggeredFadeSlide(
                        index: 0,
                        child: Column(
                          children: [
                            AnimatedBuilder(
                              animation: _floatCtrl,
                              builder: (context, child) {
                                final dy =
                                    math.sin(_floatCtrl.value * math.pi) * -4.5;
                                return Transform.translate(
                                  offset: Offset(0, dy),
                                  child: child,
                                );
                              },
                              child: const LifeLogBrandLogo(size: 74),
                            ),
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppTheme.primaryBrand
                                        .withValues(alpha: 0.20)
                                    : AppTheme.babyBlueSoft,
                                borderRadius: BorderRadius.circular(99),
                                border: Border.all(
                                  color: AppTheme.primaryBrand
                                      .withValues(alpha: 0.30),
                                ),
                              ),
                              child: Text(
                                'PERSONAL LIFE OS • DAILY JOURNAL',
                                style: AppTheme.monoStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.7,
                                  color: isDark
                                      ? AppTheme.babyBlueMid
                                      : AppTheme.primaryDeep,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'LifeLog',
                              textAlign: TextAlign.center,
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.8,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Kiến tạo kỷ luật & phát triển bản thân mỗi ngày',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: isDark
                                    ? Colors.grey.shade400
                                    : Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      StaggeredFadeSlide(
                        index: 1,
                        child: DepthCard(
                          padding: const EdgeInsets.all(22),
                          borderRadius: 28,
                          accentGlow: AppTheme.primaryBrand,
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _SlidingAuthTabSwitcher(
                                  isRegister: _isRegister,
                                  isDark: isDark,
                                  onChanged: (register) {
                                    HapticFeedback.selectionClick();
                                    setState(() {
                                      _isRegister = register;
                                      _errorText = null;
                                    });
                                  },
                                ),
                                const SizedBox(height: 20),

                                // Tên hiển thị (chỉ hiện khi Đăng ký)
                                AnimatedSize(
                                  duration: const Duration(milliseconds: 240),
                                  curve: Curves.easeOutCubic,
                                  child: _isRegister
                                      ? Padding(
                                          padding:
                                              const EdgeInsets.only(bottom: 12),
                                          child: TextFormField(
                                            controller: _nameCtrl,
                                            maxLength: 50,
                                            textInputAction:
                                                TextInputAction.next,
                                            decoration: const InputDecoration(
                                              labelText: 'Tên hiển thị',
                                              hintText: 'VD: Minh Anh',
                                              prefixIcon: Icon(
                                                Icons.person_outline_rounded,
                                              ),
                                              counterText: '',
                                            ),
                                            validator: (v) {
                                              if (!_isRegister) return null;
                                              if (v == null ||
                                                  v.trim().isEmpty) {
                                                return 'Vui lòng nhập tên hiển thị của bạn';
                                              }
                                              return null;
                                            },
                                          ),
                                        )
                                      : const SizedBox.shrink(),
                                ),

                                // Username (dùng cho cả Đăng nhập & Đăng ký)
                                TextFormField(
                                  controller: _usernameCtrl,
                                  maxLength: _isRegister ? 30 : 120,
                                  textInputAction: TextInputAction.next,
                                  autocorrect: false,
                                  decoration: InputDecoration(
                                    labelText: _isRegister
                                        ? 'Username'
                                        : 'Username',
                                    hintText: _isRegister
                                        ? 'vd: minhanh.09 (3-30 ký tự)'
                                        : 'Nhập username (hoặc email)',
                                    prefixIcon: const Icon(
                                      Icons.alternate_email_rounded,
                                    ),
                                    counterText: '',
                                  ),
                                  validator: (v) {
                                    final text = (v ?? '').trim();
                                    if (_isRegister) {
                                      return AuthService.validateUsername(text);
                                    }
                                    if (text.isEmpty) {
                                      return 'Vui lòng nhập username';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 12),

                                // Ngày tháng năm sinh & Email (chỉ hiện khi Đăng ký)
                                AnimatedSize(
                                  duration: const Duration(milliseconds: 240),
                                  curve: Curves.easeOutCubic,
                                  child: _isRegister
                                      ? Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          children: [
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                bottom: 12,
                                              ),
                                              child: InkWell(
                                                onTap: _busy
                                                    ? null
                                                    : _pickBirthDate,
                                                borderRadius:
                                                    BorderRadius.circular(16),
                                                child: InputDecorator(
                                                  decoration:
                                                      const InputDecoration(
                                                    labelText:
                                                        'Ngày tháng năm sinh *',
                                                    prefixIcon: Icon(
                                                      Icons.cake_outlined,
                                                    ),
                                                    suffixIcon: Icon(
                                                      Icons
                                                          .calendar_today_rounded,
                                                      size: 18,
                                                    ),
                                                  ),
                                                  child: Text(
                                                    _birthDate != null
                                                        ? AppDateUtils.formatVn(
                                                            AppDateUtils
                                                                .toIsoDate(
                                                              _birthDate!,
                                                            ),
                                                          )
                                                        : 'Chạm để chọn ngày sinh',
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      fontWeight:
                                                          _birthDate != null
                                                              ? FontWeight.w700
                                                              : FontWeight.w500,
                                                      color: _birthDate != null
                                                          ? null
                                                          : Colors
                                                              .grey.shade500,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                bottom: 12,
                                              ),
                                              child: TextFormField(
                                                controller: _emailCtrl,
                                                maxLength: 120,
                                                keyboardType:
                                                    TextInputType.emailAddress,
                                                textInputAction:
                                                    TextInputAction.next,
                                                decoration:
                                                    const InputDecoration(
                                                  labelText:
                                                      'Email (xác thực & khôi phục MK)',
                                                  hintText: 'email@example.com',
                                                  prefixIcon: Icon(
                                                    Icons.email_outlined,
                                                  ),
                                                  counterText: '',
                                                ),
                                                validator: (v) {
                                                  if (!_isRegister) return null;
                                                  final text = (v ?? '').trim();
                                                  if (text.isEmpty ||
                                                      !text.contains('@')) {
                                                    return 'Vui lòng nhập email hợp lệ';
                                                  }
                                                  return null;
                                                },
                                              ),
                                            ),
                                          ],
                                        )
                                      : const SizedBox.shrink(),
                                ),

                                // Mật khẩu
                                TextFormField(
                                  controller: _passwordCtrl,
                                  maxLength: 64,
                                  obscureText: _obscurePassword,
                                  textInputAction: TextInputAction.done,
                                  onFieldSubmitted: (_) => _submitAuth(),
                                  decoration: InputDecoration(
                                    labelText: 'Mật khẩu',
                                    prefixIcon:
                                        const Icon(Icons.lock_outline_rounded),
                                    counterText: '',
                                    suffixIcon: IconButton(
                                      onPressed: () => setState(
                                        () => _obscurePassword =
                                            !_obscurePassword,
                                      ),
                                      icon: Icon(
                                        _obscurePassword
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined,
                                      ),
                                    ),
                                  ),
                                  validator: (v) {
                                    if (v == null || v.length < 6) {
                                      return 'Mật khẩu cần tối thiểu 6 ký tự';
                                    }
                                    return null;
                                  },
                                ),

                                if (!_isRegister)
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: TextButton(
                                      onPressed: _busy
                                          ? null
                                          : _showForgotPasswordDialog,
                                      child: const Text(
                                        'Quên mật khẩu?',
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  )
                                else
                                  const SizedBox(height: 16),

                                AnimatedSize(
                                  duration: const Duration(milliseconds: 200),
                                  child: _errorText == null
                                      ? const SizedBox.shrink()
                                      : Padding(
                                          padding:
                                              const EdgeInsets.only(bottom: 14),
                                          child: Container(
                                            padding: const EdgeInsets.all(12),
                                            decoration: BoxDecoration(
                                              color: AppTheme.accentCoral
                                                  .withValues(alpha: 0.1),
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                              border: Border.all(
                                                color: AppTheme.accentCoral
                                                    .withValues(alpha: 0.35),
                                              ),
                                            ),
                                            child: Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                const Icon(
                                                  Icons.error_outline_rounded,
                                                  size: 18,
                                                  color: AppTheme.accentCoral,
                                                ),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: Text(
                                                    _errorText!,
                                                    style: const TextStyle(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color:
                                                          AppTheme.accentCoral,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                ),

                                BouncyTap(
                                  onTap: _busy ? null : _submitAuth,
                                  child: Container(
                                    height: 52,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(16),
                                      gradient: _busy
                                          ? null
                                          : AppTheme.brandButtonGradient,
                                      color: _busy
                                          ? Colors.grey.shade400
                                          : null,
                                      boxShadow: _busy
                                          ? null
                                          : [
                                              BoxShadow(
                                                color: AppTheme.primaryBrand
                                                    .withValues(alpha: 0.30),
                                                blurRadius: 16,
                                                offset: const Offset(0, 6),
                                              ),
                                            ],
                                    ),
                                    alignment: Alignment.center,
                                    child: _busy
                                        ? const SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2.3,
                                              color: Colors.white,
                                            ),
                                          )
                                        : Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                _isRegister
                                                    ? 'Tạo tài khoản LifeLog'
                                                    : 'Đăng nhập ngay',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w800,
                                                  fontSize: 14.5,
                                                  color: Colors.white,
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              const Icon(
                                                Icons.arrow_forward_rounded,
                                                size: 18,
                                                color: Colors.white,
                                              ),
                                            ],
                                          ),
                                  ),
                                ),

                                const SizedBox(height: 18),
                                Row(
                                  children: [
                                    const Expanded(child: Divider()),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12),
                                      child: Text(
                                        'hoặc tiếp tục với',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.grey.shade500,
                                        ),
                                      ),
                                    ),
                                    const Expanded(child: Divider()),
                                  ],
                                ),
                                const SizedBox(height: 16),

                                BouncyTap(
                                  onTap: _busy ? null : _submitGoogle,
                                  child: Container(
                                    height: 50,
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? AppTheme.darkSubtleSurface
                                          : Colors.white,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: isDark
                                            ? AppTheme.darkBorder
                                            : AppTheme.lightBorder,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CustomPaint(
                                            painter: _GoogleLogoPainter(),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Text(
                                          'Đăng nhập bằng Google',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 14,
                                            color: isDark
                                                ? Colors.white
                                                : const Color(0xFF18181B),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      StaggeredFadeSlide(
                        index: 2,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.verified_user_rounded,
                              size: 15,
                              color: AppTheme.accentEmerald,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                'Bảo mật cô lập dữ liệu riêng tư theo tài khoản Firebase',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SlidingAuthTabSwitcher extends StatelessWidget {
  const _SlidingAuthTabSwitcher({
    required this.isRegister,
    required this.isDark,
    required this.onChanged,
  });

  final bool isRegister;
  final bool isDark;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 46,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkSubtleSurface : AppTheme.lightSubtleSurface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
        ),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            alignment:
                isRegister ? Alignment.centerRight : Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              heightFactor: 1.0,
              child: Container(
                decoration: BoxDecoration(
                  color: isDark ? AppTheme.darkCardSurface : Colors.white,
                  borderRadius: BorderRadius.circular(11),
                  boxShadow: [
                    BoxShadow(
                      color:
                          Colors.black.withValues(alpha: isDark ? 0.35 : 0.06),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(false),
                  child: Center(
                    child: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 200),
                      style: TextStyle(
                        fontFamily: AppTheme.sansFontFamily,
                        fontSize: 13,
                        fontWeight:
                            !isRegister ? FontWeight.w800 : FontWeight.w600,
                        color: !isRegister
                            ? (isDark
                                ? Colors.white
                                : AppTheme.primaryDeep)
                            : Colors.grey.shade500,
                      ),
                      child: const Text('Đăng nhập'),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(true),
                  child: Center(
                    child: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 200),
                      style: TextStyle(
                        fontFamily: AppTheme.sansFontFamily,
                        fontSize: 13,
                        fontWeight:
                            isRegister ? FontWeight.w800 : FontWeight.w600,
                        color: isRegister
                            ? (isDark
                                ? Colors.white
                                : AppTheme.primaryDeep)
                            : Colors.grey.shade500,
                      ),
                      child: const Text('Đăng ký'),
                    ),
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

/// Vẽ biểu tượng chữ G 4 màu chuẩn Google sắc nét vector 100% offline.
class _GoogleLogoPainter extends CustomPainter {
  const _GoogleLogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.20;
    final rect = Rect.fromLTWH(
      stroke / 2,
      stroke / 2,
      size.width - stroke,
      size.height - stroke,
    );

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;

    paint.color = const Color(0xFFEA4335);
    canvas.drawArc(rect, -2.35, 1.55, false, paint);

    paint.color = const Color(0xFFFBBC05);
    canvas.drawArc(rect, 2.35, 1.58, false, paint);

    paint.color = const Color(0xFF34A853);
    canvas.drawArc(rect, 0.75, 1.62, false, paint);

    paint.color = const Color(0xFF4285F4);
    canvas.drawArc(rect, -0.12, 0.90, false, paint);

    final barPaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.50,
          size.height * 0.41,
          size.width * 0.48,
          stroke * 0.95,
        ),
        const Radius.circular(1.5),
      ),
      barPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
