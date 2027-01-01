import 'dart:async';

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app_time/app_rule_delivery.dart';
import '../app_time/app_time_access.dart';
import '../app_time/desktop_usage.dart';
import '../app_time/usage_summary.dart';
import '../data/journal_store.dart';
import '../day_page.dart';
import '../health/health_access.dart' show HealthType;
import '../health/health_journals.dart';
import '../health/health_importer.dart';
import '../health/health_summary.dart';
import '../l10n/generated/strings.dart';
import '../welcome_page.dart';
import 'account_page.dart';
import 'alerts.dart';
import 'alarm_session.dart';
import 'app_time_page.dart';
import 'goals.dart';
import 'holiday_preview.dart';
import 'insights.dart';
import 'journal_clock.dart';
import 'native_services.dart';
import 'notes_page.dart';
import 'plans_page.dart';
import 'protection.dart';
import 'settings_page.dart';
import 'sync_editor.dart';
import 'tabs.dart';
import 'timer_activity.dart';
import 'track_reminder.dart';

enum _Tab { day, plans, notes, stats, apps, settings }

class JournalShell extends StatefulWidget {
  const JournalShell({
    super.key,
    required this.store,
    this.repeatWelcome = false,
    this.createAccount = AccountSession.configured,
  });
  final bool repeatWelcome;
  final JournalStore store;
  final AccountSession Function() createAccount;

  @override
  State<JournalShell> createState() => _JournalShellState();
}

