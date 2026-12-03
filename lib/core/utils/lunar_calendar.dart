import 'dart:math' as math;

import '../../models/calendar_model.dart';

/// Bộ chuyển đổi Dương Lịch ↔ Âm Lịch Việt Nam (múi giờ UTC+7).
/// Thuật toán thiên văn học Hồ Ngọc Đức (Jean Meeus) — chính xác cho lịch Việt Nam
/// từ năm 1900 đến 2100+, hỗ trợ đầy đủ tháng nhuận và Can Chi năm âm lịch.
class LunarDateInfo {
  const LunarDateInfo({
    required this.day,
    required this.month,
    required this.year,
    required this.isLeap,
    required this.canChiYear,
    required this.shortLabel,
    required this.fullLabel,
  });

  final int day;
  final int month;
  final int year;
  final bool isLeap;
  final String canChiYear;

  /// Hiển thị gọn trên ô lịch: Mùng 1 hiện "1/10", ngày thường hiện "17"
  final String shortLabel;

  /// Hiển thị đầy đủ trong chi tiết ngày: "17/10/2026 ÂL (Bính Ngọ)"
  final String fullLabel;
}

/// Định nghĩa 1 ngày lễ hệ thống lặp lại hằng năm (Dương lịch hoặc Âm lịch).
class SystemHolidayDefinition {
  const SystemHolidayDefinition({
    required this.id,
    required this.title,
    required this.note,
    required this.month,
    required this.day,
    required this.isLunar,
    this.isCustomSystem = false,
    this.isOverridden = false,
  });

  final String id;
  final String title;
  final String note;
  final int month; // 1..12
  final int day; // 1..31
  final bool isLunar;
  final bool isCustomSystem;
  final bool isOverridden;

  String get dateLabel {
    final dd = day.toString().padLeft(2, '0');
    final mm = month.toString().padLeft(2, '0');
    return isLunar ? '$dd/$mm ÂL' : '$dd/$mm DL';
  }
}

class SystemHolidayItem {
  const SystemHolidayItem({
    required this.id,
    required this.displayDate,
    required this.title,
    required this.note,
    this.isLunarHoliday = false,
    this.baseId = '',
    this.month = 1,
    this.day = 1,
    this.isCustomSystem = false,
  });

  final String id;
  final String baseId;
  final String displayDate; // YYYY-MM-DD
  final String title;
  final String note;
  final bool isLunarHoliday;
  final int month;
  final int day;
  final bool isCustomSystem;
}

class VietnameseLunarCalendar {
  static const double _pi = math.pi;
  static const int _vnTz = 7;

  static const List<String> _can = [
    'Canh',
    'Tân',
    'Nhâm',
    'Quý',
    'Giáp',
    'Ất',
    'Bính',
    'Đinh',
    'Mậu',
    'Kỷ',
  ];

  static const List<String> _chi = [
    'Thân',
    'Dậu',
    'Tuất',
    'Hợi',
    'Tý',
    'Sửu',
    'Dần',
    'Mão',
    'Thìn',
    'Tỵ',
    'Ngọ',
    'Mùi',
  ];

  static int _jdFromDate(int dd, int mm, int yy) {
    final a = (14 - mm) ~/ 12;
    final y = yy + 4800 - a;
    final m = mm + 12 * a - 3;
    int jd = dd +
        (153 * m + 2) ~/ 5 +
        365 * y +
        y ~/ 4 -
        y ~/ 100 +
        y ~/ 400 -
        32045;
    if (jd < 2299161) {
      jd = dd + (153 * m + 2) ~/ 5 + 365 * y + y ~/ 4 - 32083;
    }
    return jd;
  }

