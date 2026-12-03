import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../models/personal_bio_model.dart';
import '../../widgets/cute_date_time_picker.dart';
import '../../widgets/global_search_sheet.dart';

const List<String> _kCustomFieldLabelSuggestions = [
  'Cung hoàng đạo',
  'MBTI',
  'Tình trạng mối quan hệ',
  'Quốc tịch',
  'Dân tộc',
  'Cỡ áo / giày',
  'Biển số xe',
  'Mã số SV / NV',
  'Món ăn yêu thích',
  'Sách yêu thích',
  'Mạng xã hội',
];

const String _kBioCustomManualSentinel = '__LIFELOG_BIO_MANUAL__';

/// Hộp thoại chọn nhanh có ô tìm kiếm không dấu tiếng Việt (VD: 63 Tỉnh/Thành, Nghề nghiệp, Sở thích...).
/// Luôn có nút "Tự điền thủ công" nếu lựa chọn của người dùng không nằm trong danh sách.
Future<String?> _showSearchableBioOptionPicker(
  BuildContext context, {
  required String title,
  required String searchHint,
  required List<String> options,
  required String currentValue,
  required IconData icon,
  required Color accent,
}) {
  final searchCtrl = TextEditingController();
  String query = '';

  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setPickerState) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        final folded = foldVietnameseSearch(query);
        final filtered = folded.isEmpty
            ? options
            : options
                .where((o) => foldVietnameseSearch(o).contains(folded))
                .toList();
        final trimmedCurrent = currentValue.trim().toLowerCase();

        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Material(
            color: Theme.of(ctx).colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            clipBehavior: Clip.antiAlias,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height * 0.80,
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
                  padding: const EdgeInsets.fromLTRB(18, 12, 10, 8),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: accent.withValues(alpha: isDark ? 0.24 : 0.14),
                        ),
                        child: Icon(icon, color: accent, size: 19),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(
                            fontSize: 15.5,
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
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: TextField(
                    controller: searchCtrl,
                    onChanged: (v) => setPickerState(() => query = v),
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: searchHint,
                      prefixIcon: Icon(Icons.search_rounded, size: 19, color: accent),
                      suffixIcon: query.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close_rounded, size: 17),
                              onPressed: () {
                                searchCtrl.clear();
                                setPickerState(() => query = '');
                              },
                            )
                          : null,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                  ),
                ),
                // Nút Tự điền nếu không có trong danh sách
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () {
                      HapticFeedback.selectionClick();
                      Navigator.pop(
                        ctx,
                        query.trim().isNotEmpty
                            ? query.trim()
                            : _kBioCustomManualSentinel,
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.aquaSplash.withValues(
                          alpha: isDark ? 0.16 : 0.18,
                        ),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppTheme.aquaSplash.withValues(alpha: 0.65),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.edit_outlined,
                            size: 17,
                            color: AppTheme.aquaSplashDeep,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              query.trim().isNotEmpty
                                  ? 'Dùng nội dung tự điền: "${query.trim()}"'
                                  : 'Không có trong danh sách? Tự điền thủ công',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: isDark
                                    ? AppTheme.aquaSplash
                                    : AppTheme.aquaSplashDeep,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right_rounded,
                            size: 18,
                            color: AppTheme.aquaSplashDeep,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const Divider(height: 1),
                Flexible(
                  child: filtered.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            'Không tìm thấy mục khớp "$query" — bấm thanh phía trên để tự điền ngay nhé!',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        )
                      : ListView.separated(
                          shrinkWrap: true,
                          padding: const EdgeInsets.fromLTRB(12, 6, 12, 18),
                          itemCount: filtered.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 2),
                          itemBuilder: (ctx, idx) {
                            final item = filtered[idx];
                            final selected =
                                item.toLowerCase() == trimmedCurrent;
                            return ListTile(
                              dense: true,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              tileColor: selected
                                  ? accent.withValues(alpha: isDark ? 0.22 : 0.12)
                                  : null,
                              title: Text(
                                item,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: selected
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                  color: selected ? accent : null,
                                ),
                              ),
                              trailing: selected
                                  ? Icon(
                                      Icons.check_circle_rounded,
                                      size: 18,
                                      color: accent,
                                    )
                                  : null,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                Navigator.pop(ctx, item);
                              },
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
        );
      },
    ),
  );
}

