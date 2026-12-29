import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/theme_controller.dart';
import '../../core/theme/wallpaper_controller.dart';
import '../../core/utils/date_utils.dart';
import '../../models/achievement_model.dart';
import '../../models/activity_model.dart';
import '../../models/calendar_model.dart';
import '../../models/daily_todo_model.dart';
import '../../models/day_counter_model.dart';
import '../../models/eisenhower_goal_model.dart';
import '../../models/future_letter_model.dart';
import '../../models/gamification_model.dart';
import '../../models/journal_entry_model.dart';
import '../../models/life_goal_model.dart';
import '../../models/metric_model.dart';
import '../../models/moment_model.dart';
import '../../models/permanent_note_model.dart';
import '../../models/quote_model.dart';
import '../../models/social_model.dart';
import '../../models/study_model.dart';
import '../../models/vault_model.dart';
import '../../services/auth_service.dart';
import '../../services/backup_service.dart';
import '../../services/lifelog_repository.dart';
import '../../services/notification_service.dart';
import '../../services/sound_feedback_service.dart';
import '../../services/vault_local_service.dart';
import '../../widgets/celebration_modal.dart';
import '../../widgets/cute_date_time_picker.dart';
import '../../widgets/global_search_sheet.dart';
import '../../widgets/premium_ui.dart';
import '../admin/admin_tab.dart';
import '../calendar/calendar_tab.dart';
import '../dashboard/dashboard_tab.dart';
import '../eisenhower/eisenhower_tab.dart';
import '../friends/friends_tab.dart';
import '../journal/future_mailbox_sheet.dart';
import '../journal/journal_tab.dart';
import '../metrics/metrics_tab.dart';
import '../moments/moments_tab.dart';
import '../settings/settings_screen.dart';
import '../stats/stats_tab.dart';
import '../study/study_tab.dart';
import '../vault/vault_tab.dart';

