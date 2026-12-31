import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelog_app/core/constants/system_quotes.dart';
import 'package:lifelog_app/core/constants/visual_icons.dart';
import 'package:lifelog_app/core/theme/app_theme.dart';
import 'package:lifelog_app/core/theme/theme_controller.dart';
import 'package:lifelog_app/core/utils/date_utils.dart';
import 'package:lifelog_app/core/utils/lunar_calendar.dart';
import 'package:lifelog_app/models/achievement_model.dart';
import 'package:lifelog_app/models/activity_model.dart';
import 'package:lifelog_app/models/calendar_model.dart';
import 'package:lifelog_app/models/daily_todo_model.dart';
import 'package:lifelog_app/models/day_counter_model.dart';
import 'package:lifelog_app/models/eisenhower_goal_model.dart';
import 'package:lifelog_app/models/future_letter_model.dart';
import 'package:lifelog_app/models/gamification_model.dart';
import 'package:lifelog_app/models/journal_entry_model.dart';
import 'package:lifelog_app/models/life_goal_model.dart';
import 'package:lifelog_app/models/metric_model.dart';
import 'package:lifelog_app/models/moment_model.dart';
import 'package:lifelog_app/models/permanent_note_model.dart';
import 'package:lifelog_app/models/personal_bio_model.dart';
import 'package:lifelog_app/models/quote_model.dart';
import 'package:lifelog_app/models/social_model.dart';
import 'package:lifelog_app/models/study_model.dart';
import 'package:lifelog_app/models/vault_model.dart';
import 'package:lifelog_app/screens/admin/admin_tab.dart';
import 'package:lifelog_app/screens/admin/app_cms_studio_sheet.dart';
import 'package:lifelog_app/screens/calendar/calendar_tab.dart';
import 'package:lifelog_app/screens/dashboard/dashboard_tab.dart';
import 'package:lifelog_app/screens/eisenhower/eisenhower_tab.dart';
import 'package:lifelog_app/screens/friends/friends_tab.dart';
import 'package:lifelog_app/screens/journal/future_mailbox_sheet.dart';
import 'package:lifelog_app/screens/journal/journal_tab.dart';
import 'package:lifelog_app/screens/moments/moments_tab.dart';
import 'package:lifelog_app/screens/settings/app_guide_sheet.dart';
import 'package:lifelog_app/screens/settings/local_media_vault_sheet.dart';
import 'package:lifelog_app/screens/settings/personal_bio_sheet.dart';
import 'package:lifelog_app/screens/stats/stats_tab.dart';
import 'package:lifelog_app/screens/study/study_session_sheet.dart';
import 'package:lifelog_app/screens/study/study_tab.dart';
import 'package:lifelog_app/screens/vault/vault_tab.dart';
import 'package:lifelog_app/services/app_lock_service.dart';
import 'package:lifelog_app/services/auth_service.dart';
import 'package:lifelog_app/services/backup_service.dart';
import 'package:lifelog_app/services/device_bridge_service.dart';
import 'package:lifelog_app/services/lifelog_repository.dart';
import 'package:lifelog_app/services/local_media_store.dart';
import 'package:lifelog_app/services/moment_photo_cache.dart';
import 'package:lifelog_app/services/notification_service.dart';
import 'package:lifelog_app/services/vault_local_service.dart';
import 'package:lifelog_app/widgets/activities_card.dart';
import 'package:lifelog_app/widgets/app_lock_gate.dart';
import 'package:lifelog_app/widgets/celebration_modal.dart';
import 'package:lifelog_app/widgets/color_picker_row.dart';
import 'package:lifelog_app/widgets/cute_date_time_picker.dart';
import 'package:lifelog_app/widgets/daily_ritual_card.dart';
import 'package:lifelog_app/widgets/global_search_sheet.dart';
import 'package:lifelog_app/widgets/lifelog_wrapped_sheet.dart';
import 'package:lifelog_app/widgets/on_this_day_card.dart';
import 'package:lifelog_app/widgets/premium_ui.dart';
import 'package:lifelog_app/widgets/quote_banner_card.dart';
import 'package:lifelog_app/widgets/rich_text_editor.dart';
import 'package:lifelog_app/widgets/today_todos_card.dart';
import 'package:lifelog_app/widgets/xp_streak_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('GamificationSummary computes RPG level and streak accurately', () {
    final today = DateTime.now();
    final yesterday = today.subtract(const Duration(days: 1));
    final summary = GamificationSummary.compute(
      totalXp: 150,
      activeDateSet: {
        AppDateUtils.toIsoDate(yesterday),
        AppDateUtils.toIsoDate(today),
      },
    );

    expect(summary.level, 2);
    expect(summary.currentStreak, 2);
    expect(summary.bestStreak, 2);
    expect(summary.last7Days.length, 7);
  });

  test('ActivityWithStats counts week, month, year, and all-time logs accurately', () {
    const activity = ActivityModel(
      id: 'act-1',
      name: 'Chạy bộ',
      colorHex: '#10B981',
      showWeek: true,
      showMonth: true,
      showYear: true,
      showTotal: true,
      isArchived: false,
    );

    final logs = <ActivityLogModel>[
      const ActivityLogModel(id: '1', activityId: 'act-1', loggedDate: '2026-11-29', count: 1),
      const ActivityLogModel(id: '2', activityId: 'act-1', loggedDate: '2026-11-24', count: 1),
      const ActivityLogModel(id: '3', activityId: 'act-1', loggedDate: '2026-11-05', count: 2),
      const ActivityLogModel(id: '4', activityId: 'act-1', loggedDate: '2026-06-10', count: 1),
      const ActivityLogModel(id: '5', activityId: 'act-1', loggedDate: '2025-12-31', count: 3),
      const ActivityLogModel(id: '6', activityId: 'act-other', loggedDate: '2026-11-29', count: 5),
    ];

    final stats = ActivityWithStats.compute(
      activity: activity,
      allLogs: logs,
      selectedDate: '2026-11-29',
    );

    expect(stats.weekCount, 2);
    expect(stats.monthCount, 4);
    expect(stats.monthNumber, 11);
    expect(stats.yearCount, 5);
    expect(stats.yearNumber, 2026);
    expect(stats.allTimeCount, 8);
  });

  test('DayCounterModel computes UNTIL and SINCE days accurately', () {
    final today = DateTime.now();
    final future = AppDateUtils.toIsoDate(today.add(const Duration(days: 10)));
    final past = AppDateUtils.toIsoDate(today.subtract(const Duration(days: 7)));

    final untilCounter = DayCounterModel(
      id: 'c1',
      title: 'Tốt nghiệp',
      referenceDate: future,
      mode: CounterMode.until,
      colorHex: '#F59E0B',
      isArchived: false,
    );
    final sinceCounter = DayCounterModel(
      id: 'c2',
      title: 'Kỷ luật',
      referenceDate: past,
      mode: CounterMode.since,
      colorHex: '#10B981',
      isArchived: false,
    );

    expect(untilCounter.displayDays, 10);
    expect(sinceCounter.displayDays, 7);
  });

  test('BmiInfo and MetricWithLogs formatting work accurately', () {
    final bmi = BmiInfo.compute(weightKg: 62, heightCm: 170);
    expect(bmi, isNotNull);
    expect(bmi!.bmi, 21.5);
    expect(bmi.label, 'Cân đối');

    expect(MetricWithLogs.formatValue(1500000, 'VND'), '1,500,000');
    expect(MetricWithLogs.formatValue(62.5, 'kg'), '62.5');
    expect(MetricWithLogs.formatValue(170.0, 'cm'), '170');
  });

  test('VietnameseLunarCalendar converts Tet Nguyen Dan & holidays accurately (UTC+7)', () {
    final tet2025 = VietnameseLunarCalendar.convertSolarToLunar(29, 1, 2025);
    expect(tet2025.day, 1);
    expect(tet2025.month, 1);
    expect(tet2025.year, 2025);
    expect(tet2025.canChiYear, 'Ất Tỵ');

    final tet2026 = VietnameseLunarCalendar.convertSolarToLunar(17, 2, 2026);
    expect(tet2026.day, 1);
    expect(tet2026.month, 1);
    expect(tet2026.year, 2026);
    expect(tet2026.canChiYear, 'Bính Ngọ');
    expect(tet2026.shortLabel, '1/1');

    final tetHolidays = VietnameseLunarCalendar.getSystemHolidaysForDate(2026, 2, 17);
    expect(tetHolidays.any((h) => h.title.contains('Mùng 1 Tết')), isTrue);

    final nationalDay = VietnameseLunarCalendar.getSystemHolidaysForDate(2026, 9, 2);
    expect(nationalDay.any((h) => h.title.contains('Quốc khánh')), isTrue);
  });

  testWidgets('Premium UI components render and animate without errors', (tester) async {
    int tappedPlusOne = 0;
    bool checked = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme(),
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              return Column(
                children: [
                  const LifeLogBrandLogo(size: 40),
                  StaggeredFadeSlide(
                    index: 0,
                    child: DepthCard(
                      accentGlow: AppTheme.primaryBrand,
                      child: Row(
                        children: [
                          AnimatedCheckToggle(
                            isCompleted: checked,
                            onTap: () => setState(() => checked = !checked),
                          ),
                          AnimatedCountText(
                            value: 250,
                            suffix: ' XP',
                            style: AppTheme.monoStyle(fontSize: 14),
                          ),
                          PlusOneBurstButton(
                            accent: AppTheme.accentEmerald,
                            isBusy: false,
                            onPressed: () async {
                              tappedPlusOne += 1;
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(find.text('250 XP'), findsOneWidget);

    await tester.tap(find.byType(PlusOneBurstButton));
    await tester.pumpAndSettle();
    expect(tappedPlusOne, 1);
  });

  testWidgets('KeyboardDismissWrapper unfocuses TextField when tapping empty space outside', (tester) async {
    final focusNode = FocusNode();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme(),
        builder: (context, child) => KeyboardDismissWrapper(
          child: child ?? const SizedBox.shrink(),
        ),
        home: Scaffold(
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(focusNode: focusNode),
              ),
              const Expanded(
                child: SizedBox.expand(
                  key: ValueKey('empty_space'),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(focusNode.hasFocus, isTrue);

    // Chạm lại ngay bên trong chính TextField -> vẫn giữ focus
    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(focusNode.hasFocus, isTrue);

    // Chạm ra khoảng trống bên ngoài ô nhập -> lập tức mất focus & đóng bàn phím
    await tester.tapAt(const Offset(400, 340));
    await tester.pump();
    expect(focusNode.hasFocus, isFalse);

    focusNode.dispose();
  });

  test('GamificationSummary caps at 100 levels with 8 rank tiers & tracks XP past Lv 100', () {
    expect(GamificationSummary.kMaxLevel, 100);
    expect(GamificationSummary.kXpPerTodo, 10);
    expect(GamificationSummary.kXpPerActivity, 8);
    expect(GamificationSummary.kXpPerGoal, 15);
    expect(GamificationSummary.kXpPerMetricLog, 5);
    expect(GamificationSummary.kXpPerJournal, 12);
    expect(GamificationSummary.kXpPerMoment, 20);
    expect(GamificationSummary.kXpPerLifeGoal, 50);

    String rankAt(int lv) => GamificationSummary.compute(
          totalXp: 50 * (lv - 1) * (lv - 1),
          activeDateSet: {},
        ).rankTitle;

    expect(rankAt(1), 'Tân binh Khởi hành');
    expect(rankAt(6), 'Tân binh Khởi hành');
    expect(rankAt(7), 'Người Kiến tạo');
    expect(rankAt(15), 'Người Kiến tạo');
    expect(rankAt(16), 'Chiến binh Kỷ luật');
    expect(rankAt(30), 'Chiến binh Kỷ luật');
    expect(rankAt(31), 'Chuyên gia Bền bỉ');
    expect(rankAt(49), 'Chuyên gia Bền bỉ');
    expect(rankAt(50), 'Bậc thầy LifeLog');
    expect(rankAt(69), 'Bậc thầy LifeLog');
    expect(rankAt(70), 'Đại kiện tướng Thói quen');
    expect(rankAt(89), 'Đại kiện tướng Thói quen');
    expect(rankAt(90), 'Huyền thoại Kỷ luật');
    expect(rankAt(99), 'Huyền thoại Kỷ luật');
    expect(rankAt(100), 'Đấng Sáng Tạo Kỷ Nguyên');

    // Sau Cấp 100: giữ tối đa cấp 100 và tiếp tục cộng dồn XP nhận được
    final overMaxXp = GamificationSummary.kMaxLevelMinXp + 2500;
    final maxed = GamificationSummary.compute(
      totalXp: overMaxXp,
      activeDateSet: {},
    );
    expect(maxed.level, 100);
    expect(maxed.isMaxLevel, isTrue);
    expect(maxed.progressPercent, 1.0);
    expect(maxed.totalXp, overMaxXp);
    expect(maxed.xpOverMax, 2500);
    expect(maxed.rankTitle, 'Đấng Sáng Tạo Kỷ Nguyên');
  });

  test('FutureLetterModel enforces strict 30d / 7d / <7d sealing & delivery rules', () {
    // 1. Gửi > 1 năm -> sửa trong 30 ngày đầu, sau 30 ngày khóa tuyệt đối
    const overYear = FutureLetterModel(
      id: 'l1',
      title: 'Gửi bản thân 2 năm nữa',
      content: 'Nội dung bí mật 2 năm',
      writtenDate: '2026-01-01',
      writtenTime: '09:00',
      deliverDate: '2028-01-01',
    );
    expect(overYear.editWindowDays, 30);
    expect(overYear.canRead(DateTime(2026, 1, 1)), isFalse);
    expect(overYear.canEdit(DateTime(2026, 1, 1)), isTrue);
    expect(overYear.remainingEditDays(DateTime(2026, 1, 1)), 30);
    expect(overYear.canEdit(DateTime(2026, 1, 30)), isTrue);
    expect(overYear.remainingEditDays(DateTime(2026, 1, 30)), 1);
    // Ngày thứ 30 (sau 30 ngày): khóa tuyệt đối — không sửa, không xem, không xóa
    expect(overYear.canEdit(DateTime(2026, 1, 31)), isFalse);
    expect(overYear.canRead(DateTime(2026, 1, 31)), isFalse);
    expect(overYear.canDelete(DateTime(2026, 1, 31)), isFalse);
    expect(overYear.isStrictlySealed(DateTime(2026, 1, 31)), isTrue);
    // Đúng ngày nhận: mở khóa hoàn toàn (xem, lưu trữ, xóa)
    expect(overYear.isDelivered(DateTime(2028, 1, 1)), isTrue);
    expect(overYear.canRead(DateTime(2028, 1, 1)), isTrue);
    expect(overYear.canArchive(DateTime(2028, 1, 1)), isTrue);
    expect(overYear.canDelete(DateTime(2028, 1, 1)), isTrue);

    // 2. Dưới 1 năm (>= 7 ngày) -> chỉ sửa trong 7 ngày đầu
    const underYear = FutureLetterModel(
      id: 'l2',
      title: 'Gửi tháng 6',
      content: 'Nội dung bí mật 6 tháng',
      writtenDate: '2026-01-01',
      writtenTime: '09:00',
      deliverDate: '2026-06-01',
    );
    expect(underYear.editWindowDays, 7);
    expect(underYear.canEdit(DateTime(2026, 1, 7)), isTrue);
    expect(underYear.remainingEditDays(DateTime(2026, 1, 7)), 1);
    expect(underYear.canEdit(DateTime(2026, 1, 8)), isFalse);
    expect(underYear.canDelete(DateTime(2026, 1, 8)), isFalse);
    expect(underYear.canRead(DateTime(2026, 1, 8)), isFalse);
    expect(underYear.isDelivered(DateTime(2026, 6, 1)), isTrue);

    // 3. Dưới 7 ngày -> KHÔNG được chỉnh sửa, niêm phong ngay
    const underWeek = FutureLetterModel(
      id: 'l3',
      title: 'Gửi 4 ngày sau',
      content: 'Nội dung bí mật 4 ngày',
      writtenDate: '2026-01-01',
      writtenTime: '09:00',
      deliverDate: '2026-01-05',
    );
    expect(underWeek.editWindowDays, 0);
    expect(underWeek.canEdit(DateTime(2026, 1, 1)), isFalse);
    expect(underWeek.canDelete(DateTime(2026, 1, 1)), isFalse);
    expect(underWeek.canRead(DateTime(2026, 1, 1)), isFalse);
    expect(underWeek.isStrictlySealed(DateTime(2026, 1, 1)), isTrue);
    expect(underWeek.isDelivered(DateTime(2026, 1, 5)), isTrue);
    expect(underWeek.canRead(DateTime(2026, 1, 5)), isTrue);
  });

  testWidgets(
    'JournalTab scopes entries to today, hides sealed letter content & renders LifeGoals',
    (tester) async {
      final today = AppDateUtils.todayIso();
      final yesterday = AppDateUtils.toIsoDate(
        DateTime.now().subtract(const Duration(days: 1)),
      );
      final nextYear = AppDateUtils.toIsoDate(
        DateTime.now().add(const Duration(days: 400)),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: JournalTab(
              selectedDate: today,
              journalEntries: [
                JournalEntryModel(
                  id: 'j1',
                  content: 'Dòng nhật ký hôm nay số 1',
                  entryDate: today,
                  writtenTime: '08:30',
                ),
                JournalEntryModel(
                  id: 'j2',
                  content: 'Dòng nhật ký hôm qua phải ẩn đi',
                  entryDate: yesterday,
                  writtenTime: '21:00',
                ),
              ],
              futureLetters: [
                FutureLetterModel(
                  id: 'f1',
                  title: 'Lá thư gửi năm sau',
                  content: 'BI_MAT_KHONG_DUOC_HIEN_THI',
                  writtenDate: today,
                  writtenTime: '09:00',
                  deliverDate: nextYear,
                ),
              ],
              permanentNotes: const [
                PermanentNoteModel(
                  id: 'pn1',
                  title: 'Nguyên tắc vàng',
                  content: 'Luôn ngủ trước 23h và uống đủ 2L nước',
                  colorHex: '#14B8A6',
                  iconKey: 'pin',
                ),
              ],
              lifeGoals: const [
                LifeGoalModel(
                  id: 'lg1',
                  title: 'Tự do tài chính trước 35 tuổi',
                  targetMilestone: '2035',
                  isCompleted: false,
                ),
              ],
              onAddJournalEntry: ({required content, required entryDate}) async {},
              onDeleteJournalEntry: (_) async {},
              onCreateFutureLetter: ({
                required title,
                required content,
                required deliverDate,
                mediaItems = const <NoteMediaAttachment>[],
                mediaBytesToSave = const <String, Uint8List>{},
              }) async {},
              onUpdateFutureLetter: ({
                required existing,
                required title,
                required content,
                required deliverDate,
                mediaItems,
                mediaBytesToSave = const <String, Uint8List>{},
                removedMediaIds = const <String>[],
              }) async {},
              onMarkFutureLetterRead: (_) async {},
              onArchiveFutureLetter: (_, _) async {},
              onDeleteFutureLetter: (_) async {},
              onOpenMailbox: () {},
              onCreateLifeGoal: ({
                required title,
                note,
                targetMilestone,
                category = LifeGoalCategory.lifetime,
                sectionId,
                steps = const <LifeGoalStep>[],
              }) async {},
              onUpdateLifeGoal: ({
                required goalId,
                required title,
                note,
                targetMilestone,
                category = LifeGoalCategory.lifetime,
                sectionId,
                steps,
              }) async {},
              onToggleLifeGoal: (_) async {},
              onDeleteLifeGoal: (_) async {},
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Chỉ hiển thị dòng nhật ký của hôm nay, ẩn dòng của hôm qua; bỏ chữ "ngày" ở phụ đề
      expect(find.text('Dòng nhật ký hôm nay số 1'), findsOneWidget);
      expect(find.text('Dòng nhật ký hôm qua phải ẩn đi'), findsNothing);
      expect(find.text('1 dòng · ${AppDateUtils.formatVn(today)}'), findsOneWidget);

      // Phụ đề Thư gửi Tương lai rút gọn "0 nhận · 1 chờ", hiện tiêu đề nhưng ẨN nội dung niêm phong
      expect(find.text('0 nhận · 1 chờ'), findsOneWidget);
      expect(find.text('Lá thư gửi năm sau'), findsOneWidget);
      expect(find.textContaining('BI_MAT_KHONG_DUOC_HIEN_THI'), findsNothing);

      // Cuộn xuống kiểm tra Ghi chú Vĩnh viễn (phụ đề gọn "1 ghi chú"),
      // và Mục tiêu Cuộc đời bỏ hẳn dòng giới thiệu cũ & ẩn cột mốc dự kiến ("2035") ngoài thẻ
      await tester.drag(find.byType(ListView).first, const Offset(0, -650));
      await tester.pumpAndSettle();
      expect(find.text('Ghi chú Vĩnh viễn'), findsOneWidget);
      expect(find.text('1 ghi chú'), findsOneWidget);
      expect(find.textContaining('Luôn hiện mỗi ngày'), findsNothing);
      expect(find.text('Nguyên tắc vàng'), findsOneWidget);

      await tester.drag(find.byType(ListView).first, const Offset(0, -520));
      await tester.pumpAndSettle();
      expect(find.text('Mục tiêu'), findsOneWidget);
      expect(find.textContaining('Tầm nhìn lớn'), findsNothing);
      expect(find.text('Tự do tài chính trước 35 tuổi'), findsOneWidget);
      expect(find.text('2035'), findsNothing);
      expect(find.byIcon(Icons.delete_outline_rounded), findsNothing);
      expect(find.byIcon(Icons.edit_outlined), findsNothing);

      // Bấm vào Mục tiêu Cuộc đời -> hiện cột mốc dự kiến "2035" trong chi tiết
      await tester.ensureVisible(find.text('Tự do tài chính trước 35 tuổi'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tự do tài chính trước 35 tuổi'));
      await tester.pumpAndSettle();
      expect(find.text('2035'), findsOneWidget);
    },
  );

  testWidgets(
    'Header Inbox notification sheet shows ONLY arrived letters & hides sealed letters',
    (tester) async {
      final today = AppDateUtils.todayIso();
      final pastDate = AppDateUtils.toIsoDate(
        DateTime.now().subtract(const Duration(days: 2)),
      );
      final futureDate = AppDateUtils.toIsoDate(
        DateTime.now().add(const Duration(days: 100)),
      );

      final letters = [
        FutureLetterModel(
          id: 'arrived-1',
          title: 'Thư đã tới ngày nhận',
          content: 'Chào bạn của hiện tại!',
          writtenDate: '2025-01-01',
          writtenTime: '08:00',
          deliverDate: pastDate,
        ),
        FutureLetterModel(
          id: 'sealed-1',
          title: 'Thư đang niêm phong chưa tới ngày',
          content: 'Bí mật tương lai',
          writtenDate: today,
          writtenTime: '09:00',
          deliverDate: futureDate,
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: FilledButton(
                  onPressed: () => showFutureMailboxSheet(
                    context,
                    lettersStream: Stream.value(letters),
                    initialLetters: letters,
                    onCreateLetter: ({
                      required title,
                      required content,
                      required deliverDate,
                      mediaItems = const <NoteMediaAttachment>[],
                      mediaBytesToSave = const <String, Uint8List>{},
                    }) async {},
                    onUpdateLetter: ({
                      required existing,
                      required title,
                      required content,
                      required deliverDate,
                      mediaItems,
                      mediaBytesToSave = const <String, Uint8List>{},
                      removedMediaIds = const <String>[],
                    }) async {},
                    onMarkRead: (_) async {},
                    onArchiveLetter: (_, _) async {},
                    onDeleteLetter: (_) async {},
                  ),
                  child: const Text('Mở Hộp thư'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Mở Hộp thư'));
      await tester.pumpAndSettle();

      // Chỉ thư đã tới mới hiện; thư chưa tới ngày tuyệt đối không hiện
      expect(find.text('Hộp thư & Thông báo'), findsOneWidget);
      expect(find.text('Thư đã tới ngày nhận'), findsOneWidget);
      expect(find.text('Thư đang niêm phong chưa tới ngày'), findsNothing);

      // Mở đọc thư đến: hiện nội dung và KHÔNG có nút Copy thừa
      await tester.tap(find.text('Thư đã tới ngày nhận'));
      await tester.pumpAndSettle();
      expect(find.text('Chào bạn của hiện tại!'), findsOneWidget);
      expect(find.byIcon(Icons.copy_rounded), findsNothing);
    },
  );

  test('MomentModel sorts newest-first & oldest-first accurately', () {
    const oldMoment = MomentModel(
      id: 'm1',
      caption: 'Chuyến đi Đà Lạt năm xưa',
      momentDate: '2024-07-15',
      momentTime: '08:30',
      photoIds: ['p1'],
    );
    const newMoment = MomentModel(
      id: 'm2',
      caption: 'Hoàng hôn hôm nay',
      momentDate: '2026-11-30',
      momentTime: '17:45',
      photoIds: ['p2', 'p3'],
    );

    final newest = MomentModel.sortMoments(
      [oldMoment, newMoment],
      newestFirst: true,
    );
    expect(newest.first.id, 'm2');
    expect(newest.last.id, 'm1');
    expect(newMoment.hasMultiplePhotos, isTrue);
    expect(newMoment.photoCount, 2);

    final oldest = MomentModel.sortMoments(
      [oldMoment, newMoment],
      newestFirst: false,
    );
    expect(oldest.first.id, 'm1');
    expect(oldest.last.id, 'm2');
  });

  testWidgets(
    'MomentsTab renders multi-photo carousel, swipes photos & switches feed/grid modes',
    (tester) async {
      // 1x1 PNG hợp lệ để kiểm thử hiển thị ảnh không cần mạng
      final tinyPng = Uint8List.fromList(const [
        0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A,
        0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52,
        0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
        0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4,
        0x89, 0x00, 0x00, 0x00, 0x0A, 0x49, 0x44, 0x41,
        0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
        0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00,
        0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE,
        0x42, 0x60, 0x82,
      ]);

      MomentPhotoCache.instance.put('p1', tinyPng);
      MomentPhotoCache.instance.put('p2', tinyPng);
      MomentPhotoCache.instance.put('p3', tinyPng);

      const mOld = MomentModel(
        id: 'm_old',
        caption: 'Kỷ niệm mùa hè cũ',
        momentDate: '2025-06-10',
        momentTime: '10:00',
        photoIds: ['p1'],
      );
      const mNew = MomentModel(
        id: 'm_new',
        caption: 'Chiều cuối năm cực chill',
        momentDate: '2026-11-30',
        momentTime: '16:20',
        photoIds: ['p2', 'p3'],
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: MomentsTab(
              moments: const [mOld, mNew],
              loadPhotoBytes: (_) async => tinyPng,
              onCreateMoment: ({
                photoBytesList = const <Uint8List>[],
                mediaDrafts = const [],
                required caption,
                required momentDate,
                required momentTime,
              }) async {},
              onUpdateMoment: ({
                required momentId,
                required caption,
                required momentDate,
                required momentTime,
              }) async {},
              onDeleteMoment: (_) async {},
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Mặc định ảnh mới lên đầu, phụ đề gọn không lặp chữ "khoảnh khắc",
      // bỏ logo đồng hồ & bỏ chữ "2 ảnh" ngoài thẻ, giữ bộ đếm 1/2 trên ảnh
      expect(find.text('2 kỷ niệm · 3 hình'), findsOneWidget);
      expect(find.text('Chiều cuối năm cực chill'), findsOneWidget);
      expect(find.text('1/2'), findsOneWidget);
      expect(find.byIcon(Icons.schedule_rounded), findsNothing);
      expect(find.text('2 ảnh'), findsNothing);

      // Kéo ngang trên khung ảnh (>50% bề rộng 800px của test viewport) -> chuyển sang ảnh 2/2
      await tester.fling(
        find.byType(PageView).first,
        const Offset(-500, 0),
        1000,
      );
      await tester.pumpAndSettle();
      expect(find.text('2/2'), findsOneWidget);

      // Chuyển sang chế độ Ô lưới (5 ô / 4 ô / 3 ô)
      await tester.tap(find.byIcon(Icons.grid_view_rounded));
      await tester.pumpAndSettle();
      expect(find.text('5 ô'), findsOneWidget);
      expect(find.text('3 ô'), findsOneWidget);

      MomentPhotoCache.instance.clear();
    },
  );

  test('VietnameseLunarCalendar dynamically computes year 2034 & applies Admin holiday overrides', () {
    // Kiểm tra năm 2034 (Giáp Dần): Mùng 1 Tết Nguyên Đán rơi vào 19/02/2034
    final tet2034 = VietnameseLunarCalendar.convertSolarToLunar(19, 2, 2034);
    expect(tet2034.day, 1);
    expect(tet2034.month, 1);
    expect(tet2034.year, 2034);
    expect(tet2034.canChiYear, 'Giáp Dần');

    final tet2034Holidays =
        VietnameseLunarCalendar.getSystemHolidaysForDate(2034, 2, 19);
    expect(
      tet2034Holidays.any((h) => h.title.contains('Mùng 1 Tết')),
      isTrue,
    );

    // Kiểm tra Admin ghi đè, ẩn ngày lễ gốc và thêm ngày lễ Âm lịch tùy chỉnh
    const overrides = [
      SystemHolidayOverrideModel(
        id: 'sys-l-0101',
        title: 'Tết Giáp Dần / Mùng 1 Tết',
        note: 'Admin đã cập nhật',
        month: 1,
        day: 1,
        isLunar: true,
      ),
      SystemHolidayOverrideModel(
        id: 'sys-s-0902',
        title: 'Ngày Quốc khánh Việt Nam',
        note: '',
        month: 9,
        day: 2,
        isLunar: false,
        isDeleted: true,
      ),
      SystemHolidayOverrideModel(
        id: 'admin-custom-doan-ngo',
        title: 'Tết Đoan Ngọ',
        note: 'Mùng 5 tháng 5 Âm lịch',
        month: 5,
        day: 5,
        isLunar: true,
        isCustomSystem: true,
      ),
    ];

    final editedTet = VietnameseLunarCalendar.getSystemHolidaysForDate(
      2034,
      2,
      19,
      overrides: overrides,
    );
    expect(editedTet.any((h) => h.title == 'Tết Giáp Dần / Mùng 1 Tết'), isTrue);

    final hiddenNationalDay = VietnameseLunarCalendar.getSystemHolidaysForDate(
      2034,
      9,
      2,
      overrides: overrides,
    );
    expect(hiddenNationalDay, isEmpty);

    // 5/5 ÂL năm 2034 rơi vào 20/06/2034
    final doanNgoLunar = VietnameseLunarCalendar.convertSolarToLunar(20, 6, 2034);
    expect(doanNgoLunar.day, 5);
    expect(doanNgoLunar.month, 5);
    final customDoanNgo = VietnameseLunarCalendar.getSystemHolidaysForDate(
      2034,
      6,
      20,
      overrides: overrides,
    );
    expect(customDoanNgo.any((h) => h.title == 'Tết Đoan Ngọ'), isTrue);
  });

  testWidgets(
    'KeyboardDismissWrapper keeps focus when tapping Copy/Paste toolbar inside TextFieldTapRegion',
    (tester) async {
      final focusNode = FocusNode();
      bool copyTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          builder: (context, child) => KeyboardDismissWrapper(
            child: child ?? const SizedBox.shrink(),
          ),
          home: Scaffold(
            body: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextField(focusNode: focusNode),
                ),
                // Mô phỏng nút Copy/Paste trên thanh công cụ nổi ngoài Rect của TextField
                TextFieldTapRegion(
                  child: FilledButton(
                    key: const ValueKey('mock_copy_toolbar_btn'),
                    onPressed: () => copyTapped = true,
                    child: const Text('Sao chép'),
                  ),
                ),
                const Expanded(
                  child: SizedBox.expand(key: ValueKey('outside_empty')),
                ),
              ],
            ),
          ),
        ),
      );

      await tester.tap(find.byType(TextField));
      await tester.pump();
      expect(focusNode.hasFocus, isTrue);

      // Chạm nút Copy thuộc TextFieldTapRegion -> KHÔNG bị mất focus & thực thi copy thành công
      await tester.tap(find.byKey(const ValueKey('mock_copy_toolbar_btn')));
      await tester.pump();
      expect(copyTapped, isTrue);
      expect(focusNode.hasFocus, isTrue);

      // Chạm ra vùng trống ngoài cùng -> lập tức mất focus
      await tester.tapAt(const Offset(400, 420));
      await tester.pump();
      expect(focusNode.hasFocus, isFalse);

      focusNode.dispose();
    },
  );

  test('AuthService username validation & VisualIcons presets work accurately', () {
    expect(AuthService.normalizeUsername(' @MinhAnh.09 '), 'minhanh.09');
    expect(AuthService.validateUsername('minhanh_2026'), isNull);
    expect(AuthService.validateUsername('ab'), isNotNull);
    expect(AuthService.validateUsername('co dau cach'), isNotNull);
    expect(AuthService.validateUsername('.leadingdot'), isNotNull);
    expect(AuthService.validateUsername('double..dot'), isNotNull);

    expect(VisualIcons.resolve(iconKey: 'book').key, 'book');
    expect(VisualIcons.resolve(fallbackText: 'Chạy bộ sáng').key, 'run');
    expect(VisualIcons.resolve(fallbackText: 'Du lịch Đà Lạt').key, 'plane');
  });

  testWidgets(
    'XpStreakCard renders 5 streak boxes & ActivitiesCard hides outside 4 counters',
    (tester) async {
      final today = AppDateUtils.todayIso();
      final summary = GamificationSummary.compute(
        totalXp: 120,
        activeDateSet: {today},
      );

      const act = ActivityModel(
        id: 'a1',
        name: 'Đọc sách mỗi tối',
        colorHex: '#F59E0B',
        iconKey: 'book',
        showWeek: true,
        showMonth: true,
        showYear: true,
        showTotal: true,
        isArchived: false,
      );
      final logs = [
        ActivityLogModel(
          id: 'l1',
          activityId: 'a1',
          loggedDate: today,
          count: 1,
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: ListView(
              children: [
                XpStreakCard(summary: summary),
                ActivitiesCard(
                  selectedDate: today,
                  activities: const [act],
                  allLogs: logs,
                  activitiesStream: Stream.value(const [act]),
                  logsStream: Stream.value(logs),
                  onCreateActivity: ({
                    required name,
                    required colorHex,
                    iconKey,
                    required showWeek,
                    required showMonth,
                    required showYear,
                    required showTotal,
                  }) async {},
                  onUpdateActivity: ({
                    required activityId,
                    required name,
                    required colorHex,
                    iconKey,
                    required showWeek,
                    required showMonth,
                    required showYear,
                    required showTotal,
                  }) async {},
                  onArchiveActivity: (_, _) async {},
                  onDeleteActivity: (_) async {},
                  onLogActivity: ({
                    required activityId,
                    required activityName,
                    required loggedDate,
                    loggedTime,
                    note,
                  }) async {},
                  onDeleteLog: (_) async {},
                ),
              ],
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Streak chỉ có 5 ô (1 ô active hôm nay + 4 ô dấu chấm '·')
      expect(find.text('Nay'), findsOneWidget);
      expect(find.text('·'), findsNWidgets(4));
      expect(find.text('ngày streak'), findsOneWidget);

      // Ngoài thẻ Hoạt động KHÔNG hiện 4 bộ đếm, bỏ chữ "Ngày " ở phụ đề, có biểu tượng sách đa sắc
      expect(find.text(AppDateUtils.formatVn(today)), findsOneWidget);
      expect(find.text('Ngày ${AppDateUtils.formatVn(today)}'), findsNothing);
      expect(find.text('Đọc sách mỗi tối'), findsOneWidget);
      expect(find.byType(VisualIconBadge), findsOneWidget);
      expect(find.textContaining('Tuần:'), findsNothing);
      expect(find.textContaining('Tổng:'), findsNothing);
    },
  );

  test(
    'BMI handles meters unit, BackupService round-trips JSON+photos & password reset requires verified email',
    () {
      // 1. BMI với chiều cao nhập bằng mét (1.70 m) không còn bị chia thêm 100
      final bmiMeters = BmiInfo.compute(
        weightKg: 62,
        heightCm: 1.70,
        heightUnit: 'm',
      );
      expect(bmiMeters, isNotNull);
      expect(bmiMeters!.bmi, 21.5);
      expect(bmiMeters.label, 'Cân đối');

      // 2. Điều kiện Quên mật khẩu bắt buộc email đã xác thực
      expect(AuthService.canRequestPasswordReset(emailVerified: null), isFalse);
      expect(AuthService.canRequestPasswordReset(emailVerified: false), isFalse);
      expect(AuthService.canRequestPasswordReset(emailVerified: true), isTrue);

      // 3. Xuất & Nhập gói sao lưu JSON (dữ liệu + ảnh HD local)
      final encoded = BackupService.encodePayload(
        exportedAtIso: '2026-11-30T18:00:00Z',
        collections: {
          'journal_entries': [
            {
              'id': 'j1',
              'data': {'content': 'Một ngày tuyệt vời', 'entryDate': '2026-11-30'},
            },
          ],
        },
        photosBase64: const {'m1_0': 'AQID'},
      );
      final decoded = BackupService.decodePayload(encoded);
      expect(decoded.exportedAtIso, '2026-11-30T18:00:00Z');
      expect(decoded.collections['journal_entries']?.length, 1);
      expect(decoded.photosBase64['m1_0'], 'AQID');
      expect(
        () => BackupService.decodePayload('{"format":"unknown"}'),
        throwsFormatException,
      );
    },
  );

  testWidgets(
    'StatsTab syncs active days with Journal, Moments & LifeGoals',
    (tester) async {
      final year = DateTime.now().year;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: StatsTab(
              activities: const [],
              allActivityLogs: const [],
              allTodos: const [],
              allGoals: const [],
              metrics: const [],
              allMetricLogs: const [],
              allJournalEntries: [
                JournalEntryModel(
                  id: 'j1',
                  content: 'Dòng nhật ký test',
                  entryDate: '$year-05-10',
                  writtenTime: '09:00',
                ),
              ],
              allMoments: [
                MomentModel(
                  id: 'm1',
                  caption: 'Kỷ niệm test',
                  momentDate: '$year-06-15',
                  momentTime: '17:00',
                  photoIds: const ['p1', 'p2'],
                ),
              ],
              allLifeGoals: const [
                LifeGoalModel(
                  id: 'lg1',
                  title: 'Mục tiêu lớn',
                  isCompleted: true,
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 2 ngày tích cực từ Nhật ký (10/05) + Khoảnh khắc (15/06)
      expect(find.text('Ngày tích cực'), findsOneWidget);
      expect(find.text('Việc đã xong'), findsOneWidget);
      expect(find.textContaining('Tăng trưởng năm'), findsNothing);
      expect(find.text('2'), findsWidgets);
      await tester.scrollUntilVisible(
        find.text('Dòng nhật ký'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Dòng nhật ký'), findsOneWidget);
      expect(find.text('2 ảnh lưu'), findsOneWidget);
      expect(find.text('1/1'), findsOneWidget);
    },
  );

  test(
    'Username 7-day cooldown & LifeGoal categories/steps progress work accurately',
    () {
      final now = DateTime(2026, 11, 30, 12, 0);
      expect(AuthService.remainingUsernameCooldownDays(null, now), 0);
      expect(
        AuthService.remainingUsernameCooldownDays(
          now.subtract(const Duration(hours: 12)),
          now,
        ),
        7,
      );
      expect(
        AuthService.remainingUsernameCooldownDays(
          now.subtract(const Duration(days: 2)),
          now,
        ),
        5,
      );
      expect(
        AuthService.remainingUsernameCooldownDays(
          now.subtract(const Duration(days: 6)),
          now,
        ),
        1,
      );
      expect(
        AuthService.remainingUsernameCooldownDays(
          now.subtract(const Duration(days: 7)),
          now,
        ),
        0,
      );

      const goal = LifeGoalModel(
        id: 'lg-year',
        title: 'Hoàn thành dự án cá nhân',
        category: LifeGoalCategory.year,
        targetMilestone: 'Năm 2026',
        steps: [
          LifeGoalStep(id: 's1', title: 'Lên kiến trúc tổng thể', isDone: true),
          LifeGoalStep(id: 's2', title: 'Phát hành phiên bản ổn định', isDone: false),
        ],
        isCompleted: false,
      );
      expect(goal.category, LifeGoalCategory.year);
      expect(LifeGoalCategory.year.shortLabel, 'Trong năm');
      expect(goal.completedStepsCount, 1);
      expect(goal.stepProgress, 0.5);
    },
  );

  testWidgets(
    'JournalTab scopes Permanent Notes strictly by selected Section',
    (tester) async {
      final today = AppDateUtils.todayIso();
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: JournalTab(
              selectedDate: today,
              journalEntries: const [],
              futureLetters: const [],
              permanentNoteSections: const [
                PermanentNoteSectionModel(
                  id: 'sec-study',
                  title: 'Học tập',
                  colorHex: '#F97316',
                  iconKey: 'school',
                ),
              ],
              permanentNotes: const [
                PermanentNoteModel(
                  id: 'n-general',
                  title: 'Ghi chú chung số 1',
                  content: 'Chỉ hiện trong Ghi chú chung',
                  colorHex: '#14B8A6',
                ),
                PermanentNoteModel(
                  id: 'n-study',
                  title: 'Ghi chú Ôn thi IELTS',
                  content: 'Luyện nghe và đọc mỗi tối',
                  colorHex: '#F97316',
                  sectionId: 'sec-study',
                ),
              ],
              lifeGoalSections: const [
                LifeGoalSectionModel(
                  id: 'sec-fin',
                  title: 'Tài chính',
                  colorHex: '#F59E0B',
                  iconKey: 'money',
                ),
              ],
              lifeGoals: const [
                LifeGoalModel(
                  id: 'lg-custom',
                  title: 'Tiết kiệm quỹ khẩn cấp',
                  category: LifeGoalCategory.lifetime,
                  sectionId: 'sec-fin',
                  isCompleted: false,
                ),
                LifeGoalModel(
                  id: 'lg-year-1',
                  title: 'Đọc xong 24 cuốn sách',
                  category: LifeGoalCategory.year,
                  isCompleted: false,
                ),
              ],
              onAddJournalEntry: ({required content, required entryDate}) async {},
              onDeleteJournalEntry: (_) async {},
              onCreateFutureLetter: ({
                required title,
                required content,
                required deliverDate,
                mediaItems = const <NoteMediaAttachment>[],
                mediaBytesToSave = const <String, Uint8List>{},
              }) async {},
              onUpdateFutureLetter: ({
                required existing,
                required title,
                required content,
                required deliverDate,
                mediaItems,
                mediaBytesToSave = const <String, Uint8List>{},
                removedMediaIds = const <String>[],
              }) async {},
              onMarkFutureLetterRead: (_) async {},
              onArchiveFutureLetter: (_, _) async {},
              onDeleteFutureLetter: (_) async {},
              onOpenMailbox: () {},
              onCreateLifeGoal: ({
                required title,
                note,
                targetMilestone,
                category = LifeGoalCategory.lifetime,
                sectionId,
                steps = const <LifeGoalStep>[],
              }) async {},
              onUpdateLifeGoal: ({
                required goalId,
                required title,
                note,
                targetMilestone,
                category = LifeGoalCategory.lifetime,
                sectionId,
                steps,
              }) async {},
              onToggleLifeGoal: (_) async {},
              onDeleteLifeGoal: (_) async {},
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView).first, const Offset(0, -650));
      await tester.pumpAndSettle();

      // Mặc định ở "Ghi chú chung": chỉ thấy ghi chú chung, KHÔNG thấy ghi chú của Học tập
      expect(find.text('Ghi chú chung số 1'), findsOneWidget);
      expect(find.text('Ghi chú Ôn thi IELTS'), findsNothing);

      // Chạm vào phần "Học tập": chuyển sang chỉ hiện ghi chú của Học tập, ẩn ghi chú chung
      await tester.tap(find.text('Học tập'));
      await tester.pumpAndSettle();
      expect(find.text('Ghi chú Ôn thi IELTS'), findsOneWidget);
      expect(find.text('Ghi chú chung số 1'), findsNothing);

      // Cuộn xuống Mục tiêu Cuộc đời: kiểm tra đổi chữ "Trong năm" và tách biệt hoàn toàn Phần tùy chỉnh khỏi "Cả đời"
      await tester.drag(find.byType(ListView).first, const Offset(0, -650));
      await tester.pumpAndSettle();
      expect(find.text('Trong năm'), findsWidgets);
      expect(find.text('Của năm'), findsNothing);
      expect(find.text('Tiết kiệm quỹ khẩn cấp'), findsOneWidget);

      // Chạm "Cả đời": mục tiêu thuộc phần tùy chỉnh "Tài chính" KHÔNG được xuất hiện trong "Cả đời"
      await tester.tap(find.text('Cả đời'));
      await tester.pumpAndSettle();
      expect(find.text('Tiết kiệm quỹ khẩn cấp'), findsNothing);

      // Chạm "Tài chính": chỉ hiện mục tiêu của phần "Tài chính"
      await tester.tap(find.text('Tài chính').first);
      await tester.pumpAndSettle();
      expect(find.text('Tiết kiệm quỹ khẩn cấp'), findsOneWidget);
      expect(find.text('Đọc xong 24 cuốn sách'), findsNothing);
    },
  );

  test(
    'Color helpers, FriendshipModel.pairId & LifeGoalCategory (without beforeAge) work accurately',
    () {
      expect(colorToHex(colorFromHex('#29B6F6')), '#29B6F6');
      expect(colorToHex(colorFromHex('#ff5733')), '#FF5733');

      expect(FriendshipModel.pairId('uid_b', 'uid_a'), 'uid_a_uid_b');
      expect(FriendshipModel.pairId('uid_a', 'uid_b'), 'uid_a_uid_b');

      // Đã bỏ mục "Trước tuổi" — chỉ còn Của năm, 1–3 năm, Cả đời
      expect(LifeGoalCategory.values.length, 3);
      expect(
        LifeGoalCategory.values.any((c) => c.shortLabel.contains('tuổi')),
        isFalse,
      );
      expect(
        LifeGoalCategory.fromFirestore('BEFORE_AGE'),
        LifeGoalCategory.lifetime,
      );
    },
  );

  testWidgets(
    'ColorPickerRow opens full-spectrum HSV color picker & FriendsTab renders Friends + Red Admin Broadcasts',
    (tester) async {
      String pickedHex = '#29B6F6';

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: ColorPickerRow(
              selectedHex: pickedHex,
              label: 'Chọn màu:',
              onChanged: (h) => pickedHex = h,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Chọn mọi màu'), findsOneWidget);

      await tester.tap(find.text('Chọn mọi màu'));
      await tester.pumpAndSettle();
      expect(find.text('Chọn màu tự do'), findsOneWidget);
      expect(find.text('Dùng màu này'), findsOneWidget);
      await tester.tap(find.text('Dùng màu này'));
      await tester.pumpAndSettle();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: FriendsTab(
              currentUid: 'me',
              currentDisplayName: 'Minh Anh',
              currentUsername: 'minhanh',
              friendships: const [
                FriendshipModel(
                  id: 'f1',
                  users: ['me', 'u2'],
                  requesterUid: 'me',
                  requesterName: 'Minh Anh',
                  requesterUsername: 'minhanh',
                  recipientUid: 'u2',
                  recipientName: 'Tuấn Vũ',
                  recipientUsername: 'tuanvu',
                  status: 'accepted',
                ),
              ],
              disciplineGroups: [
                DisciplineGroupModel(
                  id: 'g1',
                  title: 'Chạy bộ 30 ngày',
                  activityName: 'Chạy bộ',
                  colorHex: '#10B981',
                  iconKey: 'run',
                  targetDays: 30,
                  creatorUid: 'me',
                  creatorName: 'Minh Anh',
                  memberUids: const ['me', 'u2'],
                  memberNames: const {'me': 'Minh Anh', 'u2': 'Tuấn Vũ'},
                  memberCheckIns: {
                    'me': [AppDateUtils.todayIso()],
                    'u2': const [],
                  },
                ),
              ],
              friendMessages: const [
                FriendMessageModel(
                  id: 'm1',
                  fromUid: 'u2',
                  fromName: 'Tuấn Vũ',
                  fromUsername: 'tuanvu',
                  toUid: 'me',
                  toName: 'Minh Anh',
                  participants: ['u2', 'me'],
                  type: FriendMessageType.activityNudge,
                  title: 'Gợi ý hoạt động: Chạy bộ',
                  content: 'Chạy 5km cùng mình nha!',
                  suggestedActivityName: 'Chạy bộ',
                  suggestedActivityColor: '#10B981',
                ),
              ],
              myActivities: const [],
              onFindUserByUsername: (_) async => null,
              onSendFriendRequest: (_) async {},
              onAcceptFriendRequest: (_) async {},
              onRemoveFriendship: (_) async {},
              onSendFriendMessage: ({
                required toUid,
                required toName,
                toUsername,
                required type,
                required title,
                required content,
                deliverDate,
                suggestedActivityName,
                suggestedActivityColor,
                suggestedActivityIcon,
                mediaItems = const <NoteMediaAttachment>[],
                mediaBytesToSave = const <String, Uint8List>{},
              }) async {},
              onMarkFriendMessageRead: (_) async {},
              onDeleteFriendMessage: (_) async {},
              onAdoptSuggestedActivity: ({
                required name,
                required colorHex,
                iconKey,
              }) async {},
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Bạn bè LifeLog'), findsOneWidget);
      expect(find.text('Thử thách Nhóm Kỷ luật'), findsOneWidget);
      expect(find.text('1 nhóm'), findsOneWidget);
      expect(find.textContaining('Check-in chung'), findsNothing);
      expect(find.text('Chạy bộ 30 ngày'), findsOneWidget);
      expect(find.text('✓ Đã xong'), findsOneWidget);

      await tester.drag(find.byType(ListView).first, const Offset(0, -450));
      await tester.pumpAndSettle();
      expect(find.text('Tuấn Vũ'), findsOneWidget);
      expect(find.text('Gửi thư'), findsOneWidget);
      expect(find.text('Gửi thư / Hẹn ngày'), findsNothing);
      expect(find.text('Gợi ý hoạt động'), findsOneWidget);
      expect(find.text('Nhắc / Gợi ý'), findsNothing);
    },
  );

  test(
    '3-tier Admin RBAC enforces unique Super Admin (17vovanloi@gmail.com) & scheduled friend letter rules',
    () {
      expect(isSuperAdminEmail('17vovanloi@gmail.com'), isTrue);
      expect(isSuperAdminEmail('17VOVANLOI@GMAIL.COM'), isTrue);
      expect(isSuperAdminEmail('other@gmail.com'), isFalse);

      // Chỉ duy nhất Super Admin mới được gỡ quyền Admin khác
      expect(
        UserRole.canRevokeAdmin(
          actorRole: UserRole.superAdmin,
          targetRole: UserRole.admin,
          targetEmail: 'admin2@gmail.com',
        ),
        isTrue,
      );
      // Các Admin thường TUYỆT ĐỐI không thể gỡ quyền lẫn nhau
      expect(
        UserRole.canRevokeAdmin(
          actorRole: UserRole.admin,
          targetRole: UserRole.admin,
          targetEmail: 'admin2@gmail.com',
        ),
        isFalse,
      );
      // Không ai được gỡ quyền Super Admin
      expect(
        UserRole.canRevokeAdmin(
          actorRole: UserRole.superAdmin,
          targetRole: UserRole.superAdmin,
          targetEmail: '17vovanloi@gmail.com',
        ),
        isFalse,
      );
      // Admin thường vẫn có thể nâng Thành viên -> Admin
      expect(
        UserRole.canGrantAdmin(
          actorRole: UserRole.admin,
          targetRole: UserRole.user,
        ),
        isTrue,
      );

      // Thư hẹn ngày bạn bè: khóa trước ngày mở, mở đúng ngày hẹn
      const scheduled = FriendMessageModel(
        id: 'fm-sched',
        fromUid: 'u1',
        fromName: 'An',
        toUid: 'u2',
        toName: 'Bình',
        participants: ['u1', 'u2'],
        type: FriendMessageType.letter,
        title: 'Chúc mừng sinh nhật',
        content: 'Bí mật sinh nhật',
        deliverDate: '2026-12-25',
      );
      expect(scheduled.isScheduled, isTrue);
      expect(scheduled.isDelivered(DateTime(2026, 12, 20)), isFalse);
      expect(scheduled.daysUntilDelivery(DateTime(2026, 12, 20)), 5);
      expect(scheduled.isDelivered(DateTime(2026, 12, 25)), isTrue);
    },
  );

  testWidgets(
    'AdminTab allows ONLY Super Admin to revoke Admin & hides revoke for normal Admin',
    (tester) async {
      const sampleAccounts = [
        ManagedAccountModel(
          uid: 'super-1',
          email: '17vovanloi@gmail.com',
          displayName: 'Võ Văn Lợi',
          username: 'voloi04',
          role: UserRole.superAdmin,
        ),
        ManagedAccountModel(
          uid: 'adm-2',
          email: 'mod@gmail.com',
          displayName: 'Admin Phụ',
          username: 'mod01',
          role: UserRole.admin,
        ),
        ManagedAccountModel(
          uid: 'usr-3',
          email: 'member@gmail.com',
          displayName: 'Thành Viên A',
          username: 'membera',
          role: UserRole.user,
        ),
      ];

      // 1. Khi đăng nhập bằng Admin của Admin (17vovanloi@gmail.com) -> thấy nút "Gỡ quyền Admin"
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: AdminTab(
              currentUid: 'super-1',
              currentEmail: '17vovanloi@gmail.com',
              currentRole: UserRole.superAdmin,
              accounts: sampleAccounts,
              systemAnnouncements: const [],
              onPublishSystemAnnouncement: ({
                required title,
                required content,
              }) async {},
              onDeleteSystemAnnouncement: (_) async {},
              onUpdateAccountRole: ({
                required target,
                required newRole,
              }) async {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Admin của Admin'), findsOneWidget);
      expect(find.text('Admin của Admin (Tối cao)'), findsNothing);
      expect(find.text('Phát Thông báo Hệ thống'), findsOneWidget);
      expect(find.textContaining('(Màu đỏ)'), findsNothing);
      await tester.drag(find.byType(CustomScrollView).first, const Offset(0, -900));
      await tester.pumpAndSettle();
      expect(find.text('Quản lý Tài khoản (3)'), findsOneWidget);
      expect(
        find.text('Bạn có quyền cấp & gỡ Admin cho mọi tài khoản'),
        findsNothing,
      );
      expect(find.text('Gỡ quyền Admin'), findsOneWidget);
      expect(find.text('Cấp quyền Admin'), findsOneWidget);

      // 2. Khi đăng nhập bằng Admin thường -> KHÔNG thể gỡ quyền Admin khác!
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: AdminTab(
              currentUid: 'adm-99',
              currentEmail: 'another_admin@gmail.com',
              currentRole: UserRole.admin,
              accounts: sampleAccounts,
              systemAnnouncements: const [],
              onPublishSystemAnnouncement: ({
                required title,
                required content,
              }) async {},
              onDeleteSystemAnnouncement: (_) async {},
              onUpdateAccountRole: ({
                required target,
                required newRole,
              }) async {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.drag(find.byType(CustomScrollView).first, const Offset(0, -900));
      await tester.pumpAndSettle();
      expect(find.text('Gỡ quyền Admin'), findsNothing);
      expect(
        find.text('Chỉ Admin tối cao mới có thể gỡ quyền'),
        findsOneWidget,
      );
    },
  );

  test(
    'DisciplineGroup streakAtDate/bestStreak, FriendMessage per-user archive, & AdminSupportMessage read/done receipts',
    () {
      final group = DisciplineGroupModel(
        id: 'g-proof',
        title: 'Đọc sách 30 ngày',
        activityName: 'Đọc sách',
        colorHex: '#10B981',
        creatorUid: 'u1',
        creatorName: 'An',
        memberUids: const ['u1'],
        memberNames: const {'u1': 'An'},
        memberCheckIns: const {
          'u1': ['2026-11-28', '2026-11-29', '2026-11-30'],
        },
        memberProofs: {
          'u1': {
            '2026-11-30': DisciplineCheckInEntry(
              dateIso: '2026-11-30',
              completedAt: DateTime(2026, 11, 30, 21, 15),
              mediaItems: const [
                NoteMediaAttachment(id: 'p-img-1', type: 'image'),
              ],
            ),
          },
        },
        createdAt: DateTime(2026, 11, 1),
      );
      expect(group.memberStreakAtDate('u1', '2026-11-30'), 3);
      expect(group.memberStreakAtDate('u1', '2026-11-29'), 2);
      expect(group.memberBestStreak('u1'), 3);
      expect(group.hasProofMediaOn('u1', '2026-11-30'), isTrue);
      expect(group.hasProofMediaOn('u1', '2026-11-29'), isFalse);

      const friendMsg = FriendMessageModel(
        id: 'fm-arch',
        fromUid: 'u1',
        fromName: 'An',
        toUid: 'u2',
        toName: 'Bình',
        participants: ['u1', 'u2'],
        type: FriendMessageType.letter,
        title: 'Chào bạn',
        content: 'Cố lên nhé!',
        archivedByUids: ['u2'],
        mediaItems: [NoteMediaAttachment(id: 'fm-v1', type: 'video')],
      );
      expect(friendMsg.isArchivedFor('u2'), isTrue);
      expect(friendMsg.isArchivedFor('u1'), isFalse);
      expect(friendMsg.hasMedia, isTrue);
      expect(friendMsg.videoCount, 1);

      final support = AdminSupportMessageModel(
        id: 'sup-1',
        senderUid: 'u9',
        senderName: 'Minh',
        title: 'Góp ý tính năng mới',
        content: 'Mong có thêm biểu đồ.',
        readBy: {
          'adm-1': AdminReadReceipt(
            adminUid: 'adm-1',
            adminName: 'Võ Văn Lợi',
            readAt: DateTime(2026, 11, 30, 22, 0),
          ),
        },
        isDone: true,
        doneByUid: 'adm-1',
        doneByName: 'Võ Văn Lợi',
        doneAt: DateTime(2026, 11, 30, 22, 5),
      );
      expect(support.hasReadBy('adm-1'), isTrue);
      expect(support.hasReadBy('adm-2'), isFalse);
      expect(support.sortedReaders.first.adminName, 'Võ Văn Lợi');
      expect(support.isDone, isTrue);
    },
  );

  testWidgets(
    'LifeGoal detail syncs steps->complete live, DisciplineGroup hides cham de huy, & AdminTab renders User Inbox read/done',
    (tester) async {
      final today = AppDateUtils.todayIso();
      List<LifeGoalStep>? savedSteps;

      // 1. JournalTab: tick bước cuối cùng trong lộ trình -> tự đánh dấu "Đã chinh phục 🏆" + hiện nút Lưu trữ
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: JournalTab(
              selectedDate: today,
              journalEntries: const [],
              futureLetters: const [],
              lifeGoals: const [
                LifeGoalModel(
                  id: 'lg-sync',
                  title: 'Chạy giải Marathon 42km',
                  category: LifeGoalCategory.year,
                  steps: [
                    LifeGoalStep(id: 's1', title: 'Chạy 10km', isDone: true),
                    LifeGoalStep(id: 's2', title: 'Chạy 42km', isDone: false),
                  ],
                  isCompleted: false,
                ),
              ],
              onAddJournalEntry: ({required content, required entryDate}) async {},
              onDeleteJournalEntry: (_) async {},
              onCreateFutureLetter: ({
                required title,
                required content,
                required deliverDate,
                mediaItems = const <NoteMediaAttachment>[],
                mediaBytesToSave = const <String, Uint8List>{},
              }) async {},
              onUpdateFutureLetter: ({
                required existing,
                required title,
                required content,
                required deliverDate,
                mediaItems,
                mediaBytesToSave = const <String, Uint8List>{},
                removedMediaIds = const <String>[],
              }) async {},
              onMarkFutureLetterRead: (_) async {},
              onArchiveFutureLetter: (_, _) async {},
              onDeleteFutureLetter: (_) async {},
              onOpenMailbox: () {},
              onCreateLifeGoal: ({
                required title,
                note,
                targetMilestone,
                category = LifeGoalCategory.lifetime,
                sectionId,
                steps = const <LifeGoalStep>[],
              }) async {},
              onUpdateLifeGoal: ({
                required goalId,
                required title,
                note,
                targetMilestone,
                category = LifeGoalCategory.lifetime,
                sectionId,
                steps,
              }) async {},
              onUpdateLifeGoalSteps: (_, steps) async {
                savedSteps = steps;
              },
              onArchiveLifeGoal: (_, _) async {},
              onToggleLifeGoal: (_) async {},
              onDeleteLifeGoal: (_) async {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView).first, const Offset(0, -1100));
      await tester.pumpAndSettle();

      // Giao diện sổ kẻ dòng tối giản: lộ trình hiện ngay bên ngoài (Header 2 in nghiêng) & có thể tick trực tiếp
      expect(find.text('Chạy 42km'), findsOneWidget);
      final inlineStepText = tester.widget<Text>(find.text('Chạy 42km'));
      expect(inlineStepText.style?.fontStyle, FontStyle.italic);

      await tester.tap(find.text('Chạy giải Marathon 42km'));
      await tester.pumpAndSettle();
      expect(find.text('Chạy 42km'), findsWidgets);
      expect(find.text('Đã chinh phục'), findsNothing);

      // Tick bước cuối cùng trong chi tiết -> tự đồng bộ sang Đã chinh phục + hiện nút Lưu trữ
      await tester.tap(find.text('Chạy 42km').last);
      await tester.pumpAndSettle();
      expect(savedSteps?.every((s) => s.isDone), isTrue);
      expect(find.text('Đã chinh phục'), findsWidgets);
      expect(find.text('Lưu trữ'), findsOneWidget);
      await tester.tap(find.text('Đóng'));
      await tester.pumpAndSettle();

      // 2. FriendsTab: kiểm tra ngày tạo nhóm, nút Mời bạn bè, Tải minh chứng, Gửi thư Admin & KHÔNG có "chạm để hủy"
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: FriendsTab(
              currentUid: 'me',
              currentDisplayName: 'Minh Anh',
              friendships: const [],
              friendMessages: const [],
              disciplineGroups: [
                DisciplineGroupModel(
                  id: 'g-ui',
                  title: 'Dậy sớm 5h',
                  activityName: 'Dậy sớm',
                  colorHex: '#10B981',
                  creatorUid: 'me',
                  creatorName: 'Minh Anh',
                  memberUids: const ['me'],
                  memberNames: const {'me': 'Minh Anh'},
                  memberCheckIns: {
                    'me': [today],
                  },
                  createdAt: DateTime(2026, 11, 20),
                ),
              ],
              myActivities: const [],
              onFindUserByUsername: (_) async => null,
              onSendFriendRequest: (_) async {},
              onAcceptFriendRequest: (_) async {},
              onRemoveFriendship: (_) async {},
              onSendFriendMessage: ({
                required toUid,
                required toName,
                toUsername,
                required type,
                required title,
                required content,
                deliverDate,
                suggestedActivityName,
                suggestedActivityColor,
                suggestedActivityIcon,
                mediaItems = const <NoteMediaAttachment>[],
                mediaBytesToSave = const <String, Uint8List>{},
              }) async {},
              onMarkFriendMessageRead: (_) async {},
              onArchiveFriendMessage: (_, _) async {},
              onDeleteFriendMessage: (_) async {},
              onAdoptSuggestedActivity: ({
                required name,
                required colorHex,
                iconKey,
              }) async {},
              onSaveDisciplineCheckInProof: ({
                required group,
                required mediaItems,
                required mediaBytesToSave,
                note,
              }) async {},
              onSendMessageToAdmins: ({
                required title,
                required content,
                mediaItems = const <NoteMediaAttachment>[],
                mediaBytesToSave = const <String, Uint8List>{},
              }) async {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Tạo ngày 20/11/2026'), findsOneWidget);
      expect(find.text('Mời bạn bè'), findsOneWidget);
      expect(find.text('Tải minh chứng'), findsOneWidget);

      await tester.tap(find.text('Dậy sớm 5h'));
      await tester.pumpAndSettle();
      expect(find.text('Đã Check-in hoàn thành hôm nay'), findsOneWidget);
      expect(find.textContaining('chạm để hủy'), findsNothing);
      expect(find.textContaining('Tải minh chứng Ảnh / Video'), findsOneWidget);
      await tester.tap(find.text('Đóng'));
      await tester.pumpAndSettle();

      // 3. AdminTab: hiển thị Hộp thư từ Người dùng kèm Admin đã đọc & Admin đã Done
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: AdminTab(
              currentUid: 'adm-2',
              currentEmail: 'mod@gmail.com',
              currentRole: UserRole.admin,
              accounts: const [],
              systemAnnouncements: const [],
              userSupportMessages: [
                AdminSupportMessageModel(
                  id: 'sup-ui',
                  senderUid: 'u9',
                  senderName: 'Lan Anh',
                  title: 'Đề xuất giao diện mới',
                  content: 'App rất mượt!',
                  readBy: {
                    'super-1': AdminReadReceipt(
                      adminUid: 'super-1',
                      adminName: 'Võ Văn Lợi',
                      readAt: DateTime(2026, 11, 30, 22, 10),
                    ),
                  },
                  isDone: true,
                  doneByUid: 'super-1',
                  doneByName: 'Võ Văn Lợi',
                  doneAt: DateTime(2026, 11, 30, 22, 12),
                ),
              ],
              onPublishSystemAnnouncement: ({
                required title,
                required content,
              }) async {},
              onDeleteSystemAnnouncement: (_) async {},
              onUpdateAccountRole: ({
                required target,
                required newRole,
              }) async {},
              onToggleSupportMessageDone: (_) async {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.drag(find.byType(CustomScrollView).first, const Offset(0, -450));
      await tester.pumpAndSettle();
      expect(find.text('Hộp thư từ Người dùng (1)'), findsOneWidget);
      expect(find.text('Đề xuất giao diện mới'), findsOneWidget);
      expect(find.text('👁 Đã đọc: Võ Văn Lợi'), findsOneWidget);
      expect(find.text('Done bởi Võ Văn Lợi'), findsOneWidget);
    },
  );

  testWidgets(
    'Famous quotes replace legacy 2 quotes & FriendsTab renders pending Discipline Group invitations',
    (tester) async {
      // 1. Kho câu nói nổi tiếng phong phú & đã xóa hẳn 2 câu mặc định cũ
      expect(kSystemFallbackQuotes.length, greaterThanOrEqualTo(20));
      final authors = kSystemFallbackQuotes.map((q) => q.author).join(' | ');
      expect(authors, contains('Albert Einstein'));
      expect(authors, contains('Leonardo da Vinci'));
      expect(authors, contains('Iron Man'));
      expect(authors, contains('Conan'));
      expect(authors, contains('Cristiano Ronaldo'));
      expect(
        kSystemFallbackQuotes.any(
          (q) => q.content.contains('Kỷ luật nhỏ mỗi ngày'),
        ),
        isFalse,
      );
      expect(
        kSystemFallbackQuotes.any(
          (q) => q.content.contains('Mỗi ngày tiến bộ 1%'),
        ),
        isFalse,
      );

      // 2. Lời mời tham gia Nhóm Kỷ luật chờ đối phương chấp nhận / từ chối
      DisciplineGroupModel? acceptedGroup;
      String? declinedGroupId;
      final pendingGroup = DisciplineGroupModel(
        id: 'g-pending-1',
        title: 'Code Flutter 30 ngày',
        activityName: 'Học Code',
        colorHex: '#0284C7',
        iconKey: 'code',
        targetDays: 30,
        creatorUid: 'u2',
        creatorName: 'Tuấn Vũ',
        memberUids: const ['u2'],
        memberNames: const {'u2': 'Tuấn Vũ'},
        memberCheckIns: const {},
        invitedUids: const ['me'],
        invitedNames: const {'me': 'Minh Anh'},
      );
      expect(pendingGroup.isInvited('me'), isTrue);
      expect(pendingGroup.isMember('me'), isFalse);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: FriendsTab(
              currentUid: 'me',
              currentDisplayName: 'Minh Anh',
              friendships: const [],
              friendMessages: const [],
              disciplineGroups: const [],
              invitedDisciplineGroups: [pendingGroup],
              myActivities: const [],
              onFindUserByUsername: (_) async => null,
              onSendFriendRequest: (_) async {},
              onAcceptFriendRequest: (_) async {},
              onRemoveFriendship: (_) async {},
              onSendFriendMessage: ({
                required toUid,
                required toName,
                toUsername,
                required type,
                required title,
                required content,
                deliverDate,
                suggestedActivityName,
                suggestedActivityColor,
                suggestedActivityIcon,
                mediaItems = const <NoteMediaAttachment>[],
                mediaBytesToSave = const <String, Uint8List>{},
              }) async {},
              onMarkFriendMessageRead: (_) async {},
              onDeleteFriendMessage: (_) async {},
              onAdoptSuggestedActivity: ({
                required name,
                required colorHex,
                iconKey,
              }) async {},
              onAcceptDisciplineGroupInvite: (g) async {
                acceptedGroup = g;
              },
              onDeclineDisciplineGroupInvite: (id) async {
                declinedGroupId = id;
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Lời mời tham gia nhóm (1)'), findsOneWidget);
      expect(find.text('Code Flutter 30 ngày'), findsOneWidget);
      expect(find.text('Chấp nhận'), findsOneWidget);
      expect(find.text('Từ chối'), findsOneWidget);

      await tester.tap(find.text('Chấp nhận'));
      await tester.pumpAndSettle();
      expect(acceptedGroup?.id, 'g-pending-1');

      await tester.tap(find.text('Từ chối'));
      await tester.pumpAndSettle();
      expect(declinedGroupId, 'g-pending-1');
    },
  );

  testWidgets(
    'NotificationService schedules 20h todos, 23h streak, countdown, custom Eisenhower 16m reminder, Moment mixed photo+video, per-user soft delete & Stats popup',
    (tester) async {
      // 1. Kiểm tra tính giờ thông báo Ma trận Eisenhower tự nhập 16 phút:
      //    Hạn 20:00 02/12/2026 - 16 phút = 19:44 02/12/2026!
      final goal16m = EisenhowerGoalModel(
        id: 'g-16m',
        title: 'Nộp báo cáo đồ án',
        quadrant: EisenhowerQuadrant.doFirst,
        isCompleted: false,
        dueDate: DateTime(2026, 12, 2, 20, 0),
        remindBeforeMinutes: 16,
      );
      expect(goal16m.scheduledReminderTime, DateTime(2026, 12, 2, 19, 44));

      final plans = NotificationService.buildScheduledPlans(
        now: DateTime(2026, 12, 1, 10, 0),
        todos: const [
          DailyTodoModel(
            id: 't1',
            title: 'Ôn thi thuật toán',
            targetDate: '2026-12-01',
            isCompleted: false,
          ),
        ],
        gamification: GamificationSummary.compute(
          totalXp: 200,
          activeDateSet: const {'2026-11-30'}, // Hôm nay 2026-12-01 chưa hoạt động
        ),
        counters: const [
          DayCounterModel(
            id: 'c1',
            title: 'Bảo vệ đồ án',
            referenceDate: '2026-12-10',
            mode: CounterMode.until,
            colorHex: '#F59E0B',
            isArchived: false,
          ),
        ],
        goals: [goal16m],
        futureLetters: const [
          FutureLetterModel(
            id: 'fl-1',
            title: 'Thư năm mới',
            content: 'Cố lên!',
            writtenDate: '2026-12-01',
            writtenTime: '09:00',
            deliverDate: '2027-01-01',
            isRead: false,
            isArchived: false,
          ),
        ],
        friendMessages: const [],
        currentUid: 'me',
      );

      // Có đủ lịch: 20h todo, 23h streak hôm nay, 23h streak ngày mai, đếm ngược, Ma trận 19:44, thư tương lai
      expect(
        plans.any((p) => p.id == NotificationService.idTodo20h && p.scheduledAt == DateTime(2026, 12, 1, 20, 0)),
        isTrue,
      );
      expect(
        plans.any((p) => p.id == NotificationService.idStreak23hToday && p.scheduledAt == DateTime(2026, 12, 1, 23, 0)),
        isTrue,
      );
      expect(
        plans.any((p) => p.scheduledAt == DateTime(2026, 12, 2, 19, 44) && p.title.contains('16 phút')),
        isTrue,
      );
      expect(
        plans.any((p) => p.scheduledAt == DateTime(2026, 12, 10, 8, 0) && p.title.contains('Bảo vệ đồ án')),
        isTrue,
      );
      expect(
        plans.any((p) => p.scheduledAt == DateTime(2027, 1, 1, 8, 0) && p.title.contains('Thư gửi tương lai')),
        isTrue,
      );

      // 2. MomentModel hỗ trợ tự do ảnh + video trong cùng 1 khoảnh khắc & chỉ video
      const mixedMoment = MomentModel(
        id: 'm-mix',
        caption: 'Chuyến đi Đà Lạt',
        momentDate: '2026-12-01',
        momentTime: '09:30',
        photoIds: ['img1', 'vid1'],
        mediaItems: [
          NoteMediaAttachment(id: 'img1', type: 'image', fileName: 'a.jpg'),
          NoteMediaAttachment(id: 'vid1', type: 'video', fileName: 'clip.mp4'),
        ],
      );
      expect(mixedMoment.mediaCount, 2);
      expect(mixedMoment.photoCount, 1);
      expect(mixedMoment.videoCount, 1);
      expect(mixedMoment.hasVideos, isTrue);
      expect(mixedMoment.mediaSummaryLabel, '1 ảnh · 1 video');

      // 3. FriendMessageModel hỗ trợ xóa mềm riêng từng người (`deletedByUids`)
      const softDeletedMsg = FriendMessageModel(
        id: 'fm-del',
        fromUid: 'me',
        fromName: 'Minh Anh',
        toUid: 'u2',
        toName: 'Tuấn Vũ',
        participants: ['me', 'u2'],
        type: FriendMessageType.letter,
        title: 'Chào bạn',
        content: 'Nội dung giữ cho bên kia',
        deletedByUids: ['me'],
      );
      expect(softDeletedMsg.isDeletedFor('me'), isTrue);
      expect(softDeletedMsg.isDeletedFor('u2'), isFalse);

      // 4. StatsTab bấm vào ô thống kê nhỏ -> mở popup hiển thị trọn vẹn thông tin
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: const Scaffold(
            body: StatsTab(
              activities: [],
              allActivityLogs: [],
              allTodos: [],
              allGoals: [],
              metrics: [],
              allMetricLogs: [],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ngày tích cực'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Ngày tích cực năm'), findsOneWidget);
      await tester.tap(find.text('Đóng'));
      await tester.pumpAndSettle();
    },
  );

  test(
    'NotificationService never cancels already-fired Matrix alerts & attaches routing payloads',
    () {
      final now = DateTime(2026, 12, 3, 19, 44, 5);
      final firedMatrixTime = DateTime(2026, 12, 3, 19, 44, 0);
      final futureObsoleteTime = DateTime(2026, 12, 3, 21, 0, 0);
      final stillDesiredTime = DateTime(2026, 12, 3, 22, 0, 0);

      // ID 300001 đã tới giờ phát (19:44:00 <= 19:44:05) -> KHÔNG được cancel!
      // ID 300002 chưa tới giờ phát (21:00:00 > 19:44:05) và không còn trong desired -> ĐƯỢC cancel!
      // ID 300003 vẫn nằm trong desired -> KHÔNG cancel!
      final toCancel = NotificationService.staleIdsToCancel(
        trackedFireTimes: {
          300001: firedMatrixTime.millisecondsSinceEpoch,
          300002: futureObsoleteTime.millisecondsSinceEpoch,
          300003: stillDesiredTime.millisecondsSinceEpoch,
        },
        desiredIds: const {300003},
        now: now,
      );
      expect(toCancel, equals(const [300002]));
      expect(toCancel.contains(300001), isFalse);

      final matrixGoal = EisenhowerGoalModel(
        id: 'g-route',
        title: 'Nộp báo cáo',
        quadrant: EisenhowerQuadrant.doFirst,
        dueDate: DateTime(2026, 12, 3, 21, 0),
        remindBeforeMinutes: 15,
        isCompleted: false,
      );
      final plans = NotificationService.buildScheduledPlans(
        now: now,
        todos: const [],
        gamification: GamificationSummary.compute(totalXp: 0, activeDateSet: const {}),
        counters: const [],
        goals: [matrixGoal],
        futureLetters: const [
          FutureLetterModel(
            id: 'fl-route',
            title: 'Thư 2027',
            content: 'Chào 2027',
            writtenDate: '2026-12-03',
            writtenTime: '10:00',
            deliverDate: '2027-01-01',
            isRead: false,
            isArchived: false,
          ),
        ],
        friendMessages: const [],
        currentUid: 'me',
      );
      final matrixPlan = plans.firstWhere(
        (p) => p.scheduledAt == DateTime(2026, 12, 3, 20, 45),
      );
      expect(matrixPlan.payload, NotificationService.payloadEisenhower);
      final letterPlan = plans.firstWhere(
        (p) => p.scheduledAt == DateTime(2027, 1, 1, 8, 0),
      );
      expect(
        letterPlan.payload,
        '${NotificationService.payloadFutureLetterPrefix}fl-route',
      );
    },
  );

  test(
    'PersonalBioModel round-trips built-in + custom fields & media magic-byte detection works',
    () {
      const bio = PersonalBioModel(
        birthDate: '2004-05-12',
        gender: 'Nam',
        hometown: 'Bình Định',
        bloodType: 'O+',
        occupation: 'Lập trình viên Flutter',
        customFields: [
          CustomBioField(id: 'cf_1', label: 'MBTI', value: 'INTJ'),
          CustomBioField(id: 'cf_2', label: 'Cỡ giày', value: '42'),
        ],
      );
      final rebuilt = PersonalBioModel.fromUserData({
        'personalBio': bio.toBioMap(),
        'customBioFields': bio.toCustomFieldsList(),
      });
      expect(rebuilt.hometown, 'Bình Định');
      expect(rebuilt.bloodType, 'O+');
      expect(rebuilt.customFields.length, 2);
      expect(rebuilt.customFields.first.label, 'MBTI');
      expect(rebuilt.customFields.first.value, 'INTJ');
      expect(rebuilt.totalFilledCount, 7);

      // JPEG / PNG / MP4 header detection & DeviceBridgeService MIME detection
      final jpegHeader = Uint8List.fromList([
        0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x10, 0x4A, 0x46, 0x49, 0x46, 0x00, 0x01,
      ]);
      final pngHeader = Uint8List.fromList([
        0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D,
      ]);
      final mp4Header = Uint8List.fromList([
        0x00, 0x00, 0x00, 0x18, 0x66, 0x74, 0x79, 0x70, 0x69, 0x73, 0x6F, 0x6D,
      ]);
      expect(isLikelyVideoBytes(jpegHeader), isFalse);
      expect(isLikelyVideoBytes(mp4Header), isTrue);
      expect(DeviceBridgeService.detectExtensionAndMime(jpegHeader).ext, 'jpg');
      expect(DeviceBridgeService.detectExtensionAndMime(pngHeader).ext, 'png');
      expect(
        DeviceBridgeService.detectExtensionAndMime(mp4Header).mimeType,
        'video/mp4',
      );
    },
  );

  testWidgets(
    'AppLockService & AppLockGate enforce 4-digit PIN pad and Fingerprint unlock cleanly',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      const uid = 'user_lock_test';

      // Kiểm tra quy tắc mã PIN đúng 4 chữ số
      expect(AppLockService.isValidPin('2468'), isTrue);
      expect(AppLockService.isValidPin('0000'), isTrue);
      expect(AppLockService.isValidPin('123'), isFalse);
      expect(AppLockService.isValidPin('12345'), isFalse);
      expect(AppLockService.isValidPin('abcd'), isFalse);

      expect(await AppLockService.instance.isEnabled(uid), isFalse);
      await AppLockService.instance.enableWithPin(
        uid,
        '2468',
        biometricEnabled: true,
      );
      expect(await AppLockService.instance.isEnabled(uid), isTrue);
      expect(await AppLockService.instance.isBiometricEnabled(uid), isTrue);
      expect(await AppLockService.instance.verifyPin(uid, '0000'), isFalse);
      expect(await AppLockService.instance.verifyPin(uid, '2468'), isTrue);

      bool bioShouldSucceed = false;
      int bioCalls = 0;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: AppLockGate(
            uid: uid,
            displayName: 'Võ Lợi',
            email: '17vovanloi@gmail.com',
            canAuthenticateBiometrics: () async => true,
            authenticateBiometrics: () async {
              bioCalls += 1;
              return bioShouldSucceed;
            },
            child: const Scaffold(
              body: Center(child: Text('UNLOCKED_HOME_CONTENT')),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 150));
      await tester.pump(const Duration(milliseconds: 150));

      // Đang khóa -> hiện bàn phím PIN 4 số + nút vân tay (và tự hỏi vân tay 1 lần)
      expect(find.text('Nhập mã PIN 4 số'), findsOneWidget);
      expect(find.byKey(const ValueKey('pin_key_biometric')), findsOneWidget);
      expect(bioCalls, greaterThanOrEqualTo(1));
      expect(find.text('UNLOCKED_HOME_CONTENT'), findsNothing);

      // Nhập sai mã PIN 4 số (9-9-9-9) -> báo lỗi, vẫn khóa
      for (int i = 0; i < 4; i++) {
        await tester.tap(find.byKey(const ValueKey('pin_key_9')));
        await tester.pump(const Duration(milliseconds: 40));
      }
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.textContaining('không đúng'), findsOneWidget);
      expect(find.text('UNLOCKED_HOME_CONTENT'), findsNothing);

      // Nhập đúng mã PIN 4 số (2-4-6-8) -> tự động mở khóa
      for (final d in ['2', '4', '6', '8']) {
        await tester.tap(find.byKey(ValueKey('pin_key_$d')));
        await tester.pump(const Duration(milliseconds: 40));
      }
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('UNLOCKED_HOME_CONTENT'), findsOneWidget);

      // Kiểm tra mở khóa trực tiếp bằng Vân tay khi khởi động mới
      bioShouldSucceed = true;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: AppLockGate(
            key: const ValueKey('bio_retest'),
            uid: uid,
            displayName: 'Võ Lợi',
            canAuthenticateBiometrics: () async => true,
            authenticateBiometrics: () async => bioShouldSucceed,
            child: const Scaffold(
              body: Center(child: Text('UNLOCKED_BY_FINGERPRINT')),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 150));
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('UNLOCKED_BY_FINGERPRINT'), findsOneWidget);

      // Đổi mã PIN 4 số & tắt khóa cần xác thực mã PIN hiện tại
      expect(
        await AppLockService.instance.changePin(
          uid,
          currentPin: '0000',
          newPin: '1357',
        ),
        isFalse,
      );
      expect(
        await AppLockService.instance.changePin(
          uid,
          currentPin: '2468',
          newPin: '1357',
        ),
        isTrue,
      );
      expect(
        await AppLockService.instance.disableWithVerification(uid, '1357'),
        isTrue,
      );
      expect(await AppLockService.instance.isEnabled(uid), isFalse);
    },
  );

  testWidgets(
    'Quicksand default font, Aqua Splash 2027, 8-tier Purple Legendary Level frame & Duolingo Streak render cleanly',
    (tester) async {
      expect(AppTheme.sansFontFamily, 'Quicksand');
      expect(ThemeController.availableFonts.first.family, 'Quicksand');
      expect(AppTheme.aquaSplash, const Color(0xFF85CED1));

      expect(RankTierVisual.forLevel(1).tierNumber, 1);
      expect(RankTierVisual.forLevel(50).title, 'Bậc thầy LifeLog');
      final legendTier = RankTierVisual.forLevel(95);
      expect(legendTier.title, 'Huyền thoại Kỷ luật');
      expect(legendTier.isLegendary, isTrue);
      expect(legendTier.usesDarkLuxurySurface, isTrue);
      expect(legendTier.accentColor, const Color(0xFFA855F7));
      expect(RankTierVisual.forLevel(100).tierNumber, 8);

      final today = DateTime.now();
      final active7 = <String>{
        for (int i = 0; i < 7; i++)
          AppDateUtils.toIsoDate(today.subtract(Duration(days: i))),
      };
      final maxSummary = GamificationSummary.compute(
        totalXp: GamificationSummary.kMaxLevelMinXp + 500,
        activeDateSet: active7,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: XpStreakCard(summary: maxSummary),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Đấng Sáng Tạo Kỷ Nguyên'), findsOneWidget);
      expect(find.text('Khiên băng: 1/2'), findsOneWidget);

      // Chạm hộp LEVEL mở bảng xem thử 8 bậc hào quang
      await tester.tap(find.text('LEVEL'));
      await tester.pumpAndSettle();
      expect(find.text('8 Bậc Danh Hiệu & Hào Quang'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Huyền thoại Kỷ luật'),
        180,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Huyền thoại Kỷ luật'), findsOneWidget);
    },
  );

  testWidgets(
    'showCuteDatePicker & showCuteTimePicker return selected date and time cleanly',
    (tester) async {
      DateTime? pickedDate;
      TimeOfDay? pickedTime;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: Builder(
              builder: (ctx) => Column(
                children: [
                  ElevatedButton(
                    onPressed: () async {
                      pickedDate = await showCuteDatePicker(
                        context: ctx,
                        initialDate: DateTime(2026, 12, 3),
                        firstDate: DateTime(2000, 1, 1),
                        lastDate: DateTime(2035, 12, 31),
                        helpText: 'Chọn ngày thử nghiệm',
                      );
                    },
                    child: const Text('OPEN_DATE'),
                  ),
                  ElevatedButton(
                    onPressed: () async {
                      pickedTime = await showCuteTimePicker(
                        context: ctx,
                        initialTime: const TimeOfDay(hour: 9, minute: 15),
                        helpText: 'Chọn giờ thử nghiệm',
                      );
                    },
                    child: const Text('OPEN_TIME'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      // 1. Kiểm tra bộ chọn ngày mới: đổi tháng sang Tháng 5 -> chọn ngày 15 -> bấm Chọn ngày
      await tester.tap(find.text('OPEN_DATE'));
      await tester.pumpAndSettle();
      expect(find.text('Chọn ngày thử nghiệm'), findsOneWidget);

      await tester.tap(find.text('Tháng 12'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tháng 5'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('15'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Chọn ngày'));
      await tester.pumpAndSettle();
      expect(pickedDate, DateTime(2026, 5, 15));

      // 2. Kiểm tra bộ chọn giờ mới: bấm mốc gợi ý 20:00 -> bấm Chọn giờ
      await tester.tap(find.text('OPEN_TIME'));
      await tester.pumpAndSettle();
      expect(find.text('Chọn giờ thử nghiệm'), findsOneWidget);

      await tester.tap(find.text('20:00'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Chọn giờ'));
      await tester.pumpAndSettle();
      expect(pickedTime, const TimeOfDay(hour: 20, minute: 0));
    },
  );

  testWidgets(
    'QuoteBannerCard allows deleting & restoring default quotes and Calendar includes Intl + VN holidays',
    (tester) async {
      // 1. Kiểm tra các ngày lễ Quốc tế & Việt Nam mới bổ sung
      final halloween =
          VietnameseLunarCalendar.getSystemHolidaysForDate(2026, 10, 31);
      expect(halloween.any((h) => h.title.contains('Halloween')), isTrue);

      final nov19 =
          VietnameseLunarCalendar.getSystemHolidaysForDate(2026, 11, 19);
      expect(nov19.any((h) => h.title.contains('Quốc tế Nam giới')), isTrue);
      expect(nov19.any((h) => h.title.contains('Nhà vệ sinh Thế giới')), isTrue);

      final vnCulture =
          VietnameseLunarCalendar.getSystemHolidaysForDate(2026, 11, 24);
      expect(
        vnCulture.any((h) => h.title == 'Ngày Văn hóa Việt Nam'),
        isTrue,
      );

      // Ngày của Mẹ 2026: Chủ nhật thứ 2 tháng 5 (10/05/2026)
      final mothersDay =
          VietnameseLunarCalendar.getSystemHolidaysForDate(2026, 5, 10);
      expect(mothersDay.any((h) => h.title.contains('Ngày của Mẹ')), isTrue);

      // 2. Kiểm tra xóa & khôi phục câu nói mặc định trong Kho câu nói
      final dismissedIds = <String>[];
      bool restored = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: SingleChildScrollView(
              child: QuoteBannerCard(
                selectedDate: '2026-12-03',
                personalQuotes: const [],
                onAddQuote: (_, _) async {},
                onDeleteQuote: (_) async {},
                onDismissSystemQuote: (id) async => dismissedIds.add(id),
                onRestoreSystemQuotes: () async => restored = true,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Mở Kho câu nói
      await tester.tap(find.textContaining('Kho câu nói'));
      await tester.pumpAndSettle();

      // Nút xóa xuất hiện trên câu nói mặc định
      final firstDeleteBtn = find.byTooltip('Xóa câu mặc định này').first;
      expect(firstDeleteBtn, findsOneWidget);
      await tester.tap(firstDeleteBtn);
      await tester.pumpAndSettle();

      expect(dismissedIds, isNotEmpty);
      expect(find.text('Khôi phục (1)'), findsOneWidget);

      // Bấm Khôi phục (1) mở danh sách câu đã xóa, rồi khôi phục tất cả
      await tester.tap(find.text('Khôi phục (1)'));
      await tester.pumpAndSettle();
      expect(find.text('Khôi phục câu đã xóa (1)'), findsOneWidget);
      await tester.ensureVisible(find.text('Khôi phục tất cả (1)'));
      await tester.tap(find.text('Khôi phục tất cả (1)'));
      await tester.pumpAndSettle();
      expect(restored, isTrue);
      expect(find.text('Khôi phục (1)'), findsNothing);
    },
  );

  testWidgets(
    'Full JSON backup includes Note+FutureLetter photos, Global Search folds VN accents safely, and FriendsTab shows Level/Streak/Suggestions',
    (tester) async {
      // 1. BackupService đóng gói trọn vẹn ảnh Khoảnh khắc + Ghi chú Vĩnh viễn + Thư Tương lai
      final encoded = BackupService.encodePayload(
        exportedAtIso: '2026-12-03T15:00:00.000',
        collections: const {'journal_entries': []},
        photosBase64: const {'m1': 'AAAA'},
        notePhotosBase64: const {'n1': 'BBBB'},
        futureLetterPhotosBase64: const {'f1': 'CCCC'},
      );
      final decoded = BackupService.decodePayload(encoded);
      expect(decoded.photosBase64['m1'], 'AAAA');
      expect(decoded.notePhotosBase64['n1'], 'BBBB');
      expect(decoded.futureLetterPhotosBase64['f1'], 'CCCC');

      // 2. Global Quick Search theo cụm chính xác + KHÔNG rò rỉ nội dung thư đang niêm phong
      final phraseHits = runGlobalAppSearch(
        query: 'chay bo',
        journalEntries: const [
          JournalEntryModel(
            id: 'j1',
            entryDate: '2026-05-12',
            writtenTime: '07:30',
            content: 'Sáng nay chạy bộ 5km rất sảng khoái',
          ),
        ],
        permanentNotes: const [
          PermanentNoteModel(
            id: 'n1',
            title: 'Kế hoạch chạy bộ 2026',
            content: 'Tập đều 4 buổi mỗi tuần',
            colorHex: '#F59E0B',
          ),
        ],
        permanentNoteSections: const [],
        moments: const [],
        lifeGoals: const [],
        futureLetters: const [
          FutureLetterModel(
            id: 'fl_sealed',
            title: 'Thư bí mật',
            content: 'Bí mật chạy bộ 2026 không được lộ trước ngày mở',
            writtenDate: '2026-01-01',
            writtenTime: '20:00',
            deliverDate: '2099-12-31',
          ),
        ],
        goals: const [],
        todos: const [],
        activities: const [],
        counters: const [],
        metrics: const [],
        calendarEvents: const [],
      );
      expect(phraseHits.any((h) => h.id == 'journal_j1'), isTrue);
      expect(phraseHits.any((h) => h.id == 'note_n1'), isTrue);
      expect(phraseHits.any((h) => h.id == 'letter_fl_sealed'), isFalse);

      // Nhập cả cụm "chay bo 2026" -> CHỈ khớp ghi chú chứa đúng cụm liên tiếp, không khớp lẻ
      final hits = runGlobalAppSearch(
        query: 'chay bo 2026',
        journalEntries: const [
          JournalEntryModel(
            id: 'j1',
            entryDate: '2026-05-12',
            writtenTime: '07:30',
            content: 'Sáng nay chạy bộ 5km rất sảng khoái',
          ),
        ],
        permanentNotes: const [
          PermanentNoteModel(
            id: 'n1',
            title: 'Kế hoạch chạy bộ 2026',
            content: 'Tập đều 4 buổi mỗi tuần',
            colorHex: '#F59E0B',
          ),
        ],
        permanentNoteSections: const [],
        moments: const [],
        lifeGoals: const [],
        futureLetters: const [
          FutureLetterModel(
            id: 'fl_sealed',
            title: 'Thư bí mật',
            content: 'Bí mật chạy bộ 2026 không được lộ trước ngày mở',
            writtenDate: '2026-01-01',
            writtenTime: '20:00',
            deliverDate: '2099-12-31',
          ),
        ],
        goals: const [],
        todos: const [],
        activities: const [],
        counters: const [],
        metrics: const [],
        calendarEvents: const [],
      );
      expect(hits.any((h) => h.id == 'journal_j1'), isFalse);
      expect(hits.any((h) => h.id == 'note_n1'), isTrue);
      // Thư tương lai chưa tới ngày mở tuyệt đối không khớp qua nội dung niêm phong
      expect(hits.any((h) => h.id == 'letter_fl_sealed'), isFalse);

      // 3. FriendsTab hiện Level, Streak, khung theo bậc & Đề xuất kết bạn
      final requestedUids = <String>[];
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: FriendsTab(
              currentUid: 'me',
              currentDisplayName: 'Lợi',
              currentUsername: 'voloi',
              friendships: const [
                FriendshipModel(
                  id: 'f1_me',
                  users: ['f1', 'me'],
                  requesterUid: 'me',
                  requesterName: 'Lợi',
                  requesterUsername: 'voloi',
                  recipientUid: 'f1',
                  recipientName: 'Tên cũ',
                  recipientUsername: 'minhanh',
                  status: 'accepted',
                ),
              ],
              publicProfiles: const [
                PublicProfileModel(
                  uid: 'f1',
                  displayName: 'Minh Anh Mới',
                  username: 'minhanh',
                  level: 95,
                  rankTitle: 'Huyền thoại Kỷ luật',
                  currentStreak: 12,
                ),
                PublicProfileModel(
                  uid: 'stranger1',
                  displayName: 'Hoàng Nam',
                  username: 'hoangnam',
                  level: 14,
                  rankTitle: 'Người Kiến tạo',
                  currentStreak: 5,
                ),
              ],
              friendMessages: const [],
              myActivities: const [],
              onFindUserByUsername: (_) async => null,
              onSendFriendRequest: (p) async => requestedUids.add(p.uid),
              onAcceptFriendRequest: (_) async {},
              onRemoveFriendship: (_) async {},
              onSendFriendMessage: ({
                required toUid,
                required toName,
                toUsername,
                required type,
                required title,
                required content,
                deliverDate,
                suggestedActivityName,
                suggestedActivityColor,
                suggestedActivityIcon,
                mediaItems = const <NoteMediaAttachment>[],
                mediaBytesToSave = const <String, Uint8List>{},
              }) async {},
              onMarkFriendMessageRead: (_) async {},
              onDeleteFriendMessage: (_) async {},
              onAdoptSuggestedActivity: ({
                required name,
                required colorHex,
                iconKey,
              }) async {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Kéo xuống danh sách bạn bè & Đề xuất kết bạn
      await tester.scrollUntilVisible(
        find.text('Minh Anh Mới'),
        220,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Minh Anh Mới'), findsOneWidget);
      expect(find.text('LV.95 · Huyền thoại Kỷ luật'), findsOneWidget);
      expect(find.text('12 ngày'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Hoàng Nam'),
        220,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Đề xuất kết bạn (1)'), findsOneWidget);
      expect(find.text('Hoàng Nam'), findsOneWidget);

      await tester.tap(find.text('Kết bạn'));
      await tester.pumpAndSettle();
      expect(requestedUids, ['stranger1']);
    },
  );

  test(
    'Streak Freeze shields isolated 1-day gap after 7 consecutive days & custom reminder hours schedule accurately',
    () {
      // 1. Streak Freeze: 7 ngày liên tiếp [today-8..today-2] kiếm 1 khiên, nghỉ [today-1], hoạt động [today] -> bảo vệ chuỗi!
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final activeDates = <String>{
        for (int d = 8; d >= 2; d--)
          AppDateUtils.toIsoDate(today.subtract(Duration(days: d))),
        AppDateUtils.toIsoDate(today),
      };
      final yesterdayIso = AppDateUtils.toIsoDate(
        today.subtract(const Duration(days: 1)),
      );
      final summary = GamificationSummary.compute(
        totalXp: 400,
        activeDateSet: activeDates,
      );
      expect(summary.streakFreezesUsed, 1);
      expect(summary.frozenDates.contains(yesterdayIso), isTrue);
      expect(summary.currentStreak, 8);
      final yesterdayPoint =
          summary.last7Days.firstWhere((p) => p.isoDate == yesterdayIso);
      expect(yesterdayPoint.isFrozen, isTrue);

      // 2. Custom reminder hours (19:30 & 21:45) + toggle tắt nhắc việc
      final refNow = DateTime(2026, 12, 3, 14, 0);
      final plans = NotificationService.buildScheduledPlans(
        now: refNow,
        todos: const [
          DailyTodoModel(
            id: 'td1',
            title: 'Đọc 20 trang sách',
            targetDate: '2026-12-03',
            isCompleted: false,
          ),
        ],
        gamification: GamificationSummary.compute(
          totalXp: 50,
          activeDateSet: const {},
        ),
        counters: const [],
        goals: const [],
        futureLetters: const [],
        friendMessages: const [],
        currentUid: 'u1',
        todoReminderHour: 19,
        todoReminderMinute: 30,
        streakReminderHour: 21,
        streakReminderMinute: 45,
      );
      final todoPlan =
          plans.firstWhere((p) => p.id == NotificationService.idTodo20h);
      expect(todoPlan.scheduledAt.hour, 19);
      expect(todoPlan.scheduledAt.minute, 30);
      expect(todoPlan.body, contains('• Đọc 20 trang sách'));

      // Ma Trận Eisenhower hiển thị cả ghi chú chi tiết trong nội dung thông báo
      final matrixPlans = NotificationService.buildScheduledPlans(
        now: refNow,
        todos: const [],
        gamification: GamificationSummary.compute(
          totalXp: 50,
          activeDateSet: const {},
        ),
        counters: const [],
        goals: [
          EisenhowerGoalModel(
            id: 'g-note',
            title: 'Nộp báo cáo cuối quý',
            note: 'Đính kèm bảng doanh thu tháng 12 & gửi cho quản lý',
            quadrant: EisenhowerQuadrant.doFirst,
            dueDate: DateTime(2026, 12, 3, 17, 0),
            remindBeforeMinutes: 30,
            isCompleted: false,
          ),
        ],
        futureLetters: const [],
        friendMessages: const [],
        currentUid: 'u1',
      );
      final matrixPlan = matrixPlans.firstWhere(
        (p) => p.payload == NotificationService.payloadEisenhower,
      );
      expect(matrixPlan.body, contains('Q1'));
      expect(
        matrixPlan.body,
        contains('Chi tiết: Đính kèm bảng doanh thu tháng 12 & gửi cho quản lý'),
      );

      final streakPlan =
          plans.firstWhere((p) => p.id == NotificationService.idStreak23hToday);
      expect(streakPlan.scheduledAt.hour, 21);
      expect(streakPlan.scheduledAt.minute, 45);

      final disabledTodoPlans = NotificationService.buildScheduledPlans(
        now: refNow,
        todos: const [
          DailyTodoModel(
            id: 'td1',
            title: 'Đọc 20 trang sách',
            targetDate: '2026-12-03',
            isCompleted: false,
          ),
        ],
        gamification: GamificationSummary.compute(
          totalXp: 50,
          activeDateSet: const {},
        ),
        counters: const [],
        goals: const [],
        futureLetters: const [],
        friendMessages: const [],
        currentUid: 'u1',
        todoReminderEnabled: false,
      );
      expect(
        disabledTodoPlans.any((p) => p.id == NotificationService.idTodo20h),
        isFalse,
      );
    },
  );

  test(
    'OnThisDay, LifeLogWrappedStats, & CelebrationTracker work accurately',
    () async {
      // 1. OnThisDay matches prior-year & falls back to 1 month ago
      final yearMemories = findOnThisDayMemories(
        selectedIso: '2026-12-03',
        journalEntries: const [
          JournalEntryModel(
            id: 'j-old',
            content: 'Kỷ niệm năm ngoái tuyệt vời',
            entryDate: '2025-12-03',
            writtenTime: '21:00',
            mood: JournalMood.happy,
          ),
        ],
        moments: const [
          MomentModel(
            id: 'm-old',
            photoIds: ['p1'],
            caption: 'Đà Lạt mùa đông',
            momentDate: '2024-12-03',
            momentTime: '17:30',
          ),
        ],
      );
      expect(yearMemories.length, 2);
      expect(yearMemories.first.timeAgoLabel, '1 năm trước');

      final monthFallback = findOnThisDayMemories(
        selectedIso: '2026-12-03',
        journalEntries: const [
          JournalEntryModel(
            id: 'j-prev-month',
            content: 'Ngày này tháng trước',
            entryDate: '2026-11-03',
            writtenTime: '20:00',
            mood: JournalMood.peaceful,
          ),
        ],
        moments: const [],
      );
      expect(monthFallback.length, 1);
      expect(monthFallback.first.timeAgoLabel, '1 tháng trước');

      // 2. LifeLogWrappedStats computes dominant mood, top activity & period XP
      final wrapped = LifeLogWrappedStats.compute(
        year: 2026,
        month: 12,
        activities: const [
          ActivityModel(
            id: 'a1',
            name: 'Chạy bộ',
            colorHex: '#10B981',
            showWeek: true,
            showMonth: true,
            showYear: true,
            showTotal: true,
            isArchived: false,
          ),
          ActivityModel(
            id: 'a2',
            name: 'Đọc sách',
            colorHex: '#0EA5E9',
            showWeek: true,
            showMonth: true,
            showYear: true,
            showTotal: true,
            isArchived: false,
          ),
        ],
        allActivityLogs: const [
          ActivityLogModel(
            id: 'l1',
            activityId: 'a1',
            loggedDate: '2026-12-01',
            count: 3,
          ),
          ActivityLogModel(
            id: 'l2',
            activityId: 'a2',
            loggedDate: '2026-12-02',
            count: 1,
          ),
        ],
        allTodos: const [
          DailyTodoModel(
            id: 't1',
            title: 'Hoàn thiện báo cáo',
            targetDate: '2026-12-02',
            isCompleted: true,
          ),
        ],
        allJournalEntries: const [
          JournalEntryModel(
            id: 'j1',
            content: 'Vui quá',
            entryDate: '2026-12-01',
            writtenTime: '20:00',
            mood: JournalMood.happy,
          ),
          JournalEntryModel(
            id: 'j2',
            content: 'Rất hào hứng',
            entryDate: '2026-12-03',
            writtenTime: '21:00',
            mood: JournalMood.happy,
          ),
        ],
        allMoments: const [
          MomentModel(
            id: 'm1',
            photoIds: ['p1', 'p2'],
            caption: 'Cà phê sáng',
            momentDate: '2026-12-03',
            momentTime: '08:00',
          ),
        ],
        allLifeGoals: [
          LifeGoalModel(
            id: 'lg1',
            title: 'Đạt IELTS 8.0',
            isCompleted: true,
            completedAt: DateTime(2026, 12, 2),
          ),
        ],
      );
      expect(wrapped.activeDaysCount, 3);
      expect(wrapped.topActivityName, 'Chạy bộ');
      expect(wrapped.topActivityCount, 3);
      expect(wrapped.dominantMood, JournalMood.happy);
      expect(wrapped.completedTodosCount, 1);
      expect(wrapped.momentsCount, 1);
      expect(wrapped.completedLifeGoalsCount, 1);

      // 3. CelebrationTracker seeds silently then triggers RankTierUp & StreakMilestone
      SharedPreferences.setMockInitialValues({});
      final base = GamificationSummary.compute(
        totalXp: 0,
        activeDateSet: const {},
      );
      expect(
        await CelebrationTracker.evaluate(uid: 'u-cel', summary: base),
        isNull,
      );
      final tierUp = GamificationSummary.compute(
        totalXp: 4500, // Vượt LV.7 -> Bậc II Người Kiến tạo
        activeDateSet: const {},
      );
      final evTier = await CelebrationTracker.evaluate(
        uid: 'u-cel',
        summary: tierUp,
      );
      expect(evTier, isNotNull);
      expect(evTier!.type, CelebrationType.rankTierUp);
    },
  );

  testWidgets(
    'TodayTodosCard carry-over, DailyRitualCard morning/evening, MomentsTab year filter, CelebrationModal & StatsTab Wrapped/Mood Heatmap',
    (tester) async {
      SharedPreferences.setMockInitialValues({});

      // 1. TodayTodosCard hiển thị banner chuyển việc chưa xong hôm qua (1 chạm)
      final todayIso = AppDateUtils.todayIso();
      final yesterdayIso = AppDateUtils.toIsoDate(
        DateTime.now().subtract(const Duration(days: 1)),
      );
      List<DailyTodoModel>? carried;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: SingleChildScrollView(
              child: TodayTodosCard(
                selectedDate: todayIso,
                todos: const [],
                yesterdayPendingTodos: [
                  DailyTodoModel(
                    id: 'old-1',
                    title: 'Gọi điện cho mẹ',
                    targetDate: yesterdayIso,
                    isCompleted: false,
                  ),
                ],
                onAddTodo: (_) async {},
                onToggleTodo: (_) async {},
                onDeleteTodo: (_) async {},
                onCarryOverYesterdayTodos: (items) async => carried = items,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Hôm qua còn 1 việc chưa xong'), findsOneWidget);
      await tester.tap(find.text('Chuyển sang nay'));
      await tester.pumpAndSettle();
      expect(carried?.length, 1);
      expect(carried?.first.title, 'Gọi điện cho mẹ');

      // 2. DailyRitualCard chế độ Buổi tối (20:00) có chọn Cảm xúc & lưu nhanh Nhật ký
      JournalMood? savedMood;
      String? savedContent;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: SingleChildScrollView(
              child: DailyRitualCard(
                selectedDate: '2026-12-03',
                todosTotalToday: 2,
                todosDoneToday: 2,
                journalCountToday: 0,
                nowOverride: DateTime(2026, 12, 3, 20, 0),
                onAddPriorityTodo: (_) async {},
                onSaveQuickJournal: (content, mood) async {
                  savedContent = content;
                  savedMood = mood;
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Tổng kết 30 giây cuối ngày'), findsOneWidget);
      await tester.tap(find.text('😌'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextField),
        'Hôm nay rất năng suất và nhẹ nhàng',
      );
      await tester.tap(find.text('Lưu'));
      await tester.pumpAndSettle();
      expect(savedMood, JournalMood.peaceful);
      expect(savedContent, 'Hôm nay rất năng suất và nhẹ nhàng');

      // 3. MomentsTab lọc theo Năm (2026 vs 2025)
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: MomentsTab(
              moments: const [
                MomentModel(
                  id: 'm26',
                  photoIds: [],
                  caption: 'Mùa hè 2026 rực rỡ',
                  momentDate: '2026-06-15',
                  momentTime: '10:00',
                ),
                MomentModel(
                  id: 'm25',
                  photoIds: [],
                  caption: 'Kỷ niệm 2025 ở Huế',
                  momentDate: '2025-04-10',
                  momentTime: '16:30',
                ),
              ],
              loadPhotoBytes: (_) async => null,
              onCreateMoment: ({
                photoBytesList = const [],
                mediaDrafts = const [],
                required caption,
                required momentDate,
                required momentTime,
              }) async {},
              onUpdateMoment: ({
                required momentId,
                required caption,
                required momentDate,
                required momentTime,
              }) async {},
              onDeleteMoment: (_) async {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('2026'), findsOneWidget);
      expect(find.text('2025'), findsOneWidget);
      await tester.tap(find.text('2025'));
      await tester.pumpAndSettle();
      expect(find.text('Kỷ niệm 2025 ở Huế'), findsOneWidget);
      expect(find.text('Mùa hè 2026 rực rỡ'), findsNothing);

      // 4. StatsTab hiển thị LifeLog Wrapped & Lịch nhiệt Cảm xúc (30 ngày)
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: StatsTab(
              displayName: 'Võ Văn Lợi',
              activities: const [],
              allActivityLogs: const [],
              allTodos: const [],
              allGoals: const [],
              metrics: const [],
              allMetricLogs: const [],
              gamification: GamificationSummary.compute(
                totalXp: 500,
                activeDateSet: {AppDateUtils.todayIso()},
              ),
              allJournalEntries: [
                JournalEntryModel(
                  id: 'j-mood',
                  content: 'Một ngày tuyệt đẹp',
                  entryDate: AppDateUtils.todayIso(),
                  writtenTime: '21:00',
                  mood: JournalMood.happy,
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('LifeLog Wrapped · Tổng kết Tháng / Năm'),
        findsOneWidget,
      );
      await tester.scrollUntilVisible(
        find.text('Lịch nhiệt Cảm xúc (30 ngày)'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Lịch nhiệt Cảm xúc (30 ngày)'), findsOneWidget);

      // 5. CelebrationModal mở & đóng mượt mà
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Builder(
            builder: (ctx) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => showCelebrationModal(
                    ctx,
                    event: const CelebrationEvent(
                      type: CelebrationType.rankTierUp,
                      level: 90,
                      rankTitle: 'Huyền thoại Kỷ luật',
                      streak: 30,
                    ),
                    displayName: 'Võ Văn Lợi',
                  ),
                  child: const Text('Mở ăn mừng'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Mở ăn mừng'));
      await tester.pumpAndSettle();
      expect(find.text('LV.90'), findsOneWidget);
      expect(find.text('Huyền thoại Kỷ luật'), findsOneWidget);
      expect(find.text('Lưu ảnh khoe'), findsOneWidget);
      await tester.tap(find.text('Tiếp tục hành trình'));
      await tester.pumpAndSettle();
      expect(find.text('LV.90'), findsNothing);
    },
  );

  test(
    '10 JournalMoods & resolveDominantMoodForDay picks most frequent mood (not first)',
    () {
      expect(JournalMood.values.length, 10);

      // Ngày có 1 dòng "Căng thẳng" lúc sáng nhưng 2 dòng "Biết ơn" lúc trưa & tối -> phải chọn Biết ơn!
      final dom = resolveDominantMoodForDay(const [
        JournalEntryModel(
          id: 'e1',
          content: 'Sáng hơi áp lực',
          entryDate: '2026-12-03',
          writtenTime: '08:00',
          mood: JournalMood.stressed,
        ),
        JournalEntryModel(
          id: 'e2',
          content: 'Trưa được đồng nghiệp giúp đỡ',
          entryDate: '2026-12-03',
          writtenTime: '12:30',
          mood: JournalMood.grateful,
        ),
        JournalEntryModel(
          id: 'e3',
          content: 'Tối ăn cơm nhà ấm áp',
          entryDate: '2026-12-03',
          writtenTime: '20:30',
          mood: JournalMood.grateful,
        ),
      ]);
      expect(dom, isNotNull);
      expect(dom!.mood, JournalMood.grateful);
      expect(dom.counts[JournalMood.grateful], 2);
      expect(dom.counts[JournalMood.stressed], 1);

      // Khi hòa 1-1: ưu tiên cảm xúc được viết gần nhất trong ngày
      final tie = resolveDominantMoodForDay(const [
        JournalEntryModel(
          id: 't1',
          content: 'Sáng buồn',
          entryDate: '2026-12-03',
          writtenTime: '07:00',
          mood: JournalMood.sad,
        ),
        JournalEntryModel(
          id: 't2',
          content: 'Tối hào hứng trở lại',
          entryDate: '2026-12-03',
          writtenTime: '21:15',
          mood: JournalMood.excited,
        ),
      ]);
      expect(tie, isNotNull);
      expect(tie!.mood, JournalMood.excited);
    },
  );

  testWidgets(
    'v1.1.0 polish: XpStreakCard Ice Shield subtitle, Wrapped Light/Dark toggle, Calendar collapse, & App Guide sheet',
    (tester) async {
      // 1. XpStreakCard thay tiêu đề phụ bằng Khiên băng & không cắt 3 chấm
      final summary = GamificationSummary.compute(
        totalXp: 350,
        activeDateSet: {AppDateUtils.todayIso()},
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: SingleChildScrollView(
              child: XpStreakCard(summary: summary),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('ngày streak'), findsOneWidget);
      expect(find.text('Khiên băng: 0/2'), findsOneWidget);

      // 2. LifeLog Wrapped hỗ trợ chuyển đổi Bản Sáng / Bản Tối
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Builder(
            builder: (ctx) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => showLifeLogWrappedSheet(
                    ctx,
                    displayName: 'Võ Văn Lợi',
                    gamification: summary,
                    activities: const [],
                    allActivityLogs: const [],
                    allTodos: const [],
                    allJournalEntries: const [],
                    allMoments: const [],
                    allLifeGoals: const [],
                    initialYear: 2026,
                    initialMonth: 12,
                  ),
                  child: const Text('Mở Wrapped'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Mở Wrapped'));
      await tester.pumpAndSettle();
      expect(find.text('Sáng'), findsOneWidget);
      expect(find.text('Tối'), findsOneWidget);
      expect(find.text('Mỗi ngày một dấu ấn đáng nhớ'), findsNothing);
      expect(find.text('LifeLog v1.1'), findsNothing);
      await tester.tap(find.text('Tối'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sáng'));
      await tester.pumpAndSettle();
      Navigator.of(tester.element(find.text('Sáng'))).pop();
      await tester.pumpAndSettle();

      // 3. CalendarTab tự động thu gọn khi 1 ngày có quá 3 hoạt động & mở rộng khi chạm
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: CalendarTab(
              initialDate: '2026-12-03',
              isAdmin: false,
              systemHolidayOverrides: const [],
              customEvents: const [],
              starredDays: const [],
              allTodos: const [],
              activities: const [
                ActivityModel(
                  id: 'a1',
                  name: 'Uống nước',
                  colorHex: '#0EA5E9',
                  showWeek: true,
                  showMonth: true,
                  showYear: true,
                  showTotal: true,
                  isArchived: false,
                ),
              ],
              allActivityLogs: const [
                ActivityLogModel(id: 'l1', activityId: 'a1', loggedDate: '2026-12-03', loggedTime: '08:00', count: 1),
                ActivityLogModel(id: 'l2', activityId: 'a1', loggedDate: '2026-12-03', loggedTime: '10:00', count: 1),
                ActivityLogModel(id: 'l3', activityId: 'a1', loggedDate: '2026-12-03', loggedTime: '12:00', count: 1),
                ActivityLogModel(id: 'l4', activityId: 'a1', loggedDate: '2026-12-03', loggedTime: '15:00', count: 1),
                ActivityLogModel(id: 'l5', activityId: 'a1', loggedDate: '2026-12-03', loggedTime: '18:00', count: 1),
              ],
              allGoals: const [],
              onCreateEvent: ({
                required title,
                required eventDate,
                required isRecurringYearly,
                note,
              }) async {},
              onUpdateEvent: ({
                required eventId,
                required title,
                required isRecurringYearly,
                note,
              }) async {},
              onDeleteEvent: (_) async {},
              onUpsertSystemHolidayOverride: ({
                required holidayKey,
                required title,
                required note,
                required month,
                required day,
                required isLunar,
                isDeleted = false,
                isCustomSystem = false,
              }) async {},
              onCreateAdminSystemHoliday: ({
                required title,
                required note,
                required month,
                required day,
                required isLunar,
              }) async {},
              onDeleteCustomAdminSystemHoliday: (_) async {},
              onResetSystemHolidayOverrides: () async {},
              onToggleStar: (_) async {},
              onAddTodo: ({required title, required targetDate}) async {},
              onToggleTodo: (_) async {},
              onDeleteTodo: (_) async {},
              onToggleGoal: (_) async {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.drag(
        find.byType(CustomScrollView).first,
        const Offset(0, -650),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Xem thêm 2 mục'));
      await tester.pumpAndSettle();
      expect(find.text('Xem thêm 2 mục'), findsOneWidget);
      await tester.tap(find.text('Xem thêm 2 mục'));
      await tester.pumpAndSettle();
      expect(find.text('Thu gọn bớt'), findsOneWidget);

      // 4. App Guide Sheet mở & hiển thị đầy đủ hướng dẫn
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Builder(
            builder: (ctx) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => showAppGuideSheet(ctx),
                  child: const Text('Mở hướng dẫn'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Mở hướng dẫn'));
      await tester.pumpAndSettle();
      expect(find.text('Hướng dẫn dùng LifeLog v1.6.0'), findsOneWidget);
      expect(
        find.text('1. Cấp độ RPG, Huy hiệu Ẩn, Streak & Khiên băng'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'DashboardTab stays stable when scrolling gently up from bottom & PersonalBio sheet offers 63 provinces + quick pickers',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final todayIso = AppDateUtils.todayIso();
      final summary = GamificationSummary.compute(
        totalXp: 350,
        activeDateSet: {todayIso},
      );
      final todos = List<DailyTodoModel>.generate(
        6,
        (i) => DailyTodoModel(
          id: 'td_$i',
          title: 'Việc số ${i + 1}',
          targetDate: todayIso,
          isCompleted: false,
        ),
      );
      final activities = List<ActivityModel>.generate(
        5,
        (i) => ActivityModel(
          id: 'act_$i',
          name: 'Hoạt động ${i + 1}',
          colorHex: '#10B981',
          showWeek: true,
          showMonth: true,
          showYear: true,
          showTotal: true,
          isArchived: false,
        ),
      );
      final counters = List<DayCounterModel>.generate(
        4,
        (i) => DayCounterModel(
          id: 'cnt_$i',
          title: 'Mốc đếm ngày ${i + 1}',
          referenceDate: '2026-01-0${i + 1}',
          mode: CounterMode.since,
          colorHex: '#0EA5E9',
          isArchived: false,
        ),
      );

      // 1. DashboardTab: lướt xuống tận cuối rồi lướt nhẹ lên trên KHÔNG BAO GIỜ giật về đầu trang!
      await tester.pumpWidget(
        MaterialApp(
          key: const ValueKey('dash_backup_test'),
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: DashboardTab(
              selectedDate: todayIso,
              gamification: summary,
              personalQuotes: const [],
              todosForDay: todos,
              activities: activities,
              allActivityLogs: const [],
              counters: counters,
              activitiesStream: Stream.value(activities),
              activityLogsStream: const Stream.empty(),
              countersStream: Stream.value(counters),
              onAddQuote: (_, _) async {},
              onDeleteQuote: (_) async {},
              onAddTodo: (_) async {},
              onToggleTodo: (_) async {},
              onDeleteTodo: (_) async {},
              onSaveQuickJournal: (_, _) async {},
              onCreateActivity: ({
                required name,
                required colorHex,
                iconKey,
                required showWeek,
                required showMonth,
                required showYear,
                required showTotal,
              }) async {},
              onUpdateActivity: ({
                required activityId,
                required name,
                required colorHex,
                iconKey,
                required showWeek,
                required showMonth,
                required showYear,
                required showTotal,
              }) async {},
              onArchiveActivity: (_, _) async {},
              onDeleteActivity: (_) async {},
              onLogActivity: ({
                required activityId,
                required activityName,
                required loggedDate,
                loggedTime,
                note,
              }) async {},
              onDeleteActivityLog: (_) async {},
              onCreateCounter: ({
                required title,
                required referenceDate,
                required mode,
                required colorHex,
                iconKey,
              }) async {},
              onArchiveCounter: (_, _) async {},
              onDeleteCounter: (_) async {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final scrollFinder = find.byType(CustomScrollView).first;
      final scrollableState = tester.state<ScrollableState>(
        find.descendant(
          of: scrollFinder,
          matching: find.byType(Scrollable),
        ).first,
      );
      final pos = scrollableState.position;
      expect(pos.maxScrollExtent, greaterThan(400));

      // Lướt xuống tận cuối trang
      pos.jumpTo(pos.maxScrollExtent);
      await tester.pumpAndSettle();
      final bottomOffset = pos.pixels;

      // Lướt nhẹ lên 60px -> offset chỉ giảm nhẹ, TUYỆT ĐỐI không giật về 0!
      await tester.drag(scrollFinder, const Offset(0, 60));
      await tester.pumpAndSettle();
      expect(pos.pixels, greaterThan(bottomOffset * 0.5));

      // 2. PersonalBio: danh sách 63 tỉnh thành + tìm không dấu + "Giống quê quán" + chọn sở thích
      expect(PersonalBioModel.vietnamProvinces.length, 63);
      PersonalBioModel? savedBio;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Builder(
            builder: (ctx) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => showEditPersonalBioSheet(
                    ctx,
                    initial: const PersonalBioModel(),
                    onSave: (u) async => savedBio = u,
                  ),
                  child: const Text('Sửa lý lịch'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Sửa lý lịch'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Chọn tỉnh').first,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('Chọn tỉnh').first);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.descendant(
          of: find.byType(BottomSheet).last,
          matching: find.byType(TextField),
        ).first,
        'binh dinh',
      );
      await tester.pumpAndSettle();
      expect(find.text('Bình Định'), findsOneWidget);
      await tester.tap(find.text('Bình Định'));
      await tester.pumpAndSettle();

      // Hiện chip "Giống quê quán (Bình Định)" và tự điền Nơi ở hiện tại
      expect(find.text('Giống quê quán (Bình Định)'), findsOneWidget);
      await tester.tap(find.text('Giống quê quán (Bình Định)'));
      await tester.pumpAndSettle();

      // Chọn chip sở thích "Đọc sách"
      await tester.scrollUntilVisible(
        find.text('Đọc sách'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Đọc sách'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Lưu hồ sơ lý lịch'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Lưu hồ sơ lý lịch'));
      await tester.pumpAndSettle();

      expect(savedBio, isNotNull);
      expect(savedBio!.hometown, 'Bình Định');
      expect(savedBio!.currentAddress, 'Bình Định');
      expect(savedBio!.hobbies, contains('Đọc sách'));
    },
  );

  test(
    'RecurringTodoRuleModel schedules daily, weekdays, weekends, weekly, monthly (Feb clamp), startDate & skippedDates',
    () {
      // 2026-12-07 là Thứ 2; 2026-12-12 là Thứ 7; 2026-12-13 là Chủ nhật
      const daily = RecurringTodoRuleModel(
        id: 'r-daily',
        title: 'Uống 2 lít nước',
        kind: TodoRecurrenceKind.daily,
        startDate: '2026-12-07',
        skippedDates: ['2026-12-09'],
      );
      expect(daily.matchesDate('2026-12-06'), isFalse); // trước startDate
      expect(daily.matchesDate('2026-12-07'), isTrue);
      expect(daily.matchesDate('2026-12-09'), isFalse); // nằm trong skippedDates
      expect(daily.generatedTodoIdForDate('2026-12-07'), 'rec_r-daily_2026-12-07');

      const weekdays = RecurringTodoRuleModel(
        id: 'r-wd',
        title: 'Học tiếng Anh 20 phút',
        kind: TodoRecurrenceKind.weekdays,
        startDate: '2026-12-01',
      );
      expect(weekdays.matchesDate('2026-12-07'), isTrue); // Thứ 2
      expect(weekdays.matchesDate('2026-12-11'), isTrue); // Thứ 6
      expect(weekdays.matchesDate('2026-12-12'), isFalse); // Thứ 7
      expect(weekdays.matchesDate('2026-12-13'), isFalse); // Chủ nhật

      const weekends = RecurringTodoRuleModel(
        id: 'r-we',
        title: 'Tổng vệ sinh phòng',
        kind: TodoRecurrenceKind.weekends,
        startDate: '2026-12-01',
      );
      expect(weekends.matchesDate('2026-12-11'), isFalse);
      expect(weekends.matchesDate('2026-12-12'), isTrue);
      expect(weekends.matchesDate('2026-12-13'), isTrue);

      const sunday = RecurringTodoRuleModel(
        id: 'r-sun',
        title: 'Dọn phòng Chủ nhật',
        kind: TodoRecurrenceKind.weekly,
        startDate: '2026-12-01',
        weekday: DateTime.sunday,
      );
      expect(sunday.scheduleLabel, 'Mỗi Chủ nhật');
      expect(sunday.matchesDate('2026-12-12'), isFalse);
      expect(sunday.matchesDate('2026-12-13'), isTrue);

      const monthlyRent = RecurringTodoRuleModel(
        id: 'r-rent',
        title: 'Đóng tiền nhà',
        kind: TodoRecurrenceKind.monthly,
        startDate: '2026-01-01',
        dayOfMonth: 5,
      );
      expect(monthlyRent.scheduleLabel, 'Ngày 5 hằng tháng');
      expect(monthlyRent.matchesDate('2026-12-05'), isTrue);
      expect(monthlyRent.matchesDate('2026-12-06'), isFalse);

      // Ngày 31 hằng tháng tự co về 28/02 ở năm không nhuận
      const monthEnd = RecurringTodoRuleModel(
        id: 'r-31',
        title: 'Chốt sổ tài chính cuối tháng',
        kind: TodoRecurrenceKind.monthly,
        startDate: '2026-01-01',
        dayOfMonth: 31,
      );
      expect(monthEnd.matchesDate('2026-02-28'), isTrue);
      expect(monthEnd.matchesDate('2026-02-27'), isFalse);

      // Đã tạm dừng -> không khớp ngày nào
      const paused = RecurringTodoRuleModel(
        id: 'r-off',
        title: 'Tạm dừng',
        kind: TodoRecurrenceKind.daily,
        startDate: '2026-01-01',
        isActive: false,
      );
      expect(paused.matchesDate('2026-12-07'), isFalse);
    },
  );

  test(
    'AchievementCatalog evaluates 44 badges (10 high-difficulty secrets incl. 10 Ice Shields used) accurately',
    () {
      expect(AchievementCatalog.all.length, 44);
      expect(
        AchievementCatalog.all.where((d) => d.isSecret).length,
        10,
      );

      final gamification = GamificationSummary(
        level: 100,
        maxLevel: 100,
        rankTitle: 'Đấng Sáng Tạo Kỷ Nguyên',
        totalXp: 500000,
        xpIntoLevel: 1000,
        xpNeededForNext: 1000,
        xpOverMax: 9950,
        progressPercent: 1.0,
        currentStreak: 35,
        bestStreak: 105,
        last7Days: const [],
        streakFreezesAvailable: 2,
        streakFreezesUsed: 10,
      );

      // 30 dòng nhật ký: đủ 10 cảm xúc x 3 lần; 15 dòng sau 23h (trong đó 10 dòng lúc 00:15);
      // 20 dòng dài >= 200 ký tự; phủ đủ 28 ngày khác nhau trong tháng 2026-12!
      final deepText = 'Hôm nay là một ngày kỷ luật tuyệt vời, ' * 8;
      final journals = List<JournalEntryModel>.generate(30, (i) {
        final day = (i % 28) + 1;
        final time = i < 10
            ? '00:15'
            : (i < 15 ? '23:30' : '06:15');
        return JournalEntryModel(
          id: 'j-$i',
          content: i < 20 ? deepText : 'Nhật ký #$i',
          entryDate: '2026-12-${day.toString().padLeft(2, '0')}',
          writtenTime: time,
          mood: JournalMood.values[i % JournalMood.values.length],
        );
      });

      // 21 ngày dậy sớm (06:10) + đủ 14 ngày đầu có cả Todo + Activity + Journal + Moment
      final earlyTodos = List<DailyTodoModel>.generate(
        21,
        (i) => DailyTodoModel(
          id: 't-$i',
          title: 'Việc sáng #$i',
          isCompleted: true,
          targetDate: '2026-12-${(i + 1).toString().padLeft(2, '0')}',
          completedAt: DateTime(2026, 12, i + 1, 6, 10),
        ),
      );
      final activityLogs = List<ActivityLogModel>.generate(
        14,
        (i) => ActivityLogModel(
          id: 'al-$i',
          activityId: 'a-1',
          loggedDate: '2026-12-${(i + 1).toString().padLeft(2, '0')}',
          loggedTime: '06:20',
          count: 1,
        ),
      );
      final moments = List<MomentModel>.generate(
        14,
        (i) => MomentModel(
          id: 'm-$i',
          photoIds: ['m-img-$i'],
          caption: 'Khoảnh khắc #$i',
          momentDate: '2026-12-${(i + 1).toString().padLeft(2, '0')}',
          momentTime: '17:45',
        ),
      );

      // 5 thư tương lai đã đến hạn & đã đọc
      final openedLetters = List<FutureLetterModel>.generate(
        5,
        (i) => FutureLetterModel(
          id: 'fl-$i',
          title: 'Thư #$i',
          content: 'Nội dung',
          deliverDate: '2025-01-0${i + 1}',
          writtenDate: '2024-01-01',
          writtenTime: '08:00',
          isRead: true,
        ),
      );

      // 10 bạn bè + 3 nhóm kỷ luật (nhóm đầu có chuỗi 30 ngày)
      final friendships = List<FriendshipModel>.generate(
        10,
        (i) => FriendshipModel(
          id: 'f-$i',
          users: ['u1', 'b$i'],
          requesterUid: 'u1',
          requesterName: 'An',
          recipientUid: 'b$i',
          recipientName: 'Bạn $i',
          status: 'accepted',
        ),
      );
      final thirtyDays = List<String>.generate(
        30,
        (i) => '2026-11-${(i + 1).toString().padLeft(2, '0')}',
      );
      final groups = List<DisciplineGroupModel>.generate(
        3,
        (i) => DisciplineGroupModel(
          id: 'g-$i',
          title: 'Nhóm #$i',
          activityName: 'Chạy bộ',
          colorHex: '#10B981',
          creatorUid: 'u1',
          creatorName: 'An',
          memberUids: const ['u1'],
          memberNames: const {'u1': 'An'},
          memberCheckIns: i == 0 ? {'u1': thirtyDays} : const {},
        ),
      );

      final statuses = AchievementCatalog.evaluateAll(
        gamification: gamification,
        todos: earlyTodos,
        recurringRules: const [
          RecurringTodoRuleModel(
            id: 'r1',
            title: 'A',
            kind: TodoRecurrenceKind.daily,
            startDate: '2026-12-01',
          ),
          RecurringTodoRuleModel(
            id: 'r2',
            title: 'B',
            kind: TodoRecurrenceKind.weekdays,
            startDate: '2026-12-01',
          ),
          RecurringTodoRuleModel(
            id: 'r3',
            title: 'C',
            kind: TodoRecurrenceKind.monthly,
            startDate: '2026-12-01',
            dayOfMonth: 5,
          ),
        ],
        activityLogs: activityLogs,
        goals: const [],
        journalEntries: journals,
        futureLetters: openedLetters,
        permanentNotes: const [],
        moments: moments,
        lifeGoals: const [],
        metricLogs: const [],
        friendships: friendships,
        disciplineGroups: groups,
        currentUid: 'u1',
      );

      AchievementStatus byId(String id) =>
          statuses.firstWhere((s) => s.definition.id == id);

      expect(byId('lv100_creator').isUnlocked, isTrue);
      expect(byId('lv70_titan').isUnlocked, isTrue);
      expect(byId('streak_100').isUnlocked, isTrue);
      expect(byId('ice_guardian').isUnlocked, isTrue);
      expect(byId('recurring_architect').isUnlocked, isTrue);
      expect(byId('group_30_bond').isUnlocked, isTrue);
      expect(byId('secret_night_owl').isUnlocked, isTrue);
      expect(byId('secret_early_bird').isUnlocked, isTrue);
      expect(byId('secret_shield_save').isUnlocked, isTrue);
      expect(byId('secret_shield_save').targetCount, 10);
      expect(byId('secret_all_rounder').isUnlocked, isTrue);
      expect(byId('secret_rainbow_heart').isUnlocked, isTrue);
      expect(byId('secret_midnight_knight').isUnlocked, isTrue);
      expect(byId('secret_deep_writer').isUnlocked, isTrue);
      expect(byId('secret_iron_month').isUnlocked, isTrue);
      expect(byId('secret_time_capsule').isUnlocked, isTrue);
      expect(byId('secret_squad_captain').isUnlocked, isTrue);

      // Nếu mới dùng 9 khiên băng -> chưa mở được Bất Tử Nhờ Khiên Băng (cần 10!)
      final onlyNineShields = GamificationSummary(
        level: 20,
        maxLevel: 100,
        rankTitle: 'Hiệp sĩ Kỷ luật',
        totalXp: 20000,
        xpIntoLevel: 100,
        xpNeededForNext: 1000,
        xpOverMax: 0,
        progressPercent: 0.1,
        currentStreak: 5,
        bestStreak: 15,
        last7Days: const [],
        streakFreezesAvailable: 1,
        streakFreezesUsed: 9,
      );
      final nineStatuses = AchievementCatalog.evaluateAll(
        gamification: onlyNineShields,
        todos: const [],
        activityLogs: const [],
        goals: const [],
        journalEntries: const [],
        futureLetters: const [],
        permanentNotes: const [],
        moments: const [],
        lifeGoals: const [],
        metricLogs: const [],
        friendships: const [],
        disciplineGroups: const [],
      );
      final nineShieldBadge = nineStatuses
          .firstWhere((s) => s.definition.id == 'secret_shield_save');
      expect(nineShieldBadge.isUnlocked, isFalse);
      expect(nineShieldBadge.currentProgress, 9);
    },
  );

  test(
    'AuthService upgrades Google photo URLs to HD & ThemeController switches + persists 7 fonts incl. JetBrainsMono',
    () async {
      // 1. Nâng độ phân giải URL Google MXH cho bạn bè
      expect(
        AuthService.upgradeGooglePhotoUrl(
          'https://lh3.googleusercontent.com/a/ACg8ocSample=s96-c',
        ),
        'https://lh3.googleusercontent.com/a/ACg8ocSample=s512-c',
      );
      expect(
        AuthService.upgradeGooglePhotoUrl(
          'https://lh3.googleusercontent.com/a/ACg8ocSample?sz=50',
        ),
        'https://lh3.googleusercontent.com/a/ACg8ocSample?sz=512',
      );
      expect(
        AuthService.upgradeGooglePhotoUrl('https://example.com/avatar.jpg'),
        'https://example.com/avatar.jpg',
      );
      expect(AuthService.upgradeGooglePhotoUrl('   '), isNull);

      // 2. Bộ chọn 7 Font chữ offline (có JetBrains Mono) + lưu SharedPreferences
      SharedPreferences.setMockInitialValues({});
      expect(ThemeController.availableFonts.length, 7);
      expect(
        ThemeController.availableFonts.any((f) => f.family == 'JetBrainsMono'),
        isTrue,
      );
      final tc = ThemeController();
      await tc.load();
      expect(tc.fontFamily, 'Quicksand');

      await tc.selectFont('JetBrainsMono');
      expect(tc.fontFamily, 'JetBrainsMono');
      expect(AppTheme.activeFontFamily, 'JetBrainsMono');
      expect(AppTheme.monoStyle().fontFamily, 'JetBrainsMono');

      // Reload từ bộ nhớ máy phải giữ nguyên JetBrainsMono
      await tc.setFontScale(0.85);
      expect(tc.fontScale, 0.85);
      expect(tc.fontScalePercentLabel, '85%');
      await tc.setFontScale(0.2); // clamp tối thiểu 0.80
      expect(tc.fontScale, ThemeController.minFontScale);
      await tc.setFontScale(2.5); // clamp tối đa 1.20
      expect(tc.fontScale, ThemeController.maxFontScale);
      await tc.setFontScale(0.92);

      final tcReloaded = ThemeController();
      await tcReloaded.load();
      expect(tcReloaded.fontFamily, 'JetBrainsMono');
      expect(tcReloaded.fontScale, 0.92);

      // Trả lại mặc định cho các test sau
      await tcReloaded.selectFont('Quicksand');
      await tcReloaded.setFontScale(1.0);
      expect(AppTheme.activeFontFamily, 'Quicksand');
    },
  );

  testWidgets(
    'TodayTodosCard creates monthly recurring todo & opens manager; XpStreakCard opens Lock Vault, reveals secret guide & equips badge',
    (tester) async {
      String? createdTitle;
      TodoRecurrenceKind? createdKind;
      int? createdDayOfMonth;

      // 1. TodayTodosCard: chọn "Hằng tháng", nhập "Đóng tiền nhà" -> gọi onCreateRecurringRule
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: TodayTodosCard(
                selectedDate: '2026-12-05',
                todos: const [
                  DailyTodoModel(
                    id: 'rec_r1_2026-12-05',
                    title: 'Dọn phòng Chủ nhật',
                    isCompleted: false,
                    targetDate: '2026-12-05',
                    recurrenceRuleId: 'r1',
                    recurrenceLabel: 'Mỗi Chủ nhật',
                  ),
                ],
                recurringRules: const [
                  RecurringTodoRuleModel(
                    id: 'r1',
                    title: 'Dọn phòng Chủ nhật',
                    kind: TodoRecurrenceKind.weekly,
                    startDate: '2026-12-01',
                    weekday: DateTime.sunday,
                  ),
                ],
                onAddTodo: (_) async {},
                onToggleTodo: (_) async {},
                onDeleteTodo: (_) async {},
                onCreateRecurringRule: ({
                  required title,
                  required kind,
                  weekday,
                  dayOfMonth,
                }) async {
                  createdTitle = title;
                  createdKind = kind;
                  createdDayOfMonth = dayOfMonth;
                },
                onToggleRecurringRuleActive: (_, _) async {},
                onDeleteRecurringRule: (_) async {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Badge lịch lặp hiện cạnh việc tự sinh
      expect(find.text('Mỗi Chủ nhật'), findsOneWidget);

      // Bấm chip "Hằng tháng"
      await tester.ensureVisible(find.text('Hằng tháng'));
      await tester.tap(find.text('Hằng tháng'));
      await tester.pumpAndSettle();
      expect(find.text('Tự sinh vào ngày 5 hằng tháng'), findsOneWidget);

      // Nhập việc lặp và bấm gửi
      await tester.enterText(find.byType(TextField).first, 'Đóng tiền nhà');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(createdTitle, 'Đóng tiền nhà');
      expect(createdKind, TodoRecurrenceKind.monthly);
      expect(createdDayOfMonth, 5);

      // Mở Popup quản lý Thói quen lặp tự động
      await tester.tap(find.byTooltip('Quản lý việc lặp tự động'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Thói quen lặp tự động'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();

      // 2. XpStreakCard: nút ổ khóa mở Kho Huy Hiệu -> xem bí kíp huy hiệu ẩn -> gắn huy hiệu lên thẻ Level
      final summary = GamificationSummary.compute(
        totalXp: 600,
        activeDateSet: const {'2026-12-05'},
        nowOverride: DateTime(2026, 12, 5),
      );
      final statuses = AchievementCatalog.evaluateAll(
        gamification: summary,
        todos: const [],
        activityLogs: const [],
        goals: const [],
        journalEntries: const [],
        futureLetters: const [],
        permanentNotes: const [],
        moments: const [],
        lifeGoals: const [],
        metricLogs: const [],
        friendships: const [],
        disciplineGroups: const [],
      );
      String? equippedId;

      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setHostState) {
            return MaterialApp(
              theme: AppTheme.lightTheme(),
              home: Scaffold(
                body: Padding(
                  padding: const EdgeInsets.all(16),
                  child: XpStreakCard(
                    summary: summary,
                    achievements: statuses,
                    equippedAchievementId: equippedId,
                    onEquipAchievement: (id) async {
                      setHostState(() => equippedId = id);
                    },
                  ),
                ),
              ),
            );
          },
        ),
      );
      await tester.pumpAndSettle();

      // Nhãn "CẤP x/100 · BẬC x..." căn trái ngay trên tiêu đề; Danh hiệu (trái) & Tổng XP (phải) thẳng tâm ngang
      final tierPillFinder = find.textContaining('CẤP ${summary.level}/${summary.maxLevel}');
      final rankFinder = find.text(summary.rankTitle);
      final xpFinder = find.text('600 XP');
      expect(tierPillFinder, findsOneWidget);
      expect(rankFinder, findsOneWidget);
      expect(xpFinder, findsOneWidget);
      final tierCenter = tester.getCenter(tierPillFinder);
      final rankCenter = tester.getCenter(rankFinder);
      final xpCenter = tester.getCenter(xpFinder);
      expect(tierCenter.dy, lessThan(rankCenter.dy));
      expect(xpCenter.dx, greaterThan(rankCenter.dx));
      expect((xpCenter.dy - rankCenter.dy).abs(), lessThanOrEqualTo(4.0));

      // Nhấn biểu tượng ổ khóa trên thẻ Level
      expect(find.byKey(const Key('achievements_vault_lock_btn')), findsOneWidget);
      await tester.tap(find.byKey(const Key('achievements_vault_lock_btn')));
      await tester.pumpAndSettle();
      expect(find.text('Kho Huy Hiệu & Thành Tựu'), findsOneWidget);

      // Lọc nhóm "Huy hiệu Ẩn" -> bấm ô khóa "Huy hiệu Ẩn ???" -> mở popup xem bí kíp mở khóa
      await tester.tap(find.textContaining('Huy hiệu Ẩn ('));
      await tester.pumpAndSettle();
      expect(find.text('Huy hiệu Ẩn ???'), findsWidgets);
      await tester.tap(find.text('Huy hiệu Ẩn ???').first);
      await tester.pumpAndSettle();
      expect(find.text('Bí kíp mở khóa'), findsOneWidget);
      await tester.tap(find.text('Đã hiểu · Tiếp tục khám phá'));
      await tester.pumpAndSettle();

      // Chuyển sang nhóm "Đã mở" -> chọn "Khởi hành Rực rỡ" -> bấm "Gắn lên thẻ Level"
      await tester.tap(find.textContaining('Đã mở ('));
      await tester.pumpAndSettle();
      expect(find.text('Khởi hành Rực rỡ'), findsOneWidget);
      await tester.tap(find.text('Khởi hành Rực rỡ'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Gắn lên thẻ Level'));
      await tester.pumpAndSettle();

      expect(equippedId, 'first_spark');

      // Đóng sheet -> Huy hiệu "Khởi hành Rực rỡ" hiển thị ngay trên thẻ Level!
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Khởi hành Rực rỡ'), findsOneWidget);
    },
  );

  test(
    'EisenhowerGoalModel computes overdue/today flags & extends deadlines smartly keeping original time',
    () {
      final now = DateTime(2026, 12, 10, 14, 0);
      final overdueGoal = EisenhowerGoalModel(
        id: 'g-late',
        title: 'Nộp báo cáo',
        quadrant: EisenhowerQuadrant.doFirst,
        isCompleted: false,
        dueDate: DateTime(2026, 12, 5, 19, 30), // quá hạn 5 ngày
      );
      expect(overdueGoal.isOverdue(now), isTrue);
      expect(overdueGoal.isDueToday(now), isFalse);
      expect(overdueGoal.isDueTodayOrOverdue(now), isTrue);

      // Quá hạn nhiều ngày -> cộng từ hôm nay (10/12) + 2 ngày = 12/12 lúc 19:30
      expect(
        EisenhowerGoalModel.computeExtendedDueDate(
          overdueGoal.dueDate!,
          2,
          now: now,
        ),
        DateTime(2026, 12, 12, 19, 30),
      );

      // Đúng ngày hôm nay -> cộng từ 10/12 + 3 ngày = 13/12 lúc 21:00
      final todayGoal = EisenhowerGoalModel(
        id: 'g-today',
        title: 'Hoàn thiện slide',
        quadrant: EisenhowerQuadrant.doFirst,
        isCompleted: false,
        dueDate: DateTime(2026, 12, 10, 21, 0),
      );
      expect(todayGoal.isOverdue(now), isFalse);
      expect(todayGoal.isDueToday(now), isTrue);
      expect(
        EisenhowerGoalModel.computeExtendedDueDate(
          todayGoal.dueDate!,
          3,
          now: now,
        ),
        DateTime(2026, 12, 13, 21, 0),
      );

      // Hạn tương lai (15/12) -> cộng tiếp vào 15/12 + 5 ngày = 20/12 lúc 08:15
      expect(
        EisenhowerGoalModel.computeExtendedDueDate(
          DateTime(2026, 12, 15, 8, 15),
          5,
          now: now,
        ),
        DateTime(2026, 12, 20, 8, 15),
      );

      // Clamp giá trị tối thiểu 1 ngày
      expect(
        EisenhowerGoalModel.computeExtendedDueDate(
          DateTime(2026, 12, 10, 9, 0),
          0,
          now: now,
        ),
        DateTime(2026, 12, 11, 9, 0),
      );
    },
  );

  testWidgets(
    'EisenhowerTab shows overdue quick Extend sheet (1/2/3/custom days) & collapses quadrant with >4 items',
    (tester) async {
      final now = DateTime.now();
      final overdueDue = DateTime(now.year, now.month, now.day, 18, 0)
          .subtract(const Duration(days: 3));
      final goals = List<EisenhowerGoalModel>.generate(
        7,
        (i) => EisenhowerGoalModel(
          id: 'eq-$i',
          title: 'Mục Q1 số ${i + 1}',
          quadrant: EisenhowerQuadrant.doFirst,
          isCompleted: false,
          dueDate: i == 0 ? overdueDue : null,
        ),
      );
      EisenhowerGoalModel? extendedGoal;
      DateTime? extendedDue;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: EisenhowerTab(
              goals: goals,
              onCreateGoal: ({
                required title,
                note,
                required quadrant,
                dueDate,
                remindBeforeMinutes,
              }) async {},
              onUpdateGoal: ({
                required goalId,
                required title,
                note,
                required quadrant,
                dueDate,
                remindBeforeMinutes,
              }) async {},
              onExtendGoal: (goal, newDue) async {
                extendedGoal = goal;
                extendedDue = newDue;
              },
              onToggleComplete: (_) async {},
              onDeleteGoal: (_) async {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tự thu gọn còn 4 mục đầu + hiện nút "Xem thêm 3 mục"
      expect(find.text('Mục Q1 số 1'), findsOneWidget);
      expect(find.text('Mục Q1 số 4'), findsOneWidget);
      expect(find.text('Mục Q1 số 7'), findsNothing);
      expect(find.text('Xem thêm 3 mục'), findsOneWidget);

      // Mở rộng -> thấy đủ 7 mục & nút "Thu gọn bớt"
      await tester.ensureVisible(find.text('Xem thêm 3 mục'));
      await tester.tap(find.text('Xem thêm 3 mục'));
      await tester.pumpAndSettle();
      expect(find.text('Mục Q1 số 7'), findsOneWidget);
      expect(find.text('Thu gọn bớt'), findsOneWidget);

      // Thu gọn lại
      await tester.ensureVisible(find.text('Thu gọn bớt'));
      await tester.tap(find.text('Thu gọn bớt'));
      await tester.pumpAndSettle();
      expect(find.text('Mục Q1 số 7'), findsNothing);

      // Bấm nút Gia hạn nhanh trên mục quá hạn #1
      await tester.drag(find.byType(CustomScrollView).first, const Offset(0, 400));
      await tester.pumpAndSettle();
      expect(find.textContaining('Quá hạn ·'), findsOneWidget);
      await tester.tap(find.text('Gia hạn').first);
      await tester.pumpAndSettle();

      expect(find.text('Gia hạn công việc'), findsOneWidget);
      expect(find.text('+1 ngày'), findsOneWidget);
      expect(find.text('+2 ngày'), findsOneWidget);
      expect(find.text('+3 ngày'), findsOneWidget);

      // Tự nhập 5 ngày gia hạn
      await tester.enterText(find.byType(TextField).last, '5');
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Xác nhận gia hạn'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Xác nhận gia hạn'));
      await tester.pumpAndSettle();

      expect(extendedGoal?.id, 'eq-0');
      final expected = EisenhowerGoalModel.computeExtendedDueDate(overdueDue, 5);
      expect(extendedDue, expected);
    },
  );

  testWidgets(
    'QuoteBannerCard hides explanations outside eye detail viewer, allows editing explanations, and restores deleted default quotes individually',
    (tester) async {
      // 1. Cả 28 câu mặc định đều có lời giải thích tiếng Việt đầy đủ & được sao lưu override
      expect(kSystemFallbackQuotes.length, 28);
      for (final q in kSystemFallbackQuotes) {
        expect((q.explanation ?? '').trim(), isNotEmpty, reason: q.id);
      }
      expect(
        LifeLogRepository.backupCollectionNames,
        contains('system_quote_explanations'),
      );

      final personalQuote = QuoteModel(
        id: 'pq-1',
        content: 'Kỷ luật nhỏ mỗi ngày tạo ra tự do lớn.',
        author: 'Tôi',
        explanation: 'Ghi chú cá nhân bí mật',
      );
      String? addedContent;
      String? addedAuthor;
      String? addedExplanation;
      final editedEvents =
          <({String id, String? explanation, bool resetToDefault})>[];
      final restoredSingleIds = <String>[];

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: SingleChildScrollView(
              child: QuoteBannerCard(
                selectedDate: '2026-12-11',
                personalQuotes: [personalQuote],
                onAddQuote: (_, _) async {},
                onAddQuoteWithExplanation: (c, a, e) async {
                  addedContent = c;
                  addedAuthor = a;
                  addedExplanation = e;
                },
                onUpdateQuoteExplanation: (
                  quote,
                  explanation, {
                  bool resetToDefault = false,
                }) async {
                  editedEvents.add((
                    id: quote.id,
                    explanation: explanation,
                    resetToDefault: resetToDefault,
                  ));
                },
                onDeleteQuote: (_) async {},
                onDismissSystemQuote: (_) async {},
                onRestoreSingleSystemQuote: (id) async =>
                    restoredSingleIds.add(id),
                onRestoreSystemQuotes: () async {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 2. Banner ngoài trang tổng quan KHÔNG hiển thị lời giải thích
      expect(find.textContaining('Ghi chú cá nhân bí mật'), findsNothing);
      expect(
        find.textContaining(kSystemFallbackQuotes.first.explanation!),
        findsNothing,
      );

      // 3. Mở Kho câu nói: danh sách dòng câu nói cũng KHÔNG hiển thị giải thích
      await tester.tap(find.textContaining('Kho câu nói'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Ghi chú cá nhân bí mật'), findsNothing);
      expect(
        find.textContaining(kSystemFallbackQuotes.first.explanation!),
        findsNothing,
      );

      // 4. Bấm mắt xem kế thùng rác của câu cá nhân -> hiện lời giải thích & sửa được
      await tester.tap(find.byTooltip('Xem chi tiết & giải thích').first);
      await tester.pumpAndSettle();
      expect(find.text('LỜI GIẢI THÍCH / Ý NGHĨA'), findsOneWidget);
      expect(find.text('Ghi chú cá nhân bí mật'), findsOneWidget);

      await tester.ensureVisible(find.text('Chỉnh sửa câu nói'));
      await tester.tap(find.text('Chỉnh sửa câu nói'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextField).last,
        'Giải thích cá nhân đã chỉnh sửa',
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Lưu thay đổi'));
      await tester.tap(find.text('Lưu thay đổi'));
      await tester.pumpAndSettle();

      expect(editedEvents.last.id, 'pq-1');
      expect(editedEvents.last.explanation, 'Giải thích cá nhân đã chỉnh sửa');
      expect(editedEvents.last.resetToDefault, isFalse);
      expect(find.text('Giải thích cá nhân đã chỉnh sửa'), findsOneWidget);

      // Đóng popup chi tiết -> giải thích vẫn ẩn hoàn toàn trong danh sách kho
      await tester.tap(find.byIcon(Icons.close_rounded).last);
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Giải thích cá nhân đã chỉnh sửa'),
        findsNothing,
      );

      // 5. Bấm mắt xem câu mặc định đầu tiên -> sửa giải thích -> khôi phục về mặc định
      final firstSys = kSystemFallbackQuotes.first;
      await tester.tap(find.byTooltip('Xem chi tiết & giải thích').at(1));
      await tester.pumpAndSettle();
      expect(find.text(firstSys.explanation!), findsOneWidget);

      await tester.ensureVisible(find.text('Chỉnh sửa giải thích'));
      await tester.tap(find.text('Chỉnh sửa giải thích'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextField).last,
        'Cảm nhận riêng về câu Einstein',
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Lưu giải thích'));
      await tester.tap(find.text('Lưu giải thích'));
      await tester.pumpAndSettle();

      expect(editedEvents.last.id, firstSys.id);
      expect(editedEvents.last.explanation, 'Cảm nhận riêng về câu Einstein');
      expect(find.text('Mặc định · Đã sửa giải thích'), findsOneWidget);
      expect(find.text('Cảm nhận riêng về câu Einstein'), findsOneWidget);

      await tester.ensureVisible(find.text('Chỉnh sửa giải thích'));
      await tester.tap(find.text('Chỉnh sửa giải thích'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Về mặc định'));
      await tester.tap(find.text('Về mặc định'));
      await tester.pumpAndSettle();

      expect(editedEvents.last.id, firstSys.id);
      expect(editedEvents.last.resetToDefault, isTrue);
      expect(find.text(firstSys.explanation!), findsOneWidget);

      await tester.tap(find.byIcon(Icons.close_rounded).last);
      await tester.pumpAndSettle();

      // 6. Xóa 2 câu mặc định -> mở sheet xem riêng từng câu & khôi phục chỉ 1 câu
      final secondSys = kSystemFallbackQuotes[1];
      await tester.tap(find.byTooltip('Xóa câu mặc định này').first);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Xóa câu mặc định này').first);
      await tester.pumpAndSettle();
      expect(find.text('Khôi phục (2)'), findsOneWidget);

      await tester.tap(find.text('Khôi phục (2)'));
      await tester.pumpAndSettle();
      expect(find.text('Khôi phục câu đã xóa (2)'), findsOneWidget);
      expect(find.textContaining(firstSys.content), findsOneWidget);
      expect(find.textContaining(secondSys.content), findsOneWidget);
      expect(find.text(firstSys.explanation!), findsNothing);

      // Khôi phục riêng câu đầu tiên
      await tester.tap(find.text('Khôi phục').first);
      await tester.pumpAndSettle();
      expect(restoredSingleIds, [firstSys.id]);
      expect(find.text('Khôi phục câu đã xóa (1)'), findsOneWidget);
      expect(find.textContaining(secondSys.content), findsOneWidget);

      // Đóng sheet câu đã xóa -> còn đúng 1 câu mặc định chưa khôi phục
      await tester.tap(find.byIcon(Icons.close_rounded).last);
      await tester.pumpAndSettle();
      expect(find.text('Khôi phục (1)'), findsOneWidget);

      // 7. Mở ô thêm lời giải thích tùy chọn khi tạo câu cá nhân mới
      await tester.tap(find.text('Thêm lời giải thích (tùy chọn)'));
      await tester.pumpAndSettle();
      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'Bước chậm nhưng không dừng lại.');
      await tester.enterText(fields.at(1), 'Tự nhủ');
      await tester.enterText(fields.at(2), 'Nhắc bản thân giữ nhịp đều đặn.');
      await tester.tap(find.text('Lưu'));
      await tester.pumpAndSettle();

      expect(addedContent, 'Bước chậm nhưng không dừng lại.');
      expect(addedAuthor, 'Tự nhủ');
      expect(addedExplanation, 'Nhắc bản thân giữ nhịp đều đặn.');
    },
  );

  testWidgets(
    'QuoteBannerCard enforces 2-step delete (trash + permanent delete) for both personal and default quotes',
    (tester) async {
      final personalQuote = QuoteModel(
        id: 'pq-trash-1',
        content: 'Bình tĩnh bước tiếp từng bước nhỏ.',
        author: 'Chính mình',
        explanation: 'Giải thích riêng không hiện ngoài danh sách',
      );
      final firstSys = kSystemFallbackQuotes.first;
      final secondSys = kSystemFallbackQuotes[1];
      final softDeletedPersonal = <String>[];
      final restoredPersonal = <String>[];
      final purgedPersonal = <String>[];
      final dismissedSys = <String>[];
      final purgedSys = <String>[];
      bool purgedAll = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: SingleChildScrollView(
              child: QuoteBannerCard(
                selectedDate: '2026-12-11',
                personalQuotes: [personalQuote],
                onAddQuote: (_, _) async {},
                onDeleteQuote: (id) async => softDeletedPersonal.add(id),
                onRestorePersonalQuote: (id) async => restoredPersonal.add(id),
                onPermanentlyDeletePersonalQuote: (id) async =>
                    purgedPersonal.add(id),
                onDismissSystemQuote: (id) async => dismissedSys.add(id),
                onPermanentlyDeleteSystemQuote: (id) async => purgedSys.add(id),
                onPermanentlyDeleteAllTrashed: () async => purgedAll = true,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Mở Kho câu nói
      await tester.tap(find.textContaining('Kho câu nói'));
      await tester.pumpAndSettle();

      // 1. Xóa lần 1 câu cá nhân -> chuyển vào mục Khôi phục (chưa xóa vĩnh viễn)
      await tester.tap(find.byTooltip('Xóa câu nói').first);
      await tester.pumpAndSettle();
      expect(softDeletedPersonal, ['pq-trash-1']);
      expect(purgedPersonal, isEmpty);
      expect(find.text('Khôi phục (1)'), findsOneWidget);

      // Mở Khôi phục -> thấy câu cá nhân gắn nhãn Cá nhân, giải thích vẫn ẩn
      await tester.tap(find.text('Khôi phục (1)'));
      await tester.pumpAndSettle();
      expect(find.text('Khôi phục câu đã xóa (1)'), findsOneWidget);
      expect(find.textContaining(personalQuote.content), findsOneWidget);
      expect(find.text('Cá nhân'), findsOneWidget);
      expect(
        find.textContaining('Giải thích riêng không hiện ngoài danh sách'),
        findsNothing,
      );

      // Khôi phục lại câu cá nhân
      await tester.tap(find.text('Khôi phục').first);
      await tester.pumpAndSettle();
      expect(restoredPersonal, ['pq-trash-1']);
      expect(find.text('Khôi phục (1)'), findsNothing);
      expect(find.byTooltip('Xóa câu nói'), findsOneWidget);

      // 2. Xóa lần 1 cả câu cá nhân lẫn câu mặc định đầu tiên -> Khôi phục (2)
      await tester.tap(find.byTooltip('Xóa câu nói').first);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Xóa câu mặc định này').first);
      await tester.pumpAndSettle();
      expect(dismissedSys, [firstSys.id]);
      expect(find.text('Khôi phục (2)'), findsOneWidget);

      await tester.tap(find.text('Khôi phục (2)'));
      await tester.pumpAndSettle();
      expect(find.text('Khôi phục câu đã xóa (2)'), findsOneWidget);

      // Xóa lần 2 (xóa hẳn) câu cá nhân
      await tester.tap(find.text('Xóa hẳn').first);
      await tester.pumpAndSettle();
      expect(find.text('Xóa vĩnh viễn câu nói?'), findsOneWidget);
      await tester.tap(find.text('Xóa vĩnh viễn'));
      await tester.pumpAndSettle();
      expect(purgedPersonal, ['pq-trash-1']);
      expect(find.text('Khôi phục câu đã xóa (1)'), findsOneWidget);

      // Xóa lần 2 (xóa hẳn) câu mặc định đầu tiên
      await tester.tap(find.text('Xóa hẳn').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Xóa vĩnh viễn'));
      await tester.pumpAndSettle();
      expect(purgedSys, [firstSys.id]);
      expect(find.text('Khôi phục (1)'), findsNothing);

      // 3. Xóa lần 1 câu mặc định thứ 2 -> câu đầu tiên đã xóa vĩnh viễn KHÔNG xuất hiện lại
      await tester.tap(find.byTooltip('Xóa câu mặc định này').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Khôi phục (1)'));
      await tester.pumpAndSettle();
      expect(find.textContaining(firstSys.content), findsNothing);
      expect(find.textContaining(secondSys.content), findsOneWidget);

      // Xóa tất cả vĩnh viễn trong Khôi phục
      await tester.tap(find.text('Xóa tất cả'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Xóa tất cả').last);
      await tester.pumpAndSettle();
      expect(purgedAll, isTrue);
      expect(find.text('Khôi phục (1)'), findsNothing);
    },
  );

  testWidgets(
    'Cloud media helpers keep lossless 750KB binary Blob chunks, backward-decode base64, extract cleanup IDs & AppGuide reflects updated storage policy',
    (tester) async {
      // 1. Chunk nhị phân 750 KB giữ nguyên từng byte gốc HD (lossless)
      expect(LifeLogRepository.cloudMediaChunkRawBytes, 750 * 1024);
      final raw = Uint8List.fromList(
        List<int>.generate(2 * 750 * 1024 + 1234, (i) => (i * 31 + 7) & 0xFF),
      );
      final chunks = LifeLogRepository.splitBinaryChunks(raw);
      expect(chunks.length, 3);
      expect(chunks[0].length, 750 * 1024);
      expect(chunks[1].length, 750 * 1024);
      expect(chunks[2].length, 1234);
      final rebuilt = BytesBuilder(copy: false);
      for (final part in chunks) {
        rebuilt.add(part);
      }
      expect(rebuilt.takeBytes(), raw);
      expect(LifeLogRepository.splitBinaryChunks(Uint8List(0)), isEmpty);

      // 2. Ưu tiên giải mã binary Blob, vẫn tương thích ngược base64 cũ
      final blobBytes = Uint8List.fromList([1, 2, 3, 4, 5]);
      final legacyBytes = Uint8List.fromList([9, 8, 7]);
      expect(
        LifeLogRepository.decodeFirestoreBytes(
          blobField: Blob(blobBytes),
          base64Field: base64Encode(legacyBytes),
        ),
        blobBytes,
      );
      expect(
        LifeLogRepository.decodeFirestoreBytes(
          blobField: null,
          base64Field: base64Encode(legacyBytes),
        ),
        legacyBytes,
      );
      expect(
        LifeLogRepository.decodeFirestoreBytes(
          blobField: null,
          base64Field: '!!!invalid-base64!!!',
        ),
        isNull,
      );

      // 3. Trích xuất mediaId duy nhất để dọn shared_media khi xóa thư / xóa nhóm
      expect(
        LifeLogRepository.extractMediaIds([
          {'id': 'm1', 'type': 'image'},
          {'id': 'm2', 'type': 'video'},
          {'id': 'm1', 'type': 'image'},
          {'id': '  '},
        ]),
        ['m1', 'm2'],
      );
      expect(
        LifeLogRepository.extractDisciplineProofMediaIds({
          'u1': {
            '2026-12-10': {
              'mediaItems': [
                {'id': 'p1'},
                {'id': 'p2'},
              ],
            },
          },
          'u2': {
            '2026-12-11': {
              'mediaItems': [
                {'id': 'p2'},
                {'id': 'p3'},
              ],
            },
          },
        }),
        ['p1', 'p2', 'p3'],
      );

      // 4. PublicProfileModel lưu avatarBytes binary Blob trực tiếp
      final profile = PublicProfileModel(
        uid: 'u1',
        displayName: 'Lợi',
        avatarBytes: blobBytes,
      );
      expect(profile.avatarBytes, blobBytes);

      // 5. Hướng dẫn sử dụng trong app đã cập nhật quy tắc lưu trữ & Thư tương lai Cloud
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Builder(
            builder: (ctx) => Scaffold(
              body: ElevatedButton(
                onPressed: () => showAppGuideSheet(ctx),
                child: const Text('Guide'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Guide'));
      await tester.pumpAndSettle();
      final futureCloudText = find.textContaining(
        'lưu riêng tư trên Cloud Firestore',
      );
      await tester.scrollUntilVisible(
        futureCloudText,
        240,
        scrollable: find.byType(Scrollable).last,
      );
      expect(futureCloudText, findsOneWidget);
    },
  );

  testWidgets(
    'QuoteBannerCard immediately displays just-deleted personal quote in Restore sheet with broadcast stream & parent setState without reopening vault',
    (tester) async {
      final controller = StreamController<List<QuoteModel>>.broadcast();
      addTearDown(controller.close);

      var active = <QuoteModel>[
        const QuoteModel(
          id: 'pq-live-1',
          content: 'Câu cá nhân xóa là phải thấy ngay trong Khôi phục.',
          author: 'Lợi',
        ),
      ];
      var deleted = <QuoteModel>[];

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: StatefulBuilder(
              builder: (ctx, setHostState) => SingleChildScrollView(
                child: QuoteBannerCard(
                  selectedDate: '2026-12-11',
                  personalQuotes: active,
                  deletedPersonalQuotes: deleted,
                  allQuotesStream: controller.stream,
                  onAddQuote: (_, _) async {},
                  onDeleteQuote: (id) async {
                    setHostState(() {
                      final idx = active.indexWhere((q) => q.id == id);
                      if (idx != -1) {
                        final moved =
                            active[idx].copyWith(deletedAt: DateTime.now());
                        active = [...active]..removeAt(idx);
                        deleted = [moved, ...deleted];
                      }
                    });
                  },
                  onRestorePersonalQuote: (id) async {
                    setHostState(() {
                      final idx = deleted.indexWhere((q) => q.id == id);
                      if (idx != -1) {
                        final back = deleted[idx].copyWith(clearDeletedAt: true);
                        deleted = [...deleted]..removeAt(idx);
                        active = [back, ...active];
                      }
                    });
                  },
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Mở Kho câu nói và xóa câu cá nhân (mô phỏng HomeShell setState mà broadcast stream chưa phát lại)
      await tester.tap(find.textContaining('Kho câu nói'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Xóa câu nói').first);
      await tester.pumpAndSettle();

      // Không đóng Kho câu nói, mở ngay Khôi phục (1) -> phải thấy ngay lập tức!
      expect(find.text('Khôi phục (1)'), findsOneWidget);
      await tester.tap(find.text('Khôi phục (1)'));
      await tester.pumpAndSettle();
      expect(find.text('Khôi phục câu đã xóa (1)'), findsOneWidget);
      expect(
        find.textContaining('Câu cá nhân xóa là phải thấy ngay trong Khôi phục.'),
        findsOneWidget,
      );

      // Khôi phục lại ngay mà không cần đóng Kho câu nói
      await tester.tap(find.text('Khôi phục').first);
      await tester.pumpAndSettle();
      expect(find.text('Khôi phục (1)'), findsNothing);
      expect(find.byTooltip('Xóa câu nói'), findsOneWidget);

      // Thêm câu mới qua broadcast stream trong lúc Kho câu nói đang mở, xóa luôn và mở Khôi phục
      const added = QuoteModel(
        id: 'pq-live-2',
        content: 'Câu vừa thêm rồi xóa liền vẫn hiện ngay.',
      );
      active = [added, ...active];
      controller.add([...active, ...deleted]);
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Xóa câu nói').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Khôi phục (1)'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Câu vừa thêm rồi xóa liền vẫn hiện ngay.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Personal quote edits content+author+explanation in eye popup, CloudStorageUsageBar displays MB/1.024 MB, and 30-day backup reminder evaluates/snoozes/renders cleanly',
    (tester) async {
      // 1. Sửa nội dung, tác giả và giải thích của câu cá nhân ngay từ popup mắt xem
      String? editedId;
      String? editedContent;
      String? editedAuthor;
      String? editedExplanation;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: SingleChildScrollView(
              child: QuoteBannerCard(
                selectedDate: '2026-12-11',
                personalQuotes: const [
                  QuoteModel(
                    id: 'pq-edit-1',
                    content: 'Nội dung gõ nhầm chính ta.',
                    author: 'Tác giả cũ',
                    explanation: 'Giải thích cũ',
                  ),
                ],
                onAddQuote: (_, _) async {},
                onUpdatePersonalQuote: (id, content, author, explanation) async {
                  editedId = id;
                  editedContent = content;
                  editedAuthor = author;
                  editedExplanation = explanation;
                },
                onDeleteQuote: (_) async {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.textContaining('Kho câu nói'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Xem chi tiết & giải thích').first);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Chỉnh sửa câu nói'));
      await tester.tap(find.text('Chỉnh sửa câu nói'));
      await tester.pumpAndSettle();

      final editFields = find.descendant(
        of: find.byType(SingleChildScrollView).last,
        matching: find.byType(TextField),
      );
      await tester.enterText(editFields.at(0), 'Nội dung đã sửa chuẩn chỉnh.');
      await tester.enterText(editFields.at(1), 'Tác giả mới');
      await tester.enterText(editFields.at(2), 'Giải thích mới cực gọn');
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Lưu thay đổi'));
      await tester.tap(find.text('Lưu thay đổi'));
      await tester.pumpAndSettle();

      expect(editedId, 'pq-edit-1');
      expect(editedContent, 'Nội dung đã sửa chuẩn chỉnh.');
      expect(editedAuthor, 'Tác giả mới');
      expect(editedExplanation, 'Giải thích mới cực gọn');
      expect(
        find.text('“Nội dung đã sửa chuẩn chỉnh.”'),
        findsAtLeastNWidgets(2),
      );
      expect(find.text('Tác giả mới'), findsOneWidget);
      expect(find.text('Giải thích mới cực gọn'), findsOneWidget);

      // 2. Thanh CloudStorageUsageBar hiển thị chính xác MB / 1.024 MB
      final cloudStats = CloudMediaUsageStats(
        futureLetterFileCount: 3,
        futureLetterBytes: 12 * 1024 * 1024,
        sharedFileCount: 8,
        sharedBytes: 40 * 1024 * 1024,
      );
      expect(cloudStats.totalFileCount, 11);
      expect(cloudStats.totalMb, closeTo(52.0, 0.01));

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: CloudStorageUsageBar(stats: cloudStats),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('52.0 / 1.024 MB'), findsOneWidget);
      expect(find.textContaining('Thư tương lai: 3 tệp (12.0 MB)'), findsOneWidget);
      expect(find.textContaining('Chia sẻ: 8 tệp (40.0 MB)'), findsOneWidget);

      // 3. Nhắc nhẹ sao lưu JSON mỗi 30 ngày + tạm ẩn 7 ngày + ghi nhận sau khi sao lưu
      SharedPreferences.setMockInitialValues({});
      final day0 = DateTime(2026, 1, 1, 9);
      final day29 = DateTime(2026, 1, 30, 9);
      final day31 = DateTime(2026, 2, 1, 9);

      final initialStatus =
          await BackupService.loadReminderStatus('u-bk', now: day0);
      expect(initialStatus.isOverdue, isFalse);
      expect(initialStatus.shouldShowBanner, isFalse);

      final beforeDue =
          await BackupService.loadReminderStatus('u-bk', now: day29);
      expect(beforeDue.isOverdue, isFalse);

      final overdue =
          await BackupService.loadReminderStatus('u-bk', now: day31);
      expect(overdue.isOverdue, isTrue);
      expect(overdue.shouldShowBanner, isTrue);
      expect(overdue.daysSinceBackup, 31);

      await BackupService.snoozeReminder('u-bk', now: day31);
      final snoozed = await BackupService.loadReminderStatus(
        'u-bk',
        now: day31.add(const Duration(days: 3)),
      );
      expect(snoozed.isOverdue, isTrue);
      expect(snoozed.shouldShowBanner, isFalse);

      await BackupService.recordBackupCompleted('u-bk', at: day31);
      final afterBackup = await BackupService.loadReminderStatus(
        'u-bk',
        now: day31.add(const Duration(days: 5)),
      );
      expect(afterBackup.hasNeverBackedUp, isFalse);
      expect(afterBackup.isOverdue, isFalse);
      expect(afterBackup.daysSinceBackup, 5);

      // DashboardTab hiển thị thẻ nhắc nhẹ khi đến hạn
      bool backupTapped = false;
      bool snoozeTapped = false;
      await tester.pumpWidget(
        MaterialApp(
          key: const ValueKey('dash_backup_test'),
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: DashboardTab(
              selectedDate: '2026-12-11',
              gamification: GamificationSummary.compute(
                totalXp: 100,
                activeDateSet: const {'2026-12-11'},
              ),
              backupReminder: overdue,
              onOpenBackupSettings: () => backupTapped = true,
              onSnoozeBackupReminder: () => snoozeTapped = true,
              personalQuotes: const [],
              todosForDay: const [],
              activities: const [],
              allActivityLogs: const [],
              counters: const [],
              activitiesStream: const Stream.empty(),
              activityLogsStream: const Stream.empty(),
              countersStream: const Stream.empty(),
              onAddQuote: (_, _) async {},
              onDeleteQuote: (_) async {},
              onAddTodo: (_) async {},
              onToggleTodo: (_) async {},
              onDeleteTodo: (_) async {},
              onCreateActivity: ({
                required name,
                required colorHex,
                iconKey,
                showWeek = false,
                showMonth = true,
                showYear = true,
                showTotal = true,
              }) async {},
              onUpdateActivity: ({
                required activityId,
                required name,
                required colorHex,
                iconKey,
                clearIcon = false,
                required showWeek,
                required showMonth,
                required showYear,
                required showTotal,
              }) async {},
              onArchiveActivity: (_, _) async {},
              onDeleteActivity: (_) async {},
              onLogActivity: ({
                required String activityId,
                required String activityName,
                required String loggedDate,
                String? loggedTime,
                String? note,
              }) async {},
              onDeleteActivityLog: (_) async {},
              onCreateCounter: ({
                required title,
                required referenceDate,
                required mode,
                required colorHex,
                iconKey,
              }) async {},
              onArchiveCounter: (_, _) async {},
              onDeleteCounter: (_) async {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Nhắc nhẹ sao lưu JSON (30 ngày)'), findsOneWidget);
      await tester.ensureVisible(find.text('Sao lưu ngay'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sao lưu ngay'));
      expect(backupTapped, isTrue);
      await tester.tap(find.text('7 ngày nữa'));
      expect(snoozeTapped, isTrue);
    },
  );

  testWidgets(
    'v1.3.0 Quote Vault: daily non-repeating cycle, accent-insensitive search, star toggle & TTS speaker',
    (tester) async {
      // 1. Kiểm tra xoay vòng mỗi ngày không trùng cho tới hết kho rồi mới lặp chu kỳ mới
      final rng = math.Random(42);
      const pool = ['q1', 'q2', 'q3', 'q4'];
      var state = const DailyQuoteCycleState();
      final cycle1 = <String>[];
      for (int day = 1; day <= pool.length; day++) {
        final iso = '2026-12-${day.toString().padLeft(2, '0')}';
        state = state.syncForDate(dateIso: iso, poolIds: pool, random: rng);
        expect(state.activeQuoteId, isNotNull);
        cycle1.add(state.activeQuoteId!);
        // Gọi lại cùng ngày phải giữ nguyên câu của ngày hôm đó
        final sameDay =
            state.syncForDate(dateIso: iso, poolIds: pool, random: rng);
        expect(sameDay.activeQuoteId, state.activeQuoteId);
      }
      expect(cycle1.toSet(), pool.toSet());

      // Sang chu kỳ 2 ngày đầu tiên không lặp liền kề câu cuối chu kỳ 1
      final day5 = state.syncForDate(
        dateIso: '2026-12-05',
        poolIds: pool,
        random: rng,
      );
      expect(day5.activeQuoteId, isNot(cycle1.last));
      expect(
        DailyQuoteCycleState.fromJsonString(day5.toJsonString()).activeQuoteId,
        day5.activeQuoteId,
      );

      // 2. Widget test: Tìm kiếm không dấu, đánh dấu sao (All / Đánh sao) & nút Loa đọc TTS
      SharedPreferences.setMockInitialValues({});
      final spokenTexts = <String>[];
      int stopCount = 0;
      final starredEvents = <(String, bool)>[];
      const qA = QuoteModel(
        id: 'pq-star-1',
        content: 'Kiên trì mỗi ngày tạo nên kỳ tích.',
        author: 'Võ Văn Lợi',
        explanation: 'Giải thích ẩn không bao giờ lộ ra ngoài danh sách.',
      );
      const qB = QuoteModel(
        id: 'pq-star-2',
        content: 'Học sâu hiểu kỹ từng bước nhỏ.',
        author: 'Socrates',
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: SingleChildScrollView(
              child: QuoteBannerCard(
                selectedDate: '2026-12-12',
                overrideTodayIso: '2026-12-12',
                cycleScopeKey: 'test_v130_quote',
                personalQuotes: const [qA, qB],
                dismissedSystemQuoteIds: {
                  for (final s in kSystemFallbackQuotes) s.id,
                },
                onAddQuote: (_, _) async {},
                onDeleteQuote: (_) async {},
                onToggleQuoteStarred: (quote, starred) async {
                  starredEvents.add((quote.id, starred));
                },
                onSpeakText: (text) async {
                  spokenTexts.add(text);
                  return true;
                },
                onStopSpeaking: () async {
                  stopCount += 1;
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Bấm nút loa trên banner trang chủ -> gọi TTS, bấm lại -> dừng đọc
      await tester.tap(find.byTooltip('Đọc to câu nói hôm nay'));
      await tester.pump();
      expect(spokenTexts.length, 1);
      await tester.tap(find.byTooltip('Dừng đọc'));
      await tester.pump();
      expect(stopCount, 1);

      // Mở Kho câu nói
      await tester.tap(find.textContaining('Kho câu nói'));
      await tester.pumpAndSettle();

      // Lời giải thích vẫn ẩn tuyệt đối ngoài danh sách
      expect(
        find.textContaining('Giải thích ẩn không bao giờ lộ ra ngoài'),
        findsNothing,
      );

      // Gắn dấu sao câu đầu tiên & lọc theo tab Đánh sao
      await tester.tap(find.byTooltip('Đánh dấu sao').first);
      await tester.pumpAndSettle();
      expect(starredEvents.length, 1);
      expect(starredEvents.first.$2, isTrue);
      expect(find.text('Đánh sao (1)'), findsOneWidget);

      await tester.ensureVisible(find.text('Đánh sao (1)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Đánh sao (1)'));
      await tester.pumpAndSettle();
      final vaultList = find.byType(ListView);
      expect(
        find.descendant(
          of: vaultList,
          matching: find.text('“Kiên trì mỗi ngày tạo nên kỳ tích.”'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: vaultList,
          matching: find.text('“Học sâu hiểu kỹ từng bước nhỏ.”'),
        ),
        findsNothing,
      );

      // Quay về Tất cả & thử tìm kiếm chính xác theo cụm
      expect(
        kSystemFallbackQuotes
            .where((q) => matchesExactSearchPhrase([q.content, q.author ?? ''], 'sự đơn giản'))
            .length,
        1,
      );
      expect(
        kSystemFallbackQuotes
            .where((q) => matchesExactSearchPhrase([q.content, q.author ?? ''], 'sự thật'))
            .length,
        2,
      );
      expect(
        kSystemFallbackQuotes
            .where((q) => matchesExactSearchPhrase([q.content, q.author ?? ''], 'thất bại'))
            .length,
        2,
      );
      expect(
        kSystemFallbackQuotes
            .where((q) => matchesExactSearchPhrase([q.content, q.author ?? ''], 'đơn sự'))
            .length,
        0,
      );

      await tester.tap(find.text('Tất cả (2)'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byWidgetPredicate(
          (w) =>
              w is TextField &&
              w.decoration?.hintText == 'Tìm chính xác cụm câu nói hoặc tác giả...',
        ),
        'socrates',
      );
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: vaultList,
          matching: find.text('“Học sâu hiểu kỹ từng bước nhỏ.”'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: vaultList,
          matching: find.text('“Kiên trì mỗi ngày tạo nên kỳ tích.”'),
        ),
        findsNothing,
      );
    },
  );

  testWidgets(
    'v1.3.0 WYSIWYG Word Editor: live inline/block styles, 3 bullets (dot/circle/numbered), zero raw markup & keeps keyboard focus',
    (tester) async {
      // 1. Unit test WysiwygRichTextController: tuyệt đối không sinh ký tự lạ trong .text
      final ctrl = WysiwygRichTextController(richText: 'Xin chào LifeLog');
      expect(ctrl.text, 'Xin chào LifeLog');
      ctrl.selection = const TextSelection(baseOffset: 0, extentOffset: 8);
      ctrl.toggleBold();
      expect(ctrl.text, 'Xin chào LifeLog'); // KHÔNG có ** hay [b]
      expect(ctrl.isBoldActive, isTrue);

      ctrl.selection = const TextSelection(baseOffset: 9, extentOffset: 16);
      ctrl.applyColor('#E11D48');
      expect(ctrl.text, 'Xin chào LifeLog'); // KHÔNG có [color=...]
      expect(ctrl.activeColorHex, '#E11D48');

      ctrl.toggleBlockType(RichBlockType.h1);
      expect(ctrl.text, 'Xin chào LifeLog'); // KHÔNG có # 
      expect(ctrl.activeBlockType, RichBlockType.h1);

      final saved = ctrl.toRichText();
      expect(saved, '# [b]Xin chào[/b] [c=#E11D48]LifeLog[/c]');
      expect(RichTextFormatter.stripFormatting(saved), 'Xin chào LifeLog');

      // Nạp lại vào controller -> giữ nguyên 100% style & văn bản thuần
      final reloaded = WysiwygRichTextController(richText: saved);
      expect(reloaded.text, 'Xin chào LifeLog');
      expect(reloaded.activeBlockType, RichBlockType.h1);
      reloaded.selection = const TextSelection(baseOffset: 0, extentOffset: 8);
      expect(reloaded.isBoldActive, isTrue);
      reloaded.selection = const TextSelection(baseOffset: 9, extentOffset: 16);
      expect(reloaded.activeColorHex, '#E11D48');

      // Kiểm tra 3 kiểu danh sách: Dot bullet (•), Circle bullet (◦), Numbered list (1. 2.) + tự nối tiếp Enter
      final listCtrl = WysiwygRichTextController(richText: 'Việc A\nViệc B');
      listCtrl.selection =
          TextSelection(baseOffset: 0, extentOffset: listCtrl.text.length);
      listCtrl.toggleBullet('• ');
      expect(listCtrl.text, '• Việc A\n• Việc B');
      listCtrl.toggleBullet('◦ ');
      expect(listCtrl.text, '◦ Việc A\n◦ Việc B');
      listCtrl.toggleNumberedList();
      expect(listCtrl.text, '1. Việc A\n2. Việc B');
      // Nhấn Enter cuối dòng "2. Việc B" -> tự sinh "3. "
      listCtrl.value = TextEditingValue(
        text: '${listCtrl.text}\n',
        selection: TextSelection.collapsed(offset: listCtrl.text.length + 1),
      );
      expect(listCtrl.text, '1. Việc A\n2. Việc B\n3. ');

      // Bấm chọn màu trước khi gõ + bàn phím gửi lại selection trùng -> vẫn giữ nguyên màu khi gõ
      final preColorCtrl = WysiwygRichTextController();
      preColorCtrl.applyColor('#E11D48');
      preColorCtrl.value = const TextEditingValue(
        text: '',
        selection: TextSelection.collapsed(offset: 0),
      );
      preColorCtrl.value = const TextEditingValue(
        text: 'Đỏ',
        selection: TextSelection.collapsed(offset: 2),
      );
      expect(preColorCtrl.toRichText(), '[c=#E11D48]Đỏ[/c]');
      preColorCtrl.dispose();

      // 2. Widget test bên trong KeyboardDismissWrapper: bấm B / Màu / Dot bullet KHÔNG làm mất focus hay mất bôi đen
      final editorCtrl = WysiwygRichTextController(richText: 'Tiêu đề nổi bật');
      final focusNode = FocusNode();
      await tester.pumpWidget(
        KeyboardDismissWrapper(
          child: MaterialApp(
            theme: AppTheme.lightTheme(),
            home: Scaffold(
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: WysiwygRichTextField(
                  controller: editorCtrl,
                  focusNode: focusNode,
                  accent: AppTheme.primaryDeep,
                  labelText: 'Nội dung mẫu',
                  hintText: 'Nhập nội dung...',
                  maxLength: 5000,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byType(TextField));
      await tester.pump();
      expect(focusNode.hasFocus, isTrue);

      editorCtrl.selection = const TextSelection(baseOffset: 0, extentOffset: 7);
      await tester.tap(find.byTooltip('In đậm (Bold)'));
      await tester.pump();
      expect(focusNode.hasFocus, isTrue);
      expect(editorCtrl.isBoldActive, isTrue);
      expect(editorCtrl.text, 'Tiêu đề nổi bật');

      await tester.tap(find.byTooltip('Danh sách chấm tròn (•)'));
      await tester.pump();
      expect(editorCtrl.text, '• Tiêu đề nổi bật');

      await tester.tap(find.byTooltip('Màu chữ'));
      await tester.pumpAndSettle();
      expect(find.text('Xóa màu'), findsOneWidget);

      ctrl.dispose();
      reloaded.dispose();
      listCtrl.dispose();
      editorCtrl.dispose();
      focusNode.dispose();
    },
  );

  testWidgets(
    'v1.3.0 Journal edit, Permanent Note move-section + extraContent & Global Search indexing',
    (tester) async {
      // 1. Kiểm tra Tìm kiếm toàn app hỗ trợ bỏ cú pháp Rich Text & tìm trong Nội dung bổ sung
      final hits = runGlobalAppSearch(
        query: 'bi kip oop',
        journalEntries: [
          JournalEntryModel(
            id: 'j-rich-1',
            content: '**Hôm nay** học xong [color=#2563EB]Flutter[/color]',
            entryDate: '2026-12-12',
            writtenTime: '20:30',
          ),
        ],
        permanentNotes: const [
          PermanentNoteModel(
            id: 'pn-extra-1',
            title: 'Java cơ bản',
            content: '# Ghi chú chính\n- Đóng gói và kế thừa',
            extraContent: '**Bí kíp OOP** nằm ở tính đa hình',
            colorHex: '#14B8A6',
            sectionId: 'sec-1',
          ),
        ],
        permanentNoteSections: const [
          PermanentNoteSectionModel(
            id: 'sec-1',
            title: 'Lập trình',
            colorHex: '#0EA5E9',
          ),
        ],
        moments: const [],
        lifeGoals: const [],
        futureLetters: const [],
        goals: const [],
        todos: const [],
        activities: const [],
        counters: const [],
        metrics: const [],
        calendarEvents: const [],
      );
      expect(hits.length, 1);
      expect(hits.first.id, 'note_pn-extra-1');

      // 2. Widget test JournalTab: chỉnh sửa dòng nhật ký + đổi phần & thêm nội dung bổ sung Ghi chú
      String? editedJournalId;
      String? editedJournalContent;
      JournalMood? editedJournalMood;

      String? updatedNoteId;
      String? updatedNoteSectionId;
      String? updatedNoteExtra;

      final today = AppDateUtils.todayIso();
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: JournalTab(
              selectedDate: today,
              journalEntries: [
                JournalEntryModel(
                  id: 'je-edit-1',
                  content: 'Dòng nhật ký ban đầu',
                  entryDate: today,
                  writtenTime: '09:00',
                  mood: JournalMood.happy,
                ),
              ],
              futureLetters: const [],
              permanentNoteSections: const [
                PermanentNoteSectionModel(
                  id: 'sec-a',
                  title: 'Học tập',
                  colorHex: '#0EA5E9',
                ),
                PermanentNoteSectionModel(
                  id: 'sec-b',
                  title: 'Công việc',
                  colorHex: '#10B981',
                ),
              ],
              permanentNotes: const [
                PermanentNoteModel(
                  id: 'pn-edit-1',
                  title: 'Tài liệu Dart',
                  content: 'Nội dung ghi chú chính',
                  extraContent: 'Lưu ý bổ sung cũ',
                  colorHex: '#0EA5E9',
                  sectionId: null,
                ),
              ],
              lifeGoals: const [],
              onAddJournalEntry: ({required content, required entryDate}) async {},
              onUpdateJournalEntry: ({
                required entryId,
                required content,
                mood,
                clearMood = false,
              }) async {
                editedJournalId = entryId;
                editedJournalContent = content;
                editedJournalMood = mood;
              },
              onDeleteJournalEntry: (_) async {},
              onCreateFutureLetter: ({
                required title,
                required content,
                required deliverDate,
                mediaItems = const [],
                mediaBytesToSave = const {},
              }) async {},
              onUpdateFutureLetter: ({
                required existing,
                required title,
                required content,
                required deliverDate,
                mediaItems,
                mediaBytesToSave = const {},
                removedMediaIds = const [],
              }) async {},
              onMarkFutureLetterRead: (_) async {},
              onArchiveFutureLetter: (_, _) async {},
              onDeleteFutureLetter: (_) async {},
              onOpenMailbox: () {},
              onUpdatePermanentNote: ({
                required noteId,
                title,
                required content,
                extraContent,
                required colorHex,
                iconKey,
                sectionId,
                hasDoneCheckbox,
                isDone,
                mediaItems,
                mediaBytesToSave = const {},
                removedMediaIds = const [],
              }) async {
                updatedNoteId = noteId;
                updatedNoteSectionId = sectionId;
                updatedNoteExtra = extraContent;
              },
              onCreateLifeGoal: ({
                required title,
                note,
                targetMilestone,
                category = LifeGoalCategory.year,
                sectionId,
                steps = const [],
              }) async {},
              onUpdateLifeGoal: ({
                required goalId,
                required title,
                note,
                targetMilestone,
                category = LifeGoalCategory.year,
                sectionId,
                steps,
              }) async {},
              onToggleLifeGoal: (_) async {},
              onDeleteLifeGoal: (_) async {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Mở chi tiết dòng nhật ký -> bấm Chỉnh sửa -> sửa nội dung + cảm xúc
      await tester.tap(find.text('Dòng nhật ký ban đầu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Chỉnh sửa'));
      await tester.pumpAndSettle();
      expect(find.text('Chỉnh sửa dòng nhật ký'), findsOneWidget);
      await tester.tap(find.text('Tự hào').last);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byWidgetPredicate(
          (w) =>
              w is TextField && w.decoration?.labelText == 'Nội dung nhật ký',
        ),
        '**Đã hoàn thành** mọi mục tiêu!',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lưu thay đổi'));
      await tester.pumpAndSettle();
      expect(editedJournalId, 'je-edit-1');
      expect(editedJournalContent, '**Đã hoàn thành** mọi mục tiêu!');
      expect(editedJournalMood, JournalMood.proud);

      // Cuộn xuống Ghi chú Vĩnh viễn -> mở chi tiết kiểm tra khối NỘI DUNG BỔ SUNG -> sửa chuyển Phần & ô bổ sung
      await tester.scrollUntilVisible(
        find.text('Tài liệu Dart'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tài liệu Dart'));
      await tester.pumpAndSettle();
      expect(find.text('NỘI DUNG BỔ SUNG'), findsOneWidget);
      expect(find.text('Lưu ý bổ sung cũ'), findsOneWidget);

      await tester.tap(find.text('Chỉnh sửa'));
      await tester.pumpAndSettle();
      expect(
        find.text('Thuộc phần (chạm để chuyển phần):'),
        findsOneWidget,
      );
      // Chuyển sang phần "Công việc" và cập nhật ô nội dung bổ sung
      await tester.tap(find.text('Công việc').last);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byWidgetPredicate(
          (w) =>
              w is TextField &&
              w.decoration?.labelText == 'Nội dung bổ sung (tùy chọn)',
        ),
        '• Ví dụ bổ sung mới',
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Lưu thay đổi'));
      await tester.tap(find.text('Lưu thay đổi'));
      await tester.pumpAndSettle();
      expect(updatedNoteId, 'pn-edit-1');
      expect(updatedNoteSectionId, 'sec-b');
      expect(updatedNoteExtra, '• Ví dụ bổ sung mới');
    },
  );

  testWidgets(
    'v1.3.0 Permanent Notes support search, sort, star toggle, filters & Future Letter rich title',
    (tester) async {
      final starredCalls = <(String, bool)>[];
      final today = AppDateUtils.todayIso();
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: JournalTab(
              selectedDate: today,
              journalEntries: const [],
              futureLetters: const [],
              permanentNoteSections: const [
                PermanentNoteSectionModel(
                  id: 'sec-eng',
                  title: 'Tiếng Anh',
                  colorHex: '#0EA5E9',
                ),
              ],
              permanentNotes: [
                PermanentNoteModel(
                  id: 'n-z',
                  title: '[b]Zebra Checklist[/b]',
                  content: 'Nội dung ghi chú Z',
                  colorHex: '#14B8A6',
                  updatedAt: DateTime(2026, 12, 10),
                ),
                PermanentNoteModel(
                  id: 'n-a',
                  title: 'Alpha Bí kíp',
                  content: 'Ghi chú quan trọng về Flutter',
                  extraContent: 'Chi tiết mở rộng bổ sung',
                  colorHex: '#F59E0B',
                  updatedAt: DateTime(2026, 12, 12),
                ),
                PermanentNoteModel(
                  id: 'n-sec',
                  title: 'Từ vựng IELTS',
                  content: 'Resilient: kiên cường',
                  colorHex: '#0EA5E9',
                  sectionId: 'sec-eng',
                  isStarred: true,
                  updatedAt: DateTime(2026, 12, 11),
                ),
              ],
              lifeGoals: const [],
              onAddJournalEntry: ({required content, required entryDate}) async {},
              onDeleteJournalEntry: (_) async {},
              onCreateFutureLetter: ({
                required title,
                required content,
                required deliverDate,
                mediaItems = const [],
                mediaBytesToSave = const {},
              }) async {},
              onUpdateFutureLetter: ({
                required existing,
                required title,
                required content,
                required deliverDate,
                mediaItems,
                mediaBytesToSave = const {},
                removedMediaIds = const [],
              }) async {},
              onMarkFutureLetterRead: (_) async {},
              onArchiveFutureLetter: (_, _) async {},
              onDeleteFutureLetter: (_) async {},
              onOpenMailbox: () {},
              onTogglePermanentNoteStarred: (id, starred) async {
                starredCalls.add((id, starred));
              },
              onCreateLifeGoal: ({
                required title,
                note,
                targetMilestone,
                category = LifeGoalCategory.year,
                sectionId,
                steps = const [],
              }) async {},
              onUpdateLifeGoal: ({
                required goalId,
                required title,
                note,
                targetMilestone,
                category = LifeGoalCategory.year,
                sectionId,
                steps,
              }) async {},
              onToggleLifeGoal: (_) async {},
              onDeleteLifeGoal: (_) async {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Cuộn tới khu Ghi chú Vĩnh viễn
      await tester.scrollUntilVisible(
        find.text('Alpha Bí kíp'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      // Tiêu đề có thẻ [b]...[/b] hiển thị sạch KHÔNG lộ thẻ
      expect(find.text('Zebra Checklist'), findsOneWidget);
      expect(find.textContaining('[b]'), findsNothing);

      // Bấm sao trên ghi chú đầu tiên (Alpha Bí kíp) -> lọc "Đánh sao (1)"
      await tester.tap(find.byTooltip('Đánh dấu sao ghi chú').first);
      await tester.pumpAndSettle();
      expect(starredCalls.length, 1);
      expect(starredCalls.first, ('n-a', true));

      await tester.ensureVisible(find.text('Đánh sao (1)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Đánh sao (1)'));
      await tester.pumpAndSettle();
      expect(find.text('Alpha Bí kíp'), findsOneWidget);
      expect(find.text('Zebra Checklist'), findsNothing);

      // Bật "Mọi phần" -> hiện thêm ghi chú đã sao bên phần Tiếng Anh
      await tester.tap(find.text('Mọi phần'));
      await tester.pumpAndSettle();
      expect(find.text('Từ vựng IELTS'), findsOneWidget);

      // Tìm kiếm không dấu trong Ghi chú Vĩnh viễn
      await tester.enterText(
        find.byWidgetPredicate(
          (w) =>
              w is TextField &&
              w.decoration?.hintText == 'Tìm ghi chú theo tiêu đề, nội dung...',
        ),
        'ielts',
      );
      await tester.pumpAndSettle();
      expect(find.text('Từ vựng IELTS'), findsOneWidget);
      expect(find.text('Alpha Bí kíp'), findsNothing);
    },
  );

  test(
    'v1.3.0 Banked XP preservation on delete, ActivityAntiSpamGuard & Backup bankedXp',
    () {
      final now = DateTime(2026, 12, 15, 10, 0, 0);
      final today = '2026-12-15';

      // 1. Cooldown 60 giây chặn bấm +1 liên tục cho cùng 1 hoạt động
      final recentLog = ActivityLogModel(
        id: 'log-1',
        activityId: 'act-run',
        loggedDate: today,
        count: 1,
        createdAt: now.subtract(const Duration(seconds: 25)),
      );
      final blockedCooldown = ActivityAntiSpamGuard.checkCanLog(
        activityId: 'act-run',
        existingLogs: [recentLog],
        loggedDate: today,
        now: now,
      );
      expect(blockedCooldown.allowed, isFalse);
      expect(blockedCooldown.retryAfterSeconds, 35);

      // Qua 60 giây -> cho phép ghi nhận và cộng XP
      final allowedAfterCooldown = ActivityAntiSpamGuard.checkCanLog(
        activityId: 'act-run',
        existingLogs: [recentLog],
        loggedDate: today,
        now: now.add(const Duration(seconds: 40)),
      );
      expect(allowedAfterCooldown.allowed, isTrue);
      expect(allowedAfterCooldown.willGrantXp, isTrue);

      // Xóa log trong phiên rồi bấm lại ngay vẫn bị chặn nhờ recentSessionTimesForActivity
      final blockedAfterDeleteRelog = ActivityAntiSpamGuard.checkCanLog(
        activityId: 'act-run',
        existingLogs: const [],
        loggedDate: today,
        recentSessionTimesForActivity: [now.subtract(const Duration(seconds: 15))],
        recentSessionCountForDate: 1,
        now: now,
      );
      expect(blockedAfterDeleteRelog.allowed, isFalse);
      expect(blockedAfterDeleteRelog.retryAfterSeconds, 45);

      // 2. Trần XP hằng ngày: tối đa 3 lần/hoạt động/ngày & 12 lần/ngày toàn app
      final sixSameActLogs = List.generate(
        6,
        (i) => ActivityLogModel(
          id: 'w-$i',
          activityId: 'act-water',
          loggedDate: today,
          count: 1,
          createdAt: now.subtract(Duration(hours: 6 - i)),
        ),
      );
      expect(
        ActivityAntiSpamGuard.computeCappedActivityXpUnits(sixSameActLogs),
        ActivityAntiSpamGuard.kMaxXpLogsPerActivityPerDay,
      );
      final fourthWaterCheck = ActivityAntiSpamGuard.checkCanLog(
        activityId: 'act-water',
        existingLogs: sixSameActLogs.take(3).toList(),
        loggedDate: today,
        now: now.add(const Duration(minutes: 10)),
      );
      expect(fourthWaterCheck.allowed, isTrue);
      expect(fourthWaterCheck.willGrantXp, isFalse);

      // Giới hạn cứng 10 lần/ngày/hoạt động
      final tenSameActLogs = List.generate(
        10,
        (i) => ActivityLogModel(
          id: 'cap-$i',
          activityId: 'act-water',
          loggedDate: today,
          count: 1,
          createdAt: now.subtract(Duration(minutes: 20 + i * 5)),
        ),
      );
      final blockedDailyCap = ActivityAntiSpamGuard.checkCanLog(
        activityId: 'act-water',
        existingLogs: tenSameActLogs,
        loggedDate: today,
        now: now,
      );
      expect(blockedDailyCap.allowed, isFalse);

      // Tổng tối đa 12 lần hoạt động/ngày trên nhiều hoạt động khác nhau
      final multiActLogs = <ActivityLogModel>[];
      for (int a = 0; a < 6; a++) {
        for (int k = 0; k < 3; k++) {
          multiActLogs.add(
            ActivityLogModel(
              id: 'm-$a-$k',
              activityId: 'act-$a',
              loggedDate: today,
              count: 1,
            ),
          );
        }
      }
      expect(
        ActivityAntiSpamGuard.computeCappedActivityXpUnits(multiActLogs),
        ActivityAntiSpamGuard.kMaxTotalXpActivityLogsPerDay,
      );

      // 3. Bảo toàn XP khi xóa (bankedXp): xóa 3 mục tiêu hoàn thành (+150 XP) vẫn giữ nguyên XP,
      // hoàn thành thêm 1 mục tiêu mới (+50 XP) lập tức tăng lên 200 XP!
      final liveBefore = GamificationSummary.computeLiveXp(
        completedTodosCount: 0,
        allActivityLogs: const [],
        completedGoalsCount: 0,
        metricLogsCount: 0,
        journalEntriesCount: 0,
        momentsCount: 0,
        completedLifeGoalsCount: 3,
      );
      expect(liveBefore, 150);
      final liveAfterDelete = GamificationSummary.computeLiveXp(
        completedTodosCount: 0,
        allActivityLogs: const [],
        completedGoalsCount: 0,
        metricLogsCount: 0,
        journalEntriesCount: 0,
        momentsCount: 0,
        completedLifeGoalsCount: 0,
      );
      final bankedXp = GamificationSummary.computeDeletedXpDelta(
        liveXpBefore: liveBefore,
        liveXpAfter: liveAfterDelete,
      );
      expect(bankedXp, 150);
      final afterDeleteSummary = GamificationSummary.compute(
        totalXp: liveAfterDelete + bankedXp,
        activeDateSet: const {},
      );
      expect(afterDeleteSummary.totalXp, 150);

      final afterNewGoalXp = GamificationSummary.computeLiveXp(
            completedTodosCount: 0,
            allActivityLogs: const [],
            completedGoalsCount: 0,
            metricLogsCount: 0,
            journalEntriesCount: 0,
            momentsCount: 0,
            completedLifeGoalsCount: 1,
          ) +
          bankedXp;
      expect(afterNewGoalXp, 200);

      // 4. BackupService giữ nguyên bankedXp qua encode/decode
      final encoded = BackupService.encodePayload(
        exportedAtIso: '2026-12-15T10:00:00.000',
        collections: const {},
        bankedXp: 350,
      );
      final decoded = BackupService.decodePayload(encoded);
      expect(decoded.bankedXp, 350);
    },
  );

  test(
    'v1.3.0 Section sortSections places newly created first and honors drag sortOrder',
    () {
      final legacyNoteSections = [
        PermanentNoteSectionModel(
          id: 'old',
          title: 'Cũ',
          colorHex: '#14B8A6',
          createdAt: DateTime(2026, 1, 1),
        ),
        PermanentNoteSectionModel(
          id: 'newer',
          title: 'Mới hơn',
          colorHex: '#0EA5E9',
          createdAt: DateTime(2026, 5, 1),
        ),
      ];
      final sortedLegacy =
          PermanentNoteSectionModel.sortSections(legacyNoteSections);
      expect(sortedLegacy.map((s) => s.id).toList(), ['newer', 'old']);

      // Sau khi kéo thả đặt sortOrder: 0, 1, tạo phần mới với sortOrder = -1 sẽ lên đầu!
      final reorderedLifeSections = [
        LifeGoalSectionModel(
          id: 'sec-a',
          title: 'Sự nghiệp',
          colorHex: '#0284C7',
          sortOrder: 1,
          createdAt: DateTime(2026, 1, 1),
        ),
        LifeGoalSectionModel(
          id: 'sec-b',
          title: 'Tài chính',
          colorHex: '#F59E0B',
          sortOrder: 0,
          createdAt: DateTime(2026, 1, 2),
        ),
        LifeGoalSectionModel(
          id: 'sec-new',
          title: 'Du lịch năm 2027',
          colorHex: '#EC4899',
          sortOrder: -1,
          createdAt: DateTime(2026, 12, 15),
        ),
      ];
      final sortedLife =
          LifeGoalSectionModel.sortSections(reorderedLifeSections);
      expect(
        sortedLife.map((s) => s.id).toList(),
        ['sec-new', 'sec-b', 'sec-a'],
      );
    },
  );

  testWidgets(
    'v1.3.0 Life Goals support search, sort, star, filters & draggable sections with ellipsis truncation',
    (tester) async {
      final starredLifeCalls = <(String, bool)>[];
      final today = AppDateUtils.todayIso();
      const longNoteSectionTitle =
          'Phần Ghi Chú Rất Dài Về Kiến Thức Lập Trình Flutter Và Hệ Thống Phân Tán';
      const longLifeSectionTitle =
          'Phần Mục Tiêu Cuộc Đời Dài Ngoằng Về Tự Do Tài Chính Và Khám Phá Thế Giới';

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: JournalTab(
              selectedDate: today,
              journalEntries: const [],
              futureLetters: const [],
              permanentNoteSections: [
                PermanentNoteSectionModel(
                  id: 'p-old',
                  title: 'Học tập',
                  colorHex: '#14B8A6',
                  createdAt: DateTime(2026, 1, 1),
                ),
                PermanentNoteSectionModel(
                  id: 'p-new',
                  title: longNoteSectionTitle,
                  colorHex: '#0EA5E9',
                  createdAt: DateTime(2026, 12, 15),
                ),
              ],
              permanentNotes: const [],
              lifeGoalSections: [
                LifeGoalSectionModel(
                  id: 'l-old',
                  title: 'Sức khỏe',
                  colorHex: '#10B981',
                  createdAt: DateTime(2026, 1, 1),
                ),
                LifeGoalSectionModel(
                  id: 'l-new',
                  title: longLifeSectionTitle,
                  colorHex: '#F59E0B',
                  createdAt: DateTime(2026, 12, 15),
                ),
              ],
              lifeGoals: [
                LifeGoalModel(
                  id: 'g-zeta',
                  title: 'Zeta Chạy marathon 42km',
                  note: 'Tập đều mỗi tuần',
                  category: LifeGoalCategory.year,
                  steps: const [
                    LifeGoalStep(id: 's1', title: 'Chạy 10km', isDone: true),
                    LifeGoalStep(id: 's2', title: 'Chạy 21km', isDone: false),
                  ],
                  isCompleted: false,
                  createdAt: DateTime(2026, 12, 10),
                ),
                LifeGoalModel(
                  id: 'g-alpha',
                  title: 'Alpha Đọc 30 cuốn sách kinh điển',
                  category: LifeGoalCategory.lifetime,
                  isCompleted: false,
                  isStarred: false,
                  createdAt: DateTime(2026, 12, 12),
                ),
                LifeGoalModel(
                  id: 'g-done',
                  title: 'Hoàn thành bằng lái xe B2',
                  category: LifeGoalCategory.year,
                  isCompleted: true,
                  createdAt: DateTime(2026, 11, 1),
                ),
              ],
              onAddJournalEntry: ({required content, required entryDate}) async {},
              onDeleteJournalEntry: (_) async {},
              onCreateFutureLetter: ({
                required title,
                required content,
                required deliverDate,
                mediaItems = const [],
                mediaBytesToSave = const {},
              }) async {},
              onUpdateFutureLetter: ({
                required existing,
                required title,
                required content,
                required deliverDate,
                mediaItems,
                mediaBytesToSave = const {},
                removedMediaIds = const [],
              }) async {},
              onMarkFutureLetterRead: (_) async {},
              onArchiveFutureLetter: (_, _) async {},
              onDeleteFutureLetter: (_) async {},
              onOpenMailbox: () {},
              onToggleLifeGoalStarred: (id, starred) async {
                starredLifeCalls.add((id, starred));
              },
              onCreateLifeGoal: ({
                required title,
                note,
                targetMilestone,
                category = LifeGoalCategory.lifetime,
                sectionId,
                steps = const [],
              }) async {},
              onUpdateLifeGoal: ({
                required goalId,
                required title,
                note,
                targetMilestone,
                category = LifeGoalCategory.lifetime,
                sectionId,
                steps,
              }) async {},
              onToggleLifeGoal: (_) async {},
              onDeleteLifeGoal: (_) async {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Cuộn tới khu Ghi chú -> xác nhận phần tạo mới đứng đầu & TextOverflow.ellipsis hoạt động
      await tester.scrollUntilVisible(
        find.text(longNoteSectionTitle),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      final longNoteText = tester.widget<Text>(find.text(longNoteSectionTitle));
      expect(longNoteText.overflow, TextOverflow.ellipsis);
      expect(longNoteText.maxLines, 1);

      // 2. Cuộn xuống khu Mục tiêu Cuộc đời
      await tester.scrollUntilVisible(
        find.text('Zeta Chạy marathon 42km'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.byType(ReorderableListView), findsWidgets);

      // 3. Mặc định: ưu tiên mục chưa xong (viết trước hiện trước -> g-zeta 10/12 đứng đầu, g-alpha 12/12 thứ 2, g-done đã xong xuống dưới cùng!)
      expect(find.text('Mặc định'), findsOneWidget);
      final zetaTop = tester.getTopLeft(find.text('Zeta Chạy marathon 42km')).dy;
      final alphaTop =
          tester.getTopLeft(find.text('Alpha Đọc 30 cuốn sách kinh điển')).dy;
      final doneTop =
          tester.getTopLeft(find.text('Hoàn thành bằng lái xe B2')).dy;
      expect(zetaTop, lessThan(alphaTop));
      expect(alphaTop, lessThan(doneTop));

      await tester.tap(find.byTooltip('Đánh dấu sao mục tiêu').first);
      await tester.pumpAndSettle();
      expect(starredLifeCalls.length, 1);
      expect(starredLifeCalls.first, ('g-zeta', true));

      await tester.ensureVisible(find.text('Đánh sao (1)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Đánh sao (1)'));
      await tester.pumpAndSettle();
      expect(find.text('Zeta Chạy marathon 42km'), findsOneWidget);
      expect(find.text('Alpha Đọc 30 cuốn sách kinh điển'), findsNothing);

      // 4. Lọc "Có lộ trình" -> chỉ hiện Zeta Chạy marathon 42km
      await tester.tap(find.text('Có lộ trình'));
      await tester.pumpAndSettle();
      expect(find.text('Zeta Chạy marathon 42km'), findsOneWidget);
      expect(find.text('Alpha Đọc 30 cuốn sách kinh điển'), findsNothing);

      // 5. Lọc "Đã xong" -> chỉ hiện Hoàn thành bằng lái xe B2
      await tester.tap(find.text('Đã xong'));
      await tester.pumpAndSettle();
      expect(find.text('Hoàn thành bằng lái xe B2'), findsOneWidget);
      expect(find.text('Zeta Chạy marathon 42km'), findsNothing);

      // 6. Quay lại Tất cả & kiểm tra Tìm kiếm chính xác theo cụm từ
      await tester.tap(find.text('Tất cả (3)'));
      await tester.pumpAndSettle();

      final lifeSearchField = find.byWidgetPredicate(
        (w) =>
            w is TextField &&
            w.decoration?.hintText == 'Tìm mục tiêu, lộ trình, ghi chú...',
      );
      // Nhập cụm chính xác "chạy marathon" -> khớp
      await tester.enterText(lifeSearchField, 'chạy marathon');
      await tester.pumpAndSettle();
      expect(find.text('Zeta Chạy marathon 42km'), findsOneWidget);
      expect(find.text('Alpha Đọc 30 cuốn sách kinh điển'), findsNothing);

      // Nhập 2 từ rời không liền nhau "zeta 42km" -> KHÔNG khớp theo luật tìm cụm chính xác
      await tester.enterText(lifeSearchField, 'zeta 42km');
      await tester.pumpAndSettle();
      expect(find.text('Zeta Chạy marathon 42km'), findsNothing);
      expect(find.text('Xóa bộ lọc mục tiêu'), findsOneWidget);
    },
  );

  test(
    'v1.3.0 Default + custom section tab order persists dragged default tabs & places brand-new section first',
    () {
      final noteSections = [
        PermanentNoteSectionModel(
          id: 'n-old',
          title: 'Học tập',
          colorHex: '#14B8A6',
          createdAt: DateTime(2026, 1, 1),
        ),
        PermanentNoteSectionModel(
          id: 'n-new',
          title: 'Ý tưởng mới',
          colorHex: '#0EA5E9',
          createdAt: DateTime(2026, 12, 15),
        ),
      ];
      // Người dùng đã kéo "Ghi chú chung" ra sau "Học tập", rồi tạo thêm "Ý tưởng mới"
      final resolvedNotes = PermanentNoteSectionModel.resolveTabOrder(
        customSections: noteSections,
        savedOrder: const ['n-old', PermanentNoteSectionModel.kGeneralTabId],
      );
      expect(
        resolvedNotes,
        ['n-new', 'n-old', PermanentNoteSectionModel.kGeneralTabId],
      );

      final lifeSections = [
        LifeGoalSectionModel(
          id: 'l-fin',
          title: 'Tài chính',
          colorHex: '#F59E0B',
          createdAt: DateTime(2026, 2, 1),
        ),
        LifeGoalSectionModel(
          id: 'l-travel',
          title: 'Du lịch',
          colorHex: '#EC4899',
          createdAt: DateTime(2026, 12, 15),
        ),
      ];
      final resolvedLife = LifeGoalSectionModel.resolveTabOrder(
        customSections: lifeSections,
        savedOrder: [
          LifeGoalSectionModel.categoryTabId(LifeGoalCategory.year),
          'l-fin',
          LifeGoalSectionModel.kAllTabId,
          LifeGoalSectionModel.categoryTabId(LifeGoalCategory.shortTerm),
          LifeGoalSectionModel.categoryTabId(LifeGoalCategory.lifetime),
        ],
      );
      expect(resolvedLife.first, 'l-travel');
      expect(
        resolvedLife[1],
        LifeGoalSectionModel.categoryTabId(LifeGoalCategory.year),
      );
      expect(resolvedLife[2], 'l-fin');
      expect(resolvedLife[3], LifeGoalSectionModel.kAllTabId);
    },
  );

  testWidgets(
    'v1.3.0 Tapping Streak on XpStreakCard opens Duolingo-style Streak Calendar with active, frozen & missed days',
    (tester) async {
      // 7 ngày liên tiếp (01..07/12) tặng +1 Khiên băng, lỡ 08/12 (đóng băng!),
      // hoạt động 09/12, lỡ 10/12 (hết khiên -> bỏ lỡ!), hoạt động 11..15/12 (5 ngày streak)
      final activeSet = <String>{
        '2026-12-01',
        '2026-12-02',
        '2026-12-03',
        '2026-12-04',
        '2026-12-05',
        '2026-12-06',
        '2026-12-07',
        '2026-12-09',
        '2026-12-11',
        '2026-12-12',
        '2026-12-13',
        '2026-12-14',
        '2026-12-15',
      };
      final now = DateTime(2026, 12, 15);
      final summary = GamificationSummary.compute(
        totalXp: 420,
        activeDateSet: activeSet,
        nowOverride: now,
      );

      expect(summary.classifyDate('2026-12-15', nowOverride: now),
          StreakCalendarDayState.active);
      expect(summary.classifyDate('2026-12-08', nowOverride: now),
          StreakCalendarDayState.frozen);
      expect(summary.classifyDate('2026-12-10', nowOverride: now),
          StreakCalendarDayState.missed);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: SingleChildScrollView(
              child: XpStreakCard(summary: summary),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Chạm hàng Streak để mở Lịch Streak kiểu Duolingo
      await tester.tap(find.text('ngày streak'));
      await tester.pumpAndSettle();

      expect(find.text('5 ngày Streak'), findsOneWidget);
      expect(find.text('Ngày hoạt động'), findsOneWidget);
      expect(find.text('Đóng băng'), findsWidgets);
      expect(find.text('Bỏ lỡ'), findsWidgets);
      expect(find.text('Tổng hoạt động'), findsOneWidget);
      expect(find.text('13 ngày'), findsOneWidget);
    },
  );

  test(
    'v1.3.0 Wrapped activeDaysCount includes Matrix, Metrics & Group check-ins matching StatsTab',
    () {
      // 5 ngày từ Todo (11..15/12) + 1 ngày chỉ có Chỉ số (09/12) = 6 ngày tổng hoạt động (trong khi streak = 5)
      final wrapped = LifeLogWrappedStats.compute(
        year: 2026,
        month: 12,
        activities: const [],
        allActivityLogs: const [],
        allTodos: const [
          DailyTodoModel(
            id: 't1',
            title: 'Việc 1',
            targetDate: '2026-12-11',
            isCompleted: true,
          ),
          DailyTodoModel(
            id: 't2',
            title: 'Việc 2',
            targetDate: '2026-12-12',
            isCompleted: true,
          ),
          DailyTodoModel(
            id: 't3',
            title: 'Việc 3',
            targetDate: '2026-12-13',
            isCompleted: true,
          ),
          DailyTodoModel(
            id: 't4',
            title: 'Việc 4',
            targetDate: '2026-12-14',
            isCompleted: true,
          ),
          DailyTodoModel(
            id: 't5',
            title: 'Việc 5',
            targetDate: '2026-12-15',
            isCompleted: true,
          ),
        ],
        allJournalEntries: const [],
        allMoments: const [],
        allLifeGoals: const [],
        allMetricLogs: const [
          MetricLogModel(
            id: 'ml-1',
            metricId: 'm-weight',
            value: 65.0,
            recordedDate: '2026-12-09',
          ),
        ],
        allGoals: [
          EisenhowerGoalModel(
            id: 'eg-1',
            title: 'Xong dự án',
            quadrant: EisenhowerQuadrant.doFirst,
            isCompleted: true,
            completedAt: DateTime(2026, 12, 8),
          ),
        ],
      );
      expect(wrapped.activeDaysCount, 7);
      // 5 todos (50) + 1 metric (5) + 1 eisenhower goal (15) = 70 XP
      expect(wrapped.estimatedPeriodXp, 70);
    },
  );

  test(
    'AppSystemRulesConfig 7 XP sources, updated XP deduction/banking policy & GlobalSearch tab indices without Study module',
    () {
      // 1. Bảng màu chữ WYSIWYG 20 màu chuẩn + hỗ trợ mã HEX 16 triệu màu
      expect(RichTextFormatter.paletteColors.length, 20);
      expect(
        RichTextFormatter.resolveColorHex('#1A2B3C', isDark: false),
        const Color(0xFF1A2B3C),
      );

      // 2. AppSystemRulesConfig tùy chỉnh 7 nguồn XP, Khiên băng & Nhắc sao lưu
      const customRules = AppSystemRulesConfig(
        xpPerTodo: 25,
        xpPerActivity: 12,
        xpPerGoal: 20,
        xpPerMetricLog: 6,
        xpPerJournal: 18,
        xpPerMoment: 30,
        xpPerLifeGoal: 80,
        streakDaysPerFreeze: 5,
        maxStreakFreezes: 4,
        backupReminderDays: 14,
        adminContactEmail: 'custom@lifelog.app',
      );
      final rulesRoundTrip =
          AppSystemRulesConfig.fromMap(customRules.toJsonMap());
      expect(rulesRoundTrip.xpPerTodo, 25);
      expect(rulesRoundTrip.xpPerActivity, 12);
      expect(rulesRoundTrip.xpPerGoal, 20);
      expect(rulesRoundTrip.xpPerMetricLog, 6);
      expect(rulesRoundTrip.xpPerJournal, 18);
      expect(rulesRoundTrip.xpPerMoment, 30);
      expect(rulesRoundTrip.xpPerLifeGoal, 80);
      expect(rulesRoundTrip.streakDaysPerFreeze, 5);
      expect(rulesRoundTrip.maxStreakFreezes, 4);
      expect(rulesRoundTrip.backupReminderDays, 14);
      expect(rulesRoundTrip.adminContactEmail, 'custom@lifelog.app');

      // 3. Quy tắc XP:
      // - Hoàn thành: 2 Todo (50) + 1 Journal (18) + 1 LifeGoal (80) = 148 XP
      final baseLiveXp = GamificationSummary.computeLiveXp(
        completedTodosCount: 2,
        allActivityLogs: const [],
        completedGoalsCount: 0,
        metricLogsCount: 0,
        journalEntriesCount: 1,
        momentsCount: 0,
        completedLifeGoalsCount: 1,
        rules: rulesRoundTrip,
      );
      expect(baseLiveXp, 148);

      // - Hủy hoàn thành 1 Todo (không bank) -> trừ đúng 25 XP
      final afterUncheckTodo = GamificationSummary.computeLiveXp(
        completedTodosCount: 1,
        allActivityLogs: const [],
        completedGoalsCount: 0,
        metricLogsCount: 0,
        journalEntriesCount: 1,
        momentsCount: 0,
        completedLifeGoalsCount: 1,
        rules: rulesRoundTrip,
      );
      expect(afterUncheckTodo, 123);

      // - Xóa 1 Nhật ký (không bank) -> trừ đúng 18 XP
      final afterDeleteJournal = GamificationSummary.computeLiveXp(
        completedTodosCount: 2,
        allActivityLogs: const [],
        completedGoalsCount: 0,
        metricLogsCount: 0,
        journalEntriesCount: 0,
        momentsCount: 0,
        completedLifeGoalsCount: 1,
        rules: rulesRoundTrip,
      );
      expect(afterDeleteJournal, 130);

      // - Xóa 1 Todo đã hoàn thành (CÓ bank theo customRules) -> tổng XP giữ nguyên 148
      final liveAfterDeleteDoneTodo = GamificationSummary.computeLiveXp(
        completedTodosCount: 1,
        allActivityLogs: const [],
        completedGoalsCount: 0,
        metricLogsCount: 0,
        journalEntriesCount: 1,
        momentsCount: 0,
        completedLifeGoalsCount: 1,
        rules: rulesRoundTrip,
      );
      final bankedTodo = GamificationSummary.computeDeletedXpDelta(
        liveXpBefore: baseLiveXp,
        liveXpAfter: liveAfterDeleteDoneTodo,
      );
      expect(bankedTodo, 25);
      expect(liveAfterDeleteDoneTodo + bankedTodo, 148);

      // - Xóa 1 Mục tiêu cuộc đời đã hoàn thành (CÓ bank theo customRules) -> tổng XP giữ nguyên 148
      final liveAfterDeleteDoneLifeGoal = GamificationSummary.computeLiveXp(
        completedTodosCount: 2,
        allActivityLogs: const [],
        completedGoalsCount: 0,
        metricLogsCount: 0,
        journalEntriesCount: 1,
        momentsCount: 0,
        completedLifeGoalsCount: 0,
        rules: rulesRoundTrip,
      );
      final bankedLifeGoal = GamificationSummary.computeDeletedXpDelta(
        liveXpBefore: baseLiveXp,
        liveXpAfter: liveAfterDeleteDoneLifeGoal,
      );
      expect(bankedLifeGoal, 80);
      expect(liveAfterDeleteDoneLifeGoal + bankedLifeGoal, 148);

      // 4. Backup reminder interval tôn trọng customRules
      final backupStatus = BackupService.evaluateReminderStatus(
        lastBackupAt: DateTime(2026, 12, 1),
        firstSeenAt: DateTime(2026, 11, 1),
        now: DateTime(2026, 12, 16),
        reminderIntervalDays: rulesRoundTrip.backupReminderDays,
      );
      expect(backupStatus.isOverdue, isTrue);

      // 5. GlobalSearch trỏ đúng chỉ số tab mới sau khi thêm Học tập (Tab 3) & Kho Lưu Trữ (Tab 6):
      //    Học tập = 3, Chỉ số = 4, Khoảnh khắc = 5, Kho lưu trữ = 6, Lịch = 7
      final searchHits = runGlobalAppSearch(
        query: 'Kỷ niệm đặc biệt',
        journalEntries: const [],
        permanentNotes: const [],
        permanentNoteSections: const [],
        moments: const [
          MomentModel(
            id: 'm1',
            caption: 'Kỷ niệm đặc biệt ở Đà Lạt',
            momentDate: '2026-12-18',
            momentTime: '09:00',
            photoIds: <String>[],
          ),
        ],
        lifeGoals: const [],
        futureLetters: const [],
        goals: const [],
        todos: const [],
        activities: const [],
        counters: const [],
        metrics: const [
          MetricModel(
            id: 'mt1',
            name: 'Kỷ niệm đặc biệt BMI',
            unit: 'kg',
            colorHex: '#10B981',
            isArchived: false,
          ),
        ],
        calendarEvents: const [
          CalendarEventModel(
            id: 'ev1',
            title: 'Kỷ niệm đặc biệt cuối năm',
            eventDate: '2026-12-25',
            isRecurringYearly: false,
          ),
        ],
      );
      expect(
        searchHits.any((h) => h.id == 'metric_mt1' && h.targetTabIndex == 4),
        isTrue,
      );
      expect(
        searchHits.any((h) => h.id == 'moment_m1' && h.targetTabIndex == 5),
        isTrue,
      );
      expect(
        searchHits.any((h) => h.id == 'cal_ev1' && h.targetTabIndex == 7),
        isTrue,
      );
    },
  );

  testWidgets(
    'WYSIWYG 20+16M color picker, AppSystemRulesCmsSheet (7 XP sources, no Study) & AppGuideSheet without German study',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2280);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(tester.view.reset);

      final richCtrl = WysiwygRichTextController(richText: 'Nhật ký đẹp');
      addTearDown(richCtrl.dispose);
      AppSystemRulesConfig? savedRules;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: Builder(
              builder: (ctx) => Column(
                children: [
                  WysiwygFormattingToolbar(controller: richCtrl),
                  FilledButton(
                    onPressed: () => showAppSystemRulesCmsSheet(
                      context: ctx,
                      initialRules: AppSystemRulesConfig.defaults,
                      onSaveRules: (r) async => savedRules = r,
                    ),
                    child: const Text('Mở Quy tắc App'),
                  ),
                  FilledButton(
                    onPressed: () => showAppGuideSheet(ctx),
                    child: const Text('Mở Hướng dẫn'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Thanh định dạng WYSIWYG mở bảng 20 màu chữ + nút 16M màu
      await tester.tap(find.byTooltip('Màu chữ'));
      await tester.pumpAndSettle();
      expect(find.text('16M màu'), findsOneWidget);
      expect(find.byTooltip('Đỏ rực rỡ'), findsOneWidget);
      expect(find.byTooltip('Xám than đậm'), findsOneWidget);
      await tester.tap(find.byTooltip('Màu chữ'));
      await tester.pumpAndSettle();

      // 2. Bảng Quy tắc Hệ thống Toàn App giữ đủ 7 nguồn XP & không còn Học Tiếng Đức
      await tester.tap(find.text('Mở Quy tắc App'));
      await tester.pumpAndSettle();
      expect(find.text('Quy tắc Hệ thống Toàn App'), findsOneWidget);
      expect(find.textContaining('7 nguồn kỷ luật'), findsOneWidget);
      expect(find.textContaining('Tiếng Đức'), findsNothing);
      await tester.tap(find.byIcon(Icons.add_circle_outline_rounded).first);
      await tester.pumpAndSettle();
      expect(find.text('+11 XP'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Lưu Quy tắc App'),
        280,
        scrollable: find.descendant(
          of: find.byType(CustomScrollView).last,
          matching: find.byType(Scrollable),
        ).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lưu Quy tắc App'));
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(savedRules?.xpPerTodo, 11);

      // 3. Hướng dẫn hiển thị mục Học tập & Album Từ vựng mới
      await tester.tap(find.text('Mở Hướng dẫn'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.textContaining('Học tập & Album Từ vựng'),
        300,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Học tập & Album Từ vựng'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close_rounded).last);
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'StatsTab displays 12-month Activity vs All-App 7-source toggle + Monthly breakdown, Weekly Rhythm & active-only % without Study analytics',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2280);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(tester.view.reset);

      final year = DateTime.now().year;
      final ym = '$year-05';

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: StatsTab(
              activities: const [
                ActivityModel(
                  id: 'act_active',
                  name: 'Chạy bộ',
                  colorHex: '#10B981',
                  showWeek: true,
                  showMonth: true,
                  showYear: true,
                  showTotal: true,
                  isArchived: false,
                ),
                ActivityModel(
                  id: 'act_archived',
                  name: 'Cũ đã ẩn',
                  colorHex: '#64748B',
                  showWeek: false,
                  showMonth: true,
                  showYear: true,
                  showTotal: true,
                  isArchived: true,
                ),
              ],
              allActivityLogs: [
                ActivityLogModel(
                  id: 'l1',
                  activityId: 'act_active',
                  loggedDate: '$ym-04',
                  count: 2,
                ),
                ActivityLogModel(
                  id: 'l2',
                  activityId: 'act_archived',
                  loggedDate: '$ym-05',
                  count: 2,
                ),
              ],
              allTodos: [
                DailyTodoModel(
                  id: 'td1',
                  title: 'Đọc sách 20 trang',
                  targetDate: '$ym-04',
                  isCompleted: true,
                ),
              ],
              allGoals: const [],
              metrics: const [],
              allMetricLogs: const [],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Chuyển sang chế độ Toàn app 7 nguồn & chạm cột T5 xem chi tiết tháng
      expect(find.textContaining('Toàn app 7 nguồn'), findsOneWidget);
      await tester.tap(find.textContaining('Toàn app 7 nguồn'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('T5').first,
        220,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('T5').first);
      await tester.pumpAndSettle();
      expect(find.textContaining('Chi tiết Tháng 5/$year'), findsOneWidget);
      expect(find.textContaining('Học Đức'), findsNothing);

      // 2. Không còn thẻ Thống kê Học Tiếng Đức; vẫn hiển thị Nhịp điệu Tuần
      expect(find.textContaining('Tiếng Đức'), findsNothing);
      await tester.scrollUntilVisible(
        find.text('Nhịp điệu Tuần & Hiệu suất Kỷ luật'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Nhịp điệu Tuần & Hiệu suất Kỷ luật'), findsOneWidget);

      // 3. Bảng tổng kết Hoạt động chia chuẩn 100% cho hoạt động đang theo dõi
      await tester.scrollUntilVisible(
        find.text('Bảng tổng kết Hoạt động ($year)'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('2 lần (100%)'), findsOneWidget);
    },
  );

  test(
    'Personal Local Vault: nested folders (Meme > Meme Mèo), circular move guard, multi-format detection, lossless bytes & GlobalSearch Tab 5',
    () async {
      SharedPreferences.setMockInitialValues({});
      // 1. Nhận diện chính xác đa định dạng tệp (Video, Ảnh, Ghi âm, Tài liệu, Khác)
      final mp4 = VaultFileTypeHelper.resolve(fileName: 'meme_meo_hai.MP4');
      expect(mp4.kind, VaultMediaKind.video);
      expect(mp4.ext, 'mp4');
      expect(mp4.mimeType, 'video/mp4');

      final m4a = VaultFileTypeHelper.resolve(fileName: 'ghi_am_meo_vat.m4a');
      expect(m4a.kind, VaultMediaKind.audio);
      expect(m4a.mimeType, 'audio/mp4');

      final png = VaultFileTypeHelper.resolve(fileName: 'anh_hd.png');
      expect(png.kind, VaultMediaKind.image);

      final pdf = VaultFileTypeHelper.resolve(fileName: 'huong_dan.pdf');
      expect(pdf.kind, VaultMediaKind.document);
      expect(VaultFileTypeHelper.isTextPreviewable('pdf'), isFalse);
      expect(VaultFileTypeHelper.isTextPreviewable('txt'), isTrue);

      final zip = VaultFileTypeHelper.resolve(fileName: 'kho_tai_nguyen.zip');
      expect(zip.kind, VaultMediaKind.other);

      // 2. Tạo cấu trúc phân cấp nhiều tầng: Meme -> Meme Mèo -> Clip 2026 & kiểm tra kéo thả sắp xếp Phần
      final svc = VaultLocalService(uid: 'vault_unit_test_uid');
      await svc.load();
      final memeFolder = await svc.createFolder(
        name: 'Meme',
        colorHex: '#F59E0B',
        iconKey: 'smile',
        description: 'Kho video & ảnh meme hài',
      );
      final tipsFolder = await svc.createFolder(
        name: 'Mẹo vặt',
        colorHex: '#10B981',
        iconKey: 'idea',
      );
      // Kéo thả đổi thứ tự 2 Phần gốc trên taskbar: đặt Meme lên trước Mẹo vặt
      await svc.reorderSiblingFolders(
        parentId: null,
        orderedFolderIds: [memeFolder.id, tipsFolder.id],
      );
      expect(
        svc.snapshot.childFoldersOf(null).map((f) => f.id).toList(),
        [memeFolder.id, tipsFolder.id],
      );
      await svc.reorderSiblingFolders(
        parentId: null,
        orderedFolderIds: [tipsFolder.id, memeFolder.id],
      );
      expect(
        svc.snapshot.childFoldersOf(null).map((f) => f.id).toList(),
        [tipsFolder.id, memeFolder.id],
      );

      final catSub = await svc.createFolder(
        name: 'Meme Mèo',
        parentId: memeFolder.id,
        colorHex: '#EC4899',
        iconKey: 'camera',
      );
      final deepSub = await svc.createFolder(
        name: 'Clip 2026',
        parentId: catSub.id,
        colorHex: '#0EA5E9',
        iconKey: 'star',
      );

      expect(svc.snapshot.folderPathLabel(deepSub.id), 'Meme › Meme Mèo › Clip 2026');
      // Cấm di chuyển thư mục cha vào chính nó hoặc vào mục con cháu của nó
      expect(
        svc.snapshot.canMoveFolder(
          folderId: memeFolder.id,
          targetParentId: memeFolder.id,
        ),
        isFalse,
      );
      expect(
        svc.snapshot.canMoveFolder(
          folderId: memeFolder.id,
          targetParentId: deepSub.id,
        ),
        isFalse,
      );
      expect(
        svc.snapshot.canMoveFolder(
          folderId: deepSub.id,
          targetParentId: memeFolder.id,
        ),
        isTrue,
      );

      // 3. Import dữ liệu byte gốc (giả lập video + ghi âm + file txt) giữ nguyên 100% byte không nén
      final rawVideoBytes = Uint8List.fromList(List<int>.generate(2048, (i) => i % 251));
      final vidItem = await svc.importLocalFile(
        bytes: rawVideoBytes,
        originalFileName: 'meo_nhay_mua.mp4',
        folderId: catSub.id,
        customTitle: 'Mèo nhảy múa cực hài',
        note: 'Xem lại mỗi khi stress',
      );
      expect(vidItem, isNotNull);
      expect(vidItem!.sizeBytes, 2048);
      expect(vidItem.kind, VaultMediaKind.video);
      final readBackVideo = await svc.readItemBytes(vidItem);
      expect(readBackVideo, orderedEquals(rawVideoBytes));

      final txtBytes = Uint8List.fromList(utf8.encode('Mẹo vặt: dùng chanh làm sạch ấm siêu tốc!'));
      final txtItem = await svc.importLocalFile(
        bytes: txtBytes,
        originalFileName: 'meo_vat_bep.txt',
        folderId: deepSub.id,
      );
      expect(txtItem, isNotNull);
      expect(txtItem!.kind, VaultMediaKind.document);
      final txtPreview = await svc.readItemTextPreview(txtItem);
      expect(txtPreview, contains('Mẹo vặt: dùng chanh làm sạch ấm siêu tốc!'));

      // Thống kê đệ quy & itemsInSubtree ở Phần cha `Meme` cộng đủ cả mục nhỏ con cháu
      final memeStats = svc.snapshot.statsForFolder(memeFolder.id);
      expect(memeStats.directSubfolders, 1);
      expect(memeStats.totalSubfolders, 2);
      expect(memeStats.totalItems, 2);
      expect(memeStats.totalBytes, 2048 + txtBytes.length);
      expect(svc.snapshot.itemsInSubtree(memeFolder.id).length, 2);

      // 4. GlobalSearch lập chỉ mục cả Thư mục lẫn Tệp Kho Lưu Trữ trỏ đúng Tab 6 & folderId
      final vaultHits = runGlobalAppSearch(
        query: 'Mèo nhảy múa',
        journalEntries: const [],
        permanentNotes: const [],
        permanentNoteSections: const [],
        moments: const [],
        lifeGoals: const [],
        futureLetters: const [],
        goals: const [],
        todos: const [],
        activities: const [],
        counters: const [],
        metrics: const [],
        calendarEvents: const [],
        vaultCatalog: svc.snapshot,
      );
      expect(
        vaultHits.any(
          (h) =>
              h.id == 'vault_item_${vidItem.id}' &&
              h.category == SearchResultCategory.vault &&
              h.targetTabIndex == 6 &&
              h.targetVaultFolderId == catSub.id,
        ),
        isTrue,
      );

      // 5. Xóa đệ quy Phần cha dọn sạch toàn bộ mục con & tệp
      final delRes = await svc.deleteFolderRecursive(memeFolder.id);
      expect(delRes.deletedFolders, 3);
      expect(delRes.deletedItems, 2);
      expect(svc.snapshot.folders.map((f) => f.id).toList(), [tipsFolder.id]);
      expect(svc.snapshot.items, isEmpty);
      svc.dispose();
    },
  );

  testWidgets(
    'VaultTab renders Moments-style inline Feed (Video/Audio/Text visible directly), draggable Phần & Mục nhỏ taskbars, Feed/Grid toggle, Upload & Voice Recorder',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(1080, 2280);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(tester.view.reset);

      final svc = VaultLocalService(uid: 'vault_widget_test_uid');
      await svc.load();
      addTearDown(svc.dispose);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: VaultTab(
              service: svc,
              onNotify: (_, {color = kVaultGold}) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Hiện tiêu đề Kho Lưu Trữ Cá Nhân, thanh Phần đầu trang (Tất cả + Phần mới) & gợi ý tạo nhanh
      expect(find.text('Kho Lưu Trữ Cá Nhân'), findsOneWidget);
      expect(find.text('Tất cả'), findsOneWidget);
      expect(find.text('+ Phần mới'), findsOneWidget);
      expect(find.text('+ Meme hài'), findsOneWidget);

      // 2. Bấm tạo nhanh Phần "Meme hài" -> xuất hiện ngay trên thanh Phần đầu trang & mở thanh Mục nhỏ bên dưới
      await tester.tap(find.text('+ Meme hài'));
      await tester.pumpAndSettle();
      expect(find.text('Meme hài'), findsWidgets);
      expect(find.text('+ Mục nhỏ'), findsOneWidget);

      // 3. Tạo Mục nhỏ "Meme Mèo" ngay trên thanh Mục nhỏ bên trong "Meme hài"
      await tester.tap(find.text('+ Mục nhỏ'));
      await tester.pumpAndSettle();
      expect(find.text('Tạo Mục nhỏ trong "Meme hài"'), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextField, 'Tên mục nhỏ *'),
        'Meme Mèo',
      );
      await tester.tap(find.text('Tạo Mục nhỏ').last);
      await tester.pumpAndSettle();
      expect(find.text('Meme Mèo'), findsOneWidget);

      // 4. Tải 2 mục (Ghi chú mẹo TXT + Ghi âm M4A) vào "Meme Mèo" -> hiện TRỰC TIẾP trên dòng Feed kiểu Khoảnh khắc
      final catSub = svc.snapshot.folders.firstWhere((f) => f.name == 'Meme Mèo');
      await svc.importLocalFile(
        bytes: Uint8List.fromList(utf8.encode('Mẹo hay: dùng giấm trắng tẩy sạch kính cực nhanh!')),
        originalFileName: 'meo_tay_kinh.txt',
        folderId: catSub.id,
        customTitle: 'Mẹo tẩy kính sáng bóng',
      );
      await svc.importLocalFile(
        bytes: Uint8List.fromList(List<int>.filled(1024, 7)),
        originalFileName: 'doan_thoai_hai.m4a',
        folderId: catSub.id,
        customTitle: 'Đoạn thoại hài cực mạnh',
      );
      await tester.pumpAndSettle();

      // Đang ở Phần cha "Meme hài" vẫn hiện trực tiếp nội dung mục con kiểu Khoảnh khắc (chữ TXT & trình phát ghi âm)
      expect(find.text('Mẹo tẩy kính sáng bóng'), findsOneWidget);
      expect(find.textContaining('dùng giấm trắng tẩy sạch kính'), findsOneWidget);
      expect(find.text('Đoạn thoại hài cực mạnh'), findsOneWidget);
      expect(find.textContaining('Bấm phát để nghe ngay'), findsOneWidget);

      // Chuyển sang chế độ Ô lưới và quay lại Feed trực tiếp
      await tester.tap(find.byIcon(Icons.grid_view_rounded));
      await tester.pumpAndSettle();
      expect(find.text('2 ô'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.view_agenda_outlined));
      await tester.pumpAndSettle();

      // 5. Mở bảng Tải lên đa định dạng -> đủ tùy chọn Video, Ảnh, Ghi âm, Mọi định dạng
      await tester.tap(find.text('Tải lên'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Tải Video gốc HD'), findsOneWidget);
      expect(find.textContaining('Tải Ảnh / GIF gốc HD'), findsOneWidget);
      expect(find.textContaining('Tải tệp Ghi âm / Âm thanh'), findsOneWidget);
      expect(find.textContaining('Tải Mọi định dạng tệp'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close_rounded).last);
      await tester.pumpAndSettle();

      // 6. Mở hộp thoại Ghi âm trực tiếp
      await tester.tap(find.byIcon(Icons.mic_rounded).first);
      await tester.pumpAndSettle();
      expect(find.text('Ghi âm trực tiếp (AAC 192kbps)'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close_rounded).last);
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'AppSystemRulesConfig syncs custom maxStreakFreezes (4) & streakDaysPerFreeze (5) across GamificationSummary, XpStreakCard, StreakCalendarSheet, DailyRitualCard, NotificationService & BackupService',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(1080, 2280);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(tester.view.reset);

      const customRules = AppSystemRulesConfig(
        xpPerJournal: 25,
        xpPerLifeGoal: 80,
        streakDaysPerFreeze: 5,
        maxStreakFreezes: 4,
      );
      // 11 ngày liên tiếp với chu kỳ 5 ngày / 1 khiên & trần 4 khiên -> có 2/4 khiên, còn 4 ngày nữa lên khiên 3
      final now = DateTime(2026, 12, 28, 20, 0);
      final activeDates = <String>{
        for (int i = 0; i < 11; i++)
          AppDateUtils.toIsoDate(now.subtract(Duration(days: i))),
      };
      final summary = GamificationSummary.compute(
        totalXp: 420,
        activeDateSet: activeDates,
        nowOverride: now,
        rules: customRules,
      );
      expect(summary.maxStreakFreezes, 4);
      expect(summary.streakDaysPerFreeze, 5);
      expect(summary.streakFreezesAvailable, 2);
      expect(summary.daysUntilNextFreeze, 4);

      // NotificationService dùng đúng mẫu số /4 (không gắn cứng /2)
      final plans = NotificationService.buildScheduledPlans(
        now: DateTime(2026, 12, 29, 21, 0),
        todos: const [],
        goals: const [],
        counters: const [],
        futureLetters: const [],
        friendMessages: const [],
        currentUid: 'u_rules_test',
        gamification: GamificationSummary.compute(
          totalXp: 420,
          activeDateSet: activeDates,
          nowOverride: DateTime(2026, 12, 29, 21, 0),
          rules: customRules,
        ),
        streakReminderHour: 23,
        streakReminderMinute: 0,
      );
      final streakPlan =
          plans.firstWhere((p) => p.id == NotificationService.idStreak23hToday);
      expect(streakPlan.body, contains('2/4'));

      // BackupService giữ trọn cấu hình ẩn/hiện phần Ghi chú Vĩnh viễn
      final encoded = BackupService.encodePayload(
        exportedAtIso: '2026-12-28T16:00:00Z',
        collections: const {},
        hiddenPermanentNoteSectionIds: const {'sec_private'},
      );
      final decoded = BackupService.decodePayload(encoded);
      expect(decoded.hiddenPermanentNoteSectionIds, {'sec_private'});

      // XpStreakCard + DailyRitualCard hiện đúng 2/4 Khiên băng & (+25 XP)
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: ListView(
              children: [
                XpStreakCard(summary: summary),
                DailyRitualCard(
                  selectedDate: '2026-12-28',
                  todosTotalToday: 0,
                  todosDoneToday: 0,
                  journalCountToday: 0,
                  xpPerJournal: customRules.xpPerJournal,
                  nowOverride: now,
                  onAddPriorityTodo: (_) async {},
                  onSaveQuickJournal: (_, _) async {},
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Khiên băng: 2/4'), findsOneWidget);
      expect(find.textContaining('(+25 XP)'), findsOneWidget);

      // Chạm vào khung Streak -> Lịch Streak hiện đúng 2/4 và còn 4 ngày nhận khiên tiếp theo
      await tester.tap(find.text('Khiên băng: 2/4'));
      await tester.pumpAndSettle();
      expect(find.text('2/4'), findsOneWidget);
      expect(
        find.text('Còn 4 ngày liên tiếp nhận +1 Khiên băng'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'JournalTab keeps header Eye hide/show for Permanent Notes, removes note styles/inline quick buttons and Life Goal hide/show, while keeping optional Done tick in detail',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(1080, 2280);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(tester.view.reset);

      Set<String> hiddenNotes = const <String>{};
      bool? lastDoneToggled;

      const secTravel = PermanentNoteSectionModel(
        id: 'sec_travel',
        title: 'Du lịch',
        colorHex: '#0284C7',
      );
      const noteTravel = PermanentNoteModel(
        id: 'n_travel',
        title: 'Đồ mang đi Đà Lạt',
        content: 'Áo khoác ấm và sạc dự phòng',
        colorHex: '#0284C7',
        sectionId: 'sec_travel',
      );
      const noteGeneralDone = PermanentNoteModel(
        id: 'n_done',
        title: 'Ý tưởng kịch bản mới',
        content: 'Nháp nhanh đoạn mở đầu',
        colorHex: '#F59E0B',
        hasDoneCheckbox: true,
        isDone: false,
      );

      final lifeGoals = [
        const LifeGoalModel(
          id: 'g_year',
          title: 'Đọc 12 cuốn sách',
          category: LifeGoalCategory.year,
          isCompleted: false,
        ),
        const LifeGoalModel(
          id: 'g_short',
          title: 'Mua xe máy mới trong 1-3 năm',
          category: LifeGoalCategory.shortTerm,
          isCompleted: false,
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: JournalTab(
              selectedDate: '2026-12-28',
              journalEntries: const [],
              futureLetters: const [],
              permanentNoteSections: const [secTravel],
              permanentNotes: const [noteGeneralDone, noteTravel],
              lifeGoals: lifeGoals,
              xpPerLifeGoal: 80,
              onAddJournalEntry: ({
                required content,
                required entryDate,
              }) async {},
              onDeleteJournalEntry: (_) async {},
              onCreateFutureLetter: ({
                required title,
                required content,
                required deliverDate,
                mediaItems = const [],
                mediaBytesToSave = const {},
              }) async {},
              onUpdateFutureLetter: ({
                required existing,
                required title,
                required content,
                required deliverDate,
                mediaItems,
                mediaBytesToSave = const {},
                removedMediaIds = const [],
              }) async {},
              onMarkFutureLetterRead: (_) async {},
              onArchiveFutureLetter: (_, _) async {},
              onDeleteFutureLetter: (_) async {},
              onOpenMailbox: () {},
              onSaveHiddenPermanentNoteSectionIds: (ids) async =>
                  hiddenNotes = ids,
              onTogglePermanentNoteDone: (_, done) async =>
                  lastDoneToggled = done,
              onCreateLifeGoal: ({
                required title,
                note,
                targetMilestone,
                category = LifeGoalCategory.lifetime,
                sectionId,
                steps = const [],
              }) async {},
              onUpdateLifeGoal: ({
                required goalId,
                required title,
                note,
                targetMilestone,
                category = LifeGoalCategory.lifetime,
                sectionId,
                steps,
              }) async {},
              onToggleLifeGoal: (_) async {},
              onDeleteLifeGoal: (_) async {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Ghi chú Vĩnh viễn: KHÔNG còn 3 nút rườm rà (Kiểu / Ẩn khỏi Mọi phần / Kèm tick Done)
      await tester.scrollUntilVisible(
        find.text('Ý tưởng kịch bản mới'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Kiểu:'), findsNothing);
      expect(find.text('Ẩn khỏi Mọi phần'), findsNothing);
      expect(find.text('Kèm tick Done'), findsNothing);

      // Ghi chú có bật Done vẫn tick được trực tiếp
      await tester.tap(find.byTooltip('Đánh dấu Done').first);
      await tester.pumpAndSettle();
      expect(lastDoneToggled, isTrue);

      // 2. Nút con mắt trên thanh tiêu đề Ghi chú Vĩnh viễn vẫn mở bảng Ẩn/Hiện phần khỏi "Mọi phần"
      final eyeBtn = find.byTooltip('Ẩn / hiện phần trong Mọi phần');
      expect(eyeBtn, findsOneWidget);
      await tester.ensureVisible(eyeBtn);
      await tester.pumpAndSettle();
      await tester.tap(eyeBtn);
      await tester.pumpAndSettle();
      expect(find.text('Ẩn / Hiện phần trong Mọi phần'), findsOneWidget);
      await tester.tap(find.widgetWithText(SwitchListTile, 'Du lịch'));
      await tester.pumpAndSettle();
      expect(hiddenNotes.contains('sec_travel'), isTrue);
      await tester.tap(find.byIcon(Icons.close_rounded).last);
      await tester.pumpAndSettle();

      // Bật "Mọi phần" -> phần "Du lịch" đang bị ẩn khỏi "Mọi phần", chỉ hiện Ghi chú chung
      await tester.ensureVisible(find.text('Mọi phần'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mọi phần'));
      await tester.pumpAndSettle();
      expect(find.text('Ý tưởng kịch bản mới'), findsOneWidget);
      expect(find.text('Đồ mang đi Đà Lạt'), findsNothing);
      expect(
        find.textContaining('Đang ẩn 1 phần (1 ghi chú) khỏi "Mọi phần"'),
        findsOneWidget,
      );

      // Bấm trực tiếp vào tab "Du lịch" -> vẫn thấy ghi chú bên trong
      await tester.ensureVisible(find.text('Mọi phần'));
      await tester.tap(find.text('Mọi phần'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Du lịch'));
      await tester.tap(find.text('Du lịch'));
      await tester.pumpAndSettle();
      expect(find.text('Đồ mang đi Đà Lạt'), findsOneWidget);

      // 3. Mục tiêu: Đã xóa hoàn toàn nút con mắt ẩn/hiện & nút Ẩn phần khỏi "Tất cả"
      await tester.scrollUntilVisible(
        find.text('Mua xe máy mới trong 1-3 năm'),
        350,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.byTooltip('Ẩn / hiện phần trong Tất cả'), findsNothing);
      expect(find.text('Đọc 12 cuốn sách'), findsOneWidget);
      expect(find.text('Mua xe máy mới trong 1-3 năm'), findsOneWidget);

      await tester.ensureVisible(find.text('1–3 năm'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('1–3 năm'));
      await tester.pumpAndSettle();
      expect(find.text('Ẩn phần này khỏi "Tất cả"'), findsNothing);
      expect(find.text('Mua xe máy mới trong 1-3 năm'), findsOneWidget);
    },
  );

  test(
    'Study models: German article parsing, SRS progression, 4-tier Smart Quiz distractors, Matching rounds & Bulk Paste parser',
    () {
      // 1. Tách mạo từ tiếng Đức tự động & định dạng hiển thị không lặp
      final parsedNoun = GermanArticle.extractLeading('der Apfel');
      expect(parsedNoun.article, GermanArticle.der);
      expect(parsedNoun.word, 'Apfel');

      final c1 = const StudyCardModel(
        id: 'c1',
        deckId: 'd_de_1',
        front: 'Apfel',
        meaningVi: 'Quả táo',
        meaningEn: 'Apple',
        article: 'der',
        partOfSpeech: 'Danh từ',
        extraForms: 'die Äpfel',
      );
      expect(c1.displayFront, 'der Apfel');
      expect(c1.plainFrontWithoutArticle, 'Apfel');
      expect(c1.spokenFront, 'der Apfel');

      // 2. Tiến trình SRS (Good -> 1d -> 3d -> 7d, Forgot -> reset mastery=0)
      final now = DateTime(2026, 12, 28, 10, 0);
      final afterGood1 = c1.applyReviewOutcome(StudyReviewRating.good, now: now);
      expect(afterGood1.masteryLevel, 1);
      expect(afterGood1.correctStreak, 1);
      expect(afterGood1.nextReviewAt, now.add(const Duration(days: 1)));

      final afterGood2 =
          afterGood1.applyReviewOutcome(StudyReviewRating.good, now: now);
      expect(afterGood2.masteryLevel, 2);
      expect(afterGood2.correctStreak, 2);
      expect(afterGood2.nextReviewAt, now.add(const Duration(days: 3)));

      final afterForgot =
          afterGood2.applyReviewOutcome(StudyReviewRating.forgot, now: now);
      expect(afterForgot.masteryLevel, 0);
      expect(afterForgot.correctStreak, 0);
      expect(afterForgot.wrongCount, 1);

      // 3. Trắc nghiệm 4 đáp án thông minh: Album chỉ có 2 từ -> mượn từ Album khác cùng loại (Tầng 3)
      final c2 = const StudyCardModel(
        id: 'c2',
        deckId: 'd_de_1',
        front: 'Tisch',
        meaningVi: 'Cái bàn',
        meaningEn: 'Table',
        article: 'der',
        partOfSpeech: 'Danh từ',
      );
      final c3Ext = const StudyCardModel(
        id: 'c3',
        deckId: 'd_de_2',
        front: 'Buch',
        meaningVi: 'Quyển sách',
        meaningEn: 'Book',
        article: 'das',
        partOfSpeech: 'Danh từ',
      );
      final c4Ext = const StudyCardModel(
        id: 'c4',
        deckId: 'd_de_2',
        front: 'Schule',
        meaningVi: 'Trường học',
        meaningEn: 'School',
        article: 'die',
        partOfSpeech: 'Danh từ',
      );

      final quizBorrowed = StudyQuizEngine.buildQuestions(
        targetCards: [c1],
        deckPoolCards: [c1, c2],
        sameTypePoolCards: [c1, c2, c3Ext, c4Ext],
        direction: StudyQuizDirection.frontToVi,
        random: math.Random(42),
      );
      expect(quizBorrowed.length, 1);
      expect(quizBorrowed.first.options.length, 4);
      expect(quizBorrowed.first.borrowedFromOtherDecks, isTrue);
      expect(quizBorrowed.first.correctOption, 'Quả táo');
      expect(quizBorrowed.first.options.toSet().length, 4);

      // 4. Chế độ đặc sản Mạo từ der/die/das hoạt động ngay cả khi chỉ có 1 danh từ!
      final articleQuiz = StudyQuizEngine.buildQuestions(
        targetCards: [c1],
        deckPoolCards: [c1],
        direction: StudyQuizDirection.germanArticle,
        random: math.Random(7),
      );
      expect(articleQuiz.length, 1);
      expect(articleQuiz.first.options, ['der', 'die', 'das']);
      expect(articleQuiz.first.prompt, 'Apfel');
      expect(articleQuiz.first.correctOption, 'der');

      // 5. Chia vòng Nối từ cân bằng (8 thẻ -> 2 vòng × 4 cặp thay vì 5 + 3)
      final eightCards = List<StudyCardModel>.generate(
        8,
        (i) => StudyCardModel(
          id: 'm_$i',
          deckId: 'd_de_1',
          front: 'Wort$i',
          meaningVi: 'Nghĩa $i',
          meaningEn: 'Word $i',
        ),
      );
      final rounds = StudyMatchingEngine.buildRounds(
        cards: eightCards,
        maxPairsPerRound: 5,
        random: math.Random(3),
      );
      expect(rounds.length, 2);
      expect(rounds[0].leftTiles.length, 4);
      expect(rounds[1].leftTiles.length, 4);

      // 6. Bulk Paste Parser: tự tách mạo từ, gắn nhãn Danh từ & nhận cột 7 nghĩa ví dụ
      final bulk = StudyBulkImportParser.parse(
        'der Apfel | Quả táo | Apple | | die Äpfel | Ich esse einen Apfel. | Tôi ăn một quả táo.\n'
        'verstehen | Hiểu | Understand | Động từ\n'
        'dòng thiếu dấu ngăn cách',
        deckType: StudyDeckType.german,
      );
      expect(bulk.drafts.length, 2);
      expect(bulk.skippedLines, 1);
      expect(bulk.drafts.first.article, 'der');
      expect(bulk.drafts.first.front, 'Apfel');
      expect(bulk.drafts.first.partOfSpeech, 'Danh từ');
      expect(bulk.drafts.first.meaningEn, 'Apple');
      expect(bulk.drafts.first.example, 'Ich esse einen Apfel.');
      expect(bulk.drafts.first.exampleVi, 'Tôi ăn một quả táo.');
      expect(bulk.drafts[1].article, isNull);
      expect(bulk.drafts[1].partOfSpeech, 'Động từ');

      // 6b. Kiểm tra phân loại trạng thái Đã thuộc / Hơi quên / Chưa nhớ qua lastRating
      final cardKnown = c1.applyReviewOutcome(StudyReviewRating.good);
      final cardHard = c1.applyReviewOutcome(StudyReviewRating.hard);
      final cardForgot = c1.applyReviewOutcome(StudyReviewRating.forgot);
      expect(cardKnown.isKnown, isTrue);
      expect(cardHard.isHard, isTrue);
      expect(cardForgot.isForgot, isTrue);

      // 7. GlobalSearch lập chỉ mục Học tập trỏ đúng Tab 3 & deckId
      final deck = const StudyDeckModel(
        id: 'd_de_1',
        title: 'Tiếng Đức A1 · Đồ ăn',
        deckType: StudyDeckType.german,
      );
      final studyHits = runGlobalAppSearch(
        query: 'Quả táo',
        journalEntries: const [],
        permanentNotes: const [],
        permanentNoteSections: const [],
        moments: const [],
        lifeGoals: const [],
        futureLetters: const [],
        goals: const [],
        todos: const [],
        activities: const [],
        counters: const [],
        metrics: const [],
        calendarEvents: const [],
        studyDecks: [deck],
        studyCards: [c1],
      );
      expect(
        studyHits.any(
          (h) =>
              h.id == 'study_card_c1' &&
              h.category == SearchResultCategory.study &&
              h.targetTabIndex == 3 &&
              h.targetStudyDeckId == 'd_de_1',
        ),
        isTrue,
      );
    },
  );

  testWidgets(
    'StudyTab renders German + multi-topic albums, launches Flashcard / 4-option Quiz / Matching & Bulk Paste',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2280);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(tester.view.reset);

      final decks = <StudyDeckModel>[
        const StudyDeckModel(
          id: 'd_de',
          title: 'Tiếng Đức A1',
          deckType: StudyDeckType.german,
          groupName: 'Tiếng Đức',
          colorHex: '#475569',
          iconKey: 'study',
        ),
        const StudyDeckModel(
          id: 'd_it',
          title: 'Java Core',
          deckType: StudyDeckType.general,
          groupName: 'Lập trình',
          colorHex: '#7E4B8B',
          iconKey: 'code',
        ),
      ];
      final cards = <StudyCardModel>[
        const StudyCardModel(
          id: 'c1',
          deckId: 'd_de',
          front: 'Apfel',
          meaningVi: 'Quả táo',
          meaningEn: 'Apple',
          article: 'der',
          partOfSpeech: 'Danh từ',
          example: 'Ich esse einen Apfel.',
          exampleVi: 'Tôi ăn một quả táo.',
          lastRating: StudyReviewRating.good,
          masteryLevel: 2,
        ),
        const StudyCardModel(
          id: 'c2',
          deckId: 'd_de',
          front: 'Schule',
          meaningVi: 'Trường học',
          meaningEn: 'School',
          article: 'die',
          partOfSpeech: 'Danh từ',
          lastRating: StudyReviewRating.hard,
          masteryLevel: 1,
        ),
        const StudyCardModel(
          id: 'c3',
          deckId: 'd_de',
          front: 'Buch',
          meaningVi: 'Quyển sách',
          meaningEn: 'Book',
          article: 'das',
          partOfSpeech: 'Danh từ',
          lastRating: StudyReviewRating.forgot,
          wrongCount: 1,
        ),
        const StudyCardModel(
          id: 'c4',
          deckId: 'd_de',
          front: 'Wasser',
          meaningVi: 'Nước uống',
          meaningEn: 'Water',
          article: 'das',
          partOfSpeech: 'Danh từ',
        ),
        const StudyCardModel(
          id: 'c5',
          deckId: 'd_de',
          front: 'Tisch',
          meaningVi: 'Cái bàn',
          meaningEn: 'Table',
          article: 'der',
          partOfSpeech: 'Danh từ',
        ),
        const StudyCardModel(
          id: 'c6',
          deckId: 'd_de',
          front: 'Stuhl',
          meaningVi: 'Cái ghế',
          meaningEn: 'Chair',
          article: 'der',
          partOfSpeech: 'Danh từ',
        ),
        const StudyCardModel(
          id: 'c7',
          deckId: 'd_de',
          front: 'Haus',
          meaningVi: 'Ngôi nhà',
          meaningEn: 'House',
          article: 'das',
          partOfSpeech: 'Danh từ',
        ),
        for (int i = 8; i <= 18; i++)
          StudyCardModel(
            id: 'c$i',
            deckId: 'd_de',
            front: 'Wort$i',
            meaningVi: 'Nghĩa số $i',
            meaningEn: 'Word $i',
            article: 'der',
            partOfSpeech: 'Số từ',
          ),
      ];

      StudyReviewRating? recordedRating;
      int batchAdded = 0;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: StudyTab(
              decks: decks,
              cards: cards,
              onCreateDeck: ({
                required title,
                description,
                required deckType,
                groupName,
                required colorHex,
                iconKey,
                ttsLanguageTag,
              }) async =>
                  'd_new',
              onUpdateDeck: ({
                required deckId,
                required title,
                description,
                required deckType,
                groupName,
                required colorHex,
                iconKey,
                ttsLanguageTag,
              }) async {},
              onReorderDecks: (_) async {},
              onDeleteDeck: (_) async {},
              onCreateCard: ({
                required deckId,
                required front,
                required meaningVi,
                meaningEn,
                article,
                partOfSpeech,
                extraForms,
                example,
                exampleVi,
                note,
                customDistractors = const [],
              }) async {},
              onCreateCardsBatch: ({
                required deckId,
                required drafts,
              }) async {
                batchAdded = drafts.length;
                return drafts.length;
              },
              onUpdateCard: ({
                required cardId,
                required deckId,
                required front,
                required meaningVi,
                meaningEn,
                article,
                partOfSpeech,
                extraForms,
                example,
                exampleVi,
                note,
                customDistractors = const [],
              }) async {},
              onToggleCardStarred: (_, _) async {},
              onRecordCardReview: (_, rating) async => recordedRating = rating,
              onResetDeckProgress: (_) async {},
              onDeleteCard: (_) async {},
              onSpeak: (_, _) async => true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Tiêu đề 2 dòng cân đối ("Danh sách" hàng trên, "từ vựng" hàng dưới) + 2 hàng nút bên phải (trên: Thu gọn* -> Chọn, dưới: Dán loạt -> Thêm từ); không nhảy layout khi hiện "Thu gọn"
      expect(find.text('Học tập & Từ vựng'), findsOneWidget);
      expect(find.text('Danh sách'), findsOneWidget);
      expect(find.text('từ vựng'), findsOneWidget);
      expect(find.text('Thu gọn'), findsNothing);
      expect(find.text('Tiếng Đức A1'), findsWidgets);
      expect(find.text('Đã thuộc (1)'), findsOneWidget);
      expect(find.text('Hơi quên (1)'), findsOneWidget);
      expect(find.text('Chưa nhớ (1)'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Xem thêm 10 thẻ (6/18)'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Xem thêm 10 thẻ (6/18)'), findsOneWidget);
      await tester.tap(find.text('Xem thêm 10 thẻ (6/18)'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Xem thêm 2 thẻ (16/18)'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Xem thêm 2 thẻ (16/18)'), findsOneWidget);
      await tester.tap(find.text('Xem thêm 2 thẻ (16/18)'));
      await tester.pumpAndSettle();
      // Cuộn lên đầu danh sách -> kiểm tra vị trí 2 hàng nút (Thu gọn cạnh trái Chọn, phía trên Dán loạt & Thêm từ)
      await tester.scrollUntilVisible(
        find.text('Thu gọn'),
        -500,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Danh sách'), findsOneWidget);
      expect(find.text('từ vựng'), findsOneWidget);
      expect(find.text('Thu gọn'), findsOneWidget);
      final titleTopRect = tester.getRect(find.text('Danh sách'));
      final titleBottomRect = tester.getRect(find.text('từ vựng'));
      final collapseRect = tester.getRect(find.text('Thu gọn'));
      final selectRect = tester.getRect(find.text('Chọn'));
      final bulkRect = tester.getRect(find.text('Dán loạt'));
      final addRect = tester.getRect(find.text('Thêm từ'));
      expect(titleTopRect.center.dy, closeTo(collapseRect.center.dy, 2.0));
      expect(titleBottomRect.center.dy, closeTo(bulkRect.center.dy, 2.0));
      expect(collapseRect.center.dy, closeTo(selectRect.center.dy, 2.0));
      expect(collapseRect.right, lessThan(selectRect.left));
      expect(bulkRect.center.dy, greaterThan(collapseRect.center.dy));
      expect(bulkRect.center.dy, closeTo(addRect.center.dy, 2.0));
      expect(bulkRect.right, lessThan(addRect.left));
      await tester.tap(find.text('Thu gọn'));
      await tester.pumpAndSettle();
      expect(find.text('Thu gọn'), findsNothing);
      await tester.scrollUntilVisible(
        find.text('Xem thêm 10 thẻ (6/18)'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Xem thêm 10 thẻ (6/18)'), findsOneWidget);

      // 2. Cuộn lên bấm Flashcard -> nút "Lật thẻ" -> mặt sau hiện đầy đủ từ loại ("Danh từ" / "Số từ") không bị cắt & bấm "Đã thuộc"
      await tester.scrollUntilVisible(
        find.text('Học tập & Từ vựng'),
        -500,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Flashcard'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Flashcard'));
      await tester.pumpAndSettle();
      expect(find.text('Lật thẻ'), findsOneWidget);
      await tester.tap(find.text('Lật thẻ'));
      await tester.pumpAndSettle();
      expect(find.text('MẶT SAU'), findsOneWidget);
      expect(find.text('Đã thuộc'), findsWidgets);
      await tester.tap(find.text('Đã thuộc').last);
      await tester.pumpAndSettle();
      expect(recordedRating, StudyReviewRating.good);

      // 3. Chuyển sang Trắc nghiệm ngay trong phiên -> hiện đủ 4 đáp án A/B/C/D & chế độ Mạo từ der/die/das
      await tester.tap(find.text('Trắc nghiệm').last);
      await tester.pumpAndSettle();
      expect(find.text('A'), findsOneWidget);
      expect(find.text('B'), findsOneWidget);
      expect(find.text('C'), findsOneWidget);
      expect(find.text('D'), findsOneWidget);
      expect(find.text('Mạo từ der / die / das'), findsOneWidget);

      // 4. Chuyển sang Nối từ -> hiện bảng ghép cặp Vòng 1/4 (18 thẻ -> 4 vòng)
      await tester.tap(find.text('Nối từ').last);
      await tester.pumpAndSettle();
      expect(find.text('Vòng 1/4'), findsOneWidget);
      await tester.tap(find.byTooltip('Đóng phiên ôn tập'));
      await tester.pumpAndSettle();

      // 5. Mở Dán loạt -> nhập 2 dòng (1 mới + 1 trùng "der Apfel") -> phát hiện từ trùng & chỉ thêm thẻ mới mặc định
      await tester.tap(find.text('Dán loạt'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextField).last,
        'der Hund | Con chó | Dog | Danh từ | die Hunde | Der Hund bellt. | Con chó đang sủa.\nder Apfel | Quả táo | Apple',
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Nhận diện 1 thẻ mới'), findsOneWidget);
      expect(find.textContaining('1 từ trùng đã có'), findsOneWidget);
      await tester.ensureVisible(find.textContaining('Thêm 1 thẻ mới'));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Thêm 1 thẻ mới'));
      await tester.pumpAndSettle();
      expect(batchAdded, 1);

      // 6. Chọn giới hạn 10 thẻ/phiên -> mở Gõ từ -> hiện Thẻ 1/10 & chọn mạo từ + gõ từ
      await tester.scrollUntilVisible(
        find.text('10 thẻ'),
        -400,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('10 thẻ'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Gõ từ'));
      await tester.pumpAndSettle();
      expect(find.text('Thẻ 1/10'), findsOneWidget);
      expect(find.text('Kiểm tra'), findsOneWidget);
      await tester.tap(find.byTooltip('Đóng phiên ôn tập'));
      await tester.pumpAndSettle();

      // 7. Mở chế độ Nghe rảnh tay -> hiển thị trình phát 10 thẻ
      await tester.tap(find.text('Nghe'));
      await tester.pumpAndSettle();
      expect(find.text('Nghe rảnh tay'), findsOneWidget);
      expect(find.text('Thẻ 1/10'), findsOneWidget);
      await tester.tap(find.byTooltip('Đóng'));
      await tester.pumpAndSettle();
    },
  );

  test(
    'Study v1.6.0 engines: SessionSampler, DuplicateFinder, PipeExporter, TypingEvaluator & StudyJsonCodec',
    () {
      final deck = const StudyDeckModel(
        id: 'd1',
        title: 'Tiếng Đức A1',
        deckType: StudyDeckType.german,
        ttsLanguageTag: 'de-DE',
      );
      final futureDate = DateTime.now().add(const Duration(days: 10));
      final cards = <StudyCardModel>[
        StudyCardModel(
          id: 'known1',
          deckId: 'd1',
          front: 'Apfel',
          meaningVi: 'Quả táo',
          meaningEn: 'Apple',
          article: 'der',
          partOfSpeech: 'Danh từ',
          extraForms: 'die Äpfel',
          example: 'Ich esse einen Apfel.',
          exampleVi: 'Tôi ăn một quả táo.',
          masteryLevel: 3,
          correctStreak: 4,
          reviewCount: 4,
          lastRating: StudyReviewRating.good,
          nextReviewAt: futureDate,
        ),
        const StudyCardModel(
          id: 'forgot1',
          deckId: 'd1',
          front: 'See',
          meaningVi: 'Cái hồ',
          article: 'der',
          partOfSpeech: 'Danh từ',
          lastRating: StudyReviewRating.forgot,
        ),
        const StudyCardModel(
          id: 'hard1',
          deckId: 'd1',
          front: 'Schule',
          meaningVi: 'Trường học',
          article: 'die',
          partOfSpeech: 'Danh từ',
          lastRating: StudyReviewRating.hard,
        ),
        const StudyCardModel(
          id: 'fresh1',
          deckId: 'd1',
          front: 'Haus',
          meaningVi: 'Ngôi nhà',
          article: 'das',
          partOfSpeech: 'Danh từ',
        ),
      ];

      // 1. SessionSampler ưu tiên Chưa nhớ -> Hơi quên -> Mới trước Đã thuộc khi giới hạn 2 thẻ
      final picked2 = StudySessionSampler.pickCards(
        cards: cards,
        limit: 2,
        random: math.Random(7),
      );
      expect(picked2.length, 2);
      expect(
        picked2.map((c) => c.id).toSet(),
        equals({'forgot1', 'hard1'}),
      );

      // 2. DuplicateFinder phân biệt đúng cặp khác giống tiếng Đức (der See != die See) và bắt trùng chính xác
      expect(
        StudyDuplicateFinder.findDuplicateInDeck(
          front: 'der Apfel',
          deckType: StudyDeckType.german,
          deckCards: cards,
        )?.id,
        'known1',
      );
      expect(
        StudyDuplicateFinder.findDuplicateInDeck(
          front: 'die See',
          deckType: StudyDeckType.german,
          deckCards: cards,
        ),
        isNull,
      );

      final parsed = StudyBulkImportParser.parse(
        'der Apfel | Quả táo đỏ\ndas Buch | Quyển sách\ndas Buch | Quyển sách lặp',
        deckType: StudyDeckType.german,
      );
      final part = StudyDuplicateFinder.partitionBulkDrafts(
        drafts: parsed.drafts,
        deckType: StudyDeckType.german,
        existingDeckCards: cards,
      );
      expect(part.uniqueDrafts.length, 1);
      expect(part.uniqueDrafts.first.front, 'Buch');
      expect(part.duplicatesWithExisting.length, 1);
      expect(part.internalDuplicateCount, 1);

      // 3. PipeExporter -> BulkImportParser khứ hồi nguyên vẹn 7 cột kể cả exampleVi
      final pipeText = StudyBulkExporter.exportDeckToPipeText([cards.first]);
      expect(pipeText, contains('der Apfel | Quả táo | Apple | Danh từ'));
      expect(pipeText, contains('Tôi ăn một quả táo.'));
      final reparsed = StudyBulkImportParser.parse(
        pipeText,
        deckType: StudyDeckType.german,
      );
      expect(reparsed.drafts.length, 1);
      expect(reparsed.drafts.first.article, 'der');
      expect(reparsed.drafts.first.front, 'Apfel');
      expect(reparsed.drafts.first.exampleVi, 'Tôi ăn một quả táo.');

      // 4. TypingEvaluator chấm chính xác mạo từ, viết hoa & lỗi sai
      final exact = StudyTypingEvaluator.evaluate(
        card: cards.first,
        typedWord: 'Apfel',
        pickedArticle: 'der',
        requireArticle: true,
      );
      expect(exact.isCorrect, isTrue);
      expect(exact.isExactMatch, isTrue);
      expect(exact.capitalizationNotice, isFalse);

      final lowercaseNoun = StudyTypingEvaluator.evaluate(
        card: cards.first,
        typedWord: 'apfel',
        pickedArticle: 'der',
        requireArticle: true,
      );
      expect(lowercaseNoun.isCorrect, isTrue);
      expect(lowercaseNoun.capitalizationNotice, isTrue);

      final wrongArticle = StudyTypingEvaluator.evaluate(
        card: cards.first,
        typedWord: 'Apfel',
        pickedArticle: 'die',
        requireArticle: true,
      );
      expect(wrongArticle.isCorrect, isFalse);
      expect(wrongArticle.articleMismatch, isTrue);
      expect(wrongArticle.wordMismatch, isFalse);

      // 5. StudyJsonCodec mã hóa & giải mã khứ hồi sạch
      final jsonStr = StudyJsonCodec.encode(decks: [deck], cards: cards);
      final decoded = StudyJsonCodec.decode(jsonStr);
      expect(decoded.decks.length, 1);
      expect(decoded.decks.first.title, 'Tiếng Đức A1');
      expect(decoded.cards.length, 4);
      expect(decoded.cards.first.exampleVi, 'Tôi ăn một quả táo.');
      expect(decoded.cards.first.lastRating, StudyReviewRating.good);

      // 6. needsReview & isNewlyAdded (3 ngày / 3 lần đúng / chưa ôn lần nào luôn giữ)
      final refNow = DateTime(2026, 12, 29, 10, 0);
      final neverReviewedOld = StudyCardModel(
        id: 'nr_old',
        deckId: 'd1',
        front: 'Tisch',
        meaningVi: 'Cái bàn',
        createdAt: refNow.subtract(const Duration(days: 10)),
      );
      expect(neverReviewedOld.needsReview(refNow), isTrue);
      expect(neverReviewedOld.isNewlyAdded(refNow), isTrue);

      // Vừa bấm "Đã thuộc" lần 1 -> rời ngay khỏi "Cần ôn" cho tới ngày mai, vẫn ở "Mới thêm" vì mới thêm < 3 ngày
      final firstGoodToday = StudyCardModel(
        id: 'fg1',
        deckId: 'd1',
        front: 'Stuhl',
        meaningVi: 'Cái ghế',
        createdAt: refNow.subtract(const Duration(days: 1)),
      ).applyReviewOutcome(StudyReviewRating.good, now: refNow);
      expect(firstGoodToday.isKnown, isTrue);
      expect(firstGoodToday.needsReview(refNow), isFalse);
      expect(
        firstGoodToday.needsReview(refNow.add(const Duration(days: 1))),
        isTrue,
      );
      expect(firstGoodToday.isNewlyAdded(refNow), isTrue);

      // Làm đúng 3 lần liên tiếp -> rời khỏi "Mới thêm" ngay cả khi chưa hết 3 ngày
      final masteredFast = firstGoodToday
          .applyReviewOutcome(StudyReviewRating.good, now: refNow)
          .applyReviewOutcome(StudyReviewRating.good, now: refNow);
      expect(masteredFast.correctStreak, 3);
      expect(masteredFast.isNewlyAdded(refNow), isFalse);

      // Đã ôn 1 lần và quá 3 ngày kể từ lúc thêm -> tự rời "Mới thêm"
      final reviewedFourDaysAgo = StudyCardModel(
        id: 'r4d',
        deckId: 'd1',
        front: 'Lampe',
        meaningVi: 'Cái đèn',
        createdAt: refNow.subtract(const Duration(days: 4)),
        reviewCount: 1,
        correctStreak: 1,
        masteryLevel: 1,
        lastRating: StudyReviewRating.good,
        nextReviewAt: refNow.add(const Duration(days: 2)),
      );
      expect(reviewedFourDaysAgo.isNewlyAdded(refNow), isFalse);
      expect(reviewedFourDaysAgo.needsReview(refNow), isFalse);

      // Lọc Cũ >30 ngày
      final veryOld = StudyCardModel(
        id: 'old45',
        deckId: 'd1',
        front: 'Fenster',
        meaningVi: 'Cửa sổ',
        createdAt: refNow.subtract(const Duration(days: 45)),
      );
      expect(veryOld.isOlderThanDays(30, refNow), isTrue);
      expect(firstGoodToday.isOlderThanDays(30, refNow), isFalse);
    },
  );

  testWidgets(
    'StudyTab Mới thêm scope, status guide & multi-select batch Move to another Album work cleanly',
    (tester) async {
      final now = DateTime.now();
      final decks = <StudyDeckModel>[
        const StudyDeckModel(
          id: 'd_main',
          title: 'Từ vựng đã học',
          deckType: StudyDeckType.german,
          ttsLanguageTag: 'de-DE',
        ),
        const StudyDeckModel(
          id: 'd_archive',
          title: 'Kho đã thuộc',
          deckType: StudyDeckType.german,
          ttsLanguageTag: 'de-DE',
        ),
      ];
      final cards = <StudyCardModel>[
        StudyCardModel(
          id: 'c_new',
          deckId: 'd_main',
          front: 'Brot',
          meaningVi: 'Bánh mì',
          article: 'das',
          createdAt: now.subtract(const Duration(hours: 2)),
        ),
        StudyCardModel(
          id: 'c_old_known',
          deckId: 'd_main',
          front: 'Wasser',
          meaningVi: 'Nước',
          article: 'das',
          masteryLevel: 3,
          correctStreak: 3,
          reviewCount: 3,
          lastRating: StudyReviewRating.good,
          nextReviewAt: now.add(const Duration(days: 7)),
          createdAt: now.subtract(const Duration(days: 40)),
        ),
      ];

      List<String> movedIds = const [];
      String? movedTargetDeck;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: StudyTab(
              decks: decks,
              cards: cards,
              onCreateDeck: ({
                required title,
                description,
                required deckType,
                groupName,
                required colorHex,
                iconKey,
                ttsLanguageTag,
              }) async =>
                  'd_new',
              onUpdateDeck: ({
                required deckId,
                required title,
                description,
                required deckType,
                groupName,
                required colorHex,
                iconKey,
                ttsLanguageTag,
              }) async {},
              onReorderDecks: (_) async {},
              onDeleteDeck: (_) async {},
              onCreateCard: ({
                required deckId,
                required front,
                required meaningVi,
                meaningEn,
                article,
                partOfSpeech,
                extraForms,
                example,
                exampleVi,
                note,
                customDistractors = const [],
              }) async {},
              onCreateCardsBatch: ({
                required deckId,
                required drafts,
              }) async =>
                  drafts.length,
              onUpdateCard: ({
                required cardId,
                required deckId,
                required front,
                required meaningVi,
                meaningEn,
                article,
                partOfSpeech,
                extraForms,
                example,
                exampleVi,
                note,
                customDistractors = const [],
              }) async {},
              onToggleCardStarred: (_, _) async {},
              onRecordCardReview: (_, _) async {},
              onMoveCardsBatch: ({
                required cardIds,
                required targetDeckId,
              }) async {
                movedIds = cardIds;
                movedTargetDeck = targetDeckId;
                return cardIds.length;
              },
              onResetDeckProgress: (_) async {},
              onDeleteCard: (_) async {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Kiểm tra: 2 thẻ -> chỉ 1 Cần ôn (c_new), 1 Mới thêm (c_new), 1 Đã thuộc (c_old_known) — KHÔNG còn đếm chồng!
      expect(find.text('Cần ôn (1)'), findsOneWidget);
      expect(find.text('Mới thêm (1)'), findsOneWidget);
      expect(find.text('Đã thuộc (1)'), findsOneWidget);

      // Mở hộp thoại giải thích trạng thái (?)
      await tester.tap(find.byTooltip('Giải thích trạng thái & quản lý từ'));
      await tester.pumpAndSettle();
      expect(find.text('Cách phân loại & Quản lý từ'), findsOneWidget);
      await tester.tap(find.text('Đã hiểu'));
      await tester.pumpAndSettle();

      // Cuộn tới nút Chọn -> chọn hết -> Chuyển Album -> chọn "Kho đã thuộc"
      await tester.scrollUntilVisible(
        find.text('Chọn'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Chọn'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Chọn hết (2)'));
      await tester.pumpAndSettle();
      expect(find.text('Đã chọn 2'), findsOneWidget);
      await tester.tap(find.text('Chuyển Album'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kho đã thuộc').last);
      await tester.pumpAndSettle();
      expect(movedIds.length, 2);
      expect(movedTargetDeck, 'd_archive');
    },
  );

  testWidgets(
    'StudySessionSheet Typing mode lifts input box cleanly above software keyboard',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const cards = <StudyCardModel>[
        StudyCardModel(
          id: 't1',
          deckId: 'd1',
          front: 'Apfel',
          meaningVi: 'Quả táo',
          meaningEn: 'Apple',
          article: 'der',
          partOfSpeech: 'Danh từ',
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme(),
          home: Scaffold(
            body: Builder(
              builder: (ctx) => Center(
                child: ElevatedButton(
                  onPressed: () => showStudySessionSheet(
                    context: ctx,
                    mode: StudySessionMode.typing,
                    sessionTitle: 'Tiếng Đức A1',
                    accent: const Color(0xFF15803D),
                    primaryDeckType: StudyDeckType.german,
                    ttsLanguageTag: 'de-DE',
                    targetCards: cards,
                    deckPoolCards: cards,
                    onRecordReview: (_, _) async {},
                  ),
                  child: const Text('OPEN_TYPING'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('OPEN_TYPING'));
      await tester.pumpAndSettle();

      // Giả lập bàn phím Android cao 340px bật lên -> ô gõ & nút Kiểm tra phải nằm hoàn toàn phía trên vùng 800 - 340 = 460px
      await tester.tap(find.byType(TextField));
      tester.view.viewInsets = const FakeViewPadding(bottom: 340);
      addTearDown(tester.view.resetViewInsets);
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();

      final textFieldBottom = tester.getRect(find.byType(TextField)).bottom;
      final checkBtnBottom = tester.getRect(find.text('Kiểm tra')).bottom;
      expect(textFieldBottom, lessThanOrEqualTo(460.0));
      expect(checkBtnBottom, lessThanOrEqualTo(460.0));

      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Đóng phiên ôn tập'));
      await tester.pumpAndSettle();
    },
  );
}
