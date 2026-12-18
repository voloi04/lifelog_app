import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import 'local_media_store.dart';

/// Cầu nối đa nền tảng giữa Flutter và hệ điều hành:
/// 1) Xác thực sinh trắc học (Vân tay / Khuôn mặt qua AndroidX BiometricPrompt).
/// 2) Lưu trực tiếp ảnh/video HD về Thư viện ảnh máy (`Pictures/LifeLog` hoặc `Movies/LifeLog` trên Android;
///    tải xuống trực tiếp trên trình duyệt Web).
class DeviceBridgeService {
  DeviceBridgeService._();
  static final DeviceBridgeService instance = DeviceBridgeService._();

  static const MethodChannel _channel = MethodChannel('lifelog/device_bridge');

  /// Nhận diện phần mở rộng + MIME chuẩn từ dữ liệu byte (JPEG / PNG / GIF / WEBP / MP4 / WebM / AVI).
  static ({String ext, String mimeType, bool isVideo}) detectExtensionAndMime(
    Uint8List bytes, {
    bool? videoHint,
  }) {
    final isVid = videoHint ?? isLikelyVideoBytes(bytes);
    if (!isVid && bytes.length >= 12) {
      if (bytes[0] == 0x89 &&
          bytes[1] == 0x50 &&
          bytes[2] == 0x4E &&
          bytes[3] == 0x47) {
        return (ext: 'png', mimeType: 'image/png', isVideo: false);
      }
      if (bytes[0] == 0x47 &&
          bytes[1] == 0x49 &&
          bytes[2] == 0x46 &&
          bytes[3] == 0x38) {
        return (ext: 'gif', mimeType: 'image/gif', isVideo: false);
      }
      if (bytes[0] == 0x52 &&
          bytes[1] == 0x49 &&
          bytes[2] == 0x46 &&
          bytes[3] == 0x46 &&
          bytes[8] == 0x57 &&
          bytes[9] == 0x45 &&
          bytes[10] == 0x42 &&
          bytes[11] == 0x50) {
        return (ext: 'webp', mimeType: 'image/webp', isVideo: false);
      }
      return (ext: 'jpg', mimeType: 'image/jpeg', isVideo: false);
    }
    if (isVid && bytes.length >= 12) {
      if (bytes[0] == 0x1A &&
          bytes[1] == 0x45 &&
          bytes[2] == 0xDF &&
          bytes[3] == 0xA3) {
        return (ext: 'webm', mimeType: 'video/webm', isVideo: true);
      }
      if (bytes[0] == 0x52 &&
          bytes[1] == 0x49 &&
          bytes[2] == 0x46 &&
          bytes[3] == 0x46 &&
          bytes[8] == 0x41 &&
          bytes[9] == 0x56 &&
          bytes[10] == 0x49) {
        return (ext: 'avi', mimeType: 'video/x-msvideo', isVideo: true);
      }
      return (ext: 'mp4', mimeType: 'video/mp4', isVideo: true);
    }
    return isVid
        ? (ext: 'mp4', mimeType: 'video/mp4', isVideo: true)
        : (ext: 'jpg', mimeType: 'image/jpeg', isVideo: false);
  }