/// Khung chính của ứng dụng LifeLog Mobile (Baby Blue đa sắc):
/// Thứ tự Taskbar: Tổng quan → Ma trận → Nhật ký → Chỉ số → Khoảnh khắc → Lịch → Thống kê (cuối cùng),
/// kèm nút Hộp thư & Thông báo trên Header và Trung tâm tính năng (`Apps`).
class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.user,
    required this.themeController,
    this.wallpaperController,
  });

  final User user;
  final ThemeController themeController;
  final WallpaperController? wallpaperController;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final LifeLogRepository _repo;
  late final VaultLocalService _vaultService;
  VaultCatalogSnapshot _vaultCatalog = VaultCatalogSnapshot.empty;
  String? _vaultFocusFolderId;
  int _vaultFocusVersion = 0;
  List<StudyDeckModel> _studyDecks = const [];
  List<StudyCardModel> _studyCards = const [];
  String? _studyFocusDeckId;
  int _studyFocusVersion = 0;
  final List<StreamSubscription<dynamic>> _subs = [];
  StreamSubscription<List<ManagedAccountModel>>? _accountsSub;
  StreamSubscription<List<AdminSupportMessageModel>>? _adminSupportSub;
  StreamSubscription<String>? _notifTapSub;

  late final Stream<List<QuoteModel>> _quotesBroadcast;
  late final Stream<List<ActivityModel>> _activitiesBroadcast;
  late final Stream<List<ActivityLogModel>> _activityLogsBroadcast;
  late final Stream<List<DayCounterModel>> _countersBroadcast;
  late final Stream<List<FutureLetterModel>> _futureLettersBroadcast;

  late final AnimationController _tabAnimCtrl;
  late final Animation<double> _tabFade;

  int _tabIndex = 0;
  final Set<int> _activatedTabIndices = <int>{0};
  String _lastObservedToday = AppDateUtils.todayIso();
  String _selectedDate = AppDateUtils.todayIso();
  bool _initFailed = false;
  late UserRole _userRole;
  bool get _isAdmin => _userRole.isAdmin;
  String? _username;
  Uint8List? _avatarBytes;

  List<QuoteModel> _quotes = const [];
  List<QuoteModel> _deletedQuotes = const [];
  List<DailyTodoModel> _todos = const [];
  List<RecurringTodoRuleModel> _recurringTodoRules = const [];
  String? _equippedAchievementId;
  bool _todosLoaded = false;
  String _lastRecurringSyncSig = '';
  List<ActivityModel> _activities = const [];
  List<ActivityLogModel> _activityLogs = const [];
  List<EisenhowerGoalModel> _goals = const [];
  List<DayCounterModel> _counters = const [];
  List<MetricModel> _metrics = const [];
  List<MetricLogModel> _metricLogs = const [];
  List<CalendarEventModel> _calendarEvents = const [];
  List<StarredDayModel> _starredDays = const [];
  List<SystemHolidayOverrideModel> _systemHolidayOverrides = const [];
  List<JournalEntryModel> _journalEntries = const [];
  List<FutureLetterModel> _futureLetters = const [];
  List<PermanentNoteSectionModel> _permanentNoteSections = const [];
  List<String> _permanentNoteTabOrder = const [];
  Set<String> _hiddenPermanentNoteSectionIds = const {};
  List<PermanentNoteModel> _permanentNotes = const [];
  List<LifeGoalSectionModel> _lifeGoalSections = const [];
  List<String> _lifeGoalTabOrder = const [];
  List<LifeGoalModel> _lifeGoals = const [];
  AppSystemRulesConfig _appSystemRules = AppSystemRulesConfig.defaults;
  List<MomentModel> _moments = const [];
  List<FriendshipModel> _friendships = const [];
  List<PublicProfileModel> _publicProfiles = const [];
  List<FriendMessageModel> _friendMessages = const [];
  List<DisciplineGroupModel> _disciplineGroups = const [];
  List<DisciplineGroupModel> _invitedDisciplineGroups = const [];
  List<SystemAnnouncementModel> _systemAnnouncements = const [];
  Set<String> _readAnnouncementIds = const {};
  Set<String> _dismissedAnnouncementIds = const {};
  Set<String> _dismissedSystemQuoteIds = const {};
  Set<String> _permanentlyDeletedSystemQuoteIds = const {};
  Set<String> _starredSystemQuoteIds = const {};
  Map<String, String> _systemQuoteExplanations = const {};
  BackupReminderStatus? _backupReminder;
  List<ManagedAccountModel> _managedAccounts = const [];
  List<AdminSupportMessageModel> _adminSupportMessages = const [];
  List<AdminSupportMessageModel> _mySentAdminMessages = const [];
  String _lastPublicProfileSig = '';
  Timer? _celebrationSettleTimer;
  bool _initialStreamsSettled = false;
  bool _celebrationDialogOpen = false;
  int _lastEvaluatedXp = -1;
  int _lastEvaluatedStreak = -1;
  int _bankedXp = 0;
  final Map<String, List<DateTime>> _recentActivityLogTimes =
      <String, List<DateTime>>{};
  final Map<String, int> _sessionActivityDateCounts = <String, int>{};

  List<_LifeLogModuleSpec> get _visibleModules =>
      _kLifeLogModules.where((m) => !m.adminOnly || _isAdmin).toList();

  @override
  void initState() {
    super.initState();
    _userRole = isSuperAdminEmail(widget.user.email)
        ? UserRole.superAdmin
        : UserRole.user;
    WidgetsBinding.instance.addObserver(this);
    _tabAnimCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 110),
      value: 1.0,
    );
    _tabFade = Tween<double>(begin: 0.96, end: 1.0).animate(
      CurvedAnimation(
        parent: _tabAnimCtrl,
        curve: Curves.easeOut,
      ),
    );

    _repo = LifeLogRepository(uid: widget.user.uid);
    _vaultService = VaultLocalService(uid: widget.user.uid);
    _vaultService.catalogNotifier.addListener(_onVaultCatalogChanged);
    _vaultService.load();
    _quotesBroadcast = _repo.watchAllQuotes().asBroadcastStream();
    _activitiesBroadcast = _repo.watchAllActivities().asBroadcastStream();
    _activityLogsBroadcast = _repo.watchAllActivityLogs().asBroadcastStream();
    _countersBroadcast = _repo.watchAllCounters().asBroadcastStream();
    _futureLettersBroadcast = _repo.watchAllFutureLetters().asBroadcastStream();
    _bootstrapUser();
    _subscribeStreams();
    _loadBackupReminder();
    SoundFeedbackService.instance.init();
    NotificationService.instance.loadReminderPreferences();
    _celebrationSettleTimer = Timer(const Duration(milliseconds: 1600), () {
      if (mounted) _initialStreamsSettled = true;
    });
    _notifTapSub = NotificationService.instance.onNotificationTap.listen(
      _handleNotificationPayload,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final launchPayload =
          NotificationService.instance.takePendingLaunchPayload();
      if (launchPayload != null && launchPayload.isNotEmpty) {
        _handleNotificationPayload(launchPayload);
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      final nowToday = AppDateUtils.todayIso();
      if (nowToday != _lastObservedToday) {
        final wasViewingOldToday = _selectedDate == _lastObservedToday;
        _lastObservedToday = nowToday;
        if (mounted) {
          setState(() {
            if (wasViewingOldToday) {
              _selectedDate = nowToday;
            }
          });
        }
      }
      AuthService.instance.reloadAndSyncVerification(widget.user);
    }
  }

  void _syncAccountsSubscription(bool isAdmin) {
    if (isAdmin) {
      _accountsSub ??= _repo.watchAllManagedAccounts().listen((items) {
        if (mounted) setState(() => _managedAccounts = items);
      }, onError: (_) {});
      _adminSupportSub ??= _repo.watchAllAdminSupportMessages().listen((items) {
        if (mounted) setState(() => _adminSupportMessages = items);
      }, onError: (_) {});
    } else {
      _accountsSub?.cancel();
      _accountsSub = null;
      _adminSupportSub?.cancel();
      _adminSupportSub = null;
      if ((_managedAccounts.isNotEmpty || _adminSupportMessages.isNotEmpty) &&
          mounted) {
        setState(() {
          _managedAccounts = const [];
          _adminSupportMessages = const [];
        });
      }
    }
  }

  void _subscribeStreams() {
    _syncAccountsSubscription(_isAdmin);
    _subs.add(
      _repo.watchUserRole(widget.user.email).listen((role) {
        if (!mounted) return;
        setState(() {
          _userRole = role;
          final maxIndex = _visibleModules.length - 1;
          if (_tabIndex > maxIndex) _tabIndex = maxIndex;
        });
        _syncAccountsSubscription(role.isAdmin);
      }),
    );
    _subs.add(
      _repo.watchUsername().listen((val) {
        if (mounted) setState(() => _username = val);
      }),
    );
    _subs.add(
      _repo.watchAvatarBytes().listen((bytes) {
        if (mounted) setState(() => _avatarBytes = bytes);
      }),
    );
    _subs.add(
      _repo.watchSystemHolidayOverrides().listen((items) {
        if (mounted) setState(() => _systemHolidayOverrides = items);
      }),
    );
    _subs.add(
      _quotesBroadcast.listen((items) {
        if (mounted) {
          setState(() {
            _quotes = items.where((q) => !q.isDeleted).toList();
            _deletedQuotes = items.where((q) => q.isDeleted).toList();
          });
        }
      }),
    );
    _subs.add(
      _repo.watchAllTodos().listen((items) {
        if (mounted) {
          setState(() {
            _todos = items;
            _todosLoaded = true;
          });
          _syncRecurringTodosIfNeeded();
        }
      }),
    );
    _subs.add(
      _repo.watchRecurringTodoRules().listen((items) {
        if (mounted) {
          setState(() => _recurringTodoRules = items);
          _syncRecurringTodosIfNeeded();
        }
      }),
    );
    _subs.add(
      _repo.watchEquippedAchievementId().listen((id) {
        if (mounted) setState(() => _equippedAchievementId = id);
      }),
    );
    _subs.add(
      _repo.watchBankedXp().listen((xp) {
        if (mounted) setState(() => _bankedXp = xp);
      }, onError: (_) {}),
    );
    _subs.add(
      _repo.watchPermanentNoteTabOrder().listen((order) {
        if (mounted) setState(() => _permanentNoteTabOrder = order);
      }, onError: (_) {}),
    );
    _subs.add(
      _repo.watchLifeGoalTabOrder().listen((order) {
        if (mounted) setState(() => _lifeGoalTabOrder = order);
      }, onError: (_) {}),
    );
    _subs.add(
      _repo.watchHiddenPermanentNoteSectionIds().listen((ids) {
        if (mounted) setState(() => _hiddenPermanentNoteSectionIds = ids);
      }, onError: (_) {}),
    );
    _subs.add(
      _repo.watchAllStudyDecks().listen((decks) {
        if (mounted) setState(() => _studyDecks = decks);
      }, onError: (_) {}),
    );
    _subs.add(
      _repo.watchAllStudyCards().listen((cards) {
        if (mounted) setState(() => _studyCards = cards);
      }, onError: (_) {}),
    );
    _subs.add(
      _repo.watchAppSystemRules().listen((rules) {
        if (mounted) {
          final curTs = _appSystemRules.updatedAt;
          final nextTs = rules.updatedAt;
          if (curTs != null && nextTs != null && nextTs.isBefore(curTs)) {
            return;
          }
          final daysChanged =
              rules.backupReminderDays != _appSystemRules.backupReminderDays;
          setState(() => _appSystemRules = rules);
          if (daysChanged) _loadBackupReminder();
        }
      }, onError: (_) {}),
    );
    _subs.add(
      _repo.watchSystemAppSystemRules().listen((rules) {
        if (mounted && rules != null) {
          final curTs = _appSystemRules.updatedAt;
          final nextTs = rules.updatedAt;
          if (curTs != null && nextTs != null && nextTs.isBefore(curTs)) {
            return;
          }
          final daysChanged =
              rules.backupReminderDays != _appSystemRules.backupReminderDays;
          setState(() => _appSystemRules = rules);
          if (daysChanged) _loadBackupReminder();
        }
      }, onError: (_) {}),
    );
    _subs.add(
      _activitiesBroadcast.listen((items) {
        if (mounted) setState(() => _activities = items);
      }),
    );
    _subs.add(
      _activityLogsBroadcast.listen((items) {
        if (mounted) setState(() => _activityLogs = items);
      }),
    );
    _subs.add(
      _repo.watchAllGoals().listen((items) {
        if (mounted) setState(() => _goals = items);
      }),
    );
    _subs.add(
      _countersBroadcast.listen((items) {
        if (mounted) setState(() => _counters = items);
      }),
    );
    _subs.add(
      _repo.watchAllMetrics().listen((items) {
        if (mounted) setState(() => _metrics = items);
      }),
    );
    _subs.add(
      _repo.watchAllMetricLogs().listen((items) {
        if (mounted) setState(() => _metricLogs = items);
      }),
    );
    _subs.add(
      _repo.watchAllCalendarEvents().listen((items) {
        if (mounted) setState(() => _calendarEvents = items);
      }),
    );
    _subs.add(
      _repo.watchAllStarredDays().listen((items) {
        if (mounted) setState(() => _starredDays = items);
      }),
    );
    _subs.add(
      _repo.watchAllJournalEntries().listen((items) {
        if (mounted) setState(() => _journalEntries = items);
      }),
    );
    _subs.add(
      _futureLettersBroadcast.listen((items) {
        if (mounted) setState(() => _futureLetters = items);
      }),
    );
    _subs.add(
      _repo.watchAllLifeGoalSections().listen((items) {
        if (mounted) setState(() => _lifeGoalSections = items);
      }),
    );
    _subs.add(
      _repo.watchAllLifeGoals().listen((items) {
        if (mounted) setState(() => _lifeGoals = items);
      }),
    );
    _subs.add(
      _repo.watchAllPermanentNoteSections().listen((items) {
        if (mounted) setState(() => _permanentNoteSections = items);
      }),
    );
    _subs.add(
      _repo.watchAllPermanentNotes().listen((items) {
        if (mounted) setState(() => _permanentNotes = items);
      }),
    );
    _subs.add(
      _repo.watchAllMoments().listen((items) {
        if (mounted) setState(() => _moments = items);
      }),
    );
    _subs.add(
      _repo.watchFriendships().listen((items) {
        if (mounted) setState(() => _friendships = items);
      }),
    );
    _subs.add(
      _repo.watchFriendMessages().listen((items) {
        if (mounted) setState(() => _friendMessages = items);
      }),
    );
    _subs.add(
      _repo.watchDisciplineGroups().listen((items) {
        if (mounted) setState(() => _disciplineGroups = items);
      }),
    );
    _subs.add(
      _repo.watchInvitedDisciplineGroups().listen((items) {
        if (mounted) setState(() => _invitedDisciplineGroups = items);
      }, onError: (_) {}),
    );
    _subs.add(
      _repo.watchSystemAnnouncements().listen((items) {
        if (mounted) setState(() => _systemAnnouncements = items);
      }),
    );
    _subs.add(
      _repo.watchReadAnnouncementIds().listen((ids) {
        if (mounted) setState(() => _readAnnouncementIds = ids);
      }),
    );
    _subs.add(
      _repo.watchDismissedAnnouncementIds().listen((ids) {
        if (mounted) setState(() => _dismissedAnnouncementIds = ids);
      }),
    );
    _subs.add(
      _repo.watchSystemQuoteDeletionStates().listen((state) {
        if (mounted) {
          setState(() {
            _dismissedSystemQuoteIds = state.trashedIds;
            _permanentlyDeletedSystemQuoteIds = state.permanentlyDeletedIds;
          });
        }
      }, onError: (_) {}),
    );
    _subs.add(
      _repo.watchSystemQuoteExplanations().listen((overrides) {
        if (mounted) setState(() => _systemQuoteExplanations = overrides);
      }, onError: (_) {}),
    );
    _subs.add(
      _repo.watchStarredSystemQuoteIds().listen((ids) {
        if (mounted) setState(() => _starredSystemQuoteIds = ids);
      }, onError: (_) {}),
    );
    _subs.add(
      _repo.watchPublicProfiles().listen((profiles) {
        if (mounted) setState(() => _publicProfiles = profiles);
      }, onError: (_) {}),
    );
    _subs.add(
      _repo.watchMyAdminSupportMessages().listen((items) {
        if (mounted) setState(() => _mySentAdminMessages = items);
      }, onError: (_) {}),
    );
  }

  void _onVaultCatalogChanged() {
    if (!mounted) return;
    setState(() => _vaultCatalog = _vaultService.snapshot);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _vaultService.catalogNotifier.removeListener(_onVaultCatalogChanged);
    _vaultService.dispose();
    _celebrationSettleTimer?.cancel();
    _tabAnimCtrl.dispose();
    _notifTapSub?.cancel();
    _accountsSub?.cancel();
    _adminSupportSub?.cancel();
    for (final sub in _subs) {
      sub.cancel();
    }
    super.dispose();
  }

  void _handleNotificationPayload(String payload) {
    if (!mounted) return;
    final clean = payload.trim();
    if (clean.isEmpty) return;

    if (clean.startsWith('route:dashboard:')) {
      _switchTab(0);
      return;
    }
    if (clean == NotificationService.payloadEisenhower) {
      _switchTab(1);
      return;
    }
    if (clean.startsWith(NotificationService.payloadFutureLetterPrefix)) {
      _switchTab(2);
      final letterId =
          clean.substring(NotificationService.payloadFutureLetterPrefix.length);
      FutureLetterModel? matched;
      for (final l in _futureLetters) {
        if (l.id == letterId) {
          matched = l;
          break;
        }
      }
      if (matched != null && matched.isDelivered()) {
        final target = matched;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          showDeliveredLetterReaderSheet(
            context,
            letter: target,
            loadLetterMediaBytes: _repo.loadFutureLetterMediaBytes,
            onMarkRead: _repo.markFutureLetterRead,
            onArchive: (letter, archived) async {
              await _repo.setFutureLetterArchived(letter, archived);
              _showNotice(
                archived ? 'Đã lưu trữ bức thư' : 'Đã khôi phục bức thư',
                color: AppTheme.accentWarm,
              );
            },
            onDelete: (letter) async {
              await _repo.deleteFutureLetter(letter);
              _showNotice('Đã xóa bức thư', color: AppTheme.accentWarm);
            },
          );
        });
      }
      return;
    }
    if (clean.startsWith(NotificationService.payloadFriendLetterPrefix) ||
        clean.startsWith(NotificationService.payloadFriendNudgePrefix)) {
      _switchTab(8);
      final prefix =
          clean.startsWith(NotificationService.payloadFriendLetterPrefix)
              ? NotificationService.payloadFriendLetterPrefix
              : NotificationService.payloadFriendNudgePrefix;
      final msgId = clean.substring(prefix.length);
      FriendMessageModel? matched;
      for (final m in _friendMessages) {
        if (m.id == msgId) {
          matched = m;
          break;
        }
      }
      if (matched != null && matched.isDelivered()) {
        final target = matched;
        if (!target.isRead) {
          _repo.markFriendMessageRead(target.id);
        }
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          showFriendMessageDetailSheet(
            context,
            msg: target,
            isArchived: target.isArchivedFor(widget.user.uid),
            loadSharedMediaBytes: _repo.loadSharedMediaBytes,
            onAdoptSuggestedActivity: _adoptSuggestedActivity,
            onArchiveFriendMessage: (id, archived) async {
              await _repo.setFriendMessageArchived(id, archived);
              _showNotice(
                archived
                    ? 'Đã lưu trữ tin nhắn bạn bè'
                    : 'Đã khôi phục tin nhắn bạn bè',
                color: AppTheme.accentWarm,
              );
            },
            onDeleteFriendMessage: _repo.deleteFriendMessage,
          );
        });
      }
      return;
    }
    if (clean == NotificationService.payloadFriendRequest ||
        clean == NotificationService.payloadGroupInvite) {
      _switchTab(8);
      return;
    }
    if (clean.startsWith(NotificationService.payloadSystemAnnouncementPrefix)) {
      _openMailboxSheet(initialChannel: 2);
      return;
    }
    if (clean == NotificationService.payloadAdminSupport) {
      if (_isAdmin) {
        _switchTab(9);
      }
      return;
    }
  }

  Future<void> _bootstrapUser() async {
    try {
      await _repo.ensureUserInitialized(widget.user);
      await AuthService.instance.reloadAndSyncVerification(widget.user);
    } catch (_) {
      if (mounted) setState(() => _initFailed = true);
    }
  }

  void _switchTab(int index) {
    FocusManager.instance.primaryFocus?.unfocus();
    if (_tabIndex == index) {
      if (!_activatedTabIndices.contains(index)) {
        setState(() => _activatedTabIndices.add(index));
      }
      return;
    }
    HapticFeedback.selectionClick();
    setState(() {
      _tabIndex = index;
      _activatedTabIndices.add(index);
    });
    _tabAnimCtrl.forward(from: 0.0);
  }

  void _showNotice(String text, {Color color = AppTheme.primaryDeep}) {
    if (!mounted) return;
    XpCelebrationOverlay.show(
      context,
      message: text,
      accent: color,
    );
  }

  void _openGlobalSearchSheet() {
    showGlobalSearchSheet(
      context: context,
      journalEntries: _journalEntries,
      permanentNotes: _permanentNotes,
      permanentNoteSections: _permanentNoteSections,
      moments: _moments,
      lifeGoals: _lifeGoals,
      futureLetters: _futureLetters,
      goals: _goals,
      todos: _todos,
      activities: _activities,
      counters: _counters,
      metrics: _metrics,
      calendarEvents: _calendarEvents,
      vaultCatalog: _vaultCatalog,
      studyDecks: _studyDecks,
      studyCards: _studyCards,
      onNavigateToHit: (
        tabIndex, {
        isoDate,
        openMailbox = false,
        vaultFolderId,
        studyDeckId,
      }) {
        if (isoDate != null && isoDate.isNotEmpty) {
          setState(() => _selectedDate = isoDate);
        }
        if (tabIndex == 3) {
          setState(() {
            _studyFocusDeckId = studyDeckId;
            _studyFocusVersion += 1;
          });
        }
        if (tabIndex == 6) {
          setState(() {
            _vaultFocusFolderId = vaultFolderId;
            _vaultFocusVersion += 1;
          });
        }
        if (openMailbox) {
          _openMailboxSheet(initialChannel: 0);
          return;
        }
        _switchTab(tabIndex);
      },
    );
  }

  Future<void> _pickDate() async {
    FocusManager.instance.primaryFocus?.unfocus();
    HapticFeedback.selectionClick();
    final current =
        DateTime.tryParse('${_selectedDate}T00:00:00') ?? DateTime.now();
    final picked = await showCuteDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
      helpText: 'Chọn ngày xem trên LifeLog',
    );
    if (picked != null) {
      setState(() => _selectedDate = AppDateUtils.toIsoDate(picked));
    }
  }

  void _syncPublicProfileIfNeeded(GamificationSummary gamification) {
    final activeUser = AuthService.instance.currentUser ?? widget.user;
    final displayName = (activeUser.displayName ??
            widget.user.displayName ??
            widget.user.email?.split('@').first ??
            'LifeLog User')
        .trim();
    final bestPhotoUrl = AuthService.resolveBestPhotoUrl(activeUser);
    final avatarSig = _avatarBytes == null || _avatarBytes!.isEmpty
        ? '0'
        : '${_avatarBytes!.length}_${_avatarBytes!.first}_${_avatarBytes!.last}';
    final sig =
        '$displayName|${_username ?? ''}|${gamification.level}|${gamification.currentStreak}|$avatarSig|${bestPhotoUrl ?? ''}';
    if (sig == _lastPublicProfileSig) return;
    _lastPublicProfileSig = sig;
    _repo.syncPublicProfile(
      displayName: displayName,
      username: _username,
      avatarBytes: _avatarBytes,
      photoUrl: bestPhotoUrl,
      level: gamification.level,
      rankTitle: gamification.rankTitle,
      currentStreak: gamification.currentStreak,
    );
    _repo.syncOwnRoleRecord(
      email: widget.user.email,
      displayName: displayName,
      username: _username,
    );
  }

  void _syncRecurringTodosIfNeeded() {
    if (!_todosLoaded || _recurringTodoRules.isEmpty) return;
    final todayIso = AppDateUtils.todayIso();
    final rulesSig = _recurringTodoRules
        .map((r) => '${r.id}:${r.isActive ? 1 : 0}:${r.skippedDates.length}')
        .join(',');
    final sig = '$todayIso|$_selectedDate|$rulesSig';
    if (sig == _lastRecurringSyncSig) return;
    _lastRecurringSyncSig = sig;

    final rulesSnapshot = List<RecurringTodoRuleModel>.from(_recurringTodoRules);
    final todosSnapshot = List<DailyTodoModel>.from(_todos);
    final dates = <String>{todayIso, _selectedDate};
    for (final d in dates) {
      _repo.syncRecurringTodosForDate(
        targetDate: d,
        rules: rulesSnapshot,
        existingTodos: todosSnapshot,
      );
    }
  }

  int _nextTopSectionOrder(Iterable<int?> existingOrders) {
    int? minOrder;
    for (final o in existingOrders) {
      if (o != null && (minOrder == null || o < minOrder)) {
        minOrder = o;
      }
    }
    return minOrder != null
        ? minOrder - 1
        : -DateTime.now().millisecondsSinceEpoch;
  }

  /// Tính phần XP cần bảo lưu vào `bankedXp` trước khi xóa các mục đã hoàn thành
  /// (Nhiệm vụ hằng ngày, Mục tiêu Ma trận, Mục tiêu Cuộc đời) để xóa mục đã xong
  /// vẫn giữ nguyên XP đã đạt. Ngược lại, hủy/bỏ tick hoàn thành hoặc xóa Nhật ký,
  /// Hoạt động, Chỉ số, Khoảnh khắc sẽ KHÔNG bảo lưu và tự trừ lại XP tương ứng.
  Future<void> _bankXpBeforeDelete({
    Set<String> removeTodoIds = const <String>{},
    Set<String> removeGoalIds = const <String>{},
    Set<String> removeLifeGoalIds = const <String>{},
    String? removeLifeGoalSectionId,
  }) async {
    final liveBefore = GamificationSummary.computeLiveXp(
      completedTodosCount: _todos.where((t) => t.isCompleted).length,
      allActivityLogs: _activityLogs,
      completedGoalsCount: _goals.where((g) => g.isCompleted).length,
      metricLogsCount: _metricLogs.length,
      journalEntriesCount: _journalEntries.length,
      momentsCount: _moments.length,
      completedLifeGoalsCount: _lifeGoals.where((g) => g.isCompleted).length,
      rules: _appSystemRules,
    );

    final nextTodos = removeTodoIds.isEmpty
        ? _todos
        : _todos.where((t) => !removeTodoIds.contains(t.id)).toList();
    final nextGoals = removeGoalIds.isEmpty
        ? _goals
        : _goals.where((g) => !removeGoalIds.contains(g.id)).toList();
    final nextLifeGoals =
        (removeLifeGoalIds.isEmpty && removeLifeGoalSectionId == null)
            ? _lifeGoals
            : _lifeGoals
                .where(
                  (g) =>
                      !removeLifeGoalIds.contains(g.id) &&
                      (removeLifeGoalSectionId == null ||
                          g.normalizedSectionId != removeLifeGoalSectionId),
                )
                .toList();

    final liveAfter = GamificationSummary.computeLiveXp(
      completedTodosCount: nextTodos.where((t) => t.isCompleted).length,
      allActivityLogs: _activityLogs,
      completedGoalsCount: nextGoals.where((g) => g.isCompleted).length,
      metricLogsCount: _metricLogs.length,
      journalEntriesCount: _journalEntries.length,
      momentsCount: _moments.length,
      completedLifeGoalsCount:
          nextLifeGoals.where((g) => g.isCompleted).length,
      rules: _appSystemRules,
    );

    final delta = GamificationSummary.computeDeletedXpDelta(
      liveXpBefore: liveBefore,
      liveXpAfter: liveAfter,
    );
    if (delta > 0) {
      if (mounted) {
        setState(() => _bankedXp += delta);
      }
      await _repo.addBankedXp(delta);
    }
  }

  Future<void> _deleteTodoWithRecurrence(String todoId) async {
    DailyTodoModel? matched;
    for (final t in _todos) {
      if (t.id == todoId) {
        matched = t;
        break;
      }
    }
    await _bankXpBeforeDelete(removeTodoIds: {todoId});
    await _repo.deleteTodo(todoId, todo: matched);
  }

  void _checkCelebrationIfNeeded(
    GamificationSummary gamification,
    String displayName,
  ) {
    if (!_initialStreamsSettled || _celebrationDialogOpen) return;
    if (gamification.totalXp == _lastEvaluatedXp &&
        gamification.currentStreak == _lastEvaluatedStreak) {
      return;
    }
    _lastEvaluatedXp = gamification.totalXp;
    _lastEvaluatedStreak = gamification.currentStreak;
    CelebrationTracker.evaluate(
      uid: widget.user.uid,
      summary: gamification,
    ).then((event) {
      if (event == null || !mounted || _celebrationDialogOpen) return;
      _celebrationDialogOpen = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) {
          _celebrationDialogOpen = false;
          return;
        }
        try {
          await showCelebrationModal(
            context,
            event: event,
            displayName: displayName,
          );
        } finally {
          _celebrationDialogOpen = false;
        }
      });
    });
  }

  String _normalizeActivityTitle(String value) =>
      value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

  Future<void> _adoptSuggestedActivity({
    required String name,
    required String colorHex,
    String? iconKey,
  }) async {
    final normalized = _normalizeActivityTitle(name);
    final alreadyExists = _activities.any(
      (a) => !a.isArchived && _normalizeActivityTitle(a.name) == normalized,
    );
    if (alreadyExists) {
      _showNotice(
        'Bạn đã có hoạt động này rồi',
        color: AppTheme.accentWarm,
      );
      return;
    }
    await _repo.createActivity(
      name: name,
      colorHex: colorHex,
      iconKey: iconKey,
      showWeek: false,
      showMonth: true,
      showYear: true,
      showTotal: true,
    );
    _showNotice(
      'Đã thêm "$name" vào danh sách Hoạt động của bạn!',
      color: AppTheme.accentEmerald,
    );
  }

  Future<void> _sendMessageToAdmins({
    required String title,
    required String content,
    List<NoteMediaAttachment> mediaItems = const <NoteMediaAttachment>[],
    Map<String, Uint8List> mediaBytesToSave = const <String, Uint8List>{},
  }) async {
    final senderName = (AuthService.instance.currentUser?.displayName ??
            widget.user.displayName ??
            widget.user.email?.split('@').first ??
            'LifeLog User')
        .trim();
    await _repo.sendMessageToAdmins(
      senderName: senderName,
      senderUsername: _username,
      senderEmail: widget.user.email,
      title: title,
      content: content,
      mediaItems: mediaItems,
      mediaBytesToSave: mediaBytesToSave,
    );
    _showNotice(
      'Đã gửi thư tới toàn bộ đội ngũ Admin!',
      color: kAdminRed,
    );
  }

  void _openMailboxSheet({int initialChannel = 0}) {
    FocusManager.instance.primaryFocus?.unfocus();
    HapticFeedback.selectionClick();
    final pendingReqCount = _friendships
        .where((f) => f.isIncomingFor(widget.user.uid))
        .length;
    showFutureMailboxSheet(
      context,
      initialChannel: initialChannel,
      lettersStream: _futureLettersBroadcast,
      initialLetters: _futureLetters,
      loadFutureLetterMediaBytes: _repo.loadFutureLetterMediaBytes,
      loadSharedMediaBytes: _repo.loadSharedMediaBytes,
      systemAnnouncements: _systemAnnouncements,
      readAnnouncementIds: _readAnnouncementIds,
      dismissedAnnouncementIds: _dismissedAnnouncementIds,
      onMarkSystemAnnouncementRead: _repo.markSystemAnnouncementRead,
      onDismissSystemAnnouncement: (id) async {
        await _repo.dismissSystemAnnouncementForMe(id);
        _showNotice('Đã xóa thông báo khỏi hộp thư của bạn');
      },
      friendMessages: _friendMessages,
      currentUid: widget.user.uid,
      onMarkFriendMessageRead: _repo.markFriendMessageRead,
      onArchiveFriendMessage: (msgId, archived) async {
        await _repo.setFriendMessageArchived(msgId, archived);
        _showNotice(
          archived ? 'Đã lưu trữ tin nhắn bạn bè' : 'Đã khôi phục tin nhắn bạn bè',
          color: AppTheme.accentWarm,
        );
      },
      onDeleteFriendMessage: _repo.deleteFriendMessage,
      onAdoptSuggestedActivity: _adoptSuggestedActivity,
      onSendMessageToAdmins: _sendMessageToAdmins,
      mySentAdminMessages: _mySentAdminMessages,
      onMarkAllRead: () async {
        final deliveredFuture = _futureLetters
            .where((l) => l.isDelivered() && !l.isArchived && !l.isRead)
            .toList();
        final deliveredMsgs = _friendMessages
            .where(
              (m) =>
                  m.isIncomingFor(widget.user.uid) &&
                  m.isDelivered() &&
                  !m.isArchivedFor(widget.user.uid) &&
                  !m.isRead,
            )
            .toList();
        final visibleAnns = _systemAnnouncements
            .where((a) => !_dismissedAnnouncementIds.contains(a.id))
            .toList();
        await _repo.markAllMailboxRead(
          deliveredFutureLetters: deliveredFuture,
          deliveredIncomingMessages: deliveredMsgs,
          visibleAnnouncements: visibleAnns,
          alreadyReadAnnouncementIds: _readAnnouncementIds,
        );
        _showNotice(
          'Đã đánh dấu đã xem toàn bộ hộp thư',
          color: AppTheme.accentEmerald,
        );
      },
      pendingFriendRequestCount: pendingReqCount,
      pendingGroupInviteCount: _invitedDisciplineGroups.length,
      onOpenFriendsTab: () => _switchTab(8),
      onOpenJournalTab: () => _switchTab(2),
      onOpenAdminTab: _isAdmin ? () => _switchTab(9) : null,
      onCreateLetter: ({
        required title,
        required content,
        required deliverDate,
        mediaItems = const <NoteMediaAttachment>[],
        mediaBytesToSave = const <String, Uint8List>{},
      }) async {
        await _repo.createFutureLetter(
          title: title,
          content: content,
          deliverDate: deliverDate,
          mediaItems: mediaItems,
          mediaBytesToSave: mediaBytesToSave,
        );
        _showNotice(
          'Đã niêm phong & gửi thư tới ngày ${AppDateUtils.formatVn(deliverDate)}',
          color: AppTheme.primaryDeep,
        );
      },
      onUpdateLetter: ({
        required existing,
        required title,
        required content,
        required deliverDate,
        mediaItems,
        mediaBytesToSave = const <String, Uint8List>{},
        removedMediaIds = const <String>[],
      }) async {
        await _repo.updateFutureLetter(
          existing: existing,
          title: title,
          content: content,
          deliverDate: deliverDate,
          mediaItems: mediaItems,
          mediaBytesToSave: mediaBytesToSave,
          removedMediaIds: removedMediaIds,
        );
        _showNotice(
          'Đã cập nhật nội dung thư tương lai',
          color: AppTheme.primaryDeep,
        );
      },
      onMarkRead: _repo.markFutureLetterRead,
      onArchiveLetter: (letter, archived) async {
        await _repo.setFutureLetterArchived(letter, archived);
        _showNotice(
          archived ? 'Đã lưu trữ bức thư' : 'Đã khôi phục bức thư',
          color: AppTheme.accentWarm,
        );
      },
      onDeleteLetter: (letter) async {
        await _repo.deleteFutureLetter(letter);
        _showNotice('Đã xóa bức thư', color: AppTheme.accentWarm);
      },
    );
  }

  void _openModuleHubSheet() {
    FocusManager.instance.primaryFocus?.unfocus();
    HapticFeedback.selectionClick();

    final todayTodoCount = _todos
        .where((t) => t.targetDate == _selectedDate && !t.isCompleted)
        .length;
    final pendingGoals = _goals.where((g) => !g.isCompleted).length;
    final todayJournalCount = _journalEntries
        .where((j) => j.entryDate == AppDateUtils.todayIso())
        .length;
    final activeMetricCount = _metrics.where((m) => !m.isArchived).length;
    final activeActCount = _activities.where((a) => !a.isArchived).length;
    final acceptedFriendCount = _friendships.where((f) => f.isAccepted).length;
    final modules = _visibleModules;

    // Khớp an toàn theo tên ngắn của từng phân khu — KHÔNG BAO GIỜ lệch index hay văng khung xám!
    String liveBadgeFor(_LifeLogModuleSpec mod) {
      switch (mod.shortLabel) {
        case 'Tổng quan':
          return '$todayTodoCount việc chờ';
        case 'Ma trận':
          return '$pendingGoals mục tiêu';
        case 'Nhật ký':
          return '$todayJournalCount dòng nay';
        case 'Học tập':
          return '${_studyDecks.length} album · ${_studyCards.length} thẻ';
        case 'Chỉ số':
          return '$activeMetricCount chỉ số';
        case 'Khoảnh khắc':
          return '${_moments.length} kỷ niệm';
        case 'Kho':
          return '${_vaultCatalog.items.length} tệp';
        case 'Lịch':
          return '${_starredDays.length} ngày sao';
        case 'Bạn bè':
          return '$acceptedFriendCount bạn bè';
        case 'Admin':
          return '${_managedAccounts.length} tài khoản';
        case 'Thống kê':
          return '$activeActCount hoạt động';
        default:
          return '';
      }
    }

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * 0.78,
          ),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          decoration: BoxDecoration(
            color: Theme.of(ctx).colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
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
              const SizedBox(height: 16),
              Row(
                children: [
                  const LifeLogBrandLogo(size: 36, showShadow: false),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Trung tâm tính năng LifeLog',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'Chạm để mở nhanh bất kỳ phân khu nào',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: Colors.grey.shade500,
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
              const SizedBox(height: 14),
              Flexible(
                child: GridView.builder(
                  shrinkWrap: true,
                  itemCount: modules.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 1.55,
                  ),
                  itemBuilder: (ctx, i) {
                    final mod = modules[i];
                    final selected = i == _tabIndex;
                    return BouncyTap(
                      scaleDown: 0.96,
                      onTap: () {
                        Navigator.pop(ctx);
                        _switchTab(i);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(13),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          color: selected
                              ? mod.accent
                                  .withValues(alpha: isDark ? 0.22 : 0.12)
                              : (isDark
                                  ? AppTheme.darkSubtleSurface
                                  : AppTheme.lightSubtleSurface),
                          border: Border.all(
                            color: selected
                                ? mod.accent
                                : (isDark
                                    ? AppTheme.darkBorder
                                    : AppTheme.lightBorder),
                            width: selected ? 1.6 : 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  width: 34,
                                  height: 34,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: selected
                                        ? mod.accent
                                        : mod.accent.withValues(alpha: 0.12),
                                  ),
                                  child: Icon(
                                    selected ? mod.activeIcon : mod.icon,
                                    size: 18,
                                    color: selected ? Colors.white : mod.accent,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? Colors.white.withValues(alpha: 0.06)
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                  child: Text(
                                    liveBadgeFor(mod),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTheme.monoStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w700,
                                      color: selected
                                          ? mod.accent
                                          : Colors.grey.shade500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  mod.fullTitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  mod.subtitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey.shade500,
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
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _loadBackupReminder() async {
    try {
      final status = await BackupService.loadReminderStatus(
        widget.user.uid,
        reminderIntervalDays: _appSystemRules.backupReminderDays,
      );
      if (mounted) setState(() => _backupReminder = status);
    } catch (_) {}
  }

  Future<void> _snoozeBackupReminder() async {
    await BackupService.snoozeReminder(widget.user.uid);
    await _loadBackupReminder();
    if (mounted) {
      _showNotice('Đã tạm ẩn nhắc sao lưu trong 7 ngày');
    }
  }

  void _openAccountSheet(GamificationSummary gamification) {
    FocusManager.instance.primaryFocus?.unfocus();
    HapticFeedback.selectionClick();
    Navigator.of(context)
        .push(
      MaterialPageRoute<void>(
        builder: (_) => SettingsScreen(
          user: AuthService.instance.currentUser ?? widget.user,
          repo: _repo,
          gamification: gamification,
          isAdmin: _isAdmin,
          themeController: widget.themeController,
          wallpaperController: widget.wallpaperController,
          initialUsername: _username,
          initialAvatarBytes: _avatarBytes,
          appSystemRules: _appSystemRules,
          onReminderSettingsChanged: () {
            if (mounted) setState(() {});
          },
        ),
      ),
    )
        .then((_) => _loadBackupReminder());
  }

  @override
  Widget build(BuildContext context) {
    final todosForSelectedDay =
        _todos.where((t) => t.targetDate == _selectedDate).toList();
    final todayIso = AppDateUtils.todayIso();
    final yesterdayPendingTodos = _selectedDate == todayIso
        ? () {
            final yesterdayIso = AppDateUtils.toIsoDate(
              DateTime.now().subtract(const Duration(days: 1)),
            );
            final todayNormalizedTitles = todosForSelectedDay
                .map((t) => t.title.trim().toLowerCase())
                .toSet();
            return _todos
                .where(
                  (t) =>
                      t.targetDate == yesterdayIso &&
                      !t.isCompleted &&
                      !todayNormalizedTitles.contains(
                        t.title.trim().toLowerCase(),
                      ),
                )
                .toList();
          }()
        : const <DailyTodoModel>[];

    final gamification = _repo.computeGamification(
      allTodos: _todos,
      personalQuotes: _quotes,
      allActivityLogs: _activityLogs,
      allGoals: _goals,
      allMetricLogs: _metricLogs,
      allJournalEntries: _journalEntries,
      allMoments: _moments,
      allLifeGoals: _lifeGoals,
      bankedXp: _bankedXp,
      rules: _appSystemRules,
    );
    _syncPublicProfileIfNeeded(gamification);
    NotificationService.instance.scheduleSync(
      currentUid: widget.user.uid,
      isAdmin: _isAdmin,
      todos: _todos,
      gamification: gamification,
      counters: _counters,
      goals: _goals,
      futureLetters: _futureLetters,
      friendMessages: _friendMessages,
      friendships: _friendships,
      invitedDisciplineGroups: _invitedDisciplineGroups,
      systemAnnouncements: _systemAnnouncements,
      readAnnouncementIds: _readAnnouncementIds,
      dismissedAnnouncementIds: _dismissedAnnouncementIds,
      adminSupportMessages: _adminSupportMessages,
    );

    final unreadFutureLetters = _futureLetters
        .where((l) => l.isDelivered() && !l.isArchived && !l.isRead)
        .length;
    final visibleAnnouncements = _systemAnnouncements
        .where((a) => !_dismissedAnnouncementIds.contains(a.id))
        .toList();
    final unreadSystemCount = visibleAnnouncements
        .where((a) => !_readAnnouncementIds.contains(a.id))
        .length;
    final unreadFriendMsgs = _friendMessages
        .where(
          (m) =>
              m.isIncomingFor(widget.user.uid) &&
              m.isDelivered() &&
              !m.isArchivedFor(widget.user.uid) &&
              !m.isRead,
        )
        .length;
    final incomingFriendReqs = _friendships
        .where((f) => f.isIncomingFor(widget.user.uid))
        .length;
    final unreadDeliveredLetters = unreadFutureLetters +
        unreadSystemCount +
        unreadFriendMsgs +
        incomingFriendReqs +
        _invitedDisciplineGroups.length;
    final deliveredActiveLetters = _futureLetters
            .where((l) => l.isDelivered() && !l.isArchived)
            .length +
        visibleAnnouncements.length +
        _friendMessages
            .where((m) => m.isIncomingFor(widget.user.uid) && m.isDelivered())
            .length;
    final currentDisplayName =
        (AuthService.instance.currentUser?.displayName ??
                widget.user.displayName ??
                widget.user.email?.split('@').first ??
                'LifeLog User')
            .trim();
    _checkCelebrationIfNeeded(gamification, currentDisplayName);
    _syncRecurringTodosIfNeeded();
    final achievements = AchievementCatalog.evaluateAll(
      gamification: gamification,
      todos: _todos,
      recurringRules: _recurringTodoRules,
      activityLogs: _activityLogs,
      goals: _goals,
      journalEntries: _journalEntries,
      futureLetters: _futureLetters,
      permanentNotes: _permanentNotes,
      moments: _moments,
      lifeGoals: _lifeGoals,
      metricLogs: _metricLogs,
      friendships: _friendships,
      disciplineGroups: _disciplineGroups,
      currentUid: widget.user.uid,
    );
    final modules = _visibleModules;
    final safeTabIndex = _tabIndex.clamp(0, modules.length - 1);
    _activatedTabIndices.add(safeTabIndex);

    // Thứ tự chuẩn theo yêu cầu (lazy-build từng tab khi người dùng mở lần đầu để tiết kiệm RAM/CPU):
    // 0: Tổng quan, 1: Ma trận, 2: Nhật ký, 3: Học tập, 4: Chỉ số, 5: Khoảnh khắc, 6: Kho, 7: Lịch, 8: Bạn bè, [9: Admin], Cuối: Thống kê
    final screenBuilders = <Widget Function()>[
      () => DashboardTab(
        selectedDate: _selectedDate,
        gamification: gamification,
        xpPerJournal: _appSystemRules.xpPerJournal,
        backupReminder: _backupReminder,
        onOpenBackupSettings: () => _openAccountSheet(gamification),
        onSnoozeBackupReminder: _snoozeBackupReminder,
        personalQuotes: _quotes,
        quoteCycleScopeKey: widget.user.uid,
        deletedPersonalQuotes: _deletedQuotes,
        dismissedSystemQuoteIds: _dismissedSystemQuoteIds,
        permanentlyDeletedSystemQuoteIds: _permanentlyDeletedSystemQuoteIds,
        systemQuoteExplanations: _systemQuoteExplanations,
        starredSystemQuoteIds: _starredSystemQuoteIds,
        todosForDay: todosForSelectedDay,
        yesterdayPendingTodos: yesterdayPendingTodos,
        recurringRules: _recurringTodoRules,
        achievements: achievements,
        equippedAchievementId: _equippedAchievementId,
        journalEntries: _journalEntries,
        moments: _moments,
        activities: _activities,
        allActivityLogs: _activityLogs,
        counters: _counters,
        activitiesStream: _activitiesBroadcast,
        activityLogsStream: _activityLogsBroadcast,
        countersStream: _countersBroadcast,
        allQuotesStream: _quotesBroadcast,
        onAddQuote: (content, author) async {
          await _repo.addQuote(content: content, author: author);
          _showNotice('Đã thêm câu truyền cảm hứng');
        },
        onAddQuoteWithExplanation: (content, author, explanation) async {
          await _repo.addQuote(
            content: content,
            author: author,
            explanation: explanation,
          );
          _showNotice('Đã thêm câu truyền cảm hứng');
        },
        onUpdatePersonalQuote: (quoteId, content, author, explanation) async {
          setState(() {
            QuoteModel applyEdit(QuoteModel q) => q.id == quoteId
                ? q.copyWith(
                    content: content,
                    author: author,
                    clearAuthor: (author ?? '').isEmpty,
                    explanation: explanation,
                    clearExplanation: (explanation ?? '').isEmpty,
                  )
                : q;
            _quotes = _quotes.map(applyEdit).toList();
            _deletedQuotes = _deletedQuotes.map(applyEdit).toList();
          });
          await _repo.updatePersonalQuote(
            quoteId: quoteId,
            content: content,
            author: author,
            explanation: explanation,
          );
          _showNotice(
            'Đã cập nhật câu truyền cảm hứng',
            color: AppTheme.accentEmerald,
          );
        },
        onUpdateQuoteExplanation: (
          quote,
          explanation, {
          bool resetToDefault = false,
        }) async {
          if (quote.isSystem) {
            setState(() {
              final next = Map<String, String>.from(_systemQuoteExplanations);
              if (resetToDefault) {
                next.remove(quote.id);
              } else {
                next[quote.id] = (explanation ?? '').trim();
              }
              _systemQuoteExplanations = next;
            });
            await _repo.setSystemQuoteExplanationOverride(
              quoteId: quote.id,
              explanation: explanation,
              resetToDefault: resetToDefault,
            );
            _showNotice(
              resetToDefault
                  ? 'Đã khôi phục lời giải thích mặc định'
                  : 'Đã lưu lời giải thích câu nói',
              color: AppTheme.accentEmerald,
            );
          } else {
            await _repo.updatePersonalQuoteExplanation(
              quoteId: quote.id,
              explanation: explanation,
            );
            _showNotice(
              'Đã lưu lời giải thích câu nói',
              color: AppTheme.accentEmerald,
            );
          }
        },
        onToggleQuoteStarred: (quote, starred) async {
          if (quote.isSystem) {
            setState(() {
              if (starred) {
                _starredSystemQuoteIds = {..._starredSystemQuoteIds, quote.id};
              } else {
                _starredSystemQuoteIds = {
                  for (final id in _starredSystemQuoteIds)
                    if (id != quote.id) id,
                };
              }
            });
            await _repo.toggleSystemQuoteStarred(
              quoteId: quote.id,
              starred: starred,
            );
          } else {
            setState(() {
              QuoteModel applyStar(QuoteModel q) =>
                  q.id == quote.id ? q.copyWith(isStarred: starred) : q;
              _quotes = _quotes.map(applyStar).toList();
              _deletedQuotes = _deletedQuotes.map(applyStar).toList();
            });
            await _repo.togglePersonalQuoteStarred(
              quoteId: quote.id,
              starred: starred,
            );
          }
        },
        onDeleteQuote: (quoteId) async {
          setState(() {
            final idx = _quotes.indexWhere((q) => q.id == quoteId);
            if (idx != -1) {
              final target = _quotes[idx].copyWith(deletedAt: DateTime.now());
              _quotes = [..._quotes]..removeAt(idx);
              _deletedQuotes = [target, ..._deletedQuotes];
            }
          });
          await _repo.softDeleteQuote(quoteId);
          _showNotice(
            'Đã chuyển câu nói vào mục Khôi phục (xóa lần 2 để xóa hẳn)',
          );
        },
        onRestorePersonalQuote: (quoteId) async {
          setState(() {
            final idx = _deletedQuotes.indexWhere((q) => q.id == quoteId);
            if (idx != -1) {
              final target = _deletedQuotes[idx].copyWith(clearDeletedAt: true);
              _deletedQuotes = [..._deletedQuotes]..removeAt(idx);
              _quotes = [target, ..._quotes];
            }
          });
          await _repo.restorePersonalQuote(quoteId);
          _showNotice(
            'Đã khôi phục câu nói cá nhân',
            color: AppTheme.accentEmerald,
          );
        },
        onPermanentlyDeletePersonalQuote: (quoteId) async {
          setState(() {
            _deletedQuotes =
                _deletedQuotes.where((q) => q.id != quoteId).toList();
          });
          await _repo.deleteQuote(quoteId);
          _showNotice('Đã xóa vĩnh viễn câu nói');
        },
        onDismissSystemQuote: (quoteId) async {
          setState(() {
            _dismissedSystemQuoteIds = {
              ..._dismissedSystemQuoteIds,
              quoteId,
            };
          });
          await _repo.dismissSystemQuote(quoteId);
          _showNotice(
            'Đã chuyển câu mặc định vào mục Khôi phục (xóa lần 2 để xóa hẳn)',
          );
        },
        onRestoreSingleSystemQuote: (quoteId) async {
          setState(() {
            _dismissedSystemQuoteIds = {
              for (final id in _dismissedSystemQuoteIds)
                if (id != quoteId) id,
            };
          });
          await _repo.restoreSingleSystemQuote(quoteId);
          _showNotice(
            'Đã khôi phục câu nói mặc định',
            color: AppTheme.accentEmerald,
          );
        },
        onPermanentlyDeleteSystemQuote: (quoteId) async {
          setState(() {
            _dismissedSystemQuoteIds = {
              for (final id in _dismissedSystemQuoteIds)
                if (id != quoteId) id,
            };
            _permanentlyDeletedSystemQuoteIds = {
              ..._permanentlyDeletedSystemQuoteIds,
              quoteId,
            };
          });
          await _repo.permanentlyDeleteSystemQuote(quoteId);
          _showNotice('Đã xóa vĩnh viễn câu nói mặc định');
        },
        onRestoreSystemQuotes: () async {
          setState(() {
            final restoredPersonal = _deletedQuotes
                .map((q) => q.copyWith(clearDeletedAt: true))
                .toList();
            _quotes = [...restoredPersonal, ..._quotes];
            _deletedQuotes = const [];
            _dismissedSystemQuoteIds = const {};
          });
          await _repo.restoreAllTrashedQuotes();
          _showNotice(
            'Đã khôi phục toàn bộ câu nói trong mục Khôi phục',
            color: AppTheme.accentEmerald,
          );
        },
        onPermanentlyDeleteAllTrashed: () async {
          setState(() {
            _permanentlyDeletedSystemQuoteIds = {
              ..._permanentlyDeletedSystemQuoteIds,
              ..._dismissedSystemQuoteIds,
            };
            _dismissedSystemQuoteIds = const {};
            _deletedQuotes = const [];
          });
          await _repo.permanentlyDeleteAllTrashedQuotes();
          _showNotice('Đã xóa vĩnh viễn toàn bộ câu nói trong mục Khôi phục');
        },
        onAddTodo: (title) async {
          await _repo.addTodo(title: title, targetDate: _selectedDate);
          if (!mounted) return;
          if (_selectedDate == AppDateUtils.todayIso()) {
            final t = NotificationService.instance.todoReminderTime;
            final hhmm =
                '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
            await NotificationService.instance.ensurePermissionForTimedFeature(
              this.context,
              featureName: 'Nhắc Việc cần làm lúc $hhmm',
            );
          }
        },
        onToggleTodo: (todo) async {
          final becomingDone = !todo.isCompleted;
          await _repo.toggleTodo(todo);
          if (becomingDone) {
            SoundFeedbackService.instance.playTing();
            _showNotice(
              'Đã hoàn thành việc hôm nay (+${_appSystemRules.xpPerTodo} XP)!',
              color: AppTheme.accentEmerald,
            );
          } else {
            _showNotice(
              'Đã hủy hoàn thành việc (-${_appSystemRules.xpPerTodo} XP)',
              color: AppTheme.accentWarm,
            );
          }
        },
        onDeleteTodo: _deleteTodoWithRecurrence,
        onCreateRecurringRule: ({
          required title,
          required kind,
          weekday,
          dayOfMonth,
        }) async {
          await _repo.createRecurringTodoRule(
            title: title,
            kind: kind,
            startDate: _selectedDate,
            weekday: weekday,
            dayOfMonth: dayOfMonth,
          );
          SoundFeedbackService.instance.playChime();
          _showNotice(
            'Đã tạo thói quen lặp "$title" (${kind.shortLabel})!',
            color: AppTheme.aquaSplashDeep,
          );
        },
        onToggleRecurringRuleActive: (ruleId, active) async {
          await _repo.toggleRecurringTodoRuleActive(ruleId, active);
          _showNotice(
            active
                ? 'Đã bật lại thói quen lặp tự động'
                : 'Đã tạm dừng thói quen lặp tự động',
            color: active ? AppTheme.aquaSplashDeep : AppTheme.accentWarm,
          );
        },
        onDeleteRecurringRule: (ruleId) async {
          await _repo.deleteRecurringTodoRule(ruleId);
          _showNotice(
            'Đã xóa thói quen lặp tự động',
            color: AppTheme.accentWarm,
          );
        },
        onEquipAchievement: (achievementId) async {
          await _repo.setEquippedAchievementId(achievementId);
          final def = AchievementCatalog.findById(achievementId);
          _showNotice(
            def != null
                ? 'Đã gắn huy hiệu "${def.title}" lên thẻ Level!'
                : 'Đã gỡ huy hiệu khỏi thẻ Level',
            color: def != null ? def.rarity.color : AppTheme.accentWarm,
          );
        },
        onCarryOverYesterdayTodos: (items) async {
          final added = await _repo.carryOverTodosToDate(
            todos: items,
            targetDate: _selectedDate,
          );
          if (added > 0) {
            SoundFeedbackService.instance.playChime();
            _showNotice(
              'Đã chuyển $added việc chưa xong sang hôm nay!',
              color: AppTheme.aquaSplashDeep,
            );
          }
        },
        onSaveQuickJournal: (content, mood) async {
          await _repo.addJournalEntry(
            content: content,
            entryDate: _selectedDate,
            mood: mood,
          );
          SoundFeedbackService.instance.playChime();
          _showNotice(
            'Đã lưu nghi thức Nhật ký hôm nay!',
            color: AppTheme.cutePinkDeep,
          );
        },
        onOpenTab: (tabIndex, {isoDate}) {
          if (isoDate != null && isoDate.isNotEmpty) {
            setState(() => _selectedDate = isoDate);
          }
          _switchTab(tabIndex);
        },
        onCreateActivity: ({
          required name,
          required colorHex,
          iconKey,
          required showWeek,
          required showMonth,
          required showYear,
          required showTotal,
        }) =>
            _repo.createActivity(
              name: name,
              colorHex: colorHex,
              iconKey: iconKey,
              showWeek: showWeek,
              showMonth: showMonth,
              showYear: showYear,
              showTotal: showTotal,
            ),
        onUpdateActivity: ({
          required activityId,
          required name,
          required colorHex,
          iconKey,
          required showWeek,
          required showMonth,
          required showYear,
          required showTotal,
        }) =>
            _repo.updateActivity(
              activityId: activityId,
              name: name,
              colorHex: colorHex,
              iconKey: iconKey,
              showWeek: showWeek,
              showMonth: showMonth,
              showYear: showYear,
              showTotal: showTotal,
            ),
        onArchiveActivity: (activityId, archived) async {
          await _repo.setActivityArchived(activityId, archived);
          _showNotice(
            archived
                ? 'Đã chuyển hoạt động vào Kho lưu trữ'
                : 'Đã khôi phục hoạt động lên Tổng quan',
            color: archived ? AppTheme.accentWarm : AppTheme.accentEmerald,
          );
        },
        onDeleteActivity: (activityId) async {
          await _repo.deleteActivityPermanent(activityId);
        },
        onLogActivity: ({
          required activityId,
          required activityName,
          required loggedDate,
          loggedTime,
          note,
        }) async {
          final now = DateTime.now();
          final dateKey = '$activityId|$loggedDate';
          final recentTimes = _recentActivityLogTimes[activityId] ??
              const <DateTime>[];
          final sessionCount = _sessionActivityDateCounts[dateKey] ?? 0;
          final check = ActivityAntiSpamGuard.checkCanLog(
            activityId: activityId,
            existingLogs: _activityLogs,
            loggedDate: loggedDate,
            recentSessionTimesForActivity: recentTimes,
            recentSessionCountForDate: sessionCount,
            now: now,
          );
          if (!check.allowed) {
            _showNotice(
              check.blockedReason ??
                  'Thao tác quá nhanh, vui lòng thử lại sau ít phút.',
              color: AppTheme.accentWarm,
            );
            return;
          }

          // Ghi nhận mốc thời gian ngay lập tức để chống spam double-tap hoặc xóa rồi bấm lại
          _recentActivityLogTimes[activityId] = [
            ...recentTimes.where(
              (ts) => now.difference(ts).inHours < 24,
            ),
            now,
          ];
          _sessionActivityDateCounts[dateKey] =
              check.todayActivityCount + 1;

          await _repo.logActivity(
            activityId: activityId,
            loggedDate: loggedDate,
            loggedTime: loggedTime,
            note: note,
          );
          SoundFeedbackService.instance.playPop();
          _showNotice(
            check.willGrantXp
                ? 'Đã ghi nhận $activityName (+1 · +${_appSystemRules.xpPerActivity} XP)'
                : 'Đã ghi nhận $activityName (+1 · Đạt trần XP hoạt động trong ngày)',
            color: check.willGrantXp
                ? AppTheme.accentEmerald
                : AppTheme.aquaSplashDeep,
          );
        },
        onDeleteActivityLog: (logId) async {
          final unitsBefore =
              ActivityAntiSpamGuard.computeCappedActivityXpUnits(_activityLogs);
          final unitsAfter = ActivityAntiSpamGuard.computeCappedActivityXpUnits(
            _activityLogs.where((l) => l.id != logId).toList(),
          );
          final xpLost = (unitsBefore - unitsAfter) * _appSystemRules.xpPerActivity;
          await _repo.deleteActivityLog(logId);
          _showNotice(
            xpLost > 0
                ? 'Đã hủy lượt ghi nhận hoạt động (-$xpLost XP)'
                : 'Đã hủy lượt ghi nhận hoạt động',
            color: AppTheme.accentWarm,
          );
        },
        onCreateCounter: ({
          required title,
          required referenceDate,
          required mode,
          required colorHex,
          iconKey,
        }) =>
            _repo.createCounter(
              title: title,
              referenceDate: referenceDate,
              mode: mode,
              colorHex: colorHex,
              iconKey: iconKey,
            ),
        onArchiveCounter: (counterId, archived) async {
          await _repo.setCounterArchived(counterId, archived);
          _showNotice(
            archived ? 'Đã lưu trữ mốc đếm ngày' : 'Đã khôi phục mốc đếm ngày',
            color: AppTheme.accentWarm,
          );
        },
        onDeleteCounter: _repo.deleteCounterPermanent,
      ),
      () => EisenhowerTab(
        goals: _goals,
        onCreateGoal: ({
          required title,
          note,
          required quadrant,
          dueDate,
          remindBeforeMinutes,
        }) =>
            _repo.createGoal(
              title: title,
              note: note,
              quadrant: quadrant,
              dueDate: dueDate,
              remindBeforeMinutes: remindBeforeMinutes,
            ),
        onUpdateGoal: ({
          required goalId,
          required title,
          note,
          required quadrant,
          dueDate,
          remindBeforeMinutes,
        }) =>
            _repo.updateGoal(
              goalId: goalId,
              title: title,
              note: note,
              quadrant: quadrant,
              dueDate: dueDate,
              remindBeforeMinutes: remindBeforeMinutes,
            ),
        onExtendGoal: (goal, newDueDate) async {
          await _repo.extendGoalDueDate(goal: goal, newDueDate: newDueDate);
          SoundFeedbackService.instance.playChime();
          _showNotice(
            'Đã gia hạn đến ${AppDateUtils.formatDateTimeVn(newDueDate)}!',
            color: AppTheme.aquaSplashDeep,
          );
        },
        onToggleComplete: (goal) async {
          final becomingDone = !goal.isCompleted;
          await _repo.toggleGoalCompleted(goal);
          if (becomingDone) {
            SoundFeedbackService.instance.playTing();
            _showNotice(
              'Đã hoàn thành mục tiêu Ma Trận (+${_appSystemRules.xpPerGoal} XP)!',
              color: AppTheme.primaryDeep,
            );
          } else {
            _showNotice(
              'Đã hủy hoàn thành mục tiêu Ma Trận (-${_appSystemRules.xpPerGoal} XP)',
              color: AppTheme.accentWarm,
            );
          }
        },
        onDeleteGoal: (goalId) async {
          await _bankXpBeforeDelete(removeGoalIds: {goalId});
          await _repo.deleteGoal(goalId);
        },
      ),
      () => JournalTab(
        selectedDate: _selectedDate,
        journalEntries: _journalEntries,
        futureLetters: _futureLetters,
        permanentNoteSections: _permanentNoteSections,
        permanentNoteTabOrder: _permanentNoteTabOrder,
        hiddenPermanentNoteSectionIds: _hiddenPermanentNoteSectionIds,
        permanentNotes: _permanentNotes,
        lifeGoalSections: _lifeGoalSections,
        lifeGoalTabOrder: _lifeGoalTabOrder,
        lifeGoals: _lifeGoals,
        xpPerLifeGoal: _appSystemRules.xpPerLifeGoal,
        onAddJournalEntry: ({
          required content,
          required entryDate,
        }) async {
          await _repo.addJournalEntry(
            content: content,
            entryDate: entryDate,
          );
          SoundFeedbackService.instance.playChime();
          _showNotice(
            'Đã lưu dòng nhật ký mới!',
            color: AppTheme.primaryDeep,
          );
        },
        onAddJournalEntryWithMood: ({
          required content,
          required entryDate,
          mood,
        }) async {
          await _repo.addJournalEntry(
            content: content,
            entryDate: entryDate,
            mood: mood,
          );
          SoundFeedbackService.instance.playChime();
          _showNotice(
            'Đã lưu dòng nhật ký mới!',
            color: AppTheme.primaryDeep,
          );
        },
        onUpdateJournalEntry: ({
          required entryId,
          required content,
          mood,
          clearMood = false,
        }) async {
          await _repo.updateJournalEntry(
            entryId: entryId,
            content: content,
            mood: mood,
            clearMood: clearMood,
          );
          _showNotice(
            'Đã cập nhật dòng nhật ký!',
            color: AppTheme.accentEmerald,
          );
        },
        onDeleteJournalEntry: (entryId) async {
          await _repo.deleteJournalEntry(entryId);
          _showNotice(
            'Đã xóa dòng nhật ký (-${_appSystemRules.xpPerJournal} XP)',
            color: AppTheme.accentWarm,
          );
        },
        onCreatePermanentNoteSection: ({
          required title,
          required colorHex,
          iconKey,
        }) async {
          final id = await _repo.createPermanentNoteSection(
            title: title,
            colorHex: colorHex,
            iconKey: iconKey,
            sortOrder: _nextTopSectionOrder(
              _permanentNoteSections.map((s) => s.sortOrder),
            ),
          );
          final currentResolved = PermanentNoteSectionModel.resolveTabOrder(
            customSections: _permanentNoteSections,
            savedOrder: _permanentNoteTabOrder,
          );
          final nextOrder = <String>[
            id,
            ...currentResolved.where((e) => e != id),
          ];
          if (mounted) {
            setState(() => _permanentNoteTabOrder = nextOrder);
          }
          await _repo.savePermanentNoteTabOrder(nextOrder);
          _showNotice(
            'Đã tạo phần ghi chú "$title"!',
            color: AppTheme.accentTeal,
          );
          return id;
        },
        onSaveHiddenPermanentNoteSectionIds: (hiddenIds) async {
          if (mounted) {
            setState(() => _hiddenPermanentNoteSectionIds = hiddenIds);
          }
          await _repo.saveHiddenPermanentNoteSectionIds(hiddenIds);
        },
        onReorderPermanentNoteSections: (orderedTabIds) async {
          final customIds = orderedTabIds
              .where((id) => id != PermanentNoteSectionModel.kGeneralTabId)
              .toList();
          final byId = <String, PermanentNoteSectionModel>{
            for (final s in _permanentNoteSections) s.id: s,
          };
          final reorderedCustom = <PermanentNoteSectionModel>[];
          for (int i = 0; i < customIds.length; i++) {
            final sec = byId.remove(customIds[i]);
            if (sec != null) {
              reorderedCustom.add(sec.copyWith(sortOrder: i));
            }
          }
          for (final rest in byId.values) {
            reorderedCustom.add(rest.copyWith(sortOrder: reorderedCustom.length));
          }
          setState(() {
            _permanentNoteTabOrder = orderedTabIds;
            _permanentNoteSections = reorderedCustom;
          });
          await Future.wait([
            _repo.savePermanentNoteTabOrder(orderedTabIds),
            if (reorderedCustom.isNotEmpty)
              _repo.reorderPermanentNoteSections(
                reorderedCustom.map((s) => s.id).toList(),
              ),
          ]);
        },
        onUpdatePermanentNoteSection: ({
          required sectionId,
          required title,
          required colorHex,
          iconKey,
        }) async {
          await _repo.updatePermanentNoteSection(
            sectionId: sectionId,
            title: title,
            colorHex: colorHex,
            iconKey: iconKey,
          );
          _showNotice(
            'Đã cập nhật phần "$title"',
            color: AppTheme.accentTeal,
          );
        },
        onDeletePermanentNoteSection: (sectionId) async {
          await _repo.deletePermanentNoteSection(sectionId);
          _showNotice(
            'Đã xóa phần ghi chú (ghi chú bên trong chuyển về Ghi chú chung)',
            color: AppTheme.accentWarm,
          );
        },
        loadNoteMediaBytes: _repo.loadNoteMediaBytes,
        onCreatePermanentNote: ({
          title,
          required content,
          extraContent,
          required colorHex,
          iconKey,
          sectionId,
          hasDoneCheckbox = false,
          isDone = false,
          mediaItems = const <NoteMediaAttachment>[],
          mediaBytesToSave = const <String, Uint8List>{},
        }) async {
          await _repo.createPermanentNote(
            title: title,
            content: content,
            extraContent: extraContent,
            colorHex: colorHex,
            iconKey: iconKey,
            sectionId: sectionId,
            hasDoneCheckbox: hasDoneCheckbox,
            isDone: isDone,
            mediaItems: mediaItems,
            mediaBytesToSave: mediaBytesToSave,
          );
          _showNotice(
            'Đã ghim ghi chú vĩnh viễn!',
            color: AppTheme.accentTeal,
          );
        },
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
          mediaBytesToSave = const <String, Uint8List>{},
          removedMediaIds = const <String>[],
        }) async {
          await _repo.updatePermanentNote(
            noteId: noteId,
            title: title,
            content: content,
            extraContent: extraContent,
            colorHex: colorHex,
            iconKey: iconKey,
            sectionId: sectionId,
            hasDoneCheckbox: hasDoneCheckbox,
            isDone: isDone,
            mediaItems: mediaItems,
            mediaBytesToSave: mediaBytesToSave,
            removedMediaIds: removedMediaIds,
          );
          _showNotice(
            'Đã cập nhật ghi chú vĩnh viễn',
            color: AppTheme.accentTeal,
          );
        },
        onTogglePermanentNoteDone: (noteId, isDone) async {
          setState(() {
            _permanentNotes = _permanentNotes
                .map((n) => n.id == noteId ? n.copyWith(isDone: isDone) : n)
                .toList();
          });
          await _repo.togglePermanentNoteDone(noteId: noteId, isDone: isDone);
        },
        onTogglePermanentNoteStarred: (noteId, starred) async {
          setState(() {
            _permanentNotes = _permanentNotes
                .map(
                  (n) => n.id == noteId ? n.copyWith(isStarred: starred) : n,
                )
                .toList();
          });
          await _repo.togglePermanentNoteStarred(
            noteId: noteId,
            starred: starred,
          );
        },
        onDeletePermanentNote: (note) async {
          await _repo.deletePermanentNote(
            note.id,
            mediaIds: note.mediaItems.map((m) => m.id).toList(),
          );
          _showNotice('Đã xóa ghi chú vĩnh viễn', color: AppTheme.accentWarm);
        },
        loadFutureLetterMediaBytes: _repo.loadFutureLetterMediaBytes,
        onCreateFutureLetter: ({
          required title,
          required content,
          required deliverDate,
          mediaItems = const <NoteMediaAttachment>[],
          mediaBytesToSave = const <String, Uint8List>{},
        }) async {
          await _repo.createFutureLetter(
            title: title,
            content: content,
            deliverDate: deliverDate,
            mediaItems: mediaItems,
            mediaBytesToSave: mediaBytesToSave,
          );
          _showNotice(
            'Đã niêm phong & gửi thư tới ngày ${AppDateUtils.formatVn(deliverDate)}',
            color: AppTheme.primaryDeep,
          );
        },
        onUpdateFutureLetter: ({
          required existing,
          required title,
          required content,
          required deliverDate,
          mediaItems,
          mediaBytesToSave = const <String, Uint8List>{},
          removedMediaIds = const <String>[],
        }) async {
          await _repo.updateFutureLetter(
            existing: existing,
            title: title,
            content: content,
            deliverDate: deliverDate,
            mediaItems: mediaItems,
            mediaBytesToSave: mediaBytesToSave,
            removedMediaIds: removedMediaIds,
          );
          _showNotice(
            'Đã cập nhật nội dung thư tương lai',
            color: AppTheme.primaryDeep,
          );
        },
        onMarkFutureLetterRead: _repo.markFutureLetterRead,
        onArchiveFutureLetter: (letter, archived) async {
          await _repo.setFutureLetterArchived(letter, archived);
          _showNotice(
            archived ? 'Đã lưu trữ bức thư' : 'Đã khôi phục bức thư',
            color: AppTheme.accentWarm,
          );
        },
        onDeleteFutureLetter: (letter) async {
          await _repo.deleteFutureLetter(letter);
          _showNotice('Đã xóa bức thư', color: AppTheme.accentWarm);
        },
        onOpenMailbox: _openMailboxSheet,
        onCreateLifeGoalSection: ({
          required title,
          required colorHex,
          iconKey,
        }) async {
          final id = await _repo.createLifeGoalSection(
            title: title,
            colorHex: colorHex,
            iconKey: iconKey,
            sortOrder: _nextTopSectionOrder(
              _lifeGoalSections.map((s) => s.sortOrder),
            ),
          );
          final currentResolved = LifeGoalSectionModel.resolveTabOrder(
            customSections: _lifeGoalSections,
            savedOrder: _lifeGoalTabOrder,
          );
          final nextOrder = <String>[
            id,
            ...currentResolved.where((e) => e != id),
          ];
          if (mounted) {
            setState(() => _lifeGoalTabOrder = nextOrder);
          }
          await _repo.saveLifeGoalTabOrder(nextOrder);
          _showNotice(
            'Đã tạo phần mục tiêu "$title"!',
            color: AppTheme.primaryDeep,
          );
          return id;
        },
        onReorderLifeGoalSections: (orderedTabIds) async {
          final builtInSet = LifeGoalSectionModel.builtInTabIds.toSet();
          final customIds =
              orderedTabIds.where((id) => !builtInSet.contains(id)).toList();
          final byId = <String, LifeGoalSectionModel>{
            for (final s in _lifeGoalSections) s.id: s,
          };
          final reorderedCustom = <LifeGoalSectionModel>[];
          for (int i = 0; i < customIds.length; i++) {
            final sec = byId.remove(customIds[i]);
            if (sec != null) {
              reorderedCustom.add(sec.copyWith(sortOrder: i));
            }
          }
          for (final rest in byId.values) {
            reorderedCustom.add(rest.copyWith(sortOrder: reorderedCustom.length));
          }
          setState(() {
            _lifeGoalTabOrder = orderedTabIds;
            _lifeGoalSections = reorderedCustom;
          });
          await Future.wait([
            _repo.saveLifeGoalTabOrder(orderedTabIds),
            if (reorderedCustom.isNotEmpty)
              _repo.reorderLifeGoalSections(
                reorderedCustom.map((s) => s.id).toList(),
              ),
          ]);
        },
        onUpdateLifeGoalSection: ({
          required sectionId,
          required title,
          required colorHex,
          iconKey,
        }) async {
          await _repo.updateLifeGoalSection(
            sectionId: sectionId,
            title: title,
            colorHex: colorHex,
            iconKey: iconKey,
          );
          _showNotice(
            'Đã cập nhật phần mục tiêu "$title"',
            color: AppTheme.primaryDeep,
          );
        },
        onDeleteLifeGoalSection: (sectionId) async {
          await _bankXpBeforeDelete(removeLifeGoalSectionId: sectionId);
          await _repo.deleteLifeGoalSection(sectionId);
          _showNotice(
            'Đã xóa phần mục tiêu và các mục tiêu bên trong (giữ nguyên XP đã đạt)',
            color: AppTheme.accentWarm,
          );
        },
        onCreateLifeGoal: ({
          required title,
          note,
          targetMilestone,
          category = LifeGoalCategory.lifetime,
          sectionId,
          steps = const <LifeGoalStep>[],
        }) async {
          await _repo.createLifeGoal(
            title: title,
            note: note,
            targetMilestone: targetMilestone,
            category: category,
            sectionId: sectionId,
            steps: steps,
          );
          _showNotice(
            'Đã thêm Mục tiêu mới!',
            color: AppTheme.accentWarm,
          );
        },
        onUpdateLifeGoal: ({
          required goalId,
          required title,
          note,
          targetMilestone,
          category = LifeGoalCategory.lifetime,
          sectionId,
          steps,
        }) =>
            _repo.updateLifeGoal(
          goalId: goalId,
          title: title,
          note: note,
          targetMilestone: targetMilestone,
          category: category,
          sectionId: sectionId,
          steps: steps,
        ),
        onUpdateLifeGoalSteps: (goalId, steps) async {
          await _repo.updateLifeGoalSteps(goalId, steps);
          if (steps.isNotEmpty && steps.every((s) => s.isDone)) {
            _showNotice(
              'Đã hoàn thành toàn bộ lộ trình Mục tiêu!',
              color: AppTheme.accentEmerald,
            );
          }
        },
        onArchiveLifeGoal: (goalId, archived) async {
          await _repo.setLifeGoalArchived(goalId, archived);
          _showNotice(
            archived
                ? 'Đã lưu trữ Mục tiêu hoàn thành'
                : 'Đã khôi phục Mục tiêu',
            color: AppTheme.accentWarm,
          );
        },
        onToggleLifeGoal: (goal) async {
          final becomingDone = !goal.isCompleted;
          await _repo.toggleLifeGoalCompleted(goal);
          if (becomingDone) {
            SoundFeedbackService.instance.playTing();
            _showNotice(
              'Chúc mừng chinh phục Mục tiêu (+${_appSystemRules.xpPerLifeGoal} XP)!',
              color: AppTheme.accentEmerald,
            );
          } else {
            _showNotice(
              'Đã hủy hoàn thành Mục tiêu (-${_appSystemRules.xpPerLifeGoal} XP)',
              color: AppTheme.accentWarm,
            );
          }
        },
        onToggleLifeGoalStarred: (goalId, starred) async {
          setState(() {
            _lifeGoals = _lifeGoals
                .map((g) => g.id == goalId ? g.copyWith(isStarred: starred) : g)
                .toList();
          });
          await _repo.toggleLifeGoalStarred(goalId: goalId, starred: starred);
        },
        onDeleteLifeGoal: (goalId) async {
          await _bankXpBeforeDelete(removeLifeGoalIds: {goalId});
          await _repo.deleteLifeGoal(goalId);
        },
      ),
      () => StudyTab(
        decks: _studyDecks,
        cards: _studyCards,
        focusDeckId: _studyFocusDeckId,
        focusVersion: _studyFocusVersion,
        onCreateDeck: ({
          required title,
          description,
          required deckType,
          groupName,
          required colorHex,
          iconKey,
          ttsLanguageTag,
        }) async {
          final id = await _repo.createStudyDeck(
            title: title,
            description: description,
            deckType: deckType,
            groupName: groupName,
            colorHex: colorHex,
            iconKey: iconKey,
            ttsLanguageTag: ttsLanguageTag,
            sortOrder: _nextTopSectionOrder(_studyDecks.map((d) => d.sortOrder)),
          );
          _showNotice(
            'Đã tạo Album "$title"!',
            color: AppTheme.primaryDeep,
          );
          return id;
        },
        onUpdateDeck: ({
          required deckId,
          required title,
          description,
          required deckType,
          groupName,
          required colorHex,
          iconKey,
          ttsLanguageTag,
        }) async {
          await _repo.updateStudyDeck(
            deckId: deckId,
            title: title,
            description: description,
            deckType: deckType,
            groupName: groupName,
            colorHex: colorHex,
            iconKey: iconKey,
            ttsLanguageTag: ttsLanguageTag,
          );
          _showNotice(
            'Đã cập nhật Album "$title"',
            color: AppTheme.primaryDeep,
          );
        },
        onReorderDecks: (orderedIds) async {
          final byId = <String, StudyDeckModel>{
            for (final d in _studyDecks) d.id: d,
          };
          final reordered = <StudyDeckModel>[];
          for (int i = 0; i < orderedIds.length; i++) {
            final d = byId.remove(orderedIds[i]);
            if (d != null) reordered.add(d.copyWith(sortOrder: i));
          }
          for (final rest in byId.values) {
            reordered.add(rest.copyWith(sortOrder: reordered.length));
          }
          setState(() => _studyDecks = reordered);
          await _repo.reorderStudyDecks(orderedIds);
        },
        onDeleteDeck: (deck) async {
          final deckCardIds = _studyCards
              .where((c) => c.deckId == deck.id)
              .map((c) => c.id)
              .toList();
          await _repo.deleteStudyDeck(deck.id, knownCardIds: deckCardIds);
          _showNotice(
            'Đã xóa Album "${deck.title}" cùng ${deckCardIds.length} thẻ trên Firestore',
            color: AppTheme.accentWarm,
          );
        },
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
          customDistractors = const <String>[],
        }) async {
          await _repo.createStudyCard(
            deckId: deckId,
            front: front,
            meaningVi: meaningVi,
            meaningEn: meaningEn,
            article: article,
            partOfSpeech: partOfSpeech,
            extraForms: extraForms,
            example: example,
            exampleVi: exampleVi,
            note: note,
            customDistractors: customDistractors,
          );
          SoundFeedbackService.instance.playPop();
          _showNotice('Đã thêm thẻ mới!', color: const Color(0xFF3B7A57));
        },
        onCreateCardsBatch: ({
          required deckId,
          required drafts,
        }) async {
          final count = await _repo.createStudyCardsBatch(
            deckId: deckId,
            drafts: drafts,
          );
          SoundFeedbackService.instance.playChime();
          _showNotice(
            'Đã thêm nhanh $count thẻ vào Album!',
            color: const Color(0xFF3B7A57),
          );
          return count;
        },
        onMergeDuplicateCardsBatch: ({required pairs}) async {
          final count = await _repo.updateStudyCardsMergeBatch(pairs: pairs);
          _showNotice(
            'Đã gộp & cập nhật $count thẻ trùng!',
            color: const Color(0xFFCA8A04),
          );
          return count;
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
          customDistractors = const <String>[],
        }) async {
          await _repo.updateStudyCard(
            cardId: cardId,
            deckId: deckId,
            front: front,
            meaningVi: meaningVi,
            meaningEn: meaningEn,
            article: article,
            partOfSpeech: partOfSpeech,
            extraForms: extraForms,
            example: example,
            exampleVi: exampleVi,
            note: note,
            customDistractors: customDistractors,
          );
          _showNotice('Đã cập nhật thẻ học', color: kStudyAccent);
        },
        onToggleCardStarred: (cardId, starred) async {
          setState(() {
            _studyCards = _studyCards
                .map((c) => c.id == cardId ? c.copyWith(isStarred: starred) : c)
                .toList();
          });
          await _repo.toggleStudyCardStarred(cardId: cardId, starred: starred);
        },
        onRecordCardReview: (card, rating) async {
          final next = card.applyReviewOutcome(rating);
          setState(() {
            _studyCards = _studyCards
                .map((c) => c.id == card.id ? next : c)
                .toList();
          });
          await _repo.recordStudyCardReview(card: card, rating: rating);
        },
        onBatchRecordCardReview: (cards, rating) async {
          final updatedById = <String, StudyCardModel>{
            for (final c in cards) c.id: c.applyReviewOutcome(rating),
          };
          setState(() {
            _studyCards = _studyCards
                .map((c) => updatedById[c.id] ?? c)
                .toList();
          });
          final count = await _repo.recordStudyCardsReviewBatch(
            cards: cards,
            rating: rating,
          );
          _showNotice(
            'Đã đánh dấu "$count thẻ" là ${rating.label}',
            color: rating.color,
          );
          return count;
        },
        onMoveCardsBatch: ({
          required cardIds,
          required targetDeckId,
        }) async {
          final idSet = cardIds.toSet();
          setState(() {
            _studyCards = _studyCards
                .map((c) => idSet.contains(c.id)
                    ? c.copyWith(deckId: targetDeckId)
                    : c)
                .toList();
          });
          final count = await _repo.moveStudyCardsBatch(
            cardIds: cardIds,
            targetDeckId: targetDeckId,
          );
          final targetTitle = _studyDecks
              .where((d) => d.id == targetDeckId)
              .map((d) => d.title)
              .firstOrNull;
          _showNotice(
            'Đã chuyển $count thẻ sang "${targetTitle ?? 'Album mới'}"!',
            color: const Color(0xFFCA8A04),
          );
          return count;
        },
        onResetDeckProgress: (deckId) async {
          await _repo.resetStudyDeckProgress(deckId);
          _showNotice(
            'Đã đặt lại tiến độ ôn tập về Mới',
            color: AppTheme.accentAmber,
          );
        },
        onDeleteCard: (card) async {
          await _repo.deleteStudyCard(card.id);
          _showNotice('Đã xóa thẻ khỏi Album', color: AppTheme.accentWarm);
        },
        onDeleteCardsBatch: (cardIds) async {
          final idSet = cardIds.toSet();
          setState(() {
            _studyCards =
                _studyCards.where((c) => !idSet.contains(c.id)).toList();
          });
          final count = await _repo.deleteStudyCardsBatch(cardIds);
          _showNotice(
            'Đã xóa $count thẻ khỏi Album & Firestore',
            color: AppTheme.accentWarm,
          );
          return count;
        },
        onExportStudyJson: ({
          required decks,
          required cards,
          label,
        }) async {
          try {
            final summary = await BackupService.exportStudyJsonAndShare(
              decks: decks,
              cards: cards,
              customLabel: label,
            );
            _showNotice(
              'Đã xuất ${summary.deckCount} Album (${summary.cardCount} thẻ · ${summary.formattedSize})',
              color: const Color(0xFF15803D),
            );
          } catch (e) {
            _showNotice(
              'Không thể xuất Học tập (.json): $e',
              color: AppTheme.accentCoral,
            );
          }
        },
        onImportStudyJson: () async {
          try {
            final summary = await BackupService.pickAndImportStudyJson(
              repo: _repo,
              existingDecks: _studyDecks,
              existingCards: _studyCards,
            );
            if (summary == null) return;
            SoundFeedbackService.instance.playChime();
            _showNotice(
              'Đã nhập +${summary.addedDecks} Album, +${summary.addedCards} thẻ mới${summary.skippedDuplicates > 0 ? ' (bỏ qua ${summary.skippedDuplicates} từ trùng)' : ''}!',
              color: const Color(0xFF15803D),
            );
          } catch (e) {
            _showNotice(
              'Không thể nhập Học tập (.json): $e',
              color: AppTheme.accentCoral,
            );
          }
        },
      ),
      () => MetricsTab(
        selectedDate: _selectedDate,
        metrics: _metrics,
        allMetricLogs: _metricLogs,
        onCreateMetric: ({
          required name,
          required unit,
          required colorHex,
          initialValue,
          required recordedDate,
          initialNote,
        }) async {
          await _repo.createMetric(
            name: name,
            unit: unit,
            colorHex: colorHex,
            initialValue: initialValue,
            recordedDate: recordedDate,
            initialNote: initialNote,
          );
          _showNotice('Đã tạo chỉ số $name', color: AppTheme.primaryDeep);
        },
        onAddMetricLog: ({
          required metricId,
          required metricName,
          required value,
          required recordedDate,
          note,
        }) async {
          await _repo.addMetricLog(
            metricId: metricId,
            value: value,
            recordedDate: recordedDate,
            note: note,
          );
          _showNotice(
            'Đã cập nhật $metricName',
            color: AppTheme.primaryDeep,
          );
        },
        onDeleteMetricLog: (logId) async {
          await _repo.deleteMetricLog(logId);
          _showNotice(
            'Đã xóa mốc chỉ số (-${_appSystemRules.xpPerMetricLog} XP)',
            color: AppTheme.accentWarm,
          );
        },
        onArchiveMetric: (metricId, archived) async {
          await _repo.setMetricArchived(metricId, archived);
          _showNotice(
            archived ? 'Đã lưu trữ chỉ số' : 'Đã khôi phục chỉ số',
            color: AppTheme.primaryDeep,
          );
        },
        onDeleteMetric: (metricId) async {
          await _repo.deleteMetricPermanent(metricId);
        },
      ),
      () => MomentsTab(
        moments: _moments,
        loadPhotoBytes: _repo.loadMomentPhotoBytes,
        onCreateMoment: ({
          photoBytesList = const <Uint8List>[],
          mediaDrafts = const [],
          required caption,
          required momentDate,
          required momentTime,
        }) async {
          await _repo.createMoment(
            photoBytesList: photoBytesList,
            mediaDrafts: mediaDrafts,
            caption: caption,
            momentDate: momentDate,
            momentTime: momentTime,
          );
          final imgs = mediaDrafts.isNotEmpty
              ? mediaDrafts.where((m) => m.type != 'video').length
              : photoBytesList.length;
          final vids = mediaDrafts.where((m) => m.type == 'video').length;
          final summary = imgs > 0 && vids > 0
              ? '$imgs ảnh · $vids video'
              : (vids > 0 ? '$vids video' : '$imgs ảnh');
          _showNotice(
            'Đã lưu khoảnh khắc ($summary)!',
            color: AppTheme.accentPink,
          );
        },
        onUpdateMoment: ({
          required momentId,
          required caption,
          required momentDate,
          required momentTime,
        }) async {
          await _repo.updateMoment(
            momentId: momentId,
            caption: caption,
            momentDate: momentDate,
            momentTime: momentTime,
          );
          _showNotice(
            'Đã cập nhật khoảnh khắc',
            color: AppTheme.accentPink,
          );
        },
        onDeleteMoment: (moment) async {
          await _repo.deleteMoment(moment);
          _showNotice(
            'Đã xóa khoảnh khắc (-${_appSystemRules.xpPerMoment} XP)',
            color: AppTheme.accentWarm,
          );
        },
      ),
      () => VaultTab(
        service: _vaultService,
        onNotify: (msg, {color = kVaultGold}) => _showNotice(msg, color: color),
        focusFolderId: _vaultFocusFolderId,
        focusRequestVersion: _vaultFocusVersion,
      ),
      () => CalendarTab(
        initialDate: _selectedDate,
        isAdmin: _isAdmin,
        systemHolidayOverrides: _systemHolidayOverrides,
        customEvents: _calendarEvents,
        starredDays: _starredDays,
        allTodos: _todos,
        activities: _activities,
        allActivityLogs: _activityLogs,
        allGoals: _goals,
        onCreateEvent: _repo.createCalendarEvent,
        onUpdateEvent: _repo.updateCalendarEvent,
        onDeleteEvent: _repo.deleteCalendarEvent,
        onUpsertSystemHolidayOverride: ({
          required holidayKey,
          required title,
          required note,
          required month,
          required day,
          required isLunar,
          isDeleted = false,
          isCustomSystem = false,
        }) async {
          await _repo.upsertSystemHolidayOverride(
            holidayKey: holidayKey,
            title: title,
            note: note,
            month: month,
            day: day,
            isLunar: isLunar,
            isDeleted: isDeleted,
            isCustomSystem: isCustomSystem,
          );
          _showNotice(
            isDeleted ? 'Đã ẩn ngày lễ hệ thống' : 'Đã cập nhật ngày lễ hệ thống',
            color: AppTheme.primaryDeep,
          );
        },
        onCreateAdminSystemHoliday: ({
          required title,
          required note,
          required month,
          required day,
          required isLunar,
        }) async {
          await _repo.createAdminSystemHoliday(
            title: title,
            note: note,
            month: month,
            day: day,
            isLunar: isLunar,
          );
          _showNotice(
            'Đã thêm ngày lễ hệ thống mới',
            color: AppTheme.primaryDeep,
          );
        },
        onDeleteCustomAdminSystemHoliday: (holidayKey) async {
          await _repo.deleteCustomAdminSystemHoliday(holidayKey);
          _showNotice('Đã xóa ngày lễ hệ thống', color: AppTheme.accentWarm);
        },
        onResetSystemHolidayOverrides: () async {
          await _repo.resetAllSystemHolidayOverrides();
          _showNotice(
            'Đã khôi phục toàn bộ ngày lễ gốc',
            color: AppTheme.accentEmerald,
          );
        },
        onToggleStar: (dateIso) async {
          final starred = await _repo.toggleStarredDay(dateIso);
          _showNotice(
            starred
                ? 'Đã đánh dấu sao ngày ${AppDateUtils.formatVn(dateIso)}'
                : 'Đã bỏ sao ngày ${AppDateUtils.formatVn(dateIso)}',
            color: AppTheme.accentWarm,
          );
        },
        onAddTodo: _repo.addTodo,
        onToggleTodo: (todo) async {
          final becomingDone = !todo.isCompleted;
          await _repo.toggleTodo(todo);
          if (becomingDone) {
            SoundFeedbackService.instance.playTing();
            _showNotice(
              'Đã hoàn thành việc trong Lịch (+${_appSystemRules.xpPerTodo} XP)!',
              color: AppTheme.accentEmerald,
            );
          } else {
            _showNotice(
              'Đã hủy hoàn thành việc (-${_appSystemRules.xpPerTodo} XP)',
              color: AppTheme.accentWarm,
            );
          }
        },
        onDeleteTodo: _deleteTodoWithRecurrence,
        onToggleGoal: (goal) async {
          final becomingDone = !goal.isCompleted;
          await _repo.toggleGoalCompleted(goal);
          if (becomingDone) {
            SoundFeedbackService.instance.playTing();
            _showNotice(
              'Đã hoàn thành mục tiêu Ma Trận (+${_appSystemRules.xpPerGoal} XP)!',
              color: AppTheme.primaryDeep,
            );
          } else {
            _showNotice(
              'Đã hủy hoàn thành mục tiêu Ma Trận (-${_appSystemRules.xpPerGoal} XP)',
              color: AppTheme.accentWarm,
            );
          }
        },
      ),
      () => FriendsTab(
        currentUid: widget.user.uid,
        currentDisplayName: currentDisplayName,
        currentUsername: _username,
        friendships: _friendships,
        publicProfiles: _publicProfiles,
        friendMessages: _friendMessages,
        disciplineGroups: _disciplineGroups,
        invitedDisciplineGroups: _invitedDisciplineGroups,
        myActivities: _activities,
        onFindUserByUsername: _repo.findUserByUsername,
        onSendFriendRequest: (target) async {
          await _repo.sendFriendRequest(
            target: target,
            myDisplayName: currentDisplayName,
            myUsername: _username,
          );
          _showNotice(
            'Đã gửi lời mời kết bạn tới ${target.displayName}!',
            color: AppTheme.primaryDeep,
          );
        },
        onAcceptFriendRequest: (friendshipId) async {
          await _repo.acceptFriendRequest(friendshipId);
          _showNotice(
            'Hai bạn đã trở thành bạn bè trên LifeLog!',
            color: AppTheme.accentEmerald,
          );
        },
        onRemoveFriendship: (friendshipId) async {
          await _repo.removeFriendship(friendshipId);
          _showNotice('Đã cập nhật danh sách bạn bè', color: AppTheme.accentWarm);
        },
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
        }) async {
          await _repo.sendFriendMessage(
            toUid: toUid,
            toName: toName,
            toUsername: toUsername,
            myDisplayName: currentDisplayName,
            myUsername: _username,
            type: type,
            title: title,
            content: content,
            deliverDate: deliverDate,
            suggestedActivityName: suggestedActivityName,
            suggestedActivityColor: suggestedActivityColor,
            suggestedActivityIcon: suggestedActivityIcon,
            mediaItems: mediaItems,
            mediaBytesToSave: mediaBytesToSave,
          );
          _showNotice(
            type == FriendMessageType.activityNudge
                ? 'Đã gửi gợi ý hoạt động tới $toName!'
                : (deliverDate != null
                    ? 'Đã niêm phong Thư Hẹn Ngày mở ${AppDateUtils.formatVn(deliverDate)} tới $toName!'
                    : 'Đã gửi thư tới $toName!'),
            color: deliverDate != null
                ? AppTheme.accentLavender
                : AppTheme.accentPink,
          );
        },
        onMarkFriendMessageRead: _repo.markFriendMessageRead,
        onArchiveFriendMessage: (msgId, archived) async {
          await _repo.setFriendMessageArchived(msgId, archived);
          _showNotice(
            archived
                ? 'Đã lưu trữ thư & gợi ý bạn bè'
                : 'Đã khôi phục thư & gợi ý bạn bè',
            color: AppTheme.accentWarm,
          );
        },
        onDeleteFriendMessage: (msgId) async {
          await _repo.deleteFriendMessage(msgId);
          _showNotice('Đã xóa tin nhắn', color: AppTheme.accentWarm);
        },
        onAdoptSuggestedActivity: _adoptSuggestedActivity,
        loadSharedMediaBytes: _repo.loadSharedMediaBytes,
        onCreateDisciplineGroup: ({
          required title,
          required activityName,
          description,
          required colorHex,
          iconKey,
          required targetDays,
          required invitedMembers,
        }) async {
          await _repo.createDisciplineGroup(
            title: title,
            activityName: activityName,
            description: description,
            colorHex: colorHex,
            iconKey: iconKey,
            targetDays: targetDays,
            creatorName: currentDisplayName,
            invitedMembers: invitedMembers,
          );
          _showNotice(
            invitedMembers.isNotEmpty
                ? 'Đã tạo Nhóm "$title" & gửi lời mời tới ${invitedMembers.length} bạn!'
                : 'Đã tạo Nhóm Thử thách "$title"!',
            color: AppTheme.accentLavender,
          );
        },
        onToggleDisciplineGroupCheckIn: (group) async {
          final checked = await _repo.toggleDisciplineGroupCheckIn(group: group);
          if (checked) {
            SoundFeedbackService.instance.playPop();
          }
          _showNotice(
            checked
                ? 'Đã Check-in "${group.title}" hôm nay! 🔥'
                : 'Đã bỏ Check-in hôm nay',
            color: checked ? AppTheme.accentEmerald : AppTheme.accentWarm,
          );
        },
        onSaveDisciplineCheckInProof: ({
          required group,
          required mediaItems,
          required mediaBytesToSave,
          note,
        }) async {
          await _repo.saveDisciplineCheckInProof(
            group: group,
            mediaItems: mediaItems,
            mediaBytesToSave: mediaBytesToSave,
            note: note,
          );
          _showNotice(
            'Đã lưu minh chứng hoàn thành cho "${group.title}"!',
            color: AppTheme.accentEmerald,
          );
        },
        onAddMemberToDisciplineGroup: ({
          required groupId,
          required friendUid,
          required friendName,
        }) async {
          await _repo.addMemberToDisciplineGroup(
            groupId: groupId,
            friendUid: friendUid,
            friendName: friendName,
          );
          _showNotice(
            'Đã gửi lời mời tới $friendName — đang chờ chấp nhận!',
            color: AppTheme.accentWarm,
          );
        },
        onCancelDisciplineGroupInvite: ({
          required groupId,
          required friendUid,
          required friendName,
        }) async {
          await _repo.cancelDisciplineGroupInvite(
            groupId: groupId,
            friendUid: friendUid,
          );
          _showNotice(
            'Đã hủy lời mời tham gia nhóm tới $friendName',
            color: AppTheme.accentWarm,
          );
        },
        onAcceptDisciplineGroupInvite: (group) async {
          await _repo.acceptDisciplineGroupInvite(
            group: group,
            myDisplayName: currentDisplayName,
          );
          _showNotice(
            'Đã tham gia Nhóm Kỷ luật "${group.title}"!',
            color: AppTheme.accentEmerald,
          );
        },
        onDeclineDisciplineGroupInvite: (groupId) async {
          await _repo.declineDisciplineGroupInvite(groupId);
          _showNotice(
            'Đã từ chối lời mời tham gia nhóm',
            color: AppTheme.accentWarm,
          );
        },
        onLeaveDisciplineGroup: (group) async {
          await _repo.leaveDisciplineGroup(group);
          _showNotice('Đã rời nhóm "${group.title}"', color: AppTheme.accentWarm);
        },
        onDeleteDisciplineGroup: (groupId) async {
          await _repo.deleteDisciplineGroup(groupId);
          _showNotice('Đã giải tán nhóm thử thách', color: AppTheme.accentCoral);
        },
        onSendMessageToAdmins: _sendMessageToAdmins,
        mySentAdminMessages: _mySentAdminMessages,
      ),
      if (_isAdmin)
        () => AdminTab(
          currentUid: widget.user.uid,
          currentEmail: widget.user.email,
          currentRole: _userRole,
          accounts: _managedAccounts,
          systemAnnouncements: _systemAnnouncements,
          userSupportMessages: _adminSupportMessages,
          loadSharedMediaBytes: _repo.loadSharedMediaBytes,
          appSystemRules: _appSystemRules,
          onSaveAppSystemRules: (rules) async {
            await _repo.saveAppSystemRules(rules);
            final stamped = AppSystemRulesConfig(
              xpPerTodo: rules.xpPerTodo,
              xpPerActivity: rules.xpPerActivity,
              xpPerGoal: rules.xpPerGoal,
              xpPerMetricLog: rules.xpPerMetricLog,
              xpPerJournal: rules.xpPerJournal,
              xpPerMoment: rules.xpPerMoment,
              xpPerLifeGoal: rules.xpPerLifeGoal,
              streakDaysPerFreeze: rules.streakDaysPerFreeze,
              maxStreakFreezes: rules.maxStreakFreezes,
              backupReminderDays: rules.backupReminderDays,
              adminContactEmail: rules.adminContactEmail,
              appTagline: rules.appTagline,
              updatedAt: DateTime.now(),
            );
            if (mounted) setState(() => _appSystemRules = stamped);
            _loadBackupReminder();
          },
          onPublishSystemAnnouncement: ({
            required title,
            required content,
          }) async {
            await _repo.publishSystemAnnouncement(
              title: title,
              content: content,
              senderName: currentDisplayName,
            );
            _showNotice(
              'Đã phát Thông báo Hệ thống tới toàn bộ người dùng!',
              color: kAdminRed,
            );
          },
          onDeleteSystemAnnouncement: (id) async {
            await _repo.deleteSystemAnnouncement(id);
            _showNotice('Đã gỡ thông báo hệ thống', color: kAdminRed);
          },
          onMarkSupportMessageRead: (msgId) =>
              _repo.markAdminSupportMessageRead(
            messageId: msgId,
            adminName: currentDisplayName,
            adminEmail: widget.user.email,
          ),
          onToggleSupportMessageDone: (msg) async {
            await _repo.toggleAdminSupportMessageDone(
              message: msg,
              adminName: currentDisplayName,
              adminEmail: widget.user.email,
            );
            _showNotice(
              msg.isDone
                  ? 'Đã mở lại thư hỗ trợ'
                  : 'Đã tick Done thư từ ${msg.senderName}',
              color: msg.isDone ? AppTheme.accentWarm : AppTheme.accentEmerald,
            );
          },
          onDeleteSupportMessage: (msgId) async {
            await _repo.deleteAdminSupportMessage(msgId);
            _showNotice('Đã xóa thư hỗ trợ', color: kAdminRed);
          },
          onUpdateAccountRole: ({
            required target,
            required newRole,
          }) async {
            await _repo.updateAccountRole(
              target: target,
              actorRole: _userRole,
              newRole: newRole,
              actorUid: widget.user.uid,
            );
            _showNotice(
              newRole == UserRole.admin
                  ? 'Đã cấp quyền Admin cho ${target.displayName}!'
                  : 'Đã gỡ quyền Admin của ${target.displayName}',
              color: newRole == UserRole.admin
                  ? AppTheme.accentEmerald
                  : kAdminRed,
            );
          },
        ),
      () => StatsTab(
        activities: _activities,
        allActivityLogs: _activityLogs,
        allTodos: _todos,
        allGoals: _goals,
        metrics: _metrics,
        allMetricLogs: _metricLogs,
        gamification: gamification,
        allJournalEntries: _journalEntries,
        allFutureLetters: _futureLetters,
        allPermanentNotes: _permanentNotes,
        allPermanentNoteSections: _permanentNoteSections,
        allMoments: _moments,
        allLifeGoals: _lifeGoals,
        allCounters: _counters,
        allCalendarEvents: _calendarEvents,
        allStarredDays: _starredDays,
        friendships: _friendships,
        friendMessages: _friendMessages,
        disciplineGroups: _disciplineGroups,
        currentUid: widget.user.uid,
        displayName: currentDisplayName,
      ),
    ];

    final isDark = widget.themeController.isDark;
    final isTodaySelected = _selectedDate == AppDateUtils.todayIso();
    final userInitial =
        ((widget.user.displayName ?? widget.user.email ?? 'L').trim().isNotEmpty
                ? (widget.user.displayName ?? widget.user.email ?? 'L')
                    .trim()[0]
                : 'L')
            .toUpperCase();

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: isDark
                ? Colors.white.withValues(alpha: 0.06)
                : AppTheme.lightBorder,
          ),
        ),
        title: Row(
          children: [
            const LifeLogBrandLogo(size: 34),
            const SizedBox(width: 9),
            const Text(
              'LifeLog',
              style: TextStyle(
                fontSize: 17.5,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
              ),
            ),
          ],
        ),
        actions: [
          BouncyTap(
            onTap: _pickDate,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: isDark
                    ? AppTheme.darkCardSurface
                    : (isTodaySelected
                        ? AppTheme.aquaSplashSoft
                        : AppTheme.cutePinkSoft),
                borderRadius: BorderRadius.circular(99),
                border: Border.all(
                  color: isTodaySelected
                      ? AppTheme.aquaSplash.withValues(alpha: 0.85)
                      : AppTheme.cutePink.withValues(alpha: 0.65),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.calendar_today_rounded,
                    size: 12,
                    color: isTodaySelected
                        ? (isDark
                            ? AppTheme.aquaSplash
                            : AppTheme.aquaSplashDeep)
                        : AppTheme.cutePinkDeep,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    AppDateUtils.formatVn(_selectedDate).substring(0, 5),
                    style: AppTheme.monoStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 2),
          // Nút Hộp thư & Thông báo trên Header
          IconButton(
            onPressed: _openMailboxSheet,
            tooltip: 'Hộp thư & Thông báo',
            visualDensity: VisualDensity.compact,
            icon: Badge(
              isLabelVisible: unreadDeliveredLetters > 0,
              label: Text('$unreadDeliveredLetters'),
              backgroundColor: AppTheme.accentCoral,
              child: Icon(
                unreadDeliveredLetters > 0
                    ? Icons.mark_email_unread_rounded
                    : (deliveredActiveLetters > 0
                        ? Icons.drafts_outlined
                        : Icons.mail_outline_rounded),
                size: 21,
                color: unreadDeliveredLetters > 0
                    ? AppTheme.accentPink
                    : (isDark ? AppTheme.babyBlueMid : const Color(0xFF334155)),
              ),
            ),
          ),
          // Nút Kính lúp tìm kiếm nhanh nằm giữa Thư và Avatar
          IconButton(
            onPressed: _openGlobalSearchSheet,
            tooltip: 'Tìm kiếm nhanh toàn app',
            visualDensity: VisualDensity.compact,
            icon: Icon(
              Icons.search_rounded,
              size: 22,
              color: isDark ? AppTheme.aquaSplash : AppTheme.aquaSplashDeep,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12, left: 2),
            child: BouncyTap(
              onTap: () => _openAccountSheet(gamification),
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.aquaSplashDeep,
                      AppTheme.aquaSplash,
                      AppTheme.cutePink,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: SizedBox(
                  width: 29,
                  height: 29,
                  child: ClipOval(
                    child: Container(
                      color: isDark ? AppTheme.darkSubtleSurface : Colors.white,
                      child: _avatarBytes != null && _avatarBytes!.isNotEmpty
                          ? Image.memory(
                              _avatarBytes!,
                              fit: BoxFit.cover,
                              filterQuality: FilterQuality.high,
                              gaplessPlayback: true,
                              errorBuilder: (_, _, _) => Center(
                                child: Text(
                                  userInitial,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.primaryDeep,
                                  ),
                                ),
                              ),
                            )
                          : (AuthService.resolveBestPhotoUrl(
                                    AuthService.instance.currentUser ??
                                        widget.user,
                                  ) !=
                                  null
                              ? Image.network(
                                  AuthService.resolveBestPhotoUrl(
                                    AuthService.instance.currentUser ??
                                        widget.user,
                                  )!,
                                  fit: BoxFit.cover,
                                  filterQuality: FilterQuality.high,
                                  errorBuilder: (_, _, _) => Center(
                                    child: Text(
                                      userInitial,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        color: AppTheme.primaryDeep,
                                      ),
                                    ),
                                  ),
                                )
                              : Center(
                                  child: Text(
                                    userInitial,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: AppTheme.primaryDeep,
                                    ),
                                  ),
                                )),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: AppWallpaperBackdrop(
              isDark: isDark,
              controller: widget.wallpaperController,
            ),
          ),
          Column(
            children: [
              if (_initFailed)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.accentAmber.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Text(
                    'Chưa ghi được Firestore: hãy kiểm tra đã bật Firestore Database & Rules trong Firebase Console.',
                    style:
                        TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
                  ),
                ),
              Expanded(
                child: FadeTransition(
                  opacity: _tabFade,
                  child: IndexedStack(
                    index: safeTabIndex,
                    children: [
                      for (int i = 0; i < screenBuilders.length; i++)
                        RepaintBoundary(
                          child: _activatedTabIndices.contains(i)
                              ? screenBuilders[i]()
                              : const SizedBox.shrink(),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: _ExpandableFloatingDock(
        modules: modules,
        selectedIndex: safeTabIndex,
        isDark: isDark,
        onSelected: _switchTab,
        onOpenHub: _openModuleHubSheet,
      ),
    );
  }
}

class _LifeLogModuleSpec {
  const _LifeLogModuleSpec({
    required this.icon,
    required this.activeIcon,
    required this.shortLabel,
    required this.fullTitle,
    required this.subtitle,
    required this.accent,
    this.adminOnly = false,
  });

  final IconData icon;
  final IconData activeIcon;
  final String shortLabel;
  final String fullTitle;
  final String subtitle;
  final Color accent;
  final bool adminOnly;
}

/// Thứ tự chuẩn theo yêu cầu: Tổng quan → Ma trận → Nhật ký → Học tập → Chỉ số → Khoảnh khắc → Kho → Lịch → Bạn bè → [Admin (chỉ Admin)] → Thống kê (cuối cùng)
const List<_LifeLogModuleSpec> _kLifeLogModules = [
  _LifeLogModuleSpec(
    icon: Icons.home_outlined,
    activeIcon: Icons.home_rounded,
    shortLabel: 'Tổng quan',
    fullTitle: 'Tổng quan',
    subtitle: 'XP, Quote, Việc, Hoạt động',
    accent: AppTheme.primaryDeep,
  ),
  _LifeLogModuleSpec(
    icon: Icons.grid_view_outlined,
    activeIcon: Icons.grid_view_rounded,
    shortLabel: 'Ma trận',
    fullTitle: 'Ma Trận Eisenhower',
    subtitle: 'Ưu tiên Q1–Q4 theo hạn',
    accent: AppTheme.accentCoral,
  ),
  _LifeLogModuleSpec(
    icon: Icons.menu_book_outlined,
    activeIcon: Icons.menu_book_rounded,
    shortLabel: 'Nhật ký',
    fullTitle: 'Nhật ký & Tương lai',
    subtitle: 'Cuốn tập, Thư & Mục tiêu lớn',
    accent: AppTheme.accentLavender,
  ),
  _LifeLogModuleSpec(
    icon: Icons.school_outlined,
    activeIcon: Icons.school_rounded,
    shortLabel: 'Học tập',
    fullTitle: 'Học tập & Từ vựng',
    subtitle: 'Tiếng Đức, Flashcard, Quiz & Nối từ',
    accent: kStudyAccent,
  ),
  _LifeLogModuleSpec(
    icon: Icons.monitor_weight_outlined,
    activeIcon: Icons.monitor_weight_rounded,
    shortLabel: 'Chỉ số',
    fullTitle: 'Hồ sơ Chỉ số',
    subtitle: 'BMI, Sức khỏe & Tài chính',
    accent: AppTheme.accentTeal,
  ),
  _LifeLogModuleSpec(
    icon: Icons.photo_library_outlined,
    activeIcon: Icons.photo_library_rounded,
    shortLabel: 'Khoảnh khắc',
    fullTitle: 'Khoảnh khắc',
    subtitle: 'Nhật ký ảnh đa tấm & Kỷ niệm',
    accent: AppTheme.accentPink,
  ),
  _LifeLogModuleSpec(
    icon: Icons.folder_special_outlined,
    activeIcon: Icons.folder_special_rounded,
    shortLabel: 'Kho',
    fullTitle: 'Kho Lưu Trữ Cá Nhân',
    subtitle: 'Video, Ghi âm, Ảnh & Tệp HD máy',
    accent: kVaultGold,
  ),
  _LifeLogModuleSpec(
    icon: Icons.calendar_month_outlined,
    activeIcon: Icons.calendar_month_rounded,
    shortLabel: 'Lịch',
    fullTitle: 'Lịch LifeLog',
    subtitle: 'Âm–Dương VN & Admin lễ',
    accent: AppTheme.accentOrange,
  ),
  _LifeLogModuleSpec(
    icon: Icons.people_outline_rounded,
    activeIcon: Icons.people_rounded,
    shortLabel: 'Bạn bè',
    fullTitle: 'Bạn bè & Nhóm',
    subtitle: 'Thử thách nhóm, Thư hẹn ngày',
    accent: Color(0xFF6366F1),
  ),
  _LifeLogModuleSpec(
    icon: Icons.admin_panel_settings_outlined,
    activeIcon: Icons.admin_panel_settings_rounded,
    shortLabel: 'Admin',
    fullTitle: 'Quản trị Admin',
    subtitle: 'Thông báo đỏ & Phân quyền 3 cấp',
    accent: kAdminRed,
    adminOnly: true,
  ),
  _LifeLogModuleSpec(
    icon: Icons.bar_chart_outlined,
    activeIcon: Icons.bar_chart_rounded,
    shortLabel: 'Thống kê',
    fullTitle: 'Thống kê All',
    subtitle: 'Biểu đồ 12 tháng & KPI',
    accent: AppTheme.accentEmerald,
  ),
];

class _ExpandableFloatingDock extends StatelessWidget {
  const _ExpandableFloatingDock({
    required this.modules,
    required this.selectedIndex,
    required this.isDark,
    required this.onSelected,
    required this.onOpenHub,
  });

  final List<_LifeLogModuleSpec> modules;
  final int selectedIndex;
  final bool isDark;
  final ValueChanged<int> onSelected;
  final VoidCallback onOpenHub;

  @override
  Widget build(BuildContext context) {
    final bottomPad = MediaQuery.of(context).padding.bottom;

    return Container(
      color: Colors.transparent,
      padding:
          EdgeInsets.fromLTRB(12, 6, 12, bottomPad > 0 ? bottomPad + 4 : 10),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 58,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
              decoration: BoxDecoration(
                color: isDark ? AppTheme.darkCardSurface : Colors.white,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder,
                ),
                boxShadow: [
                  BoxShadow(
                    color: (isDark ? Colors.black : AppTheme.primaryDeep)
                        .withValues(alpha: isDark ? 0.42 : 0.10),
                    blurRadius: 22,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minWidth: constraints.maxWidth,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: List.generate(modules.length, (i) {
                          final mod = modules[i];
                          final active = i == selectedIndex;

                          return BouncyTap(
                            scaleDown: 0.92,
                            onTap: () => onSelected(i),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              curve: Curves.easeOutCubic,
                              padding: EdgeInsets.symmetric(
                                horizontal: active ? 13 : 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(22),
                                color: active
                                    ? (isDark &&
                                            mod.accent.computeLuminance() < 0.08
                                        ? Colors.white.withValues(alpha: 0.14)
                                        : mod.accent.withValues(
                                            alpha: isDark ? 0.24 : 0.14,
                                          ))
                                    : Colors.transparent,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    active ? mod.activeIcon : mod.icon,
                                    size: 20,
                                    color: active
                                        ? (isDark
                                            ? (mod.accent.computeLuminance() <
                                                    0.08
                                                ? const Color(0xFFFACC15)
                                                : Color.lerp(
                                                    mod.accent,
                                                    Colors.white,
                                                    0.28,
                                                  ))
                                            : mod.accent)
                                        : (isDark
                                            ? const Color(0xFF7B93A8)
                                            : const Color(0xFF64748B)),
                                  ),
                                  AnimatedSize(
                                    duration: const Duration(milliseconds: 180),
                                    curve: Curves.easeOutCubic,
                                    alignment: Alignment.centerLeft,
                                    child: active
                                        ? Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const SizedBox(width: 6),
                                              Text(
                                                mod.shortLabel,
                                                maxLines: 1,
                                                overflow: TextOverflow.fade,
                                                softWrap: false,
                                                style: TextStyle(
                                                  fontFamily:
                                                      AppTheme.sansFontFamily,
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w800,
                                                  color: isDark
                                                      ? (mod.accent
                                                                  .computeLuminance() <
                                                              0.08
                                                          ? Colors.white
                                                          : Color.lerp(
                                                              mod.accent,
                                                              Colors.white,
                                                              0.28,
                                                            ))
                                                      : mod.accent,
                                                ),
                                              ),
                                            ],
                                          )
                                        : const SizedBox.shrink(),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(width: 8),
          BouncyTap(
            scaleDown: 0.90,
            onTap: onOpenHub,
            child: Tooltip(
              message: 'Tất cả tính năng',
              child: Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppTheme.aquaSplashGradient,
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.aquaSplashDeep.withValues(alpha: 0.34),
                      blurRadius: 16,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.apps_rounded,
                  color: Colors.white,
                  size: 23,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
