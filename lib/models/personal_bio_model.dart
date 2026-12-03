import 'package:material_ui/material_ui.dart';

import '../core/utils/date_utils.dart';

/// Một mục lý lịch tùy chỉnh do người dùng tự thêm vào hồ sơ cá nhân
/// (VD: "Cung hoàng đạo", "MBTI", "Cỡ áo", "Biển số xe", "Mã số sinh viên"...).
class CustomBioField {
  const CustomBioField({
    required this.id,
    required this.label,
    required this.value,
  });

  final String id;
  final String label;
  final String value;

  Map<String, dynamic> toMap() => {
        'id': id,
        'label': label,
        'value': value,
      };

  factory CustomBioField.fromMap(Map<String, dynamic> map) {
    return CustomBioField(
      id: (map['id'] as String? ?? '').trim(),
      label: (map['label'] as String? ?? '').trim(),
      value: (map['value'] as String? ?? '').trim(),
    );
  }

  CustomBioField copyWith({
    String? id,
    String? label,
    String? value,
  }) {
    return CustomBioField(
      id: id ?? this.id,
      label: label ?? this.label,
      value: value ?? this.value,
    );
  }
}

/// Hồ sơ lý lịch cá nhân chi tiết lưu trong tài khoản người dùng (`users/{uid}`).
class PersonalBioModel {
  const PersonalBioModel({
    this.birthDate = '',
    this.gender = '',
    this.hometown = '',
    this.currentAddress = '',
    this.bloodType = '',
    this.phone = '',
    this.occupation = '',
    this.hobbies = '',
    this.medicalNotes = '',
    this.emergencyContact = '',
    this.bio = '',
    this.customFields = const <CustomBioField>[],
  });

  final String birthDate; // YYYY-MM-DD
  final String gender;
  final String hometown;
  final String currentAddress;
  final String bloodType;
  final String phone;
  final String occupation;
  final String hobbies;
  final String medicalNotes;
  final String emergencyContact;
  final String bio;
  final List<CustomBioField> customFields;

  static const List<String> genderPresets = [
    'Nam',
    'Nữ',
    'Khác',
    'Không muốn tiết lộ',
  ];
  static const List<String> bloodTypePresets = [
    'A+',
    'A-',
    'B+',
    'B-',
    'AB+',
    'AB-',
    'O+',
    'O-',
    'Chưa rõ',
  ];

  /// 63 Tỉnh / Thành phố Việt Nam (6 TP trực thuộc TW đặt đầu để chọn siêu nhanh).
  static const List<String> vietnamProvinces = [
    'TP. Hồ Chí Minh',
    'Hà Nội',
    'Đà Nẵng',
    'Hải Phòng',
    'Cần Thơ',
    'TP. Huế',
    'An Giang',
    'Bà Rịa - Vũng Tàu',
    'Bắc Giang',
    'Bắc Kạn',
    'Bạc Liêu',
    'Bắc Ninh',
    'Bến Tre',
    'Bình Định',
    'Bình Dương',
    'Bình Phước',
    'Bình Thuận',
    'Cà Mau',
    'Cao Bằng',
    'Đắk Lắk',
    'Đắk Nông',
    'Điện Biên',
    'Đồng Nai',
    'Đồng Tháp',
    'Gia Lai',
    'Hà Giang',
    'Hà Nam',
    'Hà Tĩnh',
    'Hải Dương',
    'Hậu Giang',
    'Hòa Bình',
    'Hưng Yên',
    'Khánh Hòa',
    'Kiên Giang',
    'Kon Tum',
    'Lai Châu',
    'Lâm Đồng',
    'Lạng Sơn',
    'Lào Cai',
    'Long An',
    'Nam Định',
    'Nghệ An',
    'Ninh Bình',
    'Ninh Thuận',
    'Phú Thọ',
    'Phú Yên',
    'Quảng Bình',
    'Quảng Nam',
    'Quảng Ngãi',
    'Quảng Ninh',
    'Quảng Trị',
    'Sóc Trăng',
    'Sơn La',
    'Tây Ninh',
    'Thái Bình',
    'Thái Nguyên',
    'Thanh Hóa',
    'Tiền Giang',
    'Trà Vinh',
    'Tuyên Quang',
    'Vĩnh Long',
    'Vĩnh Phúc',
    'Yên Bái',
  ];