  static double _newMoon(int k) {
    final t = k / 1236.85;
    final t2 = t * t;
    final t3 = t2 * t;
    const dr = _pi / 180.0;
    double jd1 =
        2415020.75933 + 29.53058868 * k + 0.0001178 * t2 - 0.000000155 * t3;
    jd1 += 0.00033 * math.sin((166.56 + 132.87 * t - 0.009173 * t2) * dr);

    final m = 359.2242 + 29.10535608 * k - 0.0000333 * t2 - 0.00000347 * t3;
    final mpr = 306.0253 + 385.81691806 * k + 0.0107306 * t2 + 0.00001236 * t3;
    final f = 21.2964 + 390.67050646 * k - 0.0016528 * t2 - 0.00000239 * t3;

    double c1 = (0.1734 - 0.000393 * t) * math.sin(m * dr) +
        0.0021 * math.sin(2 * dr * m);
    c1 = c1 - 0.4068 * math.sin(mpr * dr) + 0.0161 * math.sin(dr * 2 * mpr);
    c1 = c1 - 0.0004 * math.sin(dr * 3 * mpr);
    c1 = c1 + 0.0104 * math.sin(dr * 2 * f) - 0.0051 * math.sin(dr * (m + mpr));
    c1 = c1 - 0.0074 * math.sin(dr * (m - mpr)) + 0.0004 * math.sin(dr * (2 * f + m));
    c1 = c1 - 0.0004 * math.sin(dr * (2 * f - m)) - 0.0006 * math.sin(dr * (2 * f + mpr));
    c1 = c1 + 0.001 * math.sin(dr * (2 * f - mpr)) + 0.0005 * math.sin(dr * (2 * mpr + m));

    final double deltat;
    if (t < -11) {
      deltat = 0.001 +
          0.000839 * t +
          0.0002261 * t2 -
          0.00000845 * t3 -
          0.000000081 * t * t3;
    } else {
      deltat = -0.000278 + 0.000265 * t + 0.000262 * t2;
    }
    return jd1 + c1 - deltat;
  }

  static int _getNewMoonDay(int k, int timeZone) {
    return (_newMoon(k) + 0.5 + timeZone / 24.0).floor();
  }

  static double _sunLongitude(double jdn) {
    final t = (jdn - 2451545.0) / 36525.0;
    final t2 = t * t;
    const dr = _pi / 180.0;
    final m = 357.5291 + 35999.0503 * t - 0.0001559 * t2 - 0.00000048 * t * t2;
    final l0 = 280.46645 + 36000.76983 * t + 0.0003032 * t2;
    double dl = (1.9146 - 0.004817 * t - 0.000014 * t2) * math.sin(dr * m);
    dl += (0.019993 - 0.000101 * t) * math.sin(dr * 2 * m) +
        0.00029 * math.sin(dr * 3 * m);
    double l = (l0 + dl) * dr;
    l = l - _pi * 2 * (l / (_pi * 2)).floor();
    return l;
  }

  static int _getSunLongitude(int dayNumber, int timeZone) {
    return ((_sunLongitude(dayNumber - 0.5 - timeZone / 24.0) / _pi) * 6)
        .floor();
  }

  static int _getLunarMonth11(int yy, int timeZone) {
    final off = _jdFromDate(31, 12, yy) - 2415021;
    final k = (off / 29.530588853).floor();
    int nm = _getNewMoonDay(k, timeZone);
    final sunLong = _getSunLongitude(nm, timeZone);
    if (sunLong >= 9) {
      nm = _getNewMoonDay(k - 1, timeZone);
    }
    return nm;
  }

  static int _getLeapMonthOffset(int a11, int timeZone) {
    final k = ((a11 - 2415021.076998695) / 29.530588853 + 0.5).floor();
    int last = 0;
    int i = 1;
    int arc = _getSunLongitude(_getNewMoonDay(k + i, timeZone), timeZone);
    do {
      last = arc;
      i++;
      arc = _getSunLongitude(_getNewMoonDay(k + i, timeZone), timeZone);
    } while (arc != last && i < 14);
    return i - 1;
  }

  static String getCanChiYear(int lunarYear) {
    return '${_can[lunarYear % 10]} ${_chi[lunarYear % 12]}';
  }