/// Bật/tắt 1 mục trong chuỗi ngăn cách bởi dấu phẩy (dùng cho Sở thích & Lưu ý y tế).
void _toggleCommaTag(TextEditingController ctrl, String tag) {
  final parts = ctrl.text
      .split(',')
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();
  final lowerTarget = tag.toLowerCase();
  final existingIdx =
      parts.indexWhere((p) => p.toLowerCase() == lowerTarget);
  if (existingIdx >= 0) {
    parts.removeAt(existingIdx);
  } else {
    parts.add(tag);
  }
  ctrl.text = parts.join(', ');
  ctrl.selection = TextSelection.collapsed(offset: ctrl.text.length);
}

bool _containsCommaTag(String raw, String tag) {
  final lower = tag.toLowerCase();
  return raw
      .split(',')
      .map((s) => s.trim().toLowerCase())
      .any((p) => p == lower);
}

/// Bottom sheet chỉnh sửa toàn bộ các trường lý lịch cơ bản của người dùng,
/// tích hợp danh sách chọn nhanh (63 Tỉnh/Thành VN, Nghề nghiệp, Sở thích, Lưu ý y tế...)
/// và luôn hỗ trợ tự điền thủ công khi không có trong danh sách.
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

  final hometownFocus = FocusNode();
  final addressFocus = FocusNode();
  final occupationFocus = FocusNode();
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

        Future<void> pickProvinceFor({
          required String title,
          required TextEditingController ctrl,
          required FocusNode focus,
        }) async {
          FocusManager.instance.primaryFocus?.unfocus();
          final picked = await _showSearchableBioOptionPicker(
            ctx,
            title: title,
            searchHint: 'Tìm tỉnh / thành phố (VD: Bình Định, Hà Nội)...',
            options: PersonalBioModel.vietnamProvinces,
            currentValue: ctrl.text,
            icon: Icons.location_city_rounded,
            accent: AppTheme.aquaSplashDeep,
          );
          if (picked == null) return;
          if (picked == _kBioCustomManualSentinel) {
            focus.requestFocus();
            return;
          }
          ctrl.text = picked;
          setModalState(() {});
        }

        Future<void> pickOccupation() async {
          FocusManager.instance.primaryFocus?.unfocus();
          final picked = await _showSearchableBioOptionPicker(
            ctx,
            title: 'Chọn Nghề nghiệp / Học vấn',
            searchHint: 'Tìm nghề nghiệp (VD: Sinh viên, IT, Kỹ sư)...',
            options: PersonalBioModel.occupationPresets,
            currentValue: occupationCtrl.text,
            icon: Icons.work_outline_rounded,
            accent: AppTheme.primaryDeep,
          );
          if (picked == null) return;
          if (picked == _kBioCustomManualSentinel) {
            occupationFocus.requestFocus();
            return;
          }
          occupationCtrl.text = picked;
          setModalState(() {});
        }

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
                          shape: BoxShape.circle,
                          gradient: AppTheme.cutePinkGradient,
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
                              'Chọn nhanh từ danh sách hoặc tự điền thoải mái',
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
                  // unslop-anything-ignore unvirtualized-list (form lý lịch cố định với chip chọn nhanh)
                  // unslop-anything-ignore unvirtualized-list (form thêm mục lý lịch riêng chỉ chứa vài chip gợi ý ngắn)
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
                                  fontSize: 12,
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

                        // Quê quán (Chọn từ 63 tỉnh thành hoặc tự điền)
                        TextField(
                          controller: hometownCtrl,
                          focusNode: hometownFocus,
                          maxLength: 100,
                          onChanged: (_) => setModalState(() {}),
                          decoration: InputDecoration(
                            labelText: 'Quê quán',
                            hintText: 'Chọn tỉnh/thành hoặc tự nhập...',
                            prefixIcon: const Icon(
                              Icons.location_city_rounded,
                              size: 19,
                            ),
                            suffixIcon: TextButton(
                              onPressed: () => pickProvinceFor(
                                title: 'Chọn Tỉnh / Thành phố (Quê quán)',
                                ctrl: hometownCtrl,
                                focus: hometownFocus,
                              ),
                              style: TextButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 10),
                                minimumSize: Size.zero,
                              ),
                              child: const Text(
                                'Chọn tỉnh',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.aquaSplashDeep,
                                ),
                              ),
                            ),
                            counterText: '',
                          ),
                        ),
                        const SizedBox(height: 10),

                        // Nơi ở hiện tại (Chọn từ 63 tỉnh thành / Giống quê quán / tự điền)
                        TextField(
                          controller: addressCtrl,
                          focusNode: addressFocus,
                          maxLength: 140,
                          onChanged: (_) => setModalState(() {}),
                          decoration: InputDecoration(
                            labelText: 'Nơi ở hiện tại',
                            hintText: 'Chọn tỉnh/thành hoặc nhập địa chỉ...',
                            prefixIcon: const Icon(
                              Icons.home_outlined,
                              size: 19,
                            ),
                            suffixIcon: TextButton(
                              onPressed: () => pickProvinceFor(
                                title: 'Chọn Tỉnh / Thành phố (Nơi ở)',
                                ctrl: addressCtrl,
                                focus: addressFocus,
                              ),
                              style: TextButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 10),
                                minimumSize: Size.zero,
                              ),
                              child: const Text(
                                'Chọn tỉnh',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.aquaSplashDeep,
                                ),
                              ),
                            ),
                            counterText: '',
                          ),
                        ),
                        if (hometownCtrl.text.trim().isNotEmpty &&
                            addressCtrl.text.trim() !=
                                hometownCtrl.text.trim()) ...[
                          const SizedBox(height: 5),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: ActionChip(
                              avatar: const Icon(
                                Icons.copy_all_rounded,
                                size: 15,
                                color: AppTheme.aquaSplashDeep,
                              ),
                              label: Text(
                                'Giống quê quán (${hometownCtrl.text.trim()})',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              onPressed: () {
                                HapticFeedback.selectionClick();
                                addressCtrl.text = hometownCtrl.text.trim();
                                setModalState(() {});
                              },
                            ),
                          ),
                        ],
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

                        // Nghề nghiệp / Trường học (Chọn từ danh sách hoặc tự nhập)
                        TextField(
                          controller: occupationCtrl,
                          focusNode: occupationFocus,
                          maxLength: 120,
                          onChanged: (_) => setModalState(() {}),
                          decoration: InputDecoration(
                            labelText: 'Nghề nghiệp / Trường học',
                            hintText: 'Chọn danh sách hoặc tự điền...',
                            prefixIcon: const Icon(
                              Icons.work_outline_rounded,
                              size: 19,
                            ),
                            suffixIcon: TextButton(
                              onPressed: pickOccupation,
                              style: TextButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 10),
                                minimumSize: Size.zero,
                              ),
                              child: const Text(
                                'Chọn nhanh',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.primaryDeep,
                                ),
                              ),
                            ),
                            counterText: '',
                          ),
                        ),
                        const SizedBox(height: 10),

                        // Sở thích (Chạm chip để bật/tắt nhanh + tự điền thêm)
                        TextField(
                          controller: hobbiesCtrl,
                          maxLength: 180,
                          onChanged: (_) => setModalState(() {}),
                          decoration: const InputDecoration(
                            labelText: 'Sở thích',
                            hintText: 'Chạm gợi ý bên dưới hoặc tự nhập...',
                            prefixIcon: Icon(
                              Icons.interests_outlined,
                              size: 19,
                            ),
                            counterText: '',
                          ),
                        ),
                        const SizedBox(height: 6),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: PersonalBioModel.hobbyPresets.map((hb) {
                              final active =
                                  _containsCommaTag(hobbiesCtrl.text, hb);
                              return Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: FilterChip(
                                  selected: active,
                                  showCheckmark: false,
                                  selectedColor: AppTheme.aquaSplash.withValues(
                                    alpha: isDark ? 0.30 : 0.32,
                                  ),
                                  label: Text(
                                    hb,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: active
                                          ? FontWeight.w800
                                          : FontWeight.w600,
                                      color: active
                                          ? (isDark
                                              ? AppTheme.aquaSplash
                                              : AppTheme.aquaSplashDeep)
                                          : null,
                                    ),
                                  ),
                                  onSelected: (_) {
                                    HapticFeedback.selectionClick();
                                    _toggleCommaTag(hobbiesCtrl, hb);
                                    setModalState(() {});
                                  },
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 10),

                        // Dị ứng / Lưu ý y tế (Gợi ý nhanh + tự nhập)
                        TextField(
                          controller: medicalCtrl,
                          maxLength: 200,
                          onChanged: (_) => setModalState(() {}),
                          decoration: const InputDecoration(
                            labelText: 'Dị ứng / Lưu ý y tế',
                            hintText: 'Chọn gợi ý bên dưới hoặc tự nhập...',
                            prefixIcon: Icon(
                              Icons.medical_information_outlined,
                              size: 19,
                            ),
                            counterText: '',
                          ),
                        ),
                        const SizedBox(height: 6),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children:
                                PersonalBioModel.medicalNotePresets.map((med) {
                              final active =
                                  _containsCommaTag(medicalCtrl.text, med);
                              return Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: FilterChip(
                                  selected: active,
                                  showCheckmark: false,
                                  selectedColor: AppTheme.cutePink.withValues(
                                    alpha: isDark ? 0.30 : 0.25,
                                  ),
                                  label: Text(
                                    med,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: active
                                          ? FontWeight.w800
                                          : FontWeight.w600,
                                      color: active
                                          ? (isDark
                                              ? AppTheme.cutePink
                                              : AppTheme.cutePinkDeep)
                                          : null,
                                    ),
                                  ),
                                  onSelected: (_) {
                                    HapticFeedback.selectionClick();
                                    _toggleCommaTag(medicalCtrl, med);
                                    setModalState(() {});
                                  },
                                ),
                              );
                            }).toList(),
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