  static const List<String> occupationPresets = [
    'Học sinh',
    'Sinh viên',
    'Lập trình viên / IT',
    'Kỹ sư',
    'Nhân viên văn phòng',
    'Kinh doanh / Bán hàng',
    'Thiết kế / Sáng tạo',
    'Marketing / Truyền thông',
    'Tài chính / Kế toán',
    'Giáo viên / Giảng viên',
    'Bác sĩ / Y tế',
    'Luật sư / Pháp lý',
    'Kiến trúc / Xây dựng',
    'Du lịch / Khách sạn',
    'Freelancer',
    'Chủ doanh nghiệp',
    'Nội trợ',
  ];

  static const List<String> hobbyPresets = [
    'Đọc sách',
    'Chạy bộ',
    'Tập Gym',
    'Nghe nhạc',
    'Xem phim',
    'Du lịch',
    'Chụp ảnh',
    'Nấu ăn',
    'Lập trình',
    'Chơi game',
    'Cầu lông',
    'Bóng đá',
    'Vẽ / Thiết kế',
    'Cà phê',
    'Học ngoại ngữ',
    'Thiền / Yoga',
  ];

  static const List<String> medicalNotePresets = [
    'Không có dị ứng',
    'Cận thị',
    'Dị ứng hải sản',
    'Dị ứng thời tiết / phấn hoa',
    'Dị ứng thuốc kháng sinh',
    'Dị ứng sữa / đậu phộng',
    'Huyết áp thấp',
    'Đau dạ dày',
  ];

  static const Map<String, List<String>> customFieldValuePresets = {
    'Cung hoàng đạo': [
      'Bạch Dương',
      'Kim Ngưu',
      'Song Tử',
      'Cự Giải',
      'Sư Tử',
      'Xử Nữ',
      'Thiên Bình',
      'Bọ Cạp',
      'Nhân Mã',
      'Ma Kết',
      'Bảo Bình',
      'Song Ngư',
    ],
    'MBTI': [
      'INTJ',
      'INTP',
      'ENTJ',
      'ENTP',
      'INFJ',
      'INFP',
      'ENFJ',
      'ENFP',
      'ISTJ',
      'ISFJ',
      'ESTJ',
      'ESFJ',
      'ISTP',
      'ISFP',
      'ESTP',
      'ESFP',
    ],
    'Tình trạng mối quan hệ': [
      'Độc thân',
      'Đang hẹn hò',
      'Đã kết hôn',
      'Phức tạp',
    ],
    'Quốc tịch': [
      'Việt Nam',
      'Mỹ',
      'Nhật Bản',
      'Hàn Quốc',
      'Úc',
      'Singapore',
      'Anh',
      'Canada',
    ],
    'Dân tộc': [
      'Kinh',
      'Tày',
      'Thái',
      'Mường',
      'Khmer',
      'Hoa',
      'Nùng',
      'H\'Mông',
    ],
  };

  bool get isEmpty => filledBuiltInEntries.isEmpty && customFields.isEmpty;

  int get totalFilledCount => filledBuiltInEntries.length + customFields.length;

  /// Danh sách các mục cơ bản đã có dữ liệu để hiển thị gọn gàng trên thẻ Hồ sơ lý lịch.
  List<({String label, String value, IconData icon})> get filledBuiltInEntries {
    final items = <({String label, String value, IconData icon})>[];
    if (birthDate.trim().isNotEmpty) {
      final parsed = DateTime.tryParse('${birthDate.trim()}T00:00:00');
      final formatted = parsed != null
          ? AppDateUtils.formatVn(birthDate.trim())
          : birthDate.trim();
      items.add((
        label: 'Ngày sinh',
        value: formatted,
        icon: Icons.cake_outlined,
      ));
    }
    if (gender.trim().isNotEmpty) {
      items.add((
        label: 'Giới tính',
        value: gender.trim(),
        icon: Icons.wc_rounded,
      ));
    }
    if (hometown.trim().isNotEmpty) {
      items.add((
        label: 'Quê quán',
        value: hometown.trim(),
        icon: Icons.location_city_rounded,
      ));
    }
    if (currentAddress.trim().isNotEmpty) {
      items.add((
        label: 'Nơi ở hiện tại',
        value: currentAddress.trim(),
        icon: Icons.home_outlined,
      ));
    }
    if (bloodType.trim().isNotEmpty) {
      items.add((
        label: 'Nhóm máu',
        value: bloodType.trim(),
        icon: Icons.bloodtype_outlined,
      ));
    }
    if (phone.trim().isNotEmpty) {
      items.add((
        label: 'Số điện thoại',
        value: phone.trim(),
        icon: Icons.phone_outlined,
      ));
    }
    if (occupation.trim().isNotEmpty) {
      items.add((
        label: 'Nghề nghiệp / Học vấn',
        value: occupation.trim(),
        icon: Icons.work_outline_rounded,
      ));
    }
    if (hobbies.trim().isNotEmpty) {
      items.add((
        label: 'Sở thích',
        value: hobbies.trim(),
        icon: Icons.interests_outlined,
      ));
    }
    if (medicalNotes.trim().isNotEmpty) {
      items.add((
        label: 'Dị ứng / Lưu ý y tế',
        value: medicalNotes.trim(),
        icon: Icons.medical_information_outlined,
      ));
    }
    if (emergencyContact.trim().isNotEmpty) {
      items.add((
        label: 'Liên hệ khẩn cấp',
        value: emergencyContact.trim(),
        icon: Icons.emergency_outlined,
      ));
    }
    if (bio.trim().isNotEmpty) {
      items.add((
        label: 'Giới thiệu bản thân',
        value: bio.trim(),
        icon: Icons.format_quote_rounded,
      ));
    }
    return items;
  }