  static LunarDateInfo convertSolarToLunar(
    int dd,
    int mm,
    int yy, {
    int timeZone = _vnTz,
  }) {
    final dayNumber = _jdFromDate(dd, mm, yy);
    final k = ((dayNumber - 2415021.076998695) / 29.530588853).floor();
    int monthStart = _getNewMoonDay(k + 1, timeZone);
    if (monthStart > dayNumber) {
      monthStart = _getNewMoonDay(k, timeZone);
    }

    int a11 = _getLunarMonth11(yy, timeZone);
    int b11 = a11;
    int lunarYear;

    if (a11 >= monthStart) {
      lunarYear = yy;
      a11 = _getLunarMonth11(yy - 1, timeZone);
    } else {
      lunarYear = yy + 1;
      b11 = _getLunarMonth11(yy + 1, timeZone);
    }

    final lunarDay = dayNumber - monthStart + 1;
    final diff = ((monthStart - a11) / 29.0).floor();
    bool lunarLeap = false;
    int lunarMonth = diff + 11;

    if (b11 - a11 > 365) {
      final leapMonthDiff = _getLeapMonthOffset(a11, timeZone);
      if (diff >= leapMonthDiff) {
        lunarMonth = diff + 10;
        if (diff == leapMonthDiff) {
          lunarLeap = true;
        }
      }
    }

    if (lunarMonth > 12) {
      lunarMonth -= 12;
    }
    if (lunarMonth >= 11 && diff < 4) {
      lunarYear -= 1;
    }

    final canChiYear = getCanChiYear(lunarYear);
    final leapSuffix = lunarLeap ? ' (N)' : '';
    final shortLabel =
        lunarDay == 1 ? '$lunarDay/$lunarMonth$leapSuffix' : '$lunarDay';
    final fullLabel =
        '$lunarDay/$lunarMonth$leapSuffix/$lunarYear ÂL ($canChiYear)';

    return LunarDateInfo(
      day: lunarDay,
      month: lunarMonth,
      year: lunarYear,
      isLeap: lunarLeap,
      canChiYear: canChiYear,
      shortLabel: shortLabel,
      fullLabel: fullLabel,
    );
  }

  static LunarDateInfo fromIso(String isoDate) {
    final parts = isoDate.split('-');
    if (parts.length == 3) {
      final y = int.tryParse(parts[0]);
      final m = int.tryParse(parts[1]);
      final d = int.tryParse(parts[2]);
      if (y != null && m != null && d != null) {
        return convertSolarToLunar(d, m, y);
      }
    }
    final now = DateTime.now();
    return convertSolarToLunar(now.day, now.month, now.year);
  }

