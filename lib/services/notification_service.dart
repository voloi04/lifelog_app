import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../core/theme/app_theme.dart';
import '../core/utils/date_utils.dart';
import '../models/daily_todo_model.dart';
import '../models/day_counter_model.dart';
import '../models/eisenhower_goal_model.dart';
import '../models/future_letter_model.dart';
import '../models/gamification_model.dart';
import '../models/social_model.dart';
import '../widgets/rich_text_editor.dart';

/// Mô tả một lịch thông báo cần đặt trên hệ thống (dùng cho cả Android, Web & kiểm thử đơn vị).
class ScheduledReminderPlan {
  const ScheduledReminderPlan({
    required this.id,
    required this.scheduledAt,
    required this.title,
    required this.body,
    required this.channelId,
    required this.channelName,
    this.payload,
  });

  final int id;
  final DateTime scheduledAt;
  final String title;
  final String body;
  final String channelId;
  final String channelName;
  final String? payload;
}

/// Dịch vụ thông báo tập trung của LifeLog (Android + Web):
/// 1) Xin quyền thông báo thông minh ngay khi người dùng chọn tính năng hẹn thời gian.
/// 2) Lập lịch thông báo tự động:
///    - 20:00 hằng ngày: nhắc Việc cần làm hôm nay nếu vẫn còn việc chưa xong.
///    - 23:00 hằng ngày: nhắc giữ chuỗi Streak nếu hôm nay chưa có hoạt động nào.
///    - 08:00 ngày đến hạn Đếm ngược (`CounterMode.until`).
///    - Ma trận Eisenhower đúng ngày giờ đã chọn (trừ đi số phút nhắc trước, hỗ trợ tự nhập phút).
///    - 08:00 ngày mở Thư gửi Tương lai & Thư hẹn ngày từ Bạn bè.
/// 3) Bắn thông báo tức thì (chống trùng qua SharedPreferences):
///    - Thông báo hệ thống từ Admin
///    - Thư & Gợi ý hoạt động từ Bạn bè
///    - Lời mời kết bạn & Lời mời tham gia Nhóm Kỷ luật
///    - Thư hỗ trợ mới từ Người dùng (riêng tài khoản Admin)
/// 4) Hỗ trợ điều hướng trực tiếp tới đúng trang/thư khi người dùng bấm vào thông báo.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  static const String _channelRemindersId = 'lifelog_reminders_v2';
  static const String _channelRemindersName = 'Nhắc lịch & Ma Trận LifeLog';
  static const String _channelSocialId = 'lifelog_social';
  static const String _channelSocialName = 'Bạn bè, Thư & Nhóm Kỷ luật';
  static const String _channelAdminId = 'lifelog_admin';
  static const String _channelAdminName = 'Thông báo Hệ thống & Admin';

  static const String payloadTodo = 'route:dashboard:todo';
  static const String payloadStreak = 'route:dashboard:streak';
  static const String payloadCountdown = 'route:dashboard:countdown';
  static const String payloadEisenhower = 'route:eisenhower';
  static const String payloadFutureLetterPrefix = 'route:journal:future_letter:';
  static const String payloadFriendLetterPrefix = 'route:friends:letter:';
  static const String payloadFriendNudgePrefix = 'route:friends:nudge:';
  static const String payloadFriendRequest = 'route:friends:request';
  static const String payloadGroupInvite = 'route:friends:group_invite';
  static const String payloadSystemAnnouncementPrefix = 'route:mailbox:system:';
  static const String payloadAdminSupport = 'route:admin:support';

  static const int idTodo20h = 1001;
  static const int idStreak23hToday = 1002;
  static const int idStreak23hTomorrow = 1003;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  final StreamController<String> _tapController =
      StreamController<String>.broadcast();

  Stream<String> get onNotificationTap => _tapController.stream;

  String? _pendingLaunchPayload;
  String? takePendingLaunchPayload() {
    final p = _pendingLaunchPayload;
    _pendingLaunchPayload = null;
    return p;
  }

  bool _initialized = false;
  bool _declinedThisSession = false;
  bool _promptOpen = false;
  Timer? _syncDebounce;
  String? _loadedNotifiedUid;
  final Set<String> _notifiedEventKeys = <String>{};
  final Set<int> _trackedScheduledIds = <int>{};
  final Map<int, int> _scheduledFireTimes = <int, int>{};
  final Map<int, String> _lastScheduledSig = <int, String>{};
  final Map<int, Timer> _webFallbackTimers = <int, Timer>{};

  bool _reminderPrefsLoaded = false;
  bool _todoReminderEnabled = true;
  int _todoReminderHour = 20;
  int _todoReminderMinute = 0;
  bool _streakReminderEnabled = true;
  int _streakReminderHour = 23;
  int _streakReminderMinute = 0;

  bool get todoReminderEnabled => _todoReminderEnabled;
  TimeOfDay get todoReminderTime =>
      TimeOfDay(hour: _todoReminderHour, minute: _todoReminderMinute);
  bool get streakReminderEnabled => _streakReminderEnabled;
  TimeOfDay get streakReminderTime =>
      TimeOfDay(hour: _streakReminderHour, minute: _streakReminderMinute);

  Future<void> loadReminderPreferences() async {
    if (_reminderPrefsLoaded) return;
    _reminderPrefsLoaded = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      _todoReminderEnabled = prefs.getBool('lifelog_rem_todo_enabled') ?? true;
      _todoReminderHour =
          (prefs.getInt('lifelog_rem_todo_hour') ?? 20).clamp(0, 23);
      _todoReminderMinute =
          (prefs.getInt('lifelog_rem_todo_min') ?? 0).clamp(0, 59);
      _streakReminderEnabled =
          prefs.getBool('lifelog_rem_streak_enabled') ?? true;
      _streakReminderHour =
          (prefs.getInt('lifelog_rem_streak_hour') ?? 23).clamp(0, 23);
      _streakReminderMinute =
          (prefs.getInt('lifelog_rem_streak_min') ?? 0).clamp(0, 59);
    } catch (_) {}
  }

  Future<void> saveReminderPreferences({
    bool? todoEnabled,
    TimeOfDay? todoTime,
    bool? streakEnabled,
    TimeOfDay? streakTime,
  }) async {
    await loadReminderPreferences();
    if (todoEnabled != null) _todoReminderEnabled = todoEnabled;
    if (todoTime != null) {
      _todoReminderHour = todoTime.hour.clamp(0, 23);
      _todoReminderMinute = todoTime.minute.clamp(0, 59);
    }
    if (streakEnabled != null) _streakReminderEnabled = streakEnabled;
    if (streakTime != null) {
      _streakReminderHour = streakTime.hour.clamp(0, 23);
      _streakReminderMinute = streakTime.minute.clamp(0, 59);
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('lifelog_rem_todo_enabled', _todoReminderEnabled);
      await prefs.setInt('lifelog_rem_todo_hour', _todoReminderHour);
      await prefs.setInt('lifelog_rem_todo_min', _todoReminderMinute);
      await prefs.setBool('lifelog_rem_streak_enabled', _streakReminderEnabled);
      await prefs.setInt('lifelog_rem_streak_hour', _streakReminderHour);
      await prefs.setInt('lifelog_rem_streak_min', _streakReminderMinute);
    } catch (_) {}
  }

  /// Trả về danh sách ID lịch hẹn thực sự cần gọi `cancel(id)` trên OS.
  /// QUAN TRỌNG: Chỉ hủy những lịch CHƯA TỚI GIỜ PHÁT (`fireTime > now`).
  /// Các thông báo ĐÃ TỚI GIỜ PHÁT (`fireTime <= now`) tuyệt đối KHÔNG gọi `cancel`,
  /// vì `flutter_local_notifications.cancel(id)` sẽ xóa luôn thông báo đang hiển thị
  /// trên thanh trạng thái khiến thông báo Ma Trận vừa hiện đã tự biến mất!
  static List<int> staleIdsToCancel({
    required Map<int, int> trackedFireTimes,
    required Set<int> desiredIds,
    required DateTime now,
  }) {
    final nowMs = now.millisecondsSinceEpoch;
    final result = <int>[];
    for (final entry in trackedFireTimes.entries) {
      if (desiredIds.contains(entry.key)) continue;
      if (entry.value > nowMs) {
        result.add(entry.key);
      }
    }
    return result;
  }

  static int _stableId(int base, String key) {
    int hash = 2166136261;
    for (final code in key.codeUnits) {
      hash ^= code;
      hash = (hash * 16777619) & 0x7fffffff;
    }
    return base + (hash % 90000);
  }

  static void _configureLocalTimezone() {
    tz_data.initializeTimeZones();
    final localOffset = DateTime.now().timeZoneOffset;
    if (localOffset == const Duration(hours: 7) &&
        tz.timeZoneDatabase.locations.containsKey('Asia/Ho_Chi_Minh')) {
      tz.setLocalLocation(tz.getLocation('Asia/Ho_Chi_Minh'));
      return;
    }
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    for (final loc in tz.timeZoneDatabase.locations.values) {
      if (loc.timeZone(nowMs).offset == localOffset) {
        tz.setLocalLocation(loc);
        return;
      }
    }
    tz.setLocalLocation(tz.UTC);
  }

  /// Khởi tạo plugin thông báo & múi giờ địa phương an toàn trên mọi nền tảng.
  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    try {
      _configureLocalTimezone();
      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwinInit = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      const settings = InitializationSettings(
        android: androidInit,
        iOS: darwinInit,
        macOS: darwinInit,
      );
      await _plugin.initialize(
        settings: settings,
        onDidReceiveNotificationResponse: (resp) {
          final p = (resp.payload ?? '').trim();
          if (p.isNotEmpty) {
            _pendingLaunchPayload = p;
            _tapController.add(p);
          }
        },
      );

      final launchDetails = await _plugin.getNotificationAppLaunchDetails();
      if (launchDetails != null && launchDetails.didNotificationLaunchApp) {
        final lp = (launchDetails.notificationResponse?.payload ?? '').trim();
        if (lp.isNotEmpty) {
          _pendingLaunchPayload = lp;
        }
      }

      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
        final androidImpl = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        if (androidImpl != null) {
          await androidImpl.createNotificationChannel(
            const AndroidNotificationChannel(
              _channelRemindersId,
              _channelRemindersName,
              description:
                  'Nhắc việc 20h, giữ Streak 23h, hạn Ma Trận, Đếm ngày & Thư tới ngày.',
              importance: Importance.max,
              playSound: true,
              enableVibration: true,
            ),
          );
          await androidImpl.createNotificationChannel(
            const AndroidNotificationChannel(
              _channelSocialId,
              _channelSocialName,
              description:
                  'Thông báo thư bạn bè, gợi ý hoạt động, lời mời kết bạn & nhóm kỷ luật.',
              importance: Importance.high,
            ),
          );
          await androidImpl.createNotificationChannel(
            const AndroidNotificationChannel(
              _channelAdminId,
              _channelAdminName,
              description:
                  'Thông báo hệ thống từ Admin và thư hỗ trợ mới từ người dùng.',
              importance: Importance.max,
            ),
          );
        }
      }

      final prefs = await SharedPreferences.getInstance();
      final savedIds = prefs.getStringList('lifelog_scheduled_ids_v1') ?? const [];
      for (final s in savedIds) {
        final parsed = int.tryParse(s);
        if (parsed != null) _trackedScheduledIds.add(parsed);
      }
      final rawTimes = prefs.getString('lifelog_scheduled_fire_times_v1');
      if (rawTimes != null && rawTimes.isNotEmpty) {
        final decoded = jsonDecode(rawTimes);
        if (decoded is Map) {
          decoded.forEach((k, v) {
            final id = int.tryParse(k.toString());
            final ms = v is num ? v.toInt() : int.tryParse(v.toString());
            if (id != null && ms != null) {
              _scheduledFireTimes[id] = ms;
            }
          });
        }
      }
    } catch (_) {
      // An toàn trong môi trường test hoặc thiết bị không hỗ trợ kênh native
    }
  }

  /// Kiểm tra xem quyền thông báo hiện đã được cấp hay chưa.
  Future<bool> isPermissionGranted() async {
    await init();
    try {
      if (kIsWeb) {
        final webImpl = _plugin.resolvePlatformSpecificImplementation<
            WebFlutterLocalNotificationsPlugin>();
        return webImpl?.permissionStatus == WebNotificationPermission.granted;
      }
      if (defaultTargetPlatform == TargetPlatform.android) {
        final androidImpl = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        return await androidImpl?.areNotificationsEnabled() ?? false;
      }
    } catch (_) {}
    return false;
  }

  /// Gọi thẳng hộp thoại xin quyền của hệ điều hành (Android 13+ POST_NOTIFICATIONS + Exact Alarm / Web Notification).
  Future<bool> requestPermissionDirect() async {
    await init();
    try {
      if (kIsWeb) {
        final webImpl = _plugin.resolvePlatformSpecificImplementation<
            WebFlutterLocalNotificationsPlugin>();
        return await webImpl?.requestNotificationsPermission() ?? false;
      }
      if (defaultTargetPlatform == TargetPlatform.android) {
        final androidImpl = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        if (androidImpl == null) return false;
        final granted =
            await androidImpl.requestNotificationsPermission() ?? false;
        if (granted) {
          final canExact =
              await androidImpl.canScheduleExactNotifications() ?? true;
          if (!canExact) {
            try {
              await androidImpl.requestExactAlarmsPermission();
            } catch (_) {}
          }
        }
        return granted;
      }
    } catch (_) {}
    return false;
  }

  /// Mở thẳng trang Cài đặt thông báo của ứng dụng trên Android (dùng khi người dùng muốn bật lại).
  Future<void> openSystemNotificationSettings() async {
    try {
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
        await _plugin.openAppNotificationSettings();
      }
    } catch (_) {}
  }

  /// Xin quyền bật thông báo khi người dùng chọn một tính năng có hẹn thời gian
  /// (Ma Trận Eisenhower, Đếm ngược, Thư tương lai, Thư hẹn ngày, Việc cần làm).
  Future<bool> ensurePermissionForTimedFeature(
    BuildContext context, {
    required String featureName,
    bool forcePrompt = false,
  }) async {
    final alreadyGranted = await isPermissionGranted();
    if (alreadyGranted) return true;
    if (!forcePrompt && (_declinedThisSession || _promptOpen)) return false;
    if (!context.mounted) return false;

    _promptOpen = true;
    try {
      final agree = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  gradient: AppTheme.brandButtonGradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.notifications_active_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Bật thông báo LifeLog?',
                  style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          content: Text(
            'Bạn đang sử dụng tính năng "$featureName". Cho phép thông báo để LifeLog nhắc đúng giờ hẹn Ma Trận, việc 20h, giữ chuỗi Streak 23h, ngày đếm ngược, thư tới ngày và tin nhắn bạn bè / Admin.',
            style: const TextStyle(fontSize: 13.5, height: 1.45),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Để sau'),
            ),
            FilledButton.icon(
              onPressed: () => Navigator.pop(ctx, true),
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.primaryDeep,
              ),
              icon: const Icon(
                Icons.notifications_on_rounded,
                size: 17,
                color: Colors.white,
              ),
              label: const Text(
                'Bật thông báo',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      );

      if (agree == true) {
        final granted = await requestPermissionDirect();
        if (!granted) _declinedThisSession = true;
        return granted;
      }
      _declinedThisSession = true;
      return false;
    } finally {
      _promptOpen = false;
    }
  }

  /// Tính danh sách lịch thông báo cần đặt (hàm thuần — dễ kiểm thử 100% logic thời gian!).
  static List<ScheduledReminderPlan> buildScheduledPlans({
    required DateTime now,
    required List<DailyTodoModel> todos,
    required GamificationSummary gamification,
    required List<DayCounterModel> counters,
    required List<EisenhowerGoalModel> goals,
    required List<FutureLetterModel> futureLetters,
    required List<FriendMessageModel> friendMessages,
    required String currentUid,
    bool todoReminderEnabled = true,
    int todoReminderHour = 20,
    int todoReminderMinute = 0,
    bool streakReminderEnabled = true,
    int streakReminderHour = 23,
    int streakReminderMinute = 0,
  }) {
    final plans = <ScheduledReminderPlan>[];
    final todayIso = AppDateUtils.toIsoDate(now);

    String fmtHm(int h, int m) =>
        '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';

    // 1. Việc cần làm hôm nay — giờ tùy biến (mặc định 20:00) nếu vẫn còn việc chưa hoàn thành
    final pendingTodayTodos = todos
        .where((t) => t.targetDate == todayIso && !t.isCompleted)
        .toList();
    final todayTodoRemindAt = DateTime(
      now.year,
      now.month,
      now.day,
      todoReminderHour.clamp(0, 23),
      todoReminderMinute.clamp(0, 59),
    );
    if (todoReminderEnabled &&
        pendingTodayTodos.isNotEmpty &&
        todayTodoRemindAt.isAfter(now)) {
      final todoLines = pendingTodayTodos
          .take(5)
          .map((t) => '• ${t.title.trim()}')
          .toList();
      if (pendingTodayTodos.length > 5) {
        todoLines.add('...và ${pendingTodayTodos.length - 5} việc khác');
      }
      final hm = fmtHm(todoReminderHour, todoReminderMinute);
      plans.add(
        ScheduledReminderPlan(
          id: idTodo20h,
          scheduledAt: todayTodoRemindAt,
          title:
              '⏰ $hm rồi! Còn ${pendingTodayTodos.length} việc hôm nay chưa xong',
          body: todoLines.join('\n'),
          channelId: _channelRemindersId,
          channelName: _channelRemindersName,
          payload: payloadTodo,
        ),
      );
    }

    // 2. Giữ chuỗi Streak — giờ tùy biến (mặc định 23:00) nếu hôm nay chưa có hoạt động tích cực nào
    final todayActive = gamification.last7Days.any(
      (d) => d.isoDate == todayIso && d.active,
    );
    final streakHm = fmtHm(streakReminderHour, streakReminderMinute);
    final todayStreakRemindAt = DateTime(
      now.year,
      now.month,
      now.day,
      streakReminderHour.clamp(0, 23),
      streakReminderMinute.clamp(0, 59),
    );
    if (streakReminderEnabled &&
        !todayActive &&
        todayStreakRemindAt.isAfter(now)) {
      final shieldNote = gamification.streakFreezesAvailable > 0
          ? '\n❄️ Khiên băng hiện có: ${gamification.streakFreezesAvailable}/${gamification.maxStreakFreezes}'
          : '';
      plans.add(
        ScheduledReminderPlan(
          id: idStreak23hToday,
          scheduledAt: todayStreakRemindAt,
          title: '🔥 $streakHm rồi! Giữ chuỗi Streak của bạn',
          body: gamification.currentStreak > 0
              ? 'Đừng để đứt chuỗi ${gamification.currentStreak} ngày! Hãy làm 1 hoạt động nhỏ, tick việc hoặc viết 1 dòng nhật ký trước 0h nhé.$shieldNote'
              : 'Sắp sang ngày mới rồi — hãy ghi nhận 1 hoạt động để khởi tạo chuỗi Streak!',
          channelId: _channelRemindersId,
          channelName: _channelRemindersName,
          payload: payloadStreak,
        ),
      );
    }
    // Nhắc dự phòng ngày mai (tự hủy vào ngày mai ngay khi bạn có hoạt động)
    if (streakReminderEnabled) {
      final tomorrow = DateTime(
        now.year,
        now.month,
        now.day + 1,
        streakReminderHour.clamp(0, 23),
        streakReminderMinute.clamp(0, 59),
      );
      plans.add(
        ScheduledReminderPlan(
          id: idStreak23hTomorrow,
          scheduledAt: tomorrow,
          title: '🔥 $streakHm rồi! Giữ chuỗi Streak hôm nay',
          body:
              'Đừng quên hoàn thành 1 hoạt động, việc cần làm hoặc viết 1 dòng nhật ký trước khi hết ngày nhé!',
          channelId: _channelRemindersId,
          channelName: _channelRemindersName,
          payload: payloadStreak,
        ),
      );
    }

    // 3. Đếm ngược (`UNTIL`) — báo lúc 08:00 đúng ngày đến mốc
    for (final c in counters) {
      if (c.isArchived || c.mode != CounterMode.until) continue;
      final targetDay = AppDateUtils.parseIsoDate(c.referenceDate);
      final fireAt = DateTime(targetDay.year, targetDay.month, targetDay.day, 8, 0);
      if (fireAt.isAfter(now)) {
        plans.add(
          ScheduledReminderPlan(
            id: _stableId(200000, c.id),
            scheduledAt: fireAt,
            title: '🎉 Đã đến ngày: ${c.title}!',
            body:
                'Cột mốc đếm ngược ngày ${AppDateUtils.formatVn(c.referenceDate)} đã tới hôm nay!',
            channelId: _channelRemindersId,
            channelName: _channelRemindersName,
            payload: payloadCountdown,
          ),
        );
      }
    }

    // 4. Ma trận Eisenhower — báo đúng giờ hạn hoặc trước X phút (tùy chọn / tự nhập phút)
    for (final g in goals) {
      if (g.isCompleted) continue;
      final fireAt = g.scheduledReminderTime;
      if (fireAt == null || !fireAt.isAfter(now)) continue;
      final mins = g.effectiveRemindBeforeMinutes ?? 0;
      final beforeText = mins > 0
          ? EisenhowerGoalModel.formatRemindBeforeLabel(mins)
              .replaceFirst('Trước ', '')
          : '';
      final noteClean = (g.note ?? '').trim();
      final detailLines = <String>[
        '${g.quadrant.code} (${g.quadrant.title}) · Hạn ${AppDateUtils.formatDateTimeVn(g.dueDate!)}',
        if (noteClean.isNotEmpty) 'Chi tiết: $noteClean',
      ];
      plans.add(
        ScheduledReminderPlan(
          id: _stableId(300000, g.id),
          scheduledAt: fireAt,
          title: mins > 0
              ? '⏰ Còn $beforeText đến hạn: ${g.title}'
              : '⏰ Đến hạn Ma Trận: ${g.title}',
          body: detailLines.join('\n'),
          channelId: _channelRemindersId,
          channelName: _channelRemindersName,
          payload: payloadEisenhower,
        ),
      );
    }

    // 5. Thư gửi Tương lai — báo lúc 08:00 đúng ngày mở thư
    for (final l in futureLetters) {
      if (l.isArchived || l.isDelivered(now)) continue;
      final deliverDay = AppDateUtils.parseIsoDate(l.deliverDate);
      final fireAt =
          DateTime(deliverDay.year, deliverDay.month, deliverDay.day, 8, 0);
      if (fireAt.isAfter(now)) {
        plans.add(
          ScheduledReminderPlan(
            id: _stableId(400000, l.id),
            scheduledAt: fireAt,
            title: '💌 Thư gửi tương lai đã tới!',
            body:
                'Bức thư "${RichTextFormatter.stripFormatting(l.title)}" gửi từ ${AppDateUtils.formatVn(l.writtenDate)} đã tới ngày mở đọc.',
            channelId: _channelSocialId,
            channelName: _channelSocialName,
            payload: '$payloadFutureLetterPrefix${l.id}',
          ),
        );
      }
    }

    // 6. Thư hẹn ngày từ Bạn bè — báo lúc 08:00 đúng ngày mở thư
    for (final m in friendMessages) {
      if (!m.isIncomingFor(currentUid) ||
          !m.isScheduled ||
          m.isDelivered(now) ||
          m.isArchivedFor(currentUid) ||
          m.isDeletedFor(currentUid)) {
        continue;
      }
      final deliverDay = AppDateUtils.parseIsoDate(m.deliverDate!);
      final fireAt =
          DateTime(deliverDay.year, deliverDay.month, deliverDay.day, 8, 0);
      if (fireAt.isAfter(now)) {
        plans.add(
          ScheduledReminderPlan(
            id: _stableId(450000, m.id),
            scheduledAt: fireAt,
            title: '💌 Thư hẹn ngày từ ${m.fromName} đã mở khóa!',
            body: m.title,
            channelId: _channelSocialId,
            channelName: _channelSocialName,
            payload: '$payloadFriendLetterPrefix${m.id}',
          ),
        );
      }
    }

    return plans;
  }

  /// Đồng bộ toàn bộ lịch thông báo & bắn thông báo tức thì cho các sự kiện mới đến (debounce 400ms).
  void scheduleSync({
    required String currentUid,
    required bool isAdmin,
    required List<DailyTodoModel> todos,
    required GamificationSummary gamification,
    required List<DayCounterModel> counters,
    required List<EisenhowerGoalModel> goals,
    required List<FutureLetterModel> futureLetters,
    required List<FriendMessageModel> friendMessages,
    required List<FriendshipModel> friendships,
    required List<DisciplineGroupModel> invitedDisciplineGroups,
    required List<SystemAnnouncementModel> systemAnnouncements,
    required Set<String> readAnnouncementIds,
    required Set<String> dismissedAnnouncementIds,
    required List<AdminSupportMessageModel> adminSupportMessages,
  }) {
    _syncDebounce?.cancel();
    _syncDebounce = Timer(const Duration(milliseconds: 450), () {
      _runSyncNow(
        currentUid: currentUid,
        isAdmin: isAdmin,
        todos: todos,
        gamification: gamification,
        counters: counters,
        goals: goals,
        futureLetters: futureLetters,
        friendMessages: friendMessages,
        friendships: friendships,
        invitedDisciplineGroups: invitedDisciplineGroups,
        systemAnnouncements: systemAnnouncements,
        readAnnouncementIds: readAnnouncementIds,
        dismissedAnnouncementIds: dismissedAnnouncementIds,
        adminSupportMessages: adminSupportMessages,
      );
    });
  }

  Future<void> _ensureNotifiedLoaded(String uid) async {
    if (_loadedNotifiedUid == uid) return;
    _loadedNotifiedUid = uid;
    _notifiedEventKeys.clear();
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getStringList('lifelog_notified_events_$uid') ?? const [];
      _notifiedEventKeys.addAll(saved);
    } catch (_) {}
  }

  Future<void> _saveNotifiedKeys(String uid) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = _notifiedEventKeys.toList();
      final trimmed =
          list.length > 500 ? list.sublist(list.length - 500) : list;
      await prefs.setStringList('lifelog_notified_events_$uid', trimmed);
    } catch (_) {}
  }

  Future<void> _saveTrackedScheduledIds() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        'lifelog_scheduled_ids_v1',
        _trackedScheduledIds.map((e) => e.toString()).toList(),
      );
      final encodedTimes = <String, int>{};
      _scheduledFireTimes.forEach((k, v) {
        encodedTimes[k.toString()] = v;
      });
      await prefs.setString(
        'lifelog_scheduled_fire_times_v1',
        jsonEncode(encodedTimes),
      );
    } catch (_) {}
  }

  NotificationDetails _buildDetails({
    required String channelId,
    required String channelName,
    required String title,
    required String body,
    Importance importance = Importance.high,
  }) {
    final effectivePriority =
        importance == Importance.max ? Priority.max : Priority.high;
    return NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelName,
        importance: importance,
        priority: effectivePriority,
        autoCancel: true,
        playSound: true,
        enableVibration: true,
        styleInformation: BigTextStyleInformation(
          body,
          contentTitle: title,
        ),
      ),
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );
  }

  Future<void> _showInstant({
    required int id,
    required String title,
    required String body,
    required String channelId,
    required String channelName,
    Importance importance = Importance.high,
    String? payload,
  }) async {
    try {
      await _plugin.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: _buildDetails(
          channelId: channelId,
          channelName: channelName,
          title: title,
          body: body,
          importance: importance,
        ),
        payload: payload,
      );
    } catch (_) {}
  }

  Future<void> _schedulePlan(ScheduledReminderPlan plan) async {
    final sig =
        '${plan.scheduledAt.millisecondsSinceEpoch}|${plan.title}|${plan.body}|${plan.payload ?? ''}';
    if (_lastScheduledSig[plan.id] == sig) return;

    if (kIsWeb) {
      _webFallbackTimers[plan.id]?.cancel();
      final delay = plan.scheduledAt.difference(DateTime.now());
      if (delay > Duration.zero && delay <= const Duration(hours: 24)) {
        _webFallbackTimers[plan.id] = Timer(delay, () {
          _webFallbackTimers.remove(plan.id);
          _showInstant(
            id: plan.id,
            title: plan.title,
            body: plan.body,
            channelId: plan.channelId,
            channelName: plan.channelName,
            importance: Importance.max,
            payload: plan.payload,
          );
        });
      }
      _lastScheduledSig[plan.id] = sig;
      return;
    }

    final tzTime = tz.TZDateTime.from(plan.scheduledAt, tz.local);
    final details = _buildDetails(
      channelId: plan.channelId,
      channelName: plan.channelName,
      title: plan.title,
      body: plan.body,
      importance: plan.channelId == _channelRemindersId
          ? Importance.max
          : Importance.high,
    );
    try {
      await _plugin.zonedSchedule(
        id: plan.id,
        title: plan.title,
        body: plan.body,
        scheduledDate: tzTime,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: plan.payload,
      );
      _lastScheduledSig[plan.id] = sig;
    } catch (_) {
      try {
        await _plugin.zonedSchedule(
          id: plan.id,
          title: plan.title,
          body: plan.body,
          scheduledDate: tzTime,
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          payload: plan.payload,
        );
        _lastScheduledSig[plan.id] = sig;
      } catch (_) {}
    }
  }

  Future<void> _runSyncNow({
    required String currentUid,
    required bool isAdmin,
    required List<DailyTodoModel> todos,
    required GamificationSummary gamification,
    required List<DayCounterModel> counters,
    required List<EisenhowerGoalModel> goals,
    required List<FutureLetterModel> futureLetters,
    required List<FriendMessageModel> friendMessages,
    required List<FriendshipModel> friendships,
    required List<DisciplineGroupModel> invitedDisciplineGroups,
    required List<SystemAnnouncementModel> systemAnnouncements,
    required Set<String> readAnnouncementIds,
    required Set<String> dismissedAnnouncementIds,
    required List<AdminSupportMessageModel> adminSupportMessages,
  }) async {
    await init();
    final granted = await isPermissionGranted();
    if (!granted) return;

    await _ensureNotifiedLoaded(currentUid);
    final now = DateTime.now();
    final todayIso = AppDateUtils.toIsoDate(now);

    await loadReminderPreferences();

    // -------------------------------------------------------------------------
    // A. ĐỒNG BỘ TOÀN BỘ LỊCH THÔNG BÁO HẸN GIỜ
    // -------------------------------------------------------------------------
    final plans = buildScheduledPlans(
      now: now,
      todos: todos,
      gamification: gamification,
      counters: counters,
      goals: goals,
      futureLetters: futureLetters,
      friendMessages: friendMessages,
      currentUid: currentUid,
      todoReminderEnabled: _todoReminderEnabled,
      todoReminderHour: _todoReminderHour,
      todoReminderMinute: _todoReminderMinute,
      streakReminderEnabled: _streakReminderEnabled,
      streakReminderHour: _streakReminderHour,
      streakReminderMinute: _streakReminderMinute,
    );
    final desiredIds = plans.map((p) => p.id).toSet();

    // CHỈ hủy những lịch hẹn CHƯA TỚI GIỜ PHÁT (VD người dùng đã tích xong / xóa mục tiêu TRƯỚC giờ hẹn).
    // Những thông báo ĐÃ TỚI GIỜ PHÁT (fireTime <= now) KHÔNG gọi _plugin.cancel(id)
    // để tránh xóa mất thông báo vừa hiện trên thanh trạng thái!
    final idsToCancel = staleIdsToCancel(
      trackedFireTimes: _scheduledFireTimes,
      desiredIds: desiredIds,
      now: now,
    );
    for (final id in idsToCancel) {
      _webFallbackTimers.remove(id)?.cancel();
      try {
        await _plugin.cancel(id: id);
      } catch (_) {}
    }

    // Dọn toàn bộ ID không còn trong lịch tương lai khỏi danh sách theo dõi nội bộ
    final staleIds = _trackedScheduledIds.difference(desiredIds).toList();
    for (final stale in staleIds) {
      _trackedScheduledIds.remove(stale);
      _scheduledFireTimes.remove(stale);
      _lastScheduledSig.remove(stale);
    }

    for (final plan in plans) {
      await _schedulePlan(plan);
      _trackedScheduledIds.add(plan.id);
      _scheduledFireTimes[plan.id] = plan.scheduledAt.millisecondsSinceEpoch;
    }
    await _saveTrackedScheduledIds();

    // -------------------------------------------------------------------------
    // B. THÔNG BÁO TỨC THÌ CHO CÁC SỰ KIỆN ĐẾN MỚI (CHỐNG TRÙNG LẶP)
    // -------------------------------------------------------------------------
    bool dirtyNotified = false;

    Future<void> fireOnce({
      required String eventKey,
      required int notifBase,
      required String title,
      required String body,
      required String channelId,
      required String channelName,
      Importance importance = Importance.high,
      String? payload,
    }) async {
      if (_notifiedEventKeys.contains(eventKey)) return;
      _notifiedEventKeys.add(eventKey);
      dirtyNotified = true;
      await _showInstant(
        id: _stableId(notifBase, eventKey),
        title: title,
        body: body,
        channelId: channelId,
        channelName: channelName,
        importance: importance,
        payload: payload,
      );
    }

    // 1. Đếm ngược tới đúng hôm nay
    for (final c in counters) {
      if (!c.isArchived &&
          c.mode == CounterMode.until &&
          c.referenceDate == todayIso) {
        await fireOnce(
          eventKey: 'cnt_today_${c.id}_$todayIso',
          notifBase: 500000,
          title: '🎉 Đã đến ngày: ${c.title}!',
          body: 'Hôm nay (${AppDateUtils.formatVn(c.referenceDate)}) là ngày đếm ngược bạn đã đặt.',
          channelId: _channelRemindersId,
          channelName: _channelRemindersName,
          importance: Importance.max,
          payload: payloadCountdown,
        );
      }
    }

    // 2. Thư tương lai đã tới ngày nhận (chưa đọc)
    for (final l in futureLetters) {
      if (!l.isArchived && l.isDelivered(now) && !l.isRead) {
        await fireOnce(
          eventKey: 'fl_arrived_${l.id}',
          notifBase: 550000,
          title: '💌 Thư từ quá khứ đã tới!',
          body:
              '"${RichTextFormatter.stripFormatting(l.title)}" — gửi từ ngày ${AppDateUtils.formatVn(l.writtenDate)}. Chạm để mở đọc ngay!',
          channelId: _channelSocialId,
          channelName: _channelSocialName,
          payload: '$payloadFutureLetterPrefix${l.id}',
        );
      }
    }

    // 3. Thông báo Hệ thống từ Admin (chưa đọc & chưa xóa)
    for (final ann in systemAnnouncements) {
      if (dismissedAnnouncementIds.contains(ann.id) ||
          readAnnouncementIds.contains(ann.id)) {
        continue;
      }
      await fireOnce(
        eventKey: 'sys_ann_${ann.id}',
        notifBase: 600000,
        title: '📢 Thông báo Hệ thống: ${ann.title}',
        body: ann.content,
        channelId: _channelAdminId,
        channelName: _channelAdminName,
        importance: Importance.max,
        payload: '$payloadSystemAnnouncementPrefix${ann.id}',
      );
    }

    // 4. Thư bạn bè & Gợi ý hoạt động mới (đã tới ngày mở & chưa đọc)
    for (final msg in friendMessages) {
      if (!msg.isIncomingFor(currentUid) ||
          msg.isRead ||
          !msg.isDelivered(now) ||
          msg.isArchivedFor(currentUid) ||
          msg.isDeletedFor(currentUid)) {
        continue;
      }
      if (msg.isActivityNudge) {
        await fireOnce(
          eventKey: 'fm_nudge_${msg.id}',
          notifBase: 650000,
          title:
              '🔥 ${msg.fromName} gợi ý hoạt động: ${msg.suggestedActivityName ?? msg.title}',
          body: msg.content,
          channelId: _channelSocialId,
          channelName: _channelSocialName,
          payload: '$payloadFriendNudgePrefix${msg.id}',
        );
      } else {
        final msgPreview = msg.content.trim();
        await fireOnce(
          eventKey: 'fm_letter_${msg.id}',
          notifBase: 650000,
          title: msg.isScheduled
              ? '💌 Thư hẹn ngày từ ${msg.fromName} đã mở!'
              : '✉️ Thư mới từ ${msg.fromName}',
          body: msgPreview.isNotEmpty
              ? '${msg.title}\n$msgPreview'
              : msg.title,
          channelId: _channelSocialId,
          channelName: _channelSocialName,
          payload: '$payloadFriendLetterPrefix${msg.id}',
        );
      }
    }

    // 5. Lời mời kết bạn đến
    for (final f in friendships) {
      if (!f.isIncomingFor(currentUid)) continue;
      await fireOnce(
        eventKey: 'fr_req_${f.id}',
        notifBase: 700000,
        title: '👋 Lời mời kết bạn mới',
        body: '${f.requesterName} muốn kết bạn với bạn trên LifeLog.',
        channelId: _channelSocialId,
        channelName: _channelSocialName,
        payload: payloadFriendRequest,
      );
    }

    // 6. Lời mời tham gia Nhóm Thử thách Kỷ luật
    for (final g in invitedDisciplineGroups) {
      await fireOnce(
        eventKey: 'grp_inv_${g.id}_$currentUid',
        notifBase: 750000,
        title: '🏆 Lời mời tham gia Nhóm Kỷ luật',
        body:
            '${g.creatorName} mời bạn tham gia nhóm "${g.title}" (${g.activityName} · ${g.targetDays} ngày).',
        channelId: _channelSocialId,
        channelName: _channelSocialName,
        payload: payloadGroupInvite,
      );
    }

    // 7. Riêng Admin: thông báo khi có Thư mới từ Người dùng gửi lên
    if (isAdmin) {
      for (final sup in adminSupportMessages) {
        if (sup.isDone || sup.hasReadBy(currentUid)) continue;
        final supContent = sup.content.trim();
        await fireOnce(
          eventKey: 'adm_sup_${sup.id}',
          notifBase: 800000,
          title: '📩 Thư mới từ người dùng ${sup.senderName}',
          body: supContent.isNotEmpty
              ? '${sup.title}\n$supContent'
              : sup.title,
          channelId: _channelAdminId,
          channelName: _channelAdminName,
          importance: Importance.max,
          payload: payloadAdminSupport,
        );
      }
    }

    if (dirtyNotified) {
      await _saveNotifiedKeys(currentUid);
    }
  }
}