  /// Nén ảnh đại diện chuẩn HD (960px, giữ xoay EXIF, JPEG 92%) để đồng bộ mượt lên Firestore/Bạn bè
  /// mà vẫn đảm bảo kích thước <= 460 KB (bản gốc 100% vẫn giữ nguyên trên bộ nhớ máy).
  Future<Uint8List> compressAvatarForCloud(
    Uint8List bytes, {
    int maxDim = 960,
    int maxBytes = 460000,
  }) async {
    if (bytes.isEmpty || bytes.length <= maxBytes) return bytes;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      try {
        final compressed = await _channel.invokeMethod<Uint8List>(
          'compressImageForCloud',
          {
            'bytes': bytes,
            'maxDim': maxDim,
            'maxBytes': maxBytes,
          },
        );
        if (compressed != null && compressed.isNotEmpty) {
          return compressed;
        }
      } catch (_) {}
    }
    return bytes;
  }

  /// Kiểm tra thiết bị hiện tại có hỗ trợ mở khóa bằng vân tay / sinh trắc học không.
  Future<bool> canAuthenticateBiometrics() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return false;
    try {
      final res = await _channel.invokeMethod<bool>('canAuthenticateBiometrics');
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Bật hộp thoại xác thực Vân tay / Sinh trắc học gốc của Android.
  Future<bool> authenticateBiometrics({
    String title = 'Mở khóa LifeLog',
    String subtitle = 'Chạm cảm biến vân tay để tiếp tục',
    String negativeButton = 'Dùng mã PIN',
  }) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return false;
    try {
      final res = await _channel.invokeMethod<bool>(
        'authenticateBiometrics',
        {
          'title': title,
          'subtitle': subtitle,
          'negativeButton': negativeButton,
        },
      );
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Tải/lưu ảnh hoặc video về bộ nhớ máy:
  /// - Android: Lưu trực tiếp vào Thư viện ảnh (`Pictures/LifeLog` hoặc `Movies/LifeLog`).
  /// - Web / nền tảng khác: Tải tệp trực tiếp qua trình duyệt / Share Sheet.
  /// Trả về nhãn vị trí đã lưu (VD: `Pictures/LifeLog/...`) hoặc `null` nếu thất bại.
  Future<String?> saveMediaToDevice({
    required Uint8List bytes,
    String? baseName,
    bool? isVideoHint,
  }) async {
    if (bytes.isEmpty) return null;
    final info = detectExtensionAndMime(bytes, videoHint: isVideoHint);
    final rawBase = (baseName ?? 'lifelog_${DateTime.now().millisecondsSinceEpoch}')
        .replaceAll(RegExp(r'\.[a-zA-Z0-9]{2,5}$'), '')
        .replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final safeBase =
        rawBase.isEmpty ? 'lifelog_${DateTime.now().millisecondsSinceEpoch}' : rawBase;
    final fileName = '$safeBase.${info.ext}';

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      try {
        final savedPath = await _channel.invokeMethod<String>(
          'saveMediaToGallery',
          {
            'bytes': bytes,
            'fileName': fileName,
            'mimeType': info.mimeType,
            'isVideo': info.isVideo,
          },
        );
        if (savedPath != null && savedPath.isNotEmpty) {
          return savedPath;
        }
      } catch (_) {
        // Fallback sang Share Sheet bên dưới nếu cần
      }
    }

    // Web (download trực tiếp) hoặc fallback an toàn trên nền tảng khác
    try {
      XFile xfile;
      if (!kIsWeb) {
        final tempPath =
            await LocalMediaStore.instance.writeTempFile(fileName, bytes);
        xfile = tempPath != null
            ? XFile(tempPath, mimeType: info.mimeType, name: fileName)
            : XFile.fromData(bytes, mimeType: info.mimeType, name: fileName);
      } else {
        xfile = XFile.fromData(bytes, mimeType: info.mimeType, name: fileName);
      }
      await SharePlus.instance.share(
        ShareParams(
          files: [xfile],
          fileNameOverrides: [fileName],
          subject: fileName,
          downloadFallbackEnabled: true,
        ),
      );
      return kIsWeb ? 'Tệp tải xuống ($fileName)' : fileName;
    } catch (_) {
      return null;
    }
  }

  /// Lưu trực tiếp tệp (VD: gói sao lưu `.json`) vào thư mục công khai `Downloads/LifeLog` trên Android.
  /// Trả về đường dẫn hiển thị (`Downloads/LifeLog/...`) hoặc `null` nếu không hỗ trợ / thất bại.
  Future<String?> saveFileToDownloads({
    required Uint8List bytes,
    required String fileName,
    String mimeType = 'application/json',
  }) async {
    if (bytes.isEmpty) return null;
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return null;
    try {
      final savedPath = await _channel.invokeMethod<String>(
        'saveFileToDownloads',
        {
          'bytes': bytes,
          'fileName': fileName,
          'mimeType': mimeType,
        },
      );
      if (savedPath != null && savedPath.isNotEmpty) {
        return savedPath;
      }
    } catch (_) {}
    return null;
  }

  /// Đọc văn bản thành tiếng đa ngôn ngữ (Text-to-Speech native trên Android — hỗ trợ `vi-VN`, `de-DE`, `en-US`, `ja-JP`, `ko-KR`, `zh-CN`, `fr-FR`...).
  Future<bool> speakText(
    String text, {
    double speechRate = 0.92,
    String languageTag = 'vi-VN',
  }) async {
    final clean = text.trim();
    if (clean.isEmpty) return false;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      try {
        final ok = await _channel.invokeMethod<bool>(
          'speakText',
          {
            'text': clean,
            'speechRate': speechRate,
            'languageTag': languageTag,
          },
        );
        return ok ?? false;
      } catch (_) {}
    }
    return false;
  }

  /// Dừng phát giọng đọc TTS ngay lập tức.
  Future<void> stopSpeaking() async {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      try {
        await _channel.invokeMethod<bool>('stopSpeaking');
      } catch (_) {}
    }
  }

  /// Xuất ảnh/video trực tiếp từ đường dẫn tệp cục bộ sang Thư viện máy (streaming 0 tràn RAM, 100% gốc HD).
  Future<String?> saveMediaFromPathToDevice({
    required String sourcePath,
    required String fileName,
    required String mimeType,
    required bool isVideo,
  }) async {
    if (sourcePath.trim().isEmpty) return null;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      try {
        final saved = await _channel.invokeMethod<String>(
          'saveMediaToGalleryFromPath',
          {
            'sourcePath': sourcePath,
            'fileName': fileName,
            'mimeType': mimeType,
            'isVideo': isVideo,
          },
        );
        if (saved != null && saved.isNotEmpty) return saved;
      } catch (_) {}
    }
    try {
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(sourcePath, mimeType: mimeType, name: fileName)],
          fileNameOverrides: [fileName],
          subject: fileName,
          downloadFallbackEnabled: true,
        ),
      );
      return fileName;
    } catch (_) {
      return null;
    }
  }

  /// Xuất bất kỳ định dạng tệp nào (PDF, ghi âm, ZIP, video...) từ đường dẫn cục bộ vào `Downloads/LifeLog` (streaming 0 nén).
  Future<String?> saveFileFromPathToDownloads({
    required String sourcePath,
    required String fileName,
    required String mimeType,
  }) async {
    if (sourcePath.trim().isEmpty) return null;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      try {
        final saved = await _channel.invokeMethod<String>(
          'saveFileToDownloadsFromPath',
          {
            'sourcePath': sourcePath,
            'fileName': fileName,
            'mimeType': mimeType,
          },
        );
        if (saved != null && saved.isNotEmpty) return saved;
      } catch (_) {}
    }
    return null;
  }

  /// Chia sẻ hoặc mở tệp cục bộ bằng ứng dụng khác (giữ nguyên tên & định dạng gốc, không tải toàn bộ file lớn lên RAM).
  Future<bool> shareOrOpenLocalFile({
    String? filePath,
    Uint8List? bytes,
    required String fileName,
    required String mimeType,
  }) async {
    try {
      XFile? xfile;
      if (!kIsWeb && filePath != null && filePath.trim().isNotEmpty) {
        xfile = XFile(filePath, mimeType: mimeType, name: fileName);
      } else if (bytes != null && bytes.isNotEmpty) {
        if (!kIsWeb) {
          final tempPath =
              await LocalMediaStore.instance.writeTempFile(fileName, bytes);
          xfile = tempPath != null
              ? XFile(tempPath, mimeType: mimeType, name: fileName)
              : XFile.fromData(bytes, mimeType: mimeType, name: fileName);
        } else {
          xfile = XFile.fromData(bytes, mimeType: mimeType, name: fileName);
        }
      }
      if (xfile == null) return false;
      await SharePlus.instance.share(
        ShareParams(
          files: [xfile],
          fileNameOverrides: [fileName],
          subject: fileName,
          downloadFallbackEnabled: true,
        ),
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Trích xuất 1 khung hình xem trước nhỏ cho video (chỉ để hiện bìa, KHÔNG đụng vào tệp video gốc HD).
  Future<Uint8List?> extractVideoThumbnail(
    String filePath, {
    int maxWidth = 420,
  }) async {
    if (filePath.trim().isEmpty) return null;
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return null;
    try {
      final res = await _channel.invokeMethod<Uint8List>(
        'getVideoThumbnail',
        {
          'filePath': filePath,
          'maxWidth': maxWidth,
        },
      );
      return (res != null && res.isNotEmpty) ? res : null;
    } catch (_) {
      return null;
    }
  }

  /// Bắt đầu ghi âm chất lượng cao (AAC 192kbps `.m4a`) lưu thẳng vào `outputPath` trên bộ nhớ máy (Android).
  Future<({bool started, String? error})> startAudioRecording(
    String outputPath,
  ) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return (
        started: false,
        error: 'Ghi âm trực tiếp hỗ trợ trên điện thoại Android. Bạn vẫn có thể tải lên tệp ghi âm có sẵn.',
      );
    }
    try {
      final ok = await _channel.invokeMethod<bool>(
        'startAudioRecording',
        {'outputPath': outputPath},
      );
      return (started: ok ?? false, error: null);
    } on PlatformException catch (e) {
      return (
        started: false,
        error: e.message ?? 'Không thể bắt đầu ghi âm (kiểm tra quyền Micro).',
      );
    } catch (_) {
      return (started: false, error: 'Không thể bắt đầu ghi âm trên máy này.');
    }
  }

  /// Dừng ghi âm và trả về đường dẫn, thời lượng & kích thước tệp `.m4a` đã lưu.
  Future<({String? path, int durationMs, int sizeBytes})>
      stopAudioRecording() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return (path: null, durationMs: 0, sizeBytes: 0);
    }
    try {
      final raw = await _channel.invokeMethod<Map<dynamic, dynamic>>(
        'stopAudioRecording',
      );
      if (raw == null) return (path: null, durationMs: 0, sizeBytes: 0);
      return (
        path: raw['path']?.toString(),
        durationMs: (raw['durationMs'] as num?)?.toInt() ?? 0,
        sizeBytes: (raw['sizeBytes'] as num?)?.toInt() ?? 0,
      );
    } catch (_) {
      return (path: null, durationMs: 0, sizeBytes: 0);
    }
  }

  /// Hủy phiên ghi âm hiện tại và dọn sạch tệp dở dang.
  Future<void> cancelAudioRecording() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await _channel.invokeMethod<bool>('cancelAudioRecording');
    } catch (_) {}
  }
}