  /// Bộ ngày lễ Dương lịch Việt Nam & Quốc tế (tự động áp dụng cho mọi năm 1900–2100+)
  static const List<SystemHolidayDefinition> defaultSolarHolidays = [
    SystemHolidayDefinition(
      id: 'sys-s-0101',
      month: 1,
      day: 1,
      isLunar: false,
      title: 'Tết Dương lịch',
      note: 'Ngày đầu năm mới Dương lịch (New Year’s Day)',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-0109',
      month: 1,
      day: 9,
      isLunar: false,
      title: 'Ngày Học sinh – Sinh viên Việt Nam',
      note: 'Ngày truyền thống học sinh, sinh viên Việt Nam (9/1)',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-0203',
      month: 2,
      day: 3,
      isLunar: false,
      title: 'Ngày thành lập Đảng CSVN',
      note: 'Kỷ niệm ngày thành lập Đảng Cộng sản Việt Nam (3/2)',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-0214',
      month: 2,
      day: 14,
      isLunar: false,
      title: 'Lễ Tình nhân (Valentine)',
      note: 'Ngày lễ tình yêu quốc tế',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-0227',
      month: 2,
      day: 27,
      isLunar: false,
      title: 'Ngày Thầy thuốc Việt Nam',
      note: 'Tri ân đội ngũ y bác sĩ và nhân viên y tế Việt Nam',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-0308',
      month: 3,
      day: 8,
      isLunar: false,
      title: 'Ngày Quốc tế Phụ nữ',
      note: 'Tôn vinh phụ nữ trên toàn thế giới (8/3)',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-0314',
      month: 3,
      day: 14,
      isLunar: false,
      title: 'Valentine Trắng & Ngày Số Pi',
      note: 'White Day & Pi Day (3.14) quốc tế',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-0320',
      month: 3,
      day: 20,
      isLunar: false,
      title: 'Ngày Quốc tế Hạnh phúc',
      note: 'International Day of Happiness (Liên Hợp Quốc)',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-0322',
      month: 3,
      day: 22,
      isLunar: false,
      title: 'Ngày Nước Thế giới',
      note: 'World Water Day — nâng cao ý thức bảo vệ nguồn nước sạch',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-0326',
      month: 3,
      day: 26,
      isLunar: false,
      title: 'Ngày thành lập Đoàn TNCS HCM',
      note: 'Kỷ niệm ngày thành lập Đoàn Thanh niên Cộng sản Hồ Chí Minh',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-0401',
      month: 4,
      day: 1,
      isLunar: false,
      title: 'Ngày Cá tháng Tư',
      note: 'April Fools’ Day — ngày nói đùa vui vẻ quốc tế',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-0407',
      month: 4,
      day: 7,
      isLunar: false,
      title: 'Ngày Sức khỏe Thế giới',
      note: 'World Health Day (WHO)',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-0421',
      month: 4,
      day: 21,
      isLunar: false,
      title: 'Ngày Sách và Văn hóa đọc Việt Nam',
      note: 'Khuyến khích thói quen đọc sách và lan tỏa tri thức',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-0422',
      month: 4,
      day: 22,
      isLunar: false,
      title: 'Ngày Trái Đất (Earth Day)',
      note: 'Ngày hành động vì hành tinh xanh và môi trường',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-0423',
      month: 4,
      day: 23,
      isLunar: false,
      title: 'Ngày Sách và Bản quyền Thế giới',
      note: 'World Book and Copyright Day (UNESCO)',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-0430',
      month: 4,
      day: 30,
      isLunar: false,
      title: 'Ngày Giải phóng miền Nam',
      note: 'Kỷ niệm ngày thống nhất đất nước 30/4',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-0501',
      month: 5,
      day: 1,
      isLunar: false,
      title: 'Ngày Quốc tế Lao động',
      note: 'Ngày lễ Quốc tế Lao động 1/5',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-0507',
      month: 5,
      day: 7,
      isLunar: false,
      title: 'Ngày Chiến thắng Điện Biên Phủ',
      note: 'Kỷ niệm chiến thắng lịch sử Điện Biên Phủ (7/5/1954)',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-0515',
      month: 5,
      day: 15,
      isLunar: false,
      title: 'Ngày Quốc tế Gia đình',
      note: 'International Day of Families (Liên Hợp Quốc)',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-0519',
      month: 5,
      day: 19,
      isLunar: false,
      title: 'Ngày sinh Chủ tịch Hồ Chí Minh',
      note: 'Kỷ niệm ngày sinh Chủ tịch Hồ Chí Minh (19/5/1890)',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-0601',
      month: 6,
      day: 1,
      isLunar: false,
      title: 'Ngày Quốc tế Thiếu nhi',
      note: 'Ngày hội của thiếu nhi (1/6)',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-0605',
      month: 6,
      day: 5,
      isLunar: false,
      title: 'Ngày Môi trường Thế giới',
      note: 'World Environment Day (Liên Hợp Quốc)',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-0614',
      month: 6,
      day: 14,
      isLunar: false,
      title: 'Ngày Hiến máu Thế giới',
      note: 'World Blood Donor Day — tôn vinh nghĩa cử hiến máu cứu người',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-0621-vn',
      month: 6,
      day: 21,
      isLunar: false,
      title: 'Ngày Báo chí Cách mạng Việt Nam',
      note: 'Kỷ niệm ngày Báo chí Cách mạng Việt Nam (21/6)',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-0621-yoga',
      month: 6,
      day: 21,
      isLunar: false,
      title: 'Ngày Quốc tế Yoga',
      note: 'International Day of Yoga',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-0628',
      month: 6,
      day: 28,
      isLunar: false,
      title: 'Ngày Gia đình Việt Nam',
      note: 'Tôn vinh giá trị truyền thống và yêu thương gia đình Việt',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-0706',
      month: 7,
      day: 6,
      isLunar: false,
      title: 'Ngày Quốc tế Nụ hôn',
      note: 'International Kissing Day',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-0711',
      month: 7,
      day: 11,
      isLunar: false,
      title: 'Ngày Dân số Thế giới',
      note: 'World Population Day (Liên Hợp Quốc)',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-0727',
      month: 7,
      day: 27,
      isLunar: false,
      title: 'Ngày Thương binh – Liệt sĩ',
      note: 'Ngày tri ân các anh hùng liệt sĩ, thương binh Việt Nam (27/7)',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-0730',
      month: 7,
      day: 30,
      isLunar: false,
      title: 'Ngày Quốc tế Tình bạn',
      note: 'International Day of Friendship (Liên Hợp Quốc)',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-0812',
      month: 8,
      day: 12,
      isLunar: false,
      title: 'Ngày Quốc tế Thanh niên',
      note: 'International Youth Day (Liên Hợp Quốc)',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-0819-vn',
      month: 8,
      day: 19,
      isLunar: false,
      title: 'Ngày Cách mạng Tháng Tám',
      note: 'Kỷ niệm Cách mạng Tháng Tám thành công (19/8/1945)',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-0819-photo',
      month: 8,
      day: 19,
      isLunar: false,
      title: 'Ngày Nhiếp ảnh Thế giới',
      note: 'World Photography Day',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-0902',
      month: 9,
      day: 2,
      isLunar: false,
      title: 'Ngày Quốc khánh Việt Nam',
      note: 'Kỷ niệm ngày Quốc khánh nước CHXHCN Việt Nam',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-0908',
      month: 9,
      day: 8,
      isLunar: false,
      title: 'Ngày Quốc tế Xóa mù chữ',
      note: 'International Literacy Day (UNESCO)',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-0921',
      month: 9,
      day: 21,
      isLunar: false,
      title: 'Ngày Quốc tế Hòa bình',
      note: 'International Day of Peace (Liên Hợp Quốc)',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-0927',
      month: 9,
      day: 27,
      isLunar: false,
      title: 'Ngày Du lịch Thế giới',
      note: 'World Tourism Day (UNWTO)',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-1001',
      month: 10,
      day: 1,
      isLunar: false,
      title: 'Ngày Quốc tế Người cao tuổi',
      note: 'International Day of Older Persons',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-1010-hn',
      month: 10,
      day: 10,
      isLunar: false,
      title: 'Ngày Giải phóng Thủ đô',
      note: 'Kỷ niệm ngày Giải phóng Thủ đô Hà Nội (10/10/1954)',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-1010-mh',
      month: 10,
      day: 10,
      isLunar: false,
      title: 'Ngày Sức khỏe Tâm thần Thế giới',
      note: 'World Mental Health Day — chăm sóc sức khỏe tinh thần',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-1013',
      month: 10,
      day: 13,
      isLunar: false,
      title: 'Ngày Doanh nhân Việt Nam',
      note: 'Tôn vinh cộng đồng doanh nhân Việt Nam (13/10)',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-1016',
      month: 10,
      day: 16,
      isLunar: false,
      title: 'Ngày Lương thực Thế giới',
      note: 'World Food Day (FAO)',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-1020',
      month: 10,
      day: 20,
      isLunar: false,
      title: 'Ngày Phụ nữ Việt Nam',
      note: 'Kỷ niệm ngày thành lập Hội LHPN Việt Nam',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-1031',
      month: 10,
      day: 31,
      isLunar: false,
      title: 'Lễ hội Halloween',
      note: 'Lễ hội hóa trang Halloween quốc tế (31/10)',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-1109',
      month: 11,
      day: 9,
      isLunar: false,
      title: 'Ngày Pháp luật Việt Nam',
      note: 'Tôn vinh Hiến pháp và pháp luật nước CHXHCN Việt Nam (9/11)',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-1111',
      month: 11,
      day: 11,
      isLunar: false,
      title: 'Ngày Độc thân (Singles’ Day)',
      note: 'Ngày lễ Độc thân quốc tế 11/11',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-1113',
      month: 11,
      day: 13,
      isLunar: false,
      title: 'Ngày Tử tế Thế giới',
      note: 'World Kindness Day — lan tỏa sự tử tế mỗi ngày',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-1119-men',
      month: 11,
      day: 19,
      isLunar: false,
      title: 'Ngày Quốc tế Nam giới',
      note: 'International Men’s Day — tôn vinh phái mạnh (19/11)',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-1119-toilet',
      month: 11,
      day: 19,
      isLunar: false,
      title: 'Ngày Nhà vệ sinh Thế giới',
      note: 'World Toilet Day (Liên Hợp Quốc — vệ sinh & sức khỏe cộng đồng)',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-1120',
      month: 11,
      day: 20,
      isLunar: false,
      title: 'Ngày Nhà giáo Việt Nam',
      note: 'Ngày tri ân các thầy cô giáo (20/11)',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-1124',
      month: 11,
      day: 24,
      isLunar: false,
      title: 'Ngày Văn hóa Việt Nam',
      note: 'Kỷ niệm Hội nghị Văn hóa toàn quốc đầu tiên (24/11/1946)',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-1201',
      month: 12,
      day: 1,
      isLunar: false,
      title: 'Ngày Thế giới Phòng chống AIDS',
      note: 'World AIDS Day',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-1203',
      month: 12,
      day: 3,
      isLunar: false,
      title: 'Ngày Quốc tế Người khuyết tật',
      note: 'International Day of Persons with Disabilities (Liên Hợp Quốc)',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-1210',
      month: 12,
      day: 10,
      isLunar: false,
      title: 'Ngày Quốc tế Nhân quyền',
      note: 'Human Rights Day (Liên Hợp Quốc)',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-1222',
      month: 12,
      day: 22,
      isLunar: false,
      title: 'Ngày thành lập QĐND Việt Nam',
      note: 'Ngày thành lập Quân đội Nhân dân Việt Nam & Quốc phòng toàn dân',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-1224',
      month: 12,
      day: 24,
      isLunar: false,
      title: 'Đêm Giáng sinh (Christmas Eve)',
      note: 'Đêm trước lễ Giáng sinh an lành',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-1225',
      month: 12,
      day: 25,
      isLunar: false,
      title: 'Lễ Giáng sinh',
      note: 'Giáng sinh an lành (Christmas Day)',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-1231',
      month: 12,
      day: 31,
      isLunar: false,
      title: 'Đêm Giao thừa Dương lịch',
      note: 'New Year’s Eve — chào đón năm mới sắp đến',
    ),
  ];

