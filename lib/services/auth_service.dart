import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Dịch vụ xác thực & quản lý tài khoản hoàn chỉnh chuẩn Firebase (Android & Web):
/// - Đăng ký kèm Username + Email + Mật khẩu & tự động gửi thư xác thực Email
/// - Đăng nhập bằng Username + Mật khẩu (hỗ trợ cả nhập Email cho tài khoản cũ)
/// - Google Sign-In (Android: google_sign_in v7, Web: Firebase Popup)
/// - Xác thực Email (`sendEmailVerification`, `reloadAndSyncVerification`)
/// - Quên mật khẩu: **BẮT BUỘC email tài khoản đã được xác thực** mới gửi liên kết đặt lại!
/// - Đổi Tên hiển thị, Đặt/Đổi Username, Đổi mật khẩu & Đặt mật khẩu cho tài khoản Google
class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  static const String _googleServerClientId =
      '396370330119-4ee04db0763ic75dn9mc1377tk18cfqq.apps.googleusercontent.com';

  static const String _usernamePrefPrefix = 'lifelog_username_email_v1_';
  static const String _verifiedPrefPrefix = 'lifelog_email_verified_v1_';
  static const String _usernameChangedPrefPrefix =
      'lifelog_username_changed_ms_v1_';
  static const int kUsernameCooldownDays = 7;
  static final RegExp _usernamePattern = RegExp(r'^[a-z0-9._]{3,30}$');

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  bool _googleInitialized = false;
  String? _pendingBirthDate;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  Stream<User?> get userChanges => _auth.userChanges();
  User? get currentUser => _auth.currentUser;

  /// Đọc & giải phóng ngày sinh vừa chọn lúc đăng ký (tránh race condition khi tạo mốc đếm ngày đầu tiên).
  String? consumePendingBirthDate() {
    final v = _pendingBirthDate;
    _pendingBirthDate = null;
    return v;
  }

  /// Tính số ngày còn lại phải chờ trước khi được đổi username tiếp (khóa 7 ngày sau khi chỉnh).
  static int remainingUsernameCooldownDays(
    DateTime? lastChangedAt, [
    DateTime? now,
  ]) {
    if (lastChangedAt == null) return 0;
    final current = now ?? DateTime.now();
    final elapsed = current.difference(lastChangedAt);
    if (elapsed.isNegative) return kUsernameCooldownDays;
    final elapsedDays = elapsed.inDays;
    if (elapsedDays >= kUsernameCooldownDays) return 0;
    return kUsernameCooldownDays - elapsedDays;
  }

  /// Chuẩn hóa username: chữ thường, bỏ khoảng trắng & ký tự `@` đầu chuỗi.
  static String normalizeUsername(String raw) {
    return raw.trim().toLowerCase().replaceFirst(RegExp(r'^@+'), '');
  }

  /// Chuẩn hóa khóa tra cứu email.
  static String normalizeEmailKey(String raw) => raw.trim().toLowerCase();

  /// Điều kiện bắt buộc để gửi thư Quên mật khẩu: email phải đã xác thực (`true`).
  static bool canRequestPasswordReset({required bool? emailVerified}) =>
      emailVerified == true;

  /// Kiểm tra hợp lệ cho Username (3–30 ký tự, chỉ chữ thường, số, `.` hoặc `_`).
  static String? validateUsername(String? raw) {
    final normalized = normalizeUsername(raw ?? '');
    if (normalized.isEmpty) {
      return 'Vui lòng nhập username';
    }
    if (normalized.length < 3 || normalized.length > 30) {
      return 'Username cần từ 3 đến 30 ký tự';
    }
    if (!_usernamePattern.hasMatch(normalized)) {
      return 'Chỉ dùng chữ cái không dấu, số, dấu chấm (.) hoặc gạch dưới (_)';
    }
    if (normalized.startsWith('.') ||
        normalized.endsWith('.') ||
        normalized.contains('..')) {
      return 'Username không hợp lệ với dấu chấm liên tiếp hoặc ở đầu/cuối';
    }
    return null;
  }

  /// Kiểm tra tài khoản hiện tại đã có phương thức đăng nhập bằng mật khẩu chưa.
  static bool hasPasswordProvider(User user) {
    return user.providerData.any((p) => p.providerId == 'password');
  }

  /// Nâng độ phân giải URL ảnh đại diện Google (`=s96-c` / `sz=96` -> `=s512-c`)
  /// để hiển thị sắc nét trên cả máy cá nhân lẫn danh sách Bạn bè.
  static String? upgradeGooglePhotoUrl(String? rawUrl, {int size = 512}) {
    final clean = (rawUrl ?? '').trim();
    if (clean.isEmpty) return null;
    if (clean.contains('googleusercontent.com')) {
      final replacedEq = clean.replaceAllMapped(
        RegExp(r'=s\d+(-c)?(\b|$)'),
        (_) => '=s$size-c',
      );
      if (replacedEq != clean) return replacedEq;
      final replacedSz = clean.replaceAllMapped(
        RegExp(r'([?&])sz=\d+'),
        (m) => '${m.group(1)}sz=$size',
      );
      if (replacedSz != clean) return replacedSz;
      if (!clean.contains('=')) return '$clean=s$size-c';
    }
    return clean;
  }

  /// Lấy URL ảnh đại diện tốt nhất từ tài khoản Firebase Auth (tự quét cả `providerData` của Google MXH).
  static String? resolveBestPhotoUrl(User? user) {
    if (user == null) return null;
    final direct = (user.photoURL ?? '').trim();
    if (direct.isNotEmpty) return upgradeGooglePhotoUrl(direct);
    for (final p in user.providerData) {
      final pUrl = (p.photoURL ?? '').trim();
      if (pUrl.isNotEmpty) return upgradeGooglePhotoUrl(pUrl);
    }
    return null;
  }

  /// Khởi tạo GoogleSignIn đúng 1 lần trên Android (trên Web dùng signInWithPopup trực tiếp).
  Future<void> initGoogleSignIn() async {
    if (kIsWeb || _googleInitialized) return;
    await GoogleSignIn.instance.initialize(
      serverClientId: _googleServerClientId,
    );
    _googleInitialized = true;
  }

  Future<void> _cacheUsernameEmail(String username, String email) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('$_usernamePrefPrefix$username', email);
    } catch (_) {}
  }

  Future<String?> _readCachedEmail(String username) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('$_usernamePrefPrefix$username');
    } catch (_) {
      return null;
    }
  }

  Future<void> _cacheEmailVerified(String email, bool verified) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(
        '$_verifiedPrefPrefix${normalizeEmailKey(email)}',
        verified,
      );
    } catch (_) {}
  }

  Future<bool?> _readCachedEmailVerified(String email) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool('$_verifiedPrefPrefix${normalizeEmailKey(email)}');
    } catch (_) {
      return null;
    }
  }

  /// Tra cứu email & trạng thái xác thực từ username hoặc email.
  Future<({String? email, bool? emailVerified})> _resolveAccountInfo(
    String rawIdentifier,
  ) async {
    final clean = rawIdentifier.trim();
    if (clean.isEmpty) return (email: null, emailVerified: null);

    String? email;
    bool? verifiedFromUsernameDoc;

    if (clean.contains('@') && !clean.startsWith('@')) {
      email = clean;
    } else {
      final username = normalizeUsername(clean);
      try {
        final doc = await _db.collection('usernames').doc(username).get();
        final data = doc.data();
        final foundEmail = (data?['email'] as String?)?.trim();
        if (foundEmail != null && foundEmail.isNotEmpty) {
          email = foundEmail;
          verifiedFromUsernameDoc = data?['emailVerified'] as bool?;
          await _cacheUsernameEmail(username, foundEmail);
        }
      } catch (_) {}
      email ??= await _readCachedEmail(username);
    }

    if (email == null || email.isEmpty) {
      return (email: null, emailVerified: null);
    }

    final emailKey = normalizeEmailKey(email);
    bool? emailVerified;
    try {
      final statusDoc =
          await _db.collection('email_status').doc(emailKey).get();
      if (statusDoc.exists) {
        emailVerified = statusDoc.data()?['emailVerified'] as bool?;
        if (emailVerified != null) {
          await _cacheEmailVerified(email, emailVerified);
        }
      }
    } catch (_) {}

    emailVerified ??= verifiedFromUsernameDoc;
    emailVerified ??= await _readCachedEmailVerified(email);

    return (email: email, emailVerified: emailVerified);
  }

  /// Tra cứu email từ username (phục vụ đăng nhập).
  Future<String?> resolveEmailForUsername(String rawUsername) async {
    final resolved = await _resolveAccountInfo(rawUsername);
    return resolved.email;
  }

  /// Đồng bộ trạng thái xác thực email mới nhất từ Firebase Auth lên Firestore + cache.
  Future<bool> reloadAndSyncVerification([User? userArg]) async {
    final target = userArg ?? _auth.currentUser;
    if (target == null) return false;

    try {
      await target.reload();
    } catch (_) {}

    final fresh = _auth.currentUser ?? target;
    final verified = fresh.emailVerified;
    final email = (fresh.email ?? '').trim();

    if (email.isNotEmpty) {
      await _cacheEmailVerified(email, verified);
      try {
        await _db
            .collection('email_status')
            .doc(normalizeEmailKey(email))
            .set(
          {
            'uid': fresh.uid,
            'emailVerified': verified,
            'updatedAt': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        );
      } catch (_) {}
    }

    try {
      final userDocRef = _db.collection('users').doc(fresh.uid);
      final snap = await userDocRef.get();
      final username = (snap.data()?['username'] as String? ?? '').trim();
      await userDocRef.set(
        {
          'emailVerified': verified,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
      if (username.isNotEmpty) {
        await _db.collection('usernames').doc(username).set(
          {
            'emailVerified': verified,
            'updatedAt': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        );
      }
    } catch (_) {}

    return verified;
  }

  /// Gửi thư xác nhận địa chỉ email cho tài khoản đang đăng nhập.
  Future<void> sendEmailVerification() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthFailure('Bạn cần đăng nhập để thực hiện thao tác này.');
    }
    try {
      await user.reload();
    } catch (_) {}
    final fresh = _auth.currentUser ?? user;
    if (fresh.emailVerified) {
      await reloadAndSyncVerification(fresh);
      throw const AuthFailure('Email tài khoản của bạn đã được xác thực rồi.');
    }
    try {
      await fresh.sendEmailVerification();
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_mapFirebaseAuthError(e));
    }
  }

  /// Đăng nhập bằng Username (hoặc Email cho tài khoản cũ) & Mật khẩu.
  Future<UserCredential> signInWithUsername({
    required String identifier,
    required String password,
  }) async {
    final cleanId = identifier.trim();
    if (cleanId.isEmpty) {
      throw const AuthFailure('Vui lòng nhập username để đăng nhập.');
    }

    String resolvedEmail;
    if (cleanId.contains('@') && !cleanId.startsWith('@')) {
      resolvedEmail = cleanId;
    } else {
      final username = normalizeUsername(cleanId);
      final found = await resolveEmailForUsername(username);
      if (found == null || found.isEmpty) {
        throw AuthFailure(
          'Không tìm thấy tài khoản với username "@$username". '
          'Hãy kiểm tra lại username hoặc đăng nhập bằng email đã đăng ký.',
        );
      }
      resolvedEmail = found;
    }

    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: resolvedEmail,
        password: password,
      );
      if (cred.user != null) {
        await reloadAndSyncVerification(cred.user);
      }
      return cred;
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_mapFirebaseAuthError(e));
    }
  }

  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) {
    return signInWithUsername(identifier: email, password: password);
  }

  /// Đăng ký tài khoản mới kèm Username duy nhất, Tên hiển thị, Ngày sinh, Email & Mật khẩu.
  /// Tự động gửi thư xác thực email ngay khi tạo tài khoản!
  Future<UserCredential> registerWithUsername({
    required String displayName,
    required String username,
    required String email,
    required String password,
    String? birthDate,
  }) async {
    final cleanName = displayName.trim();
    final cleanEmail = email.trim();
    final cleanBirthDate = (birthDate ?? '').trim();
    final normalizedUsername = normalizeUsername(username);

    final usernameErr = validateUsername(normalizedUsername);
    if (usernameErr != null) {
      throw AuthFailure(usernameErr);
    }

    try {
      final existing =
          await _db.collection('usernames').doc(normalizedUsername).get();
      if (existing.exists) {
        throw AuthFailure(
          'Username "@$normalizedUsername" đã có người sử dụng. Vui lòng chọn tên khác.',
        );
      }
    } on AuthFailure {
      rethrow;
    } catch (_) {}

    if (cleanBirthDate.isNotEmpty) {
      _pendingBirthDate = cleanBirthDate;
    }

    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: cleanEmail,
        password: password,
      );
      if (cleanName.isNotEmpty) {
        await cred.user?.updateDisplayName(cleanName);
        await cred.user?.reload();
      }

      final uid = cred.user?.uid;
      if (uid != null) {
        try {
          await _db.collection('users').doc(uid).set(
            {
              'displayName':
                  cleanName.isNotEmpty ? cleanName : normalizedUsername,
              'username': normalizedUsername,
              'email': cleanEmail,
              if (cleanBirthDate.isNotEmpty) 'birthDate': cleanBirthDate,
              'emailVerified': false,
              'isAdmin': cleanEmail.toLowerCase() == '17vovanloi@gmail.com',
              'role': cleanEmail.toLowerCase() == '17vovanloi@gmail.com'
                  ? 'super_admin'
                  : 'user',
              'updatedAt': FieldValue.serverTimestamp(),
            },
            SetOptions(merge: true),
          );
        } catch (_) {}

        try {
          await _db.collection('usernames').doc(normalizedUsername).set(
            {
              'username': normalizedUsername,
              'email': cleanEmail,
              'uid': uid,
              'emailVerified': false,
              'updatedAt': FieldValue.serverTimestamp(),
            },
            SetOptions(merge: true),
          );
        } catch (_) {}

        try {
          await _db
              .collection('email_status')
              .doc(normalizeEmailKey(cleanEmail))
              .set(
            {
              'uid': uid,
              'emailVerified': false,
              'updatedAt': FieldValue.serverTimestamp(),
            },
            SetOptions(merge: true),
          );
        } catch (_) {}
      }

      await _cacheUsernameEmail(normalizedUsername, cleanEmail);
      await _cacheEmailVerified(cleanEmail, false);

      // Tự động gửi thư xác thực email ngay khi đăng ký thành công
      try {
        await cred.user?.sendEmailVerification();
      } catch (_) {}

      return cred;
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_mapFirebaseAuthError(e));
    }
  }

  /// Gửi email khôi phục mật khẩu (hỗ trợ nhập Username hoặc Email).
  /// QUY TẮC BẢO MẬT: CHỈ gửi khi tài khoản đã xác thực Email (`emailVerified == true`)!
  Future<String> sendPasswordReset(String identifier) async {
    final clean = identifier.trim();
    if (clean.isEmpty) {
      throw const AuthFailure('Vui lòng nhập Username hoặc Email đã đăng ký.');
    }

    // Nếu chính người dùng đang đăng nhập muốn gửi thư đặt lại cho email của mình -> kiểm tra trực tiếp từ Firebase Auth
    final signedIn = _auth.currentUser;
    if (signedIn != null &&
        signedIn.email != null &&
        normalizeEmailKey(signedIn.email!) == normalizeEmailKey(clean)) {
      final verified = await reloadAndSyncVerification(signedIn);
      if (!canRequestPasswordReset(emailVerified: verified)) {
        throw AuthFailure(
          'Email "${signedIn.email}" chưa được xác thực. '
          'Hãy bấm "Gửi thư xác nhận" và xác minh email trước khi dùng tính năng Quên mật khẩu.',
        );
      }
      try {
        await _auth.sendPasswordResetEmail(email: signedIn.email!);
        return signedIn.email!;
      } on FirebaseAuthException catch (e) {
        throw AuthFailure(_mapFirebaseAuthError(e));
      }
    }

    final resolved = await _resolveAccountInfo(clean);
    final targetEmail = resolved.email;
    if (targetEmail == null || targetEmail.isEmpty) {
      throw const AuthFailure(
        'Không tìm thấy tài khoản tương ứng. Hãy kiểm tra lại Username hoặc Email đã đăng ký.',
      );
    }

    if (!canRequestPasswordReset(emailVerified: resolved.emailVerified)) {
      throw AuthFailure(
        'Tài khoản "$targetEmail" chưa xác thực email. '
        'Chỉ những email đã xác nhận thư kích hoạt trong Cài đặt mới được phép Quên mật khẩu.',
      );
    }

    try {
      await _auth.sendPasswordResetEmail(email: targetEmail);
      return targetEmail;
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_mapFirebaseAuthError(e));
    }
  }

  /// Cập nhật Tên hiển thị (đồng bộ Firebase Auth + Firestore).
  Future<void> updateDisplayName(String newName) async {
    final user = _auth.currentUser;
    final clean = newName.trim();
    if (user == null) {
      throw const AuthFailure('Bạn cần đăng nhập để thay đổi tên hiển thị.');
    }
    if (clean.isEmpty) {
      throw const AuthFailure('Tên hiển thị không được để trống.');
    }
    try {
      await user.updateDisplayName(clean);
      await user.reload();
      await _db.collection('users').doc(user.uid).set(
        {
          'displayName': clean,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_mapFirebaseAuthError(e));
    }
  }

  /// Lấy thời điểm đổi username gần nhất (từ Firestore hoặc cache cục bộ) để kiểm tra khóa 7 ngày.
  Future<DateTime?> getUsernameLastChangedAt() async {
    final user = _auth.currentUser;
    if (user == null) return null;

    DateTime? fromCloud;
    try {
      final snap = await _db.collection('users').doc(user.uid).get();
      final ts = snap.data()?['usernameUpdatedAt'];
      if (ts is Timestamp) {
        fromCloud = ts.toDate();
      }
    } catch (_) {}

    DateTime? fromLocal;
    try {
      final prefs = await SharedPreferences.getInstance();
      final ms = prefs.getInt('$_usernameChangedPrefPrefix${user.uid}');
      if (ms != null) {
        fromLocal = DateTime.fromMillisecondsSinceEpoch(ms);
      }
    } catch (_) {}

    if (fromCloud != null && fromLocal != null) {
      return fromCloud.isAfter(fromLocal) ? fromCloud : fromLocal;
    }
    return fromCloud ?? fromLocal;
  }

  /// Đặt mới hoặc đổi Username cho tài khoản hiện tại.
  /// QUY TẮC: Sau khi đã chỉnh username, bị khóa không thể đổi lại trong 7 ngày!
  Future<String> updateUsername({
    required String newUsername,
    String? oldUsername,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthFailure('Bạn cần đăng nhập để cập nhật username.');
    }
    final normalized = normalizeUsername(newUsername);
    final err = validateUsername(normalized);
    if (err != null) throw AuthFailure(err);

    final oldNorm =
        oldUsername != null ? normalizeUsername(oldUsername) : '';
    if (normalized == oldNorm) return normalized;

    // Kiểm tra khóa 7 ngày kể từ lần chỉnh username trước đó
    final lastChangedAt = await getUsernameLastChangedAt();
    final waitDays = remainingUsernameCooldownDays(lastChangedAt);
    if (waitDays > 0) {
      throw AuthFailure(
        'Bạn vừa chỉnh username gần đây. Cần đợi thêm $waitDays ngày nữa mới có thể đổi lại.',
      );
    }

    try {
      final existing = await _db.collection('usernames').doc(normalized).get();
      if (existing.exists && existing.data()?['uid'] != user.uid) {
        throw AuthFailure(
          'Username "@$normalized" đã có người sử dụng. Hãy chọn tên khác.',
        );
      }
    } on AuthFailure {
      rethrow;
    } catch (_) {}

    final email = (user.email ?? '').trim();
    final now = DateTime.now();
    await _db.collection('users').doc(user.uid).set(
      {
        'username': normalized,
        'usernameUpdatedAt': Timestamp.fromDate(now),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(
        '$_usernameChangedPrefPrefix${user.uid}',
        now.millisecondsSinceEpoch,
      );
    } catch (_) {}

    try {
      await _db.collection('usernames').doc(normalized).set(
        {
          'username': normalized,
          'email': email,
          'uid': user.uid,
          'emailVerified': user.emailVerified,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
      if (oldNorm.isNotEmpty && oldNorm != normalized) {
        await _db.collection('usernames').doc(oldNorm).delete();
      }
    } catch (_) {}

    if (email.isNotEmpty) {
      await _cacheUsernameEmail(normalized, email);
    }
    return normalized;
  }

  /// Đổi mật khẩu trực tiếp (yêu cầu nhập đúng mật khẩu hiện tại).
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _auth.currentUser;
    if (user == null || user.email == null) {
      throw const AuthFailure('Không tìm thấy tài khoản đang đăng nhập.');
    }
    if (newPassword.length < 6) {
      throw const AuthFailure('Mật khẩu mới cần tối thiểu 6 ký tự.');
    }
    try {
      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );
      await user.reauthenticateWithCredential(credential);
      await user.updatePassword(newPassword);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
        throw const AuthFailure('Mật khẩu hiện tại chưa chính xác.');
      }
      throw AuthFailure(_mapFirebaseAuthError(e));
    }
  }

  /// Đặt mật khẩu lần đầu cho tài khoản đăng nhập bằng Google để có thể đăng nhập bằng Username + Mật khẩu.
  Future<void> setPasswordForGoogleAccount({
    required String newPassword,
  }) async {
    final user = _auth.currentUser;
    if (user == null || user.email == null) {
      throw const AuthFailure('Không tìm thấy tài khoản đang đăng nhập.');
    }
    if (newPassword.length < 6) {
      throw const AuthFailure('Mật khẩu mới cần tối thiểu 6 ký tự.');
    }
    try {
      final cred = EmailAuthProvider.credential(
        email: user.email!,
        password: newPassword,
      );
      await user.linkWithCredential(cred);
      await user.reload();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'provider-already-linked') {
        throw const AuthFailure(
          'Tài khoản này đã có mật khẩu rồi. Hãy dùng mục Đổi mật khẩu.',
        );
      }
      throw AuthFailure(_mapFirebaseAuthError(e));
    }
  }

  /// Đồng bộ ảnh đại diện Google MXH (độ phân giải HD) lên hồ sơ cá nhân & hồ sơ công khai cho bạn bè.
  Future<void> _syncSocialPhotoUrl(User? user, {String? fallbackUrl}) async {
    if (user == null) return;
    final bestPhoto = upgradeGooglePhotoUrl(
      fallbackUrl ?? resolveBestPhotoUrl(user),
    );
    if (bestPhoto == null || bestPhoto.isEmpty) return;
    try {
      if ((user.photoURL ?? '').trim().isEmpty) {
        await user.updatePhotoURL(bestPhoto);
        await user.reload();
      }
    } catch (_) {}
    final now = FieldValue.serverTimestamp();
    try {
      await _db.collection('users').doc(user.uid).set(
        {'photoUrl': bestPhoto, 'updatedAt': now},
        SetOptions(merge: true),
      );
    } catch (_) {}
    try {
      await _db.collection('public_profiles').doc(user.uid).set(
        {'uid': user.uid, 'photoUrl': bestPhoto, 'updatedAt': now},
        SetOptions(merge: true),
      );
    } catch (_) {}
  }

  /// Đăng nhập bằng tài khoản Google (Android: google_sign_in v7 | Web: Firebase signInWithPopup).
  Future<UserCredential?> signInWithGoogle() async {
    try {
      if (kIsWeb) {
        final provider = GoogleAuthProvider();
        final cred = await _auth.signInWithPopup(provider);
        if (cred.user != null) {
          await reloadAndSyncVerification(cred.user);
          await _syncSocialPhotoUrl(cred.user);
        }
        return cred;
      }

      await initGoogleSignIn();
      final GoogleSignInAccount account =
          await GoogleSignIn.instance.authenticate();
      final String? idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw const AuthFailure(
          'Không nhận được mã xác thực Google (idToken). Hãy kiểm tra cấu hình SHA-1 trên Firebase.',
        );
      }

      final OAuthCredential credential = GoogleAuthProvider.credential(
        idToken: idToken,
      );
      final res = await _auth.signInWithCredential(credential);
      if (res.user != null) {
        await reloadAndSyncVerification(res.user);
        await _syncSocialPhotoUrl(
          res.user,
          fallbackUrl: account.photoUrl ?? resolveBestPhotoUrl(res.user),
        );
      }
      return res;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return null;
      }
      throw AuthFailure(
        'Đăng nhập Google thất bại (${e.code.name}). '
        'Lưu ý: trên Android cần thêm khóa SHA-1 vào Firebase Console.',
      );
    } on FirebaseAuthException catch (e) {
      if (e.code == 'popup-closed-by-user' ||
          e.code == 'cancelled-popup-request') {
        return null;
      }
      throw AuthFailure(_mapFirebaseAuthError(e));
    }
  }

  /// Đăng xuất an toàn cả Firebase lẫn phiên Google.
  Future<void> signOut() async {
    try {
      if (!kIsWeb && _googleInitialized) {
        await GoogleSignIn.instance.signOut();
      }
    } catch (_) {}
    await _auth.signOut();
  }

  static String _mapFirebaseAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Địa chỉ email không đúng định dạng.';
      case 'user-disabled':
        return 'Tài khoản này đã bị tạm khóa.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Username hoặc mật khẩu chưa chính xác.';
      case 'email-already-in-use':
        return 'Email này đã được đăng ký. Hãy chuyển sang tab Đăng nhập.';
      case 'weak-password':
        return 'Mật khẩu quá yếu. Vui lòng nhập ít nhất 6 ký tự.';
      case 'requires-recent-login':
        return 'Phiên đăng nhập đã lâu. Vui lòng đăng xuất rồi đăng nhập lại trước khi đổi mật khẩu.';
      case 'too-many-requests':
        return 'Bạn thao tác quá nhiều lần liên tiếp. Vui lòng đợi ít phút rồi thử lại.';
      case 'network-request-failed':
        return 'Không có kết nối mạng. Vui lòng kiểm tra Wi-Fi / 4G.';
      default:
        return e.message ?? 'Đã xảy ra lỗi xác thực (${e.code}).';
    }
  }
}

class AuthFailure implements Exception {
  const AuthFailure(this.message);
  final String message;

  @override
  String toString() => message;
}
