import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

/// Dịch vụ quản lý Khóa bảo mật bằng **Mã PIN 4 số** & **Vân tay / Sinh trắc học**
/// khi mở App / vào tài khoản (bật/tắt độc lập theo từng tài khoản).
/// Mã PIN được băm SHA-256 kèm salt ngẫu nhiên trước khi lưu cục bộ (không lưu plaintext).
class AppLockService {
  AppLockService._();
  static final AppLockService instance = AppLockService._();

  static String _enabledKey(String uid) => 'lifelog_applock_enabled_$uid';
  static String _resumeKey(String uid) => 'lifelog_applock_resume_$uid';
  static String _biometricKey(String uid) => 'lifelog_applock_biometric_$uid';
  static String _saltKey(String uid) => 'lifelog_applock_salt_$uid';
  static String _hashKey(String uid) => 'lifelog_applock_hash_$uid';

  static const int pinLength = 4;
  static final RegExp _pinRegex = RegExp(r'^\d{4}$');

  /// Kiểm tra chuỗi có đúng định dạng mã PIN 4 chữ số (`0000`–`9999`) hay không.
  static bool isValidPin(String input) => _pinRegex.hasMatch(input.trim());

  Future<bool> isEnabled(String uid) async {
    if (uid.trim().isEmpty) return false;
    final prefs = await SharedPreferences.getInstance();
    final enabled = prefs.getBool(_enabledKey(uid)) ?? false;
    final hash = (prefs.getString(_hashKey(uid)) ?? '').trim();
    return enabled && hash.isNotEmpty;
  }