  /// 14 ngày lễ Âm lịch truyền thống Việt Nam (tự động quy đổi chính xác theo từng năm, kể cả 2034+)
  static const List<SystemHolidayDefinition> defaultLunarHolidays = [
    SystemHolidayDefinition(
      id: 'sys-l-0101',
      month: 1,
      day: 1,
      isLunar: true,
      title: 'Mùng 1 Tết Nguyên Đán',
      note: 'Chúc mừng năm mới Âm lịch!',
    ),
    SystemHolidayDefinition(
      id: 'sys-l-0102',
      month: 1,
      day: 2,
      isLunar: true,
      title: 'Mùng 2 Tết Nguyên Đán',
      note: 'Mùng 2 Tết cổ truyền',
    ),
    SystemHolidayDefinition(
      id: 'sys-l-0103',
      month: 1,
      day: 3,
      isLunar: true,
      title: 'Mùng 3 Tết Nguyên Đán',
      note: 'Mùng 3 Tết cổ truyền',
    ),
    SystemHolidayDefinition(
      id: 'sys-l-0115',
      month: 1,
      day: 15,
      isLunar: true,
      title: 'Rằm tháng Giêng',
      note: 'Tết Nguyên Tiêu (15/1 Âm lịch)',
    ),
    SystemHolidayDefinition(
      id: 'sys-l-0303',
      month: 3,
      day: 3,
      isLunar: true,
      title: 'Tết Hàn Thực',
      note: 'Tết bánh trôi bánh chay (3/3 Âm lịch)',
    ),
    SystemHolidayDefinition(
      id: 'sys-l-0310',
      month: 3,
      day: 10,
      isLunar: true,
      title: 'Giỗ Tổ Hùng Vương',
      note: 'Lễ hội Đền Hùng (10/3 Âm lịch)',
    ),
    SystemHolidayDefinition(
      id: 'sys-l-0415',
      month: 4,
      day: 15,
      isLunar: true,
      title: 'Lễ Phật Đản',
      note: 'Đại lễ Phật Đản Vesak (15/4 Âm lịch)',
    ),
    SystemHolidayDefinition(
      id: 'sys-l-0505',
      month: 5,
      day: 5,
      isLunar: true,
      title: 'Tết Đoan Ngọ',
      note: 'Tết diệt sâu bọ giữa năm (5/5 Âm lịch)',
    ),
    SystemHolidayDefinition(
      id: 'sys-l-0707',
      month: 7,
      day: 7,
      isLunar: true,
      title: 'Lễ Thất Tịch',
      note: 'Ngày Ngưu Lang – Chức Nữ (7/7 Âm lịch)',
    ),
    SystemHolidayDefinition(
      id: 'sys-l-0715',
      month: 7,
      day: 15,
      isLunar: true,
      title: 'Lễ Vu Lan',
      note: 'Mùa báo hiếu (15/7 Âm lịch)',
    ),
    SystemHolidayDefinition(
      id: 'sys-l-0815',
      month: 8,
      day: 15,
      isLunar: true,
      title: 'Tết Trung Thu',
      note: 'Tết Đoàn viên (15/8 Âm lịch)',
    ),
    SystemHolidayDefinition(
      id: 'sys-l-0909',
      month: 9,
      day: 9,
      isLunar: true,
      title: 'Tết Trùng Cửu',
      note: 'Lễ Trùng Dương (9/9 Âm lịch)',
    ),
    SystemHolidayDefinition(
      id: 'sys-l-1010',
      month: 10,
      day: 10,
      isLunar: true,
      title: 'Tết Cơm Mới',
      note: 'Tết Trùng Thập (10/10 Âm lịch)',
    ),
    SystemHolidayDefinition(
      id: 'sys-l-1223',
      month: 12,
      day: 23,
      isLunar: true,
      title: 'Ông Công Ông Táo',
      note: 'Tiễn Táo Quân chầu trời (23/12 Âm lịch)',
    ),
  ];

