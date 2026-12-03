import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../services/app_lock_service.dart';
import '../services/auth_service.dart';
import '../services/device_bridge_service.dart';
import 'premium_ui.dart';

/// Màn chắn Khóa bảo mật bằng **Mã PIN 4 số** & **Vân tay / Sinh trắc học** khi mở App / vào tài khoản.
/// - Tự động kiểm tra cấu hình `AppLockService` theo `uid` hiện tại.
/// - Nếu đã bật khóa PIN: hiển thị bàn phím số 4 chữ số gọn đẹp (tự xác thực ngay khi nhập đủ 4 số).
/// - Nếu bật mở khóa bằng vân tay: tự động gọi hộp thoại vân tay Android ngay khi mở app hoặc bấm nút vân tay.
/// - Nếu bật "Khóa lại khi rời app sang nền", tự khóa lại khi quay về sau > 5 giây.
class AppLockGate extends StatefulWidget {
  const AppLockGate({
    super.key,
    required this.uid,
    required this.displayName,
    this.email,
    required this.child,
    this.onSignOut,
    this.canAuthenticateBiometrics,
    this.authenticateBiometrics,
  });

  final String uid;
  final String displayName;
  final String? email;
  final Widget child;
  final Future<void> Function()? onSignOut;
  final Future<bool> Function()? canAuthenticateBiometrics;
  final Future<bool> Function()? authenticateBiometrics;

  @override
  State<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends State<AppLockGate> with WidgetsBindingObserver {
  final FocusNode _keyboardFocus = FocusNode();
  bool _checking = true;
  bool _locked = false;
  bool _verifying = false;
  bool _biometricReady = false;
  bool _promptingBiometric = false;
  String _pin = '';
  String? _error;
  DateTime? _pausedAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkInitialLock();
  }

  @override
  void didUpdateWidget(covariant AppLockGate oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.uid != widget.uid) {
      _pin = '';
      _error = null;
      _checkInitialLock();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _keyboardFocus.dispose();
    super.dispose();
  }

  Future<bool> _checkBioReady() async {
    final bioPref = await AppLockService.instance.isBiometricEnabled(widget.uid);
    if (!bioPref) return false;
    final canFn = widget.canAuthenticateBiometrics ??
        DeviceBridgeService.instance.canAuthenticateBiometrics;
    return canFn();
  }