/// Bottom sheet thêm hoặc chỉnh sửa một mục lý lịch tùy chỉnh do người dùng tự đặt tên,
/// tự động gợi ý danh sách giá trị khi chọn MBTI, Cung hoàng đạo, Tình trạng mối quan hệ, Quốc tịch, Dân tộc.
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
        final matchedPresets =
            PersonalBioModel.customFieldValuePresets[labelCtrl.text.trim()] ??
                const <String>[];
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(ctx).size.height * 0.86,
            ),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            decoration: BoxDecoration(
              color: Theme.of(ctx).colorScheme.surface,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(28)),
            ),
            // unslop-anything-ignore unvirtualized-list (form thêm mục lý lịch riêng chỉ chứa vài chip gợi ý ngắn)
            child: SingleChildScrollView(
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
                            HapticFeedback.selectionClick();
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
                      hintText: 'Chọn gợi ý bên dưới hoặc tự nhập...',
                    ),
                  ),
                  if (matchedPresets.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: matchedPresets.map((opt) {
                        final selected = valueCtrl.text.trim() == opt;
                        return ChoiceChip(
                          label: Text(
                            opt,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: selected ? Colors.white : null,
                            ),
                          ),
                          selected: selected,
                          selectedColor: AppTheme.aquaSplashDeep,
                          onSelected: (v) {
                            HapticFeedback.selectionClick();
                            valueCtrl.text = v ? opt : '';
                            setModalState(() {});
                          },
                        );
                      }).toList(),
                    ),
                  ],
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
                              color:
                                  AppTheme.accentCoral.withValues(alpha: 0.4),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 13,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            size: 17,
                          ),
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
                                : (isEdit
                                    ? 'Cập nhật mục'
                                    : 'Thêm vào lý lịch'),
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
          ),
        );
      },
    ),
  );
}