  /// Tính ngày thứ N của một thứ trong tuần trong tháng (vd: Chủ nhật thứ 2 của tháng 5).
  static int _nthWeekdayOfMonth(int year, int month, int weekday, int nth) {
    final firstWd = DateTime(year, month, 1).weekday;
    final offset = (weekday - firstWd + 7) % 7;
    return 1 + offset + (nth - 1) * 7;
  }

  /// Tổng hợp toàn bộ định nghĩa ngày lễ hệ thống đang hiệu lực sau khi áp dụng bản chỉnh sửa của Admin.
  static List<SystemHolidayDefinition> getEffectiveHolidayDefinitions([
    List<SystemHolidayOverrideModel> overrides = const [],
  ]) {
    final overrideById = <String, SystemHolidayOverrideModel>{
      for (final o in overrides) o.id: o,
    };

    final list = <SystemHolidayDefinition>[];

    for (final def in [...defaultSolarHolidays, ...defaultLunarHolidays]) {
      final ov = overrideById[def.id];
      if (ov != null) {
        if (ov.isDeleted) continue;
        list.add(
          SystemHolidayDefinition(
            id: def.id,
            title: ov.title.isNotEmpty ? ov.title : def.title,
            note: ov.note,
            month: ov.month.clamp(1, 12),
            day: ov.day.clamp(1, 31),
            isLunar: ov.isLunar,
            isCustomSystem: false,
            isOverridden: true,
          ),
        );
      } else {
        list.add(def);
      }
    }

    for (final ov in overrides) {
      if (ov.isCustomSystem && !ov.isDeleted && ov.title.isNotEmpty) {
        list.add(
          SystemHolidayDefinition(
            id: ov.id,
            title: ov.title,
            note: ov.note,
            month: ov.month.clamp(1, 12),
            day: ov.day.clamp(1, 31),
            isLunar: ov.isLunar,
            isCustomSystem: true,
            isOverridden: false,
          ),
        );
      }
    }

    list.sort((a, b) {
      if (a.isLunar != b.isLunar) return a.isLunar ? 1 : -1;
      final mc = a.month.compareTo(b.month);
      if (mc != 0) return mc;
      return a.day.compareTo(b.day);
    });
    return list;
  }