  Future<void> _checkInitialLock() async {
    setState(() => _checking = true);
    final enabled = await AppLockService.instance.isEnabled(widget.uid);
    final bioReady = enabled ? await _checkBioReady() : false;
    if (!mounted) return;
    setState(() {
      _checking = false;
      _locked = enabled;
      _biometricReady = bioReady;
      _pin = '';
      _error = null;
    });
    if (enabled && bioReady) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _locked) _tryBiometricUnlock();
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      if (!_promptingBiometric) {
        _pausedAt = DateTime.now();
      }
    } else if (state == AppLifecycleState.resumed) {
      final pausedAt = _pausedAt;
      _pausedAt = null;
      if (!_promptingBiometric &&
          pausedAt != null &&
          DateTime.now().difference(pausedAt) >= const Duration(seconds: 5)) {
        _lockIfResumeEnabled();
      }
    }
  }

  Future<void> _lockIfResumeEnabled() async {
    final enabled = await AppLockService.instance.isEnabled(widget.uid);
    if (!enabled) return;
    final lockOnResume = await AppLockService.instance.isLockOnResume(widget.uid);
    if (!lockOnResume || !mounted || _locked) return;
    final bioReady = await _checkBioReady();
    if (!mounted) return;
    setState(() {
      _locked = true;
      _biometricReady = bioReady;
      _pin = '';
      _error = null;
    });
    if (bioReady) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _locked) _tryBiometricUnlock();
      });
    }
  }

  Future<void> _tryBiometricUnlock() async {
    if (_promptingBiometric || !_locked) return;
    setState(() {
      _promptingBiometric = true;
      _error = null;
    });
    try {
      final authFn = widget.authenticateBiometrics ??
          () => DeviceBridgeService.instance.authenticateBiometrics(
                title: 'Mở khóa LifeLog',
                subtitle: 'Xác thực vân tay để vào tài khoản ${widget.displayName}',
                negativeButton: 'Dùng mã PIN',
              );
      final ok = await authFn();
      if (!mounted) return;
      if (ok) {
        HapticFeedback.mediumImpact();
        setState(() {
          _locked = false;
          _pin = '';
          _error = null;
        });
      }
    } finally {
      if (mounted) {
        setState(() => _promptingBiometric = false);
      }
    }
  }

  void _onDigitTap(String digit) {
    if (_verifying || _pin.length >= AppLockService.pinLength) return;
    HapticFeedback.selectionClick();
    final next = '$_pin$digit';
    setState(() {
      _pin = next;
      _error = null;
    });
    if (next.length == AppLockService.pinLength) {
      _verifyPin(next);
    }
  }

  void _onBackspace() {
    if (_verifying || _pin.isEmpty) return;
    HapticFeedback.selectionClick();
    setState(() {
      _pin = _pin.substring(0, _pin.length - 1);
      _error = null;
    });
  }

  Future<void> _verifyPin(String candidate) async {
    setState(() => _verifying = true);
    final ok = await AppLockService.instance.verifyPin(widget.uid, candidate);
    if (!mounted) return;
    if (ok) {
      HapticFeedback.mediumImpact();
      setState(() {
        _verifying = false;
        _locked = false;
        _pin = '';
        _error = null;
      });
    } else {
      HapticFeedback.heavyImpact();
      setState(() {
        _verifying = false;
        _pin = '';
        _error = 'Mã PIN không đúng. Vui lòng nhập lại.';
      });
    }
  }

  void _handleKeyEvent(KeyEvent event) {
    if (event is! KeyDownEvent) return;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.backspace) {
      _onBackspace();
      return;
    }
    final char = event.character;
    if (char != null && char.length == 1 && RegExp(r'^\d$').hasMatch(char)) {
      _onDigitTap(char);
    }
  }

  Future<void> _confirmForgotLockSignOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Quên mã PIN khóa app?',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        content: const Text(
          'Để bảo vệ dữ liệu của bạn, LifeLog sẽ đăng xuất tài khoản và xóa mã PIN trên thiết bị này. Sau đó bạn chỉ cần đăng nhập lại bằng tài khoản chính để vào lại ứng dụng.',
          style: TextStyle(fontSize: 13.5, height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: AppTheme.accentCoral),
            child: const Text(
              'Đăng xuất & đặt lại',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await AppLockService.instance.resetForUid(widget.uid);
      if (widget.onSignOut != null) {
        await widget.onSignOut!();
      } else {
        await AuthService.instance.signOut();
      }
    }
  }

  Widget _buildPinDot(int index, bool isDark) {
    final filled = index < _pin.length;
    final hasError = _error != null && _pin.isEmpty;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOutBack,
      width: filled ? 18 : 16,
      height: filled ? 18 : 16,
      margin: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: filled
            ? AppTheme.primaryDeep
            : (hasError
                ? AppTheme.accentCoral.withValues(alpha: 0.16)
                : (isDark
                    ? Colors.white.withValues(alpha: 0.08)
                    : const Color(0xFFE2EFF7))),
        border: Border.all(
          color: hasError
              ? AppTheme.accentCoral
              : (filled
                  ? AppTheme.primaryDeep
                  : AppTheme.primaryBrand.withValues(alpha: 0.55)),
          width: 2,
        ),
      ),
    );
  }

  Widget _buildKeypadButton({
    required Widget child,
    required VoidCallback? onTap,
    required bool isDark,
    Key? buttonKey,
    bool accent = false,
  }) {
    return SizedBox(
      width: 72,
      height: 72,
      child: Material(
        color: accent
            ? AppTheme.primaryBrand.withValues(alpha: isDark ? 0.22 : 0.13)
            : (isDark
                ? Colors.white.withValues(alpha: 0.06)
                : Colors.white.withValues(alpha: 0.85)),
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: buttonKey,
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: accent
                    ? AppTheme.primaryBrand.withValues(alpha: 0.45)
                    : (isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
              ),
            ),
            alignment: Alignment.center,
            child: child,
          ),
        ),
      ),
    );
  }

  Widget _buildDigitKey(String digit, bool isDark) {
    return _buildKeypadButton(
      buttonKey: ValueKey('pin_key_$digit'),
      isDark: isDark,
      onTap: _verifying ? null : () => _onDigitTap(digit),
      child: Text(
        digit,
        style: AppTheme.monoStyle(
          fontSize: 24,
          fontWeight: FontWeight.w800,
          color: isDark ? Colors.white : const Color(0xFF0F172A),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (_checking) {
      return Scaffold(
        body: Stack(
          children: [
            Positioned.fill(child: AnimatedAuroraBackdrop(isDark: isDark)),
            const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  LifeLogBrandLogo(size: 64),
                  SizedBox(height: 16),
                  CircularProgressIndicator(strokeWidth: 2.5),
                ],
              ),
            ),
          ],
        ),
      );
    }

    if (!_locked) {
      return widget.child;
    }

    return KeyboardListener(
      focusNode: _keyboardFocus,
      autofocus: true,
      onKeyEvent: _handleKeyEvent,
      child: Scaffold(
        body: Stack(
          children: [
            Positioned.fill(child: AnimatedAuroraBackdrop(isDark: isDark)),
            SafeArea(
              child: Center(
                // unslop-anything-ignore unvirtualized-list (bàn phím PIN 4 số cố định 3 hàng)
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 16,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 380),
                    child: DepthCard(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 18),
                      accentGlow: AppTheme.primaryBrand,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const LifeLogBrandLogo(size: 58),
                          const SizedBox(height: 12),
                          const Text(
                            'Nhập mã PIN 4 số',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.email != null && widget.email!.isNotEmpty
                                ? '${widget.displayName} · ${widget.email}'
                                : widget.displayName,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark
                                  ? Colors.grey.shade400
                                  : Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 20),

                          // 4 chấm mã PIN
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(
                              AppLockService.pinLength,
                              (i) => _buildPinDot(i, isDark),
                            ),
                          ),
                          const SizedBox(height: 12),

                          SizedBox(
                            height: 22,
                            child: _verifying
                                ? const Center(
                                    child: SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    ),
                                  )
                                : _error != null
                                    ? Text(
                                        _error!,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: AppTheme.accentCoral,
                                        ),
                                      )
                                    : Text(
                                        _biometricReady
                                            ? 'Nhập PIN hoặc chạm vân tay để mở khóa'
                                            : 'Nhập 4 chữ số để mở khóa LifeLog',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          color: Colors.grey.shade500,
                                        ),
                                      ),
                          ),
                          const SizedBox(height: 16),

                          // Bàn phím số 3x4
                          for (final row in const [
                            ['1', '2', '3'],
                            ['4', '5', '6'],
                            ['7', '8', '9'],
                          ]) ...[
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                for (final d in row) _buildDigitKey(d, isDark),
                              ],
                            ),
                            const SizedBox(height: 12),
                          ],
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              if (_biometricReady)
                                _buildKeypadButton(
                                  buttonKey: const ValueKey('pin_key_biometric'),
                                  isDark: isDark,
                                  accent: true,
                                  onTap: _promptingBiometric
                                      ? null
                                      : _tryBiometricUnlock,
                                  child: const Icon(
                                    Icons.fingerprint_rounded,
                                    size: 32,
                                    color: AppTheme.primaryDeep,
                                  ),
                                )
                              else
                                const SizedBox(width: 72, height: 72),
                              _buildDigitKey('0', isDark),
                              _buildKeypadButton(
                                buttonKey: const ValueKey('pin_key_backspace'),
                                isDark: isDark,
                                onTap: _pin.isEmpty ? null : _onBackspace,
                                child: Icon(
                                  Icons.backspace_outlined,
                                  size: 24,
                                  color: _pin.isEmpty
                                      ? Colors.grey.shade400
                                      : (isDark
                                          ? Colors.white
                                          : const Color(0xFF0F172A)),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          TextButton(
                            onPressed: _confirmForgotLockSignOut,
                            child: Text(
                              'Quên mã PIN? Đăng xuất',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Colors.grey.shade500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
