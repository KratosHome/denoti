import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/journal_store.dart';
import '../day_page.dart';
import '../l10n/generated/strings.dart';
import '../welcome_page.dart';
import 'area_settings.dart';
import 'insights.dart';
import 'languages.dart';
import 'tabs.dart';
import 'tracker_settings.dart';
import 'track_reminder.dart';

class JournalShell extends StatefulWidget {
  const JournalShell({super.key, required this.store});
  final JournalStore store;

  @override
  State<JournalShell> createState() => _JournalShellState();
}

class _JournalShellState extends State<JournalShell>
    with WidgetsBindingObserver {
  int tab = 0, revision = 0, areaRevision = 0;
  bool showCalendar = false;
  DateTime today = DateUtils.dateOnly(DateTime.now());
  late DateTime selected = today;
  Timer? _midnight;
  Locale? _locale;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final next = Localizations.localeOf(context);
    if (_locale != next) {
      _locale = next;
      unawaited(syncTrackReminder(widget.store, Strings.of(context)));
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _updateDay();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _midnight?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _updateDay();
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
      _updateDay,
    );
  }

  void _selectTab(int index) {
    if (index == tab) return;
    FocusManager.instance.primaryFocus?.unfocus();
    ScaffoldMessenger.of(context).clearSnackBars();
    setState(() {
      // Keep the Calendar shortcut until Plans takes its place.
      if (index == 1) showCalendar = true;
      if (index == 2 && tab == 1) showCalendar = false;
      tab = index;
    });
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
              index: switch (tab) {
                0 => 0,
                1 || 2 => 1,
                _ => 2,
              },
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
                StatsPage(
                  active: tab == 1 || tab == 2,
                  showCalendar: showCalendar,
                  onViewChanged: (calendar) => setState(() {
                    tab = 2;
                    showCalendar = calendar;
                  }),
                  store: store,
                  today: today,
                  onEdit: _edit,
                  revision: revision,
                ),
                _Settings(
                  onManageAreas: () =>
                      manageAreas(context, store, _areasChanged),
                  onTrackers: () =>
                      showTrackerSettings(context, store, _areasChanged),
                  onDay: () => _selectTab(0),
                  skippedImports: store.skippedImports,
                ),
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
                labels: [s.day, s.calendar, s.stats, s.settings],
                onSelect: _selectTab,
              ),
            ),
        ],
      ),
    );
  }
}

class _Settings extends StatelessWidget {
  const _Settings({
    required this.onDay,
    required this.skippedImports,
    required this.onManageAreas,
    required this.onTrackers,
  });
  final VoidCallback onDay, onManageAreas, onTrackers;
  final int skippedImports;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final selected = LanguageScope.of(context).selected;
    final current =
        languageNames[Localizations.localeOf(context).languageCode]!;
    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 112),
            children: [
              Text(
                s.settings,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: Color(0xfff6f6ff),
                ),
              ),
              const SizedBox(height: 22),
              Material(
                color: const Color(0xff181d32),
                shape: RoundedRectangleBorder(
                  side: const BorderSide(color: Color(0xff2b314a)),
                  borderRadius: BorderRadius.circular(20),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    ListTile(
                      key: const ValueKey('settings-areas'),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      leading: const Icon(
                        Icons.tune_rounded,
                        color: Color(0xff93bfff),
                      ),
                      title: Text(
                        s.areas,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: onManageAreas,
                    ),
                    const Divider(
                      height: 1,
                      indent: 56,
                      endIndent: 16,
                      color: Color(0xff2b314a),
                    ),
                    ListTile(
                      key: const ValueKey('settings-trackers'),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      leading: const Icon(
                        Icons.visibility_off_outlined,
                        color: Color(0xffffa1c2),
                      ),
                      title: Text(
                        s.privateTrackers,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: onTrackers,
                    ),
                    const Divider(
                      height: 1,
                      indent: 56,
                      endIndent: 16,
                      color: Color(0xff2b314a),
                    ),
                    ListTile(
                      key: const ValueKey('settings-language'),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      leading: const Icon(
                        Icons.language_rounded,
                        color: Color(0xffc2b0ff),
                      ),
                      title: Text(
                        s.language,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        selected == null
                            ? '${s.systemLanguage} · $current'
                            : current,
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => chooseLanguage(context),
                    ),
                    const Divider(
                      height: 1,
                      indent: 56,
                      endIndent: 16,
                      color: Color(0xff2b314a),
                    ),
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      leading: const Icon(
                        Icons.lock_outline_rounded,
                        color: Color(0xff76ddc1),
                      ),
                      title: Text(
                        s.storage,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(s.localOnly),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => showStorage(context, onDay),
                    ),
                  ],
                ),
              ),
              if (skippedImports > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 18),
                  child: Text(
                    s.migrationWarning,
                    style: const TextStyle(color: Color(0xfff8cd86)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
