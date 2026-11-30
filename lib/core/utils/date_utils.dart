/// Tiện ích định dạng ngày giờ chuẩn Việt Nam (DD/MM/YYYY) và ISO (YYYY-MM-DD).
class AppDateUtils {
  /// Chuỗi ngày chuẩn ISO "YYYY-MM-DD" theo giờ máy người dùng
  static String toIsoDate(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static String todayIso() => toIsoDate(DateTime.now());

  /// Giờ hiện tại dạng "HH:mm"
  static String nowTimeHm() {
    final now = DateTime.now();
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  /// Chuyển chuỗi "YYYY-MM-DD" sang DateTime(year, month, day) an toàn
  static DateTime parseIsoDate(String isoDate) {
    final parts = isoDate.split('-');
    if (parts.length == 3) {
      final y = int.tryParse(parts[0]);
      final m = int.tryParse(parts[1]);
      final d = int.tryParse(parts[2]);
      if (y != null && m != null && d != null) {
        return DateTime(y, m, d);
      }
    }
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  /// Chuyển "2026-11-29" → "29/11/2026"
  static String formatVn(String isoDate) {
    final parts = isoDate.split('-');
    if (parts.length != 3) return isoDate;
    return '${parts[2]}/${parts[1]}/${parts[0]}';
  }

  /// Định dạng DateTime thành "HH:mm · dd/MM/yyyy"
  static String formatDateTimeVn(DateTime dt) {
    final local = dt.toLocal();
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    final d = local.day.toString().padLeft(2, '0');
    final mo = local.month.toString().padLeft(2, '0');
    final y = local.year.toString().padLeft(4, '0');
    return '$hh:$mm · $d/$mo/$y';
  }

  /// Chuyển "2026-11-29" → "29" (ngày ngắn hiển thị dưới 7 ô Streak)
  static String dayNumberOnly(String isoDate) {
    final parts = isoDate.split('-');
    if (parts.length != 3) return isoDate;
    return parts[2];
  }

  /// Trả về cặp (thứ Hai, Chủ Nhật) dạng ISO "YYYY-MM-DD" của tuần chứa `isoDate`
  static ({String startIso, String endIso}) weekRangeFor(String isoDate) {
    final dt = parseIsoDate(isoDate);
    // DateTime.weekday: Monday = 1 ... Sunday = 7
    final monday = dt.subtract(Duration(days: dt.weekday - 1));
    final sunday = monday.add(const Duration(days: 6));
    return (startIso: toIsoDate(monday), endIso: toIsoDate(sunday));
  }

  /// Số ngày chênh lệch từ hôm nay tới `referenceIso`:
  /// - `isSince = true`: số ngày đã trôi qua (hôm nay - ngày mốc)
  /// - `isSince = false`: số ngày còn lại đếm ngược (ngày mốc - hôm nay)
  static int daysDiffFromToday(String referenceIso, {required bool isSince}) {
    final now = DateTime.now();
    final todayUtc = DateTime.utc(now.year, now.month, now.day);
    final ref = parseIsoDate(referenceIso);
    final refUtc = DateTime.utc(ref.year, ref.month, ref.day);
    return isSince
        ? todayUtc.difference(refUtc).inDays
        : refUtc.difference(todayUtc).inDays;
  }

  /// Lời chào thân thiện theo khung giờ
  static String greetingByHour() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Chào buổi sáng';
    if (hour < 18) return 'Chào buổi chiều';
    return 'Chào buổi tối';
  }
}
