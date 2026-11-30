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

  /// 10 ngày lễ Dương lịch gốc chuẩn Việt Nam (tự động áp dụng cho mọi năm 1900–2100+)
  static const List<SystemHolidayDefinition> defaultSolarHolidays = [
    SystemHolidayDefinition(
      id: 'sys-s-0101',
      month: 1,
      day: 1,
      isLunar: false,
      title: 'Tết Dương lịch',
      note: 'Ngày đầu năm mới Dương lịch',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-0214',
      month: 2,
      day: 14,
      isLunar: false,
      title: 'Lễ Tình nhân (Valentine)',
      note: 'Ngày lễ tình yêu',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-0308',
      month: 3,
      day: 8,
      isLunar: false,
      title: 'Ngày Quốc tế Phụ nữ',
      note: 'Tôn vinh phụ nữ trên toàn thế giới',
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
      id: 'sys-s-0601',
      month: 6,
      day: 1,
      isLunar: false,
      title: 'Ngày Quốc tế Thiếu nhi',
      note: 'Ngày hội của thiếu nhi',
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
      id: 'sys-s-1020',
      month: 10,
      day: 20,
      isLunar: false,
      title: 'Ngày Phụ nữ Việt Nam',
      note: 'Kỷ niệm ngày thành lập Hội LHPN Việt Nam',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-1120',
      month: 11,
      day: 20,
      isLunar: false,
      title: 'Ngày Nhà giáo Việt Nam',
      note: 'Ngày tri ân các thầy cô giáo',
    ),
    SystemHolidayDefinition(
      id: 'sys-s-1225',
      month: 12,
      day: 25,
      isLunar: false,
      title: 'Lễ Giáng sinh',
      note: 'Giáng sinh an lành',
    ),
  ];

  /// 8 ngày lễ Âm lịch gốc chuẩn Việt Nam (tự động quy đổi chính xác theo từng năm, kể cả 2034+)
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
      id: 'sys-l-0310',
      month: 3,
      day: 10,
      isLunar: true,
      title: 'Giỗ Tổ Hùng Vương',
      note: 'Lễ hội Đền Hùng (10/3 Âm lịch)',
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
      id: 'sys-l-1223',
      month: 12,
      day: 23,
      isLunar: true,
      title: 'Ông Công Ông Táo',
      note: 'Tiễn Táo Quân chầu trời (23/12 Âm lịch)',
    ),
  ];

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

    return results;
  }
}