class _JournalShellState extends State<JournalShell>
    with WidgetsBindingObserver {
  AccountSession? _account;
  bool _firstFrameDone = false;
  final _plans = GlobalKey<PlansPageState>();
  final _dayScroll = ScrollController();
  _Tab tab = _Tab.day;
  final _visited = <_Tab>{};
  DateTime? _initialTaskDay;
  bool _initialReminders = false;
  late bool _welcome = widget.repeatWelcome;
  int revision = 0, areaRevision = 0;
  bool showCalendar = false;
  final _dayClock = ValueNotifier(DateUtils.dateOnly(JournalClock.now()));
  DateTime get today => _dayClock.value;
  late DateTime selected = today;
  Timer? _midnight;
  Timer? _refill;
  Timer? _alertRetry;
  Timer? _alarmRetry;
  int _alarmRetrySeconds = 5;
  Timer? _incoming;
  Timer? _incomingHealthRetry;
  Timer? _ruleTimer;
  int _ruleRevision = 0;
  bool _applyingRules = false;
  final _screenPublisher = ScreenTimePublisher();
  late final _healthImporter = HealthImporter(widget.store);
  bool get _isPhone =>
      hasAppleServices && defaultTargetPlatform == TargetPlatform.iOS;
  String? _healthProfile;

  void _attachHealth() {
    final account = _account;
    final profile = _blocked || account == null
        ? null
        : healthJournalsFor(widget.store, account)?.profile;
    if (_healthProfile != profile) {
      _healthProfile = profile;
      _healthChanged();
    }
    _healthImporter.attach(_isPhone && _canRun ? profile : null);
  }

  bool _refreshScheduled = false;
  void _healthChanged() {
    if (!mounted || _refreshScheduled) return;
    _refreshScheduled = true;
    scheduleMicrotask(() {
      _refreshScheduled = false;
      if (mounted) setState(() => revision++);
    });
  }

  MacUsageTimers? _usageTimers;
  DesktopUsage? _desktopUsage;
  bool? _canDeliver;
  Locale? _locale;
  static const _navigation = OptionalMethodChannel(
    'app.denoti.journal/navigation',
  );
  ProtectionController? _protection;
  bool get _blocked => _protection?.blocked ?? true;
  HealthJournals? _statsJournals() {
    final account = _account;
    if (!mounted || _blocked || account == null || tab != _Tab.stats) {
      return null;
    }
    return healthJournalsFor(widget.store, account);
  }

  ModalRoute<dynamic>? _route;
  bool get _supportsTaps =>
      hasAppleServices ||
      defaultTargetPlatform == TargetPlatform.android ||
      _desktopUsage != null;
  bool _checkTap = true, _checkingTap = false;
  String? _pendingTap;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final protection = ProtectionScope.of(context);
    if (!identical(_protection, protection)) {
      // A hidden Mac window may not receive a frame when the lock timer fires.
      _protection?.removeListener(_checkDelivery);
      _protection = protection;
      protection.addListener(_checkDelivery);
    }
    _checkDelivery();
    _route = ModalRoute.of(context);
    final activity = timerActivityFor(widget.store);
    activity.update(Strings.of(context));
    _desktopUsage?.strings = Strings.of(context);
    _scheduleTap();
    final next = Localizations.localeOf(context);
    if (_locale != next) {
      _locale = next;
      _refreshAlerts();
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.store.healthChanges.addListener(_healthChanged);
    unawaited(_startDelivery());
    syncEditors(widget.store).addListener(_checkDelivery);
    _updateDay();
    if (defaultTargetPlatform == TargetPlatform.macOS) {
      _usageTimers = MacUsageTimers(widget.store);
    } else if (DesktopUsage.supported) {
      _desktopUsage = DesktopUsage(widget.store);
    }
    if (_supportsTaps) {
      _navigation.setMethodCallHandler((call) async {
        if (call.method != 'pending' || !mounted) return;
        _checkTap = true;
        _scheduleTap();
      });
    }
    if (!hasAppleServices) return;
    alertsFor(widget.store).state.addListener(_alertStateChanged);
    alarmsFor(widget.store).state.addListener(_alarmStateChanged);
    timerActivityFor(widget.store).attach((message) {
      if (!mounted || _blocked) return;
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(SnackBar(content: Text(message)));
    });
    _refill = Timer.periodic(const Duration(hours: 1), (_) {
      if (WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
        return;
      }
      final alerts = alertsFor(widget.store);
      if (alarmsFor(widget.store).state.value.needed) {
        unawaited(alarmsFor(widget.store).refresh(Strings.of(context)));
      }
      if (alerts.state.value.needed) {
        unawaited(alerts.refresh());
      }
    });
  }

  @override
  void dispose() {
    _account?.syncChanges.removeListener(_accountChanged);
    _ruleTimer?.cancel();
    _screenPublisher.dispose();
    widget.store.healthChanges.removeListener(_healthChanged);
    _healthImporter.dispose();
    _usageTimers?.dispose();
    _desktopUsage?.dispose();
    timerActivityFor(widget.store).detach();
    _navigation.setMethodCallHandler(null);
    WidgetsBinding.instance.removeObserver(this);
    _midnight?.cancel();
    _refill?.cancel();
    _alertRetry?.cancel();
    _alarmRetry?.cancel();
    alertsFor(widget.store).state.removeListener(_alertStateChanged);
    alarmsFor(widget.store).state.removeListener(_alarmStateChanged);
    _incoming?.cancel();
    _incomingHealthRetry?.cancel();
    _protection?.removeListener(_checkDelivery);
    syncEditors(widget.store).removeListener(_checkDelivery);
    _account?.dispose();
    _dayClock.dispose();
    _dayScroll.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final wasAllowed = _canDeliver == true;
    _checkDelivery();
    if (state == AppLifecycleState.resumed) {
      // Retry an interrupted startup without restarting a healthy channel.
      final account = _account;
      if (account != null &&
          wasAllowed &&
          _canDeliver == true &&
          account.restoreIssue != null &&
          account.syncChannel == null) {
        account.resume(widget.store);
      }
      _updateDay();
      _usageTimers?.refresh();
      unawaited(timerActivityFor(widget.store).resume());
      _refreshAlerts();
      _scheduleTap();
    }
  }

  bool get _canRun => switch (WidgetsBinding.instance.lifecycleState) {
    null || AppLifecycleState.resumed => true,
    AppLifecycleState.inactive ||
    AppLifecycleState.hidden => defaultTargetPlatform == TargetPlatform.macOS,
    AppLifecycleState.paused || AppLifecycleState.detached => false,
  };

  Future<void> _startDelivery() async {
    // Let the welcome or day frame and pending notification callbacks go first.
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    _firstFrameDone = true;
    _checkDelivery();
  }

  AccountSession _createAccount() => widget.createAccount()
    ..onIncoming = _remoteChanges
    ..syncChanges.addListener(_accountChanged);

  void _checkDelivery() {
    if (!_firstFrameDone || (_account == null && _blocked)) return;
    final allowed =
        _canRun && !_blocked && syncEditors(widget.store).value == 0;
    if (_canDeliver == allowed) {
      _attachHealth();
      return;
    }
    _canDeliver = allowed;
    final firstAccount = _account == null;
    final account = _account ??= _createAccount();
    if (allowed) {
      account.resume(widget.store);
      _scheduleRules();
    } else {
      account.pause();
    }
    _attachPublisher();
    _attachHealth();
    if (firstAccount &&
        hasAppleServices &&
        defaultTargetPlatform == TargetPlatform.iOS) {
      setState(() {});
    }
  }

  void _attachPublisher() => _screenPublisher.attach(
    mounted && _canDeliver == true ? _account?.syncChannel?.sync : null,
    _desktopUsage,
  );

  void _accountChanged() {
    _attachPublisher();
    _attachHealth();
    if (mounted &&
        (tab == _Tab.apps || tab == _Tab.plans || tab == _Tab.stats)) {
      setState(() {});
    }
    _scheduleRules();
  }

  void _scheduleRules() {
    if (_canDeliver != true || _account?.syncChannel?.sync.enabled != true) {
      return;
    }
    _ruleTimer ??= Timer(const Duration(milliseconds: 150), () async {
      _ruleTimer = null;
      if (!mounted || _canDeliver != true) return;
      if (_applyingRules) {
        _scheduleRules();
        return;
      }
      final sync = _account?.syncChannel?.sync;
      if (sync == null || !sync.enabled) return;
      _applyingRules = true;
      bool active() =>
          mounted &&
          _canDeliver == true &&
          identical(sync, _account?.syncChannel?.sync);
      try {
        if (await applyAppRules(
              sync,
              Strings.of(context),
              desktop: _desktopUsage,
              active: active,
            ) &&
            active()) {
          setState(() => _ruleRevision++);
        }
      } on Exception {
        // Keep unapplied rules pending until the next unlock or resume.
      } finally {
        _applyingRules = false;
      }
    });
  }

  // A baseline may deliver many records in succession. Refresh each visible
  // screen and the complete alert schedule once per batch, including pauses.
  void _remoteChanges() {
    _scheduleRules();
    _incoming ??= Timer(const Duration(milliseconds: 120), () {
      _incoming = null;
      if (!mounted) return;
      syncUpdates(widget.store).value++;
      _areasChanged();
      if (hasAppleServices && alarmsFor(widget.store).hasChanges) {
        unawaited(alarmsFor(widget.store).refresh(Strings.of(context)));
      }
      timerActivityFor(widget.store).update(Strings.of(context));
    });
  }

  @override
  void reassemble() {
    super.reassemble();
    // Hot reload returns to today's journal without interrupting an editor,
    // a protected session or an incoming notification.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_canNavigate || _pendingTap != null || _checkingTap) return;
      if (_supportsTaps && _checkTap) return;
      _openToday();
    });
  }

  bool get _canNavigate =>
      mounted &&
      _route?.isCurrent == true &&
      !_blocked &&
      WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;

  // Leave a tap queued while the lock screen, editor or a modal route is open.
  // Recheck after native I/O since the app can lose focus during the request.
  void _scheduleTap() {
    if (!_supportsTaps) return;
    if (_checkingTap || (!_checkTap && _pendingTap == null) || !_canNavigate) {
      return;
    }
    _checkingTap = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        if (!_canNavigate) return;
        if (_checkTap) {
          _checkTap = false;
          final value = await _navigation.invokeMethod<Object?>('takePending');
          if (value is String) _pendingTap = value;
        }
        if (!_canNavigate || _checkTap) return;
        // Mount the journal before routing a cold notification tap.
        // The finally block schedules another frame for the pending tap.
        if (_welcome && _pendingTap != null) {
          setState(() => _welcome = false);
          return;
        }
        final tap = _pendingTap;
        _pendingTap = null;
        if (tap != null) _openTap(tap);
      } on PlatformException {
        // A failed notification link must not block a normal app launch.
      } finally {
        _checkingTap = false;
        _scheduleTap();
      }
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  void _openTap(String tap) {
    switch (tap.split(':')) {
      case ['goal', final raw]:
        final id = int.tryParse(raw);
        if (id != null && id > 0) unawaited(_openGoals(focusId: id));
      case ['journal'] || ['day']:
        _openToday();
      case ['apps']:
        _updateDay();
        _selectTab(_Tab.apps);
      case ['journal', final key]:
        _updateDay();
        final day = _destinationDate(key);
        if (day == null || day.isAfter(today)) return;
        FocusManager.instance.primaryFocus?.unfocus();
        if (day.isBefore(_firstEditableDay)) {
          unawaited(showArchiveDay(context, widget.store, day, today, _edit));
        } else {
          _edit(day);
        }
      case ['reminders']:
        _showReminders();
      case ['reminder', final raw]:
        final id = _destinationId(raw);
        if (id == null) return;
        _showReminders();
        _openAfterTabChange(tap, (plans) => plans.openReminder(id));
      case ['task', final key, ...final args]:
        final id = args.length == 1 ? _destinationId(args.single) : null;
        if (args.isNotEmpty && id == null) return;
        final day = _destinationDate(key);
        if (day != null) _showTask(day, id, tap: tap);
    }
  }

  void _showTask(DateTime day, int? id, {String? tap}) {
    final plans = _plans.currentState;
    if (plans == null) {
      _initialTaskDay = day;
      _initialReminders = false;
    } else if (!plans.showTasks(day)) {
      return;
    }
    _selectTab(_Tab.plans);
    if (id != null) {
      _openAfterTabChange(tap, (plans) => plans.openTask(day, id));
    }
  }

  DateTime? _destinationDate(String key) {
    if (key.length != 8) return null;
    final date = DateTime.tryParse(key);
    if (date == null || date.year < 1900) return null;
    // DateTime rolls invalid dates into the next month.
    final actual = date.year * 10000 + date.month * 100 + date.day;
    return actual.toString() == key ? date : null;
  }

  int? _destinationId(String raw) {
    final id = int.tryParse(raw);
    return id != null && id > 0 && id.toString() == raw ? id : null;
  }

  // The plans tab loads its week when it becomes active. Never push a
  // detail route behind the lock or over a newly opened editor.
  void _openAfterTabChange(String? tap, void Function(PlansPageState) open) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _pendingTap != null || tab != _Tab.plans) return;
      if (tap == null) {
        // A tap inside the app works without a native notification channel.
        if (_route?.isCurrent != true || _blocked) return;
      } else if (_checkTap) {
        return;
      } else if (!_canNavigate) {
        _pendingTap = tap;
        _scheduleTap();
        return;
      }
      if (_plans.currentState case final plans?) open(plans);
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  void _showReminders() {
    final plans = _plans.currentState;
    if (plans == null) {
      _initialTaskDay = null;
      _initialReminders = true;
    } else {
      plans.showReminders();
    }
    _selectTab(_Tab.plans);
  }

  void _alertStateChanged() {
    _alertRetry?.cancel();
    _alertRetry = null;
    _scheduleAlertRetry();
  }

  // Native snapshots can arrive while a retry is pending. Keep its deadline.
  void _alarmStateChanged() {
    final alarms = alarmsFor(widget.store);
    if (alarms.state.value.status != 'error') {
      _alarmRetry?.cancel();
      _alarmRetry = null;
      _alarmRetrySeconds = 5;
      return;
    }
    if (!_canRun) return;
    _alarmRetry ??= Timer(Duration(seconds: _alarmRetrySeconds), () {
      _alarmRetry = null;
      if (!mounted || !_canRun) return;
      _alarmRetrySeconds = (_alarmRetrySeconds * 2).clamp(5, 300);
      unawaited(alarms.refresh(Strings.of(context)));
    });
  }

  // Equal errors don't notify ValueNotifier again. Keep retrying a failed
  // cancellation, even with no remaining alerts, while the app can run.
  void _scheduleAlertRetry([int seconds = 5]) {
    final alerts = alertsFor(widget.store);
    if (alerts.state.value.status != 'error' || !_canRun) return;
    _alertRetry ??= Timer(Duration(seconds: seconds), () async {
      _alertRetry = null;
      if (!mounted || !_canRun) return;
      await alerts.refresh();
      if (mounted) _scheduleAlertRetry((seconds * 2).clamp(5, 300));
    });
  }

  void _refreshAlerts() {
    if (!hasAppleServices) return;
    _scheduleAlertRetry();
    unawaited(alarmsFor(widget.store).refresh(Strings.of(context)));
    unawaited(
      alertsFor(widget.store).refresh(
        journalBody: Strings.of(context).journalPromptBody,
        goalBody: Strings.of(context).goalAlertBody,
        timerBody: Strings.of(context).timerEndedBody,
      ),
    );
    unawaited(syncTrackReminder(widget.store, Strings.of(context)));
  }

  DateTime get _firstEditableDay =>
      DateTime(today.year, today.month, today.day - 5);

  void _updateDay() {
    final now = JournalClock.now();
    final current = DateUtils.dateOnly(now);
    if (current != today) {
      setState(() {
        _dayClock.value = current;
        if (selected.isBefore(_firstEditableDay) || selected.isAfter(current)) {
          selected = current;
        }
      });
    }
    _midnight?.cancel();
    _midnight = Timer(
      DateTime(now.year, now.month, now.day + 1).difference(now),
      () {
        _updateDay();
        timerActivityFor(widget.store).update(Strings.of(context));
        _refreshAlerts();
      },
    );
  }

  void _selectTab(_Tab next) {
    if (next == tab) return;
    FocusManager.instance.primaryFocus?.unfocus();
    ScaffoldMessenger.of(context).clearSnackBars();
    setState(() {
      tab = next;
      _visited.add(next);
    });
  }

  Future<void> _openGoals({int? focusId}) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final date = await showGoals(
      context,
      widget.store,
      _dayClock,
      focusId: focusId,
    );
    if (!mounted) return;
    _goalsChanged();
    if (date != null) _edit(date);
  }

  void _goalsChanged() => setState(() => revision++);

  void _openToday() {
    _updateDay();
    FocusManager.instance.primaryFocus?.unfocus();
    _edit(today);
  }

  void _edit(DateTime day) {
    setState(() => selected = day);
    _selectTab(_Tab.day);
    if (_dayScroll.hasClients) _dayScroll.jumpTo(0);
  }

  void _areasChanged() {
    unawaited(alertsFor(widget.store).refresh());
    setState(() {
      areaRevision++;
      revision++;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_welcome) {
      return WelcomePage(
        onStart: () {
          setState(() => _welcome = false);
          _openToday();
        },
      );
    }
    final store = widget.store;
    final account = _account;
    final s = Strings.of(context);
    // Scaffold consumes the bottom inset before laying out its body. Read it
    // once here and leave the journal in place behind a sheet or editor.
    final current = ModalRoute.isCurrentOf(context) ?? true;
    final keyboard = current && MediaQuery.viewInsetsOf(context).bottom > 0;
    HealthDaySummary? summary;
    var legacy = false;
    final profile = _healthProfile;
    if (!_blocked && profile != null && tab == _Tab.day) {
      try {
        store.withoutBusyWait(() {
          summary = store.healthDays(profile, selected, selected)[selected];
          if (_isPhone) {
            final config = store.healthImportSettings();
            legacy =
                config == null ||
                config.profile != profile ||
                (!config.sleep && !config.workouts);
          }
        });
      } on Object catch (error) {
        if (!JournalStore.isBusy(error)) rethrow;
        _incomingHealthRetry ??= Timer(const Duration(milliseconds: 100), () {
          _incomingHealthRetry = null;
          _healthChanged();
        });
      }
    }
    return Scaffold(
      resizeToAvoidBottomInset: current,
      body: Stack(
        children: [
          Positioned.fill(
            child: HolidayPreviewFrame(
              keyboard: keyboard,
              child: IndexedStack(
                index: tab.index,
                children: [
                  DayPage(
                    store: store,
                    healthSummary: summary,
                    healthRecords:
                        legacy && current && account != null && summary == null
                        ? (area, readEntry) => HealthDay(
                            key: ValueKey((store, selected, area)),
                            type: area == 'sleep'
                                ? HealthType.sleep
                                : HealthType.workouts,
                            day: selected,
                            store: store,
                            account: account,
                            readEntry: readEntry,
                          )
                        : null,
                    active: tab == _Tab.day,
                    keyboardVisible: keyboard,
                    scrollController: _dayScroll,
                    goalRevision: revision,
                    onGoals: _openGoals,
                    onGoalsChanged: _goalsChanged,
                    today: today,
                    selected: selected,
                    onSelect: (value) => setState(() => selected = value),
                    onOpenTask: (task) => _showTask(task.date, task.id),
                    onProgressChanged: () {
                      setState(() => revision++);
                      unawaited(alertsFor(store).refresh(dayChanged: true));
                    },
                    areaRevision: areaRevision,
                    onAreasChanged: _areasChanged,
                  ),
                  if (_visited.contains(_Tab.plans))
                    PlansPage(
                      key: _plans,
                      initialTaskDay: _initialTaskDay,
                      initialReminders: _initialReminders,
                      alarmSync: account?.syncChannel?.sync,
                      alarmPeers: account?.alarmPeers ?? const {},
                      active: tab == _Tab.plans,
                      store: store,
                      today: today,
                      areaRevision: areaRevision,
                    )
                  else
                    const SizedBox.shrink(),
                  if (_visited.contains(_Tab.notes))
                    NotesPage(
                      store: store,
                      active: tab == _Tab.notes,
                      revision: areaRevision,
                    )
                  else
                    const SizedBox.shrink(),
                  if (_visited.contains(_Tab.stats))
                    StatsPage(
                      active: tab == _Tab.stats,
                      health: _statsJournals,
                      showCalendar: showCalendar,
                      onViewChanged: (calendar) =>
                          setState(() => showCalendar = calendar),
                      store: store,
                      today: today,
                      onEdit: _edit,
                      onGoals: _openGoals,
                      onGoalsChanged: _goalsChanged,
                      onGoal: (id) => _openGoals(focusId: id),
                      revision: revision,
                    )
                  else
                    const SizedBox.shrink(),
                  if (tab == _Tab.apps)
                    AppTimePage(
                      store: store,
                      desktopUsage: _desktopUsage,
                      sync: account?.syncChannel?.sync,
                      syncConfigured: account?.client != null,
                      ruleRevision: _ruleRevision,
                      today: today,
                      onTasks: () => _showTask(today, null),
                    )
                  else
                    const SizedBox.shrink(),
                  if (tab == _Tab.settings && account != null)
                    SettingsPage(
                      healthImporter: _healthImporter,
                      account: account,
                      store: store,
                      onAreasChanged: _areasChanged,
                      onDay: () => _selectTab(_Tab.day),
                      onReminders: _showReminders,
                      onGoals: _openGoals,
                    )
                  else
                    const SizedBox.shrink(),
                ],
              ),
            ),
          ),
          if (!keyboard)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: JournalTabs(
                selected: tab.index,
                labels: [s.day, s.plans, s.notes, s.stats, s.apps, s.settings],
                onSelect: (index) => _selectTab(_Tab.values[index]),
              ),
            ),
        ],
      ),
    );
  }
}
