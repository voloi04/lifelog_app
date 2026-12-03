import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart' show WidgetsBinding;
import 'package:shared_preferences/shared_preferences.dart';

/// Dịch vụ Âm thanh phản hồi nhẹ nhàng & Rung Haptic đúng nhịp (có thể bật/tắt trong Cài đặt).
/// - Android: tổng hợp trực tiếp tiếng *ting*, *bụp (+1)*, *chuông êm* và *lên cấp* qua AudioTrack,
///   tự im khi máy đang ở chế độ Im lặng hoàn toàn.
/// - Web / Nền tảng khác: dùng phản hồi nhẹ an toàn.
class SoundFeedbackService {
  SoundFeedbackService._();
  static final SoundFeedbackService instance = SoundFeedbackService._();

  static const String _prefKey = 'lifelog_sound_feedback_enabled_v1';
  static const MethodChannel _channel = MethodChannel('lifelog/device_bridge');

  bool _loaded = false;
  bool _enabled = true;

  bool get isEnabled => _enabled;

  Future<void> init() async {
    if (_loaded) return;
    _loaded = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      _enabled = prefs.getBool(_prefKey) ?? true;
    } catch (_) {}
  }

  Future<void> setEnabled(bool enabled) async {
    _enabled = enabled;
    _loaded = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefKey, enabled);
    } catch (_) {}
  }

  Future<void> _playNative(String kind) async {
    if (WidgetsBinding.instance.runtimeType.toString().contains('Test')) {
      return;
    }
    if (!_loaded) await init();
    if (!_enabled) return;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      try {
        await _channel.invokeMethod<bool>('playFeedbackSound', {'kind': kind});
        return;
      } catch (_) {}
    }
    try {
      await SystemSound.play(SystemSoundType.click);
    } catch (_) {}
  }

  /// Tiếng "ting!" trong trẻo khi tick hoàn thành Việc / Mục tiêu.
  Future<void> playTing() async {
    HapticFeedback.lightImpact();
    await _playNative('ting');
  }

  /// Tiếng "bụp!" vui tai khi bấm +1 Hoạt động.
  Future<void> playPop() async {
    HapticFeedback.selectionClick();
    await _playNative('pop');
  }

  /// Chuông ấm áp khi lưu Nhật ký / Nghi thức đầu-cuối ngày.
  Future<void> playChime() async {
    HapticFeedback.lightImpact();
    await _playNative('chime');
  }

  /// Hợp âm vui tươi khi Lên Cấp bậc mới hoặc chạm mốc Streak!
  Future<void> playLevelUp() async {
    HapticFeedback.mediumImpact();
    await _playNative('levelUp');
  }
}
