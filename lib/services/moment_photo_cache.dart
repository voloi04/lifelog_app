import 'dart:collection';
import 'dart:typed_data';

/// Bộ nhớ đệm ảnh LRU trong RAM cho trang Khoảnh khắc.
/// - Giữ tối đa 90 ảnh gần nhất (~10–15MB RAM) để cuộn 60fps không nhấp nháy.
/// - Khử trùng lặp yêu cầu tải song song (in-flight deduplication).
class MomentPhotoCache {
  MomentPhotoCache._();

  static final MomentPhotoCache instance = MomentPhotoCache._();
  static const int _maxEntries = 90;

  final LinkedHashMap<String, Uint8List> _cache =
      LinkedHashMap<String, Uint8List>();
  final Map<String, Future<Uint8List?>> _inFlight = {};

  Uint8List? getCached(String photoId) {
    final existing = _cache.remove(photoId);
    if (existing != null) {
      _cache[photoId] = existing;
    }
    return existing;
  }

  void put(String photoId, Uint8List bytes) {
    if (photoId.isEmpty || bytes.isEmpty) return;
    _cache.remove(photoId);
    _cache[photoId] = bytes;
    while (_cache.length > _maxEntries) {
      _cache.remove(_cache.keys.first);
    }
  }

  void evict(Iterable<String> photoIds) {
    for (final id in photoIds) {
      _cache.remove(id);
      _inFlight.remove(id);
    }
  }

  void clear() {
    _cache.clear();
    _inFlight.clear();
  }

  Future<Uint8List?> load(
    String photoId,
    Future<Uint8List?> Function(String photoId) fetcher,
  ) {
    final hit = getCached(photoId);
    if (hit != null) return Future<Uint8List?>.value(hit);

    final pending = _inFlight[photoId];
    if (pending != null) return pending;

    final future = fetcher(photoId).then((bytes) {
      _inFlight.remove(photoId);
      if (bytes != null && bytes.isNotEmpty) {
        put(photoId, bytes);
      }
      return bytes;
    }).catchError((Object _) {
      _inFlight.remove(photoId);
      return null;
    });

    _inFlight[photoId] = future;
    return future;
  }
}