  Map<String, dynamic> toBioMap() => {
        'birthDate': birthDate.trim(),
        'gender': gender.trim(),
        'hometown': hometown.trim(),
        'currentAddress': currentAddress.trim(),
        'bloodType': bloodType.trim(),
        'phone': phone.trim(),
        'occupation': occupation.trim(),
        'hobbies': hobbies.trim(),
        'medicalNotes': medicalNotes.trim(),
        'emergencyContact': emergencyContact.trim(),
        'bio': bio.trim(),
      };

  List<Map<String, dynamic>> toCustomFieldsList() => customFields
      .where((f) => f.label.trim().isNotEmpty && f.value.trim().isNotEmpty)
      .map((f) => f.toMap())
      .toList();

  factory PersonalBioModel.fromUserData(Map<String, dynamic>? userData) {
    if (userData == null) return const PersonalBioModel();
    final rawBio = userData['personalBio'];
    final bioMap = rawBio is Map
        ? rawBio.map((k, v) => MapEntry(k.toString(), v))
        : const <String, dynamic>{};

    final topBirth = (userData['birthDate'] as String? ?? '').trim();
    final nestedBirth = (bioMap['birthDate'] as String? ?? '').trim();
    final effectiveBirth = nestedBirth.isNotEmpty ? nestedBirth : topBirth;

    final rawCustom = userData['customBioFields'];
    final customList = <CustomBioField>[];
    if (rawCustom is List) {
      for (final item in rawCustom) {
        if (item is Map) {
          final parsed = CustomBioField.fromMap(
            item.map((k, v) => MapEntry(k.toString(), v)),
          );
          if (parsed.label.isNotEmpty && parsed.value.isNotEmpty) {
            customList.add(parsed);
          }
        }
      }
    }

    return PersonalBioModel(
      birthDate: effectiveBirth,
      gender: (bioMap['gender'] as String? ?? '').trim(),
      hometown: (bioMap['hometown'] as String? ?? '').trim(),
      currentAddress: (bioMap['currentAddress'] as String? ?? '').trim(),
      bloodType: (bioMap['bloodType'] as String? ?? '').trim(),
      phone: (bioMap['phone'] as String? ?? '').trim(),
      occupation: (bioMap['occupation'] as String? ?? '').trim(),
      hobbies: (bioMap['hobbies'] as String? ?? '').trim(),
      medicalNotes: (bioMap['medicalNotes'] as String? ?? '').trim(),
      emergencyContact: (bioMap['emergencyContact'] as String? ?? '').trim(),
      bio: (bioMap['bio'] as String? ?? '').trim(),
      customFields: customList,
    );
  }

  PersonalBioModel copyWith({
    String? birthDate,
    String? gender,
    String? hometown,
    String? currentAddress,
    String? bloodType,
    String? phone,
    String? occupation,
    String? hobbies,
    String? medicalNotes,
    String? emergencyContact,
    String? bio,
    List<CustomBioField>? customFields,
  }) {
    return PersonalBioModel(
      birthDate: birthDate ?? this.birthDate,
      gender: gender ?? this.gender,
      hometown: hometown ?? this.hometown,
      currentAddress: currentAddress ?? this.currentAddress,
      bloodType: bloodType ?? this.bloodType,
      phone: phone ?? this.phone,
      occupation: occupation ?? this.occupation,
      hobbies: hobbies ?? this.hobbies,
      medicalNotes: medicalNotes ?? this.medicalNotes,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      bio: bio ?? this.bio,
      customFields: customFields ?? this.customFields,
    );
  }
}
