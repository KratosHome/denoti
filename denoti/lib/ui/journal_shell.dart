import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/journal_store.dart';
import '../day_page.dart';
import '../l10n/generated/strings.dart';
import 'alerts.dart';
import 'alarm_session.dart';
import 'insights.dart';
import 'plans_page.dart';
import 'settings_page.dart';
import 'tabs.dart';
import 'track_reminder.dart';

class JournalShell extends StatefulWidget {
  const JournalShell({super.key, required this.store});
  final JournalStore store;

  @override
  State<JournalShell> createState() => _JournalShellState();
}

class _JournalShellState extends State<JournalShell>
    with WidgetsBindingObserver {
  final _plans = GlobalKey<PlansPageState>();
  int tab = 0, revision = 0, areaRevision = 0;
  bool showCalendar = false;
  DateTime today = DateUtils.dateOnly(DateTime.now());
  late DateTime selected = today;
  Timer? _midnight;
  Timer? _refill;
  Locale? _locale;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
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
    _updateDay();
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
    WidgetsBinding.instance.removeObserver(this);
    _midnight?.cancel();
    _refill?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _updateDay();
      _refreshAlerts();
    }
  }

  void _refreshAlerts() {
    unawaited(alarmsFor(widget.store).refresh(Strings.of(context)));
    unawaited(alertsFor(widget.store).refresh());
    unawaited(syncTrackReminder(widget.store, Strings.of(context)));
  }

  void _updateDay() {
    final now = DateTime.now();
    final current = DateUtils.dateOnly(now);
    if (current != today) {
      setState(() {
        final first = DateTime(now.year, now.month, now.day - 5);
        if (selected.isBefore(first) || selected.isAfter(current)) {
          selected = current;
        }
        today = current;
      });
    }
    _midnight?.cancel();
    _midnight = Timer(
      DateTime(now.year, now.month, now.day + 1).difference(now),
      () {
        _updateDay();
        _refreshAlerts();
      },
    );
  }

  void _selectTab(int index) {
    if (index == tab) return;
    FocusManager.instance.primaryFocus?.unfocus();
    ScaffoldMessenger.of(context).clearSnackBars();
    setState(() => tab = index);
  }

  void _edit(DateTime day) {
    selected = day;
    _selectTab(0);
  }

  void _areasChanged() {
    setState(() {
      areaRevision++;
      revision++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final s = Strings.of(context);
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: IndexedStack(
              index: tab,
              children: [
                DayPage(
                  store: store,
                  today: today,
                  selected: selected,
                  onSelect: (value) => setState(() => selected = value),
                  onSave: () => setState(() => revision++),
                  areaRevision: areaRevision,
                  onAreasChanged: _areasChanged,
                ),
                PlansPage(
                  key: _plans,
                  active: tab == 1,
                  store: store,
                  today: today,
                  areaRevision: areaRevision,
                ),
                StatsPage(
                  active: tab == 2,
                  showCalendar: showCalendar,
                  onViewChanged: (calendar) =>
                      setState(() => showCalendar = calendar),
                  store: store,
                  today: today,
                  onEdit: _edit,
                  revision: revision,
                ),
                if (tab == 3)
                  SettingsPage(
                    store: store,
                    onAreasChanged: _areasChanged,
                    onDay: () => _selectTab(0),
                    onReminders: () {
                      _plans.currentState?.showReminders();
                      _selectTab(1);
                    },
                  )
                else
                  const SizedBox.shrink(),
              ],
            ),
          ),
          if (MediaQuery.viewInsetsOf(context).bottom == 0)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: JournalTabs(
                selected: tab,
                labels: [s.day, s.plans, s.stats, s.settings],
                onSelect: _selectTab,
              ),
            ),
        ],
      ),
    );
  }
}