  Future<bool> isLockOnResume(String uid) async {
    if (uid.trim().isEmpty) return true;
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_resumeKey(uid)) ?? true;
  }

  Future<void> setLockOnResume(String uid, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_resumeKey(uid), value);
  }

  Future<bool> isBiometricEnabled(String uid) async {
    if (uid.trim().isEmpty) return false;
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_biometricKey(uid)) ?? false;
  }

  Future<void> setBiometricEnabled(String uid, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_biometricKey(uid), value);
  }

  /// Bật khóa app & đặt mã PIN 4 số mới.
  Future<void> enableWithPin(
    String uid,
    String pin, {
    bool lockOnResume = true,
    bool biometricEnabled = false,
  }) async {
    final clean = pin.trim();
    if (!isValidPin(clean)) {
      throw ArgumentError('Mã PIN phải gồm đúng $pinLength chữ số (0–9).');
    }
    final salt = _generateSalt();
    final hash = _hashWithSalt(clean, salt);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_saltKey(uid), salt);
    await prefs.setString(_hashKey(uid), hash);
    await prefs.setBool(_enabledKey(uid), true);
    await prefs.setBool(_resumeKey(uid), lockOnResume);
    await prefs.setBool(_biometricKey(uid), biometricEnabled);
  }

  /// Kiểm tra mã PIN người dùng nhập vào có khớp hay không.
  Future<bool> verifyPin(String uid, String input) async {
    final prefs = await SharedPreferences.getInstance();
    final salt = prefs.getString(_saltKey(uid)) ?? '';
    final expectedHash = prefs.getString(_hashKey(uid)) ?? '';
    if (salt.isEmpty || expectedHash.isEmpty) return false;
    final actualHash = _hashWithSalt(input.trim(), salt);
    return _constantTimeEquals(actualHash, expectedHash);
  }

  /// Đổi mã PIN 4 số (bắt buộc xác nhận đúng mã PIN hiện tại).
  Future<bool> changePin(
    String uid, {
    required String currentPin,
    required String newPin,
  }) async {
    if (!isValidPin(newPin)) return false;
    final ok = await verifyPin(uid, currentPin);
    if (!ok) return false;
    final resume = await isLockOnResume(uid);
    final bio = await isBiometricEnabled(uid);
    await enableWithPin(
      uid,
      newPin,
      lockOnResume: resume,
      biometricEnabled: bio,
    );
    return true;
  }

  /// Tắt khóa app sau khi xác nhận đúng mã PIN hiện tại.
  Future<bool> disableWithVerification(String uid, String currentPin) async {
    final ok = await verifyPin(uid, currentPin);
    if (!ok) return false;
    await resetForUid(uid);
    return true;
  }

  /// Xóa khóa thiết bị cho `uid` (chỉ gọi sau khi xác nhận PIN/Vân tay hoặc đăng xuất tài khoản).
  Future<void> resetForUid(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_enabledKey(uid));
    await prefs.remove(_resumeKey(uid));
    await prefs.remove(_biometricKey(uid));
    await prefs.remove(_saltKey(uid));
    await prefs.remove(_hashKey(uid));
  }

  static String _generateSalt() {
    final rng = Random.secure();
    final bytes = List<int>.generate(16, (_) => rng.nextInt(256));
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  static String _hashWithSalt(String passcode, String salt) {
    // 2000 vòng kéo giãn SHA-256 thuần Dart — nhanh trên mọi máy, chống dò trực tiếp
    var acc = sha256Hex('$salt:$passcode:lifelog_lock_v1');
    for (int i = 0; i < 2000; i++) {
      acc = sha256Hex('$acc:$salt:$i');
    }
    return acc;
  }

  static bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (int i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }

  /// Cài đặt SHA-256 chuẩn FIPS 180-4 thuần Dart (tương thích 100% Android, Web & Test).
  static String sha256Hex(String input) {
    final bytes = utf8.encode(input);
    const k = <int>[
      0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1,
      0x923f82a4, 0xab1c5ed5, 0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3,
      0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174, 0xe49b69c1, 0xefbe4786,
      0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
      0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147,
      0x06ca6351, 0x14292967, 0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13,
      0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85, 0xa2bfe8a1, 0xa81a664b,
      0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
      0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a,
      0x5b9cca4f, 0x682e6ff3, 0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208,
      0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
    ];

    int h0 = 0x6a09e667;
    int h1 = 0xbb67ae85;
    int h2 = 0x3c6ef372;
    int h3 = 0xa54ff53a;
    int h4 = 0x510e527f;
    int h5 = 0x9b05688c;
    int h6 = 0x1f83d9ab;
    int h7 = 0x5be0cd19;

    final bitLen = bytes.length * 8;
    final padded = <int>[...bytes, 0x80];
    while ((padded.length % 64) != 56) {
      padded.add(0);
    }
    final highBits = (bitLen ~/ 0x100000000) & 0xffffffff;
    final lowBits = bitLen & 0xffffffff;
    padded.addAll([
      (highBits >> 24) & 0xff,
      (highBits >> 16) & 0xff,
      (highBits >> 8) & 0xff,
      highBits & 0xff,
      (lowBits >> 24) & 0xff,
      (lowBits >> 16) & 0xff,
      (lowBits >> 8) & 0xff,
      lowBits & 0xff,
    ]);

    int rotr(int x, int n) => ((x & 0xffffffff) >> n) | ((x << (32 - n)) & 0xffffffff);

    final w = List<int>.filled(64, 0);
    for (int offset = 0; offset < padded.length; offset += 64) {
      for (int i = 0; i < 16; i++) {
        final j = offset + i * 4;
        w[i] = ((padded[j] << 24) |
                (padded[j + 1] << 16) |
                (padded[j + 2] << 8) |
                padded[j + 3]) &
            0xffffffff;
      }
      for (int i = 16; i < 64; i++) {
        final s0 = rotr(w[i - 15], 7) ^ rotr(w[i - 15], 18) ^ ((w[i - 15] & 0xffffffff) >> 3);
        final s1 = rotr(w[i - 2], 17) ^ rotr(w[i - 2], 19) ^ ((w[i - 2] & 0xffffffff) >> 10);
        w[i] = (w[i - 16] + s0 + w[i - 7] + s1) & 0xffffffff;
      }

      int a = h0;
      int b = h1;
      int c = h2;
      int d = h3;
      int e = h4;
      int f = h5;
      int g = h6;
      int h = h7;

      for (int i = 0; i < 64; i++) {
        final s1 = rotr(e, 6) ^ rotr(e, 11) ^ rotr(e, 25);
        final ch = (e & f) ^ ((~e & 0xffffffff) & g);
        final temp1 = (h + s1 + ch + k[i] + w[i]) & 0xffffffff;
        final s0 = rotr(a, 2) ^ rotr(a, 13) ^ rotr(a, 22);
        final maj = (a & b) ^ (a & c) ^ (b & c);
        final temp2 = (s0 + maj) & 0xffffffff;

        h = g;
        g = f;
        f = e;
        e = (d + temp1) & 0xffffffff;
        d = c;
        c = b;
        b = a;
        a = (temp1 + temp2) & 0xffffffff;
      }

      h0 = (h0 + a) & 0xffffffff;
      h1 = (h1 + b) & 0xffffffff;
      h2 = (h2 + c) & 0xffffffff;
      h3 = (h3 + d) & 0xffffffff;
      h4 = (h4 + e) & 0xffffffff;
      h5 = (h5 + f) & 0xffffffff;
      h6 = (h6 + g) & 0xffffffff;
      h7 = (h7 + h) & 0xffffffff;
    }

    String hex32(int v) => (v & 0xffffffff).toRadixString(16).padLeft(8, '0');
    return '${hex32(h0)}${hex32(h1)}${hex32(h2)}${hex32(h3)}'
        '${hex32(h4)}${hex32(h5)}${hex32(h6)}${hex32(h7)}';
  }
}
