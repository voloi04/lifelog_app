import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../models/personal_bio_model.dart';
import '../../widgets/cute_date_time_picker.dart';

const List<String> _kCustomFieldLabelSuggestions = [
  'MBTI',
  'Cung hoàng đạo',
  'Cỡ áo / giày',
  'Biển số xe',
  'Mã số SV / NV',
  'Món ăn yêu thích',
  'Sách yêu thích',
  'Mạng xã hội',
];

/// Bottom sheet chỉnh sửa toàn bộ các trường lý lịch cơ bản của người dùng.
Future<void> showEditPersonalBioSheet(
  BuildContext context, {
  required PersonalBioModel initial,
  required Future<void> Function(PersonalBioModel updated) onSave,
}) {
  FocusManager.instance.primaryFocus?.unfocus();
  String birthDate = initial.birthDate.trim();
  String gender = initial.gender.trim();
  String bloodType = initial.bloodType.trim();

  final hometownCtrl = TextEditingController(text: initial.hometown);
  final addressCtrl = TextEditingController(text: initial.currentAddress);
  final phoneCtrl = TextEditingController(text: initial.phone);
  final occupationCtrl = TextEditingController(text: initial.occupation);
  final hobbiesCtrl = TextEditingController(text: initial.hobbies);
  final medicalCtrl = TextEditingController(text: initial.medicalNotes);
  final emergencyCtrl = TextEditingController(text: initial.emergencyContact);
  final bioCtrl = TextEditingController(text: initial.bio);
  bool saving = false;

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setModalState) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        final birthParsed = birthDate.isNotEmpty
            ? DateTime.tryParse('${birthDate}T00:00:00')
            : null;
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(ctx).size.height * 0.92,
            ),
            decoration: BoxDecoration(
              color: Theme.of(ctx).colorScheme.surface,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade400.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 12, 10),
                  child: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          gradient: AppTheme.cutePinkGradient,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.badge_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Chỉnh sửa Hồ sơ Lý lịch',
                              style: TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              'Lưu trữ thông tin cá nhân chỉ riêng bạn xem được',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(ctx),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Flexible(
                  // unslop-anything-ignore unvirtualized-list (form lý lịch cố định với chip nhóm máu/giới tính)
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Ngày sinh
                        Text(
                          'Ngày sinh',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? Colors.grey.shade300
                                : Colors.grey.shade700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () async {
                                  final now = DateTime.now();
                                  final picked = await showCuteDatePicker(
                                    context: ctx,
                                    initialDate: birthParsed ??
                                        DateTime(now.year - 20, 1, 1),
                                    firstDate: DateTime(1920),
                                    lastDate: now,
                                    helpText: 'Chọn ngày sinh của bạn',
                                  );
                                  if (picked != null) {
                                    setModalState(
                                      () => birthDate =
                                          AppDateUtils.toIsoDate(picked),
                                    );
                                  }
                                },
                                icon: const Icon(Icons.cake_outlined, size: 17),
                                label: Text(
                                  birthParsed != null
                                      ? AppDateUtils.formatVn(birthDate)
                                      : 'Chọn ngày tháng năm sinh',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                              ),
                            ),
                            if (birthDate.isNotEmpty) ...[
                              const SizedBox(width: 6),
                              IconButton(
                                tooltip: 'Xóa ngày sinh',
                                onPressed: () =>
                                    setModalState(() => birthDate = ''),
                                icon: const Icon(
                                  Icons.clear_rounded,
                                  size: 19,
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 14),

                        // Giới tính
                        Text(
                          'Giới tính',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? Colors.grey.shade300
                                : Colors.grey.shade700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: PersonalBioModel.genderPresets.map((g) {
                            final selected = gender == g;
                            return ChoiceChip(
                              label: Text(
                                g,
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: selected ? Colors.white : null,
                                ),
                              ),
                              selected: selected,
                              selectedColor: AppTheme.primaryDeep,
                              onSelected: (v) =>
                                  setModalState(() => gender = v ? g : ''),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 14),

                        // Nhóm máu
                        Text(
                          'Nhóm máu',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? Colors.grey.shade300
                                : Colors.grey.shade700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: PersonalBioModel.bloodTypePresets.map((bt) {
                            final selected = bloodType == bt;
                            return ChoiceChip(
                              label: Text(
                                bt,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: selected ? Colors.white : null,
                                ),
                              ),
                              selected: selected,
                              selectedColor: AppTheme.accentCoral,
                              onSelected: (v) =>
                                  setModalState(() => bloodType = v ? bt : ''),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 14),

                        TextField(
                          controller: hometownCtrl,
                          maxLength: 100,
                          decoration: const InputDecoration(
                            labelText: 'Quê quán',
                            hintText: 'VD: Bình Định, Việt Nam',
                            prefixIcon: Icon(Icons.location_city_rounded, size: 19),
                            counterText: '',
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: addressCtrl,
                          maxLength: 140,
                          decoration: const InputDecoration(
                            labelText: 'Nơi ở hiện tại',
                            hintText: 'VD: TP. Thủ Đức, TP. Hồ Chí Minh',
                            prefixIcon: Icon(Icons.home_outlined, size: 19),
                            counterText: '',
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: phoneCtrl,
                          maxLength: 30,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                            labelText: 'Số điện thoại',
                            hintText: 'VD: 09xx xxx xxx',
                            prefixIcon: Icon(Icons.phone_outlined, size: 19),
                            counterText: '',
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: occupationCtrl,
                          maxLength: 120,
                          decoration: const InputDecoration(
                            labelText: 'Nghề nghiệp / Trường học',
                            hintText: 'VD: Sinh viên CNTT / Lập trình viên',
                            prefixIcon:
                                Icon(Icons.work_outline_rounded, size: 19),
                            counterText: '',
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: hobbiesCtrl,
                          maxLength: 180,
                          decoration: const InputDecoration(
                            labelText: 'Sở thích',
                            hintText: 'VD: Chạy bộ, đọc sách, lập trình, nghe nhạc...',
                            prefixIcon:
                                Icon(Icons.interests_outlined, size: 19),
                            counterText: '',
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: medicalCtrl,
                          maxLength: 200,
                          decoration: const InputDecoration(
                            labelText: 'Dị ứng / Lưu ý y tế',
                            hintText: 'VD: Dị ứng hải sản, cận thị...',
                            prefixIcon: Icon(
                              Icons.medical_information_outlined,
                              size: 19,
                            ),
                            counterText: '',
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: emergencyCtrl,
                          maxLength: 140,
                          decoration: const InputDecoration(
                            labelText: 'Liên hệ khẩn cấp',
                            hintText: 'VD: Ba/Mẹ - 09xx xxx xxx',
                            prefixIcon:
                                Icon(Icons.emergency_outlined, size: 19),
                            counterText: '',
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: bioCtrl,
                          maxLength: 400,
                          minLines: 2,
                          maxLines: 5,
                          decoration: const InputDecoration(
                            labelText: 'Giới thiệu bản thân / Phương châm sống',
                            hintText: 'Viết vài dòng mô tả ngắn về chính bạn...',
                            alignLabelWithHint: true,
                          ),
                        ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: saving
                              ? null
                              : () async {
                                  setModalState(() => saving = true);
                                  HapticFeedback.mediumImpact();
                                  try {
                                    final updated = initial.copyWith(
                                      birthDate: birthDate.trim(),
                                      gender: gender.trim(),
                                      bloodType: bloodType.trim(),
                                      hometown: hometownCtrl.text.trim(),
                                      currentAddress: addressCtrl.text.trim(),
                                      phone: phoneCtrl.text.trim(),
                                      occupation: occupationCtrl.text.trim(),
                                      hobbies: hobbiesCtrl.text.trim(),
                                      medicalNotes: medicalCtrl.text.trim(),
                                      emergencyContact:
                                          emergencyCtrl.text.trim(),
                                      bio: bioCtrl.text.trim(),
                                    );
                                    await onSave(updated);
                                    if (ctx.mounted) Navigator.pop(ctx);
                                  } finally {
                                    if (ctx.mounted) {
                                      setModalState(() => saving = false);
                                    }
                                  }
                                },
                          style: FilledButton.styleFrom(
                            backgroundColor: AppTheme.primaryDeep,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          icon: const Icon(
                            Icons.save_rounded,
                            size: 18,
                            color: Colors.white,
                          ),
                          label: Text(
                            saving ? 'Đang lưu...' : 'Lưu hồ sơ lý lịch',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

/// Bottom sheet thêm hoặc chỉnh sửa một mục lý lịch tùy chỉnh do người dùng tự đặt tên.
Future<void> showCustomBioFieldSheet(
  BuildContext context, {
  CustomBioField? existing,
  required Future<void> Function(CustomBioField field) onSave,
  Future<void> Function(String id)? onDelete,
}) {
  FocusManager.instance.primaryFocus?.unfocus();
  final isEdit = existing != null;
  final labelCtrl = TextEditingController(text: existing?.label ?? '');
  final valueCtrl = TextEditingController(text: existing?.value ?? '');
  bool saving = false;

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setModalState) {
        final canSave = !saving &&
            labelCtrl.text.trim().isNotEmpty &&
            valueCtrl.text.trim().isNotEmpty;
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            decoration: BoxDecoration(
              color: Theme.of(ctx).colorScheme.surface,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade400.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const Icon(
                      Icons.playlist_add_rounded,
                      color: AppTheme.primaryDeep,
                      size: 22,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        isEdit
                            ? 'Chỉnh sửa mục lý lịch riêng'
                            : 'Thêm mục lý lịch riêng',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(ctx),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                if (!isEdit) ...[
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: _kCustomFieldLabelSuggestions.map((s) {
                      return ActionChip(
                        label: Text(
                          s,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        onPressed: () {
                          labelCtrl.text = s;
                          setModalState(() {});
                        },
                      );
                    }).toList(),
                  ),
                ],
                const SizedBox(height: 12),
                TextField(
                  controller: labelCtrl,
                  maxLength: 60,
                  onChanged: (_) => setModalState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Tên mục *',
                    hintText: 'VD: MBTI, Cung hoàng đạo, Biển số xe...',
                    counterText: '',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: valueCtrl,
                  maxLength: 300,
                  minLines: 1,
                  maxLines: 4,
                  onChanged: (_) => setModalState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Nội dung *',
                    hintText: 'Nhập thông tin bạn muốn lưu lại...',
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    if (isEdit && onDelete != null) ...[
                      OutlinedButton.icon(
                        onPressed: saving
                            ? null
                            : () async {
                                setModalState(() => saving = true);
                                try {
                                  await onDelete(existing.id);
                                  if (ctx.mounted) Navigator.pop(ctx);
                                } finally {
                                  if (ctx.mounted) {
                                    setModalState(() => saving = false);
                                  }
                                }
                              },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.accentCoral,
                          side: BorderSide(
                            color: AppTheme.accentCoral.withValues(alpha: 0.4),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 13,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(Icons.delete_outline_rounded, size: 17),
                        label: const Text(
                          'Xóa',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: canSave
                            ? () async {
                                setModalState(() => saving = true);
                                HapticFeedback.mediumImpact();
                                try {
                                  final field = CustomBioField(
                                    id: existing?.id ??
                                        'cf_${DateTime.now().microsecondsSinceEpoch}',
                                    label: labelCtrl.text.trim(),
                                    value: valueCtrl.text.trim(),
                                  );
                                  await onSave(field);
                                  if (ctx.mounted) Navigator.pop(ctx);
                                } finally {
                                  if (ctx.mounted) {
                                    setModalState(() => saving = false);
                                  }
                                }
                              }
                            : null,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppTheme.primaryDeep,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(
                          Icons.check_rounded,
                          size: 18,
                          color: Colors.white,
                        ),
                        label: Text(
                          saving
                              ? 'Đang lưu...'
                              : (isEdit ? 'Cập nhật mục' : 'Thêm vào lý lịch'),
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