  /// Trả về danh sách ngày lễ hệ thống cho một ngày cụ thể (gồm cả Dương lịch & Âm lịch VN),
  /// đã áp dụng đầy đủ bản chỉnh sửa / thêm mới / ẩn ngày lễ của Admin.
  static List<SystemHolidayItem> getSystemHolidaysForDate(
    int year,
    int month,
    int day, {
    List<SystemHolidayOverrideModel> overrides = const [],
  }) {
    final iso =
        '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
    final results = <SystemHolidayItem>[];
    final defs = getEffectiveHolidayDefinitions(overrides);
    final maxSolarDay = DateTime(year, month + 1, 0).day;
    final lunar = convertSolarToLunar(day, month, year);

    for (final def in defs) {
      if (!def.isLunar) {
        final clampedDay = def.day > maxSolarDay ? maxSolarDay : def.day;
        if (def.month == month && clampedDay == day) {
          results.add(
            SystemHolidayItem(
              id: '${def.id}-$year',
              baseId: def.id,
              displayDate: iso,
              title: def.title,
              note: def.note,
              isLunarHoliday: false,
              month: def.month,
              day: def.day,
              isCustomSystem: def.isCustomSystem,
            ),
          );
        }
      } else if (!lunar.isLeap) {
        if (def.month == lunar.month && def.day == lunar.day) {
          results.add(
            SystemHolidayItem(
              id: '${def.id}-$year',
              baseId: def.id,
              displayDate: iso,
              title: def.title,
              note: def.note,
              isLunarHoliday: true,
              month: def.month,
              day: def.day,
              isCustomSystem: def.isCustomSystem,
            ),
          );
        }
      }
    }

    // Các ngày lễ quốc tế tính động theo thứ trong tuần (Ngày của Mẹ, Ngày của Cha, Black Friday)
    final deletedIds = {
      for (final o in overrides)
        if (o.isDeleted) o.id,
    };
    if (month == 5 &&
        day == _nthWeekdayOfMonth(year, 5, DateTime.sunday, 2) &&
        !deletedIds.contains('sys-f-mothers-day')) {
      results.add(
        SystemHolidayItem(
          id: 'sys-f-mothers-day-$year',
          baseId: 'sys-f-mothers-day',
          displayDate: iso,
          title: 'Ngày của Mẹ (Mother’s Day)',
          note: 'Chủ nhật thứ 2 của tháng 5 — tri ân tình yêu thương của Mẹ',
          isLunarHoliday: false,
          month: month,
          day: day,
        ),
      );
    }
    if (month == 6 &&
        day == _nthWeekdayOfMonth(year, 6, DateTime.sunday, 3) &&
        !deletedIds.contains('sys-f-fathers-day')) {
      results.add(
        SystemHolidayItem(
          id: 'sys-f-fathers-day-$year',
          baseId: 'sys-f-fathers-day',
          displayDate: iso,
          title: 'Ngày của Cha (Father’s Day)',
          note: 'Chủ nhật thứ 3 của tháng 6 — tri ân công ơn của Cha',
          isLunarHoliday: false,
          month: month,
          day: day,
        ),
      );
    }
    if (month == 11 &&
        day == _nthWeekdayOfMonth(year, 11, DateTime.friday, 4) &&
        !deletedIds.contains('sys-f-black-friday')) {
      results.add(
        SystemHolidayItem(
          id: 'sys-f-black-friday-$year',
          baseId: 'sys-f-black-friday',
          displayDate: iso,
          title: 'Black Friday (Thứ Sáu Đen tối)',
          note: 'Thứ Sáu thứ 4 của tháng 11 — ngày hội mua sắm quốc tế',
          isLunarHoliday: false,
          month: month,
          day: day,
        ),
      );
    }

    return results;
  }
}
