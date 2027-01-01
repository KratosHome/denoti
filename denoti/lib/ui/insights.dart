import 'dart:async' show scheduleMicrotask, unawaited;

import 'package:intl/intl.dart'
    show DateFormat, NumberFormat, toBeginningOfSentenceCase;
import 'package:material_ui/material_ui.dart';

import '../data/journal_store.dart';
import '../health/health_access.dart';
import '../health/health_journals.dart';
import '../l10n/generated/strings.dart';
import 'app_theme.dart';
import 'tabs.dart';
import 'area_card.dart' show JournalCard;
import 'area_style.dart';
import 'journal_clock.dart';
import 'native_services.dart';

import 'package:flutter/foundation.dart' show defaultTargetPlatform;

import 'day_media.dart';
import 'day_goal.dart' show GoalSummaryCard;
import 'notes_page.dart' show AreaNotesButton, DayNotesButton;
import 'plans_page.dart' show editWeeklyGoal, togglePlanCompletion;
import 'protection.dart' show ProtectionScope;
import 'segments.dart';
import 'stats_ai.dart';
import 'stats_labels.dart';
import 'sync_editor.dart' show syncUpdates;

part 'archive_day.dart';
part 'archive_week.dart';
part 'older_drafts.dart';
part 'stats_calendar.dart';
part 'stats_health.dart';
part 'stats_private.dart';
part 'stats_filters.dart';
part 'stats_dashboard.dart';
part 'stats_task_day.dart';
part 'stats_areas.dart';
part 'stats_overview.dart';
part 'stats_period.dart';
part 'stats_week.dart';
part 'stats_area_chart.dart';
part 'stats_report.dart';
part 'stats_tip.dart';
part 'stats_fields.dart';
part 'stats_month.dart';
part 'stats_year.dart';

extension on AppPalette {
  TextStyle get heading =>
      TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: text);
  TextStyle get sub => TextStyle(color: muted, fontSize: 14, height: 1.45);
}

DateTime _offset(DateTime day, int delta) =>
    DateTime(day.year, day.month, day.day + delta);
bool _editable(DateTime day, DateTime today) =>
    !day.isBefore(_offset(today, -5)) && !day.isAfter(today);

String _dateLabel(String value, Strings s) =>
    toBeginningOfSentenceCase(value.replaceAll('ʼ', '’'), s.localeName);

String _mood(Strings s, int? mood) =>
    [s.noMood, s.mood1, s.mood2, s.mood3, s.mood4, s.mood5][mood ?? 0];

Widget _panel(
  BuildContext context,
  Widget child, {
  Key? key,
  VoidCallback? onTap,
}) {
  if (onTap == null) return JournalCard(child: child);
  return JournalCard(
    padding: EdgeInsets.zero,
    child: InkWell(
      key: key,
      onTap: onTap,
      child: Padding(padding: const EdgeInsets.all(16), child: child),
    ),
  );
}

enum _Period {
  day,
  week,
  month,
  year,
  all,
  custom;

  DateTime start(DateTime date) => switch (this) {
    day || all || custom => date,
    week => DayGoal.monday(date),
    month => DateTime(date.year, date.month),
    year => DateTime(date.year),
  };

  DateTime shift(DateTime first, int delta) => switch (this) {
    day || all || custom => _offset(first, delta),
    week => _offset(first, delta * 7),
    month => DateTime(first.year, first.month + delta),
    year => DateTime(first.year + delta),
  };

  DateTime end(DateTime first) => _offset(shift(first, 1), -1);

  String range(Strings s, DateTime first) {
    final last = end(first);
    return switch (this) {
      day || all || custom => DateFormat.yMMMd(s.localeName).format(first),
      week when first.month == last.month && s.localeName == 'uk' =>
        '${first.day}–${DateFormat.yMMMMd(s.localeName).format(last)}',
      week => _archiveRange(s, first, last),
      month => _dateLabel(DateFormat.yMMMM(s.localeName).format(first), s),
      year => DateFormat.y(s.localeName).format(first),
    };
  }

  String title(Strings s) => switch (this) {
    day => s.day,
    all => s.statsAllTime,
    custom => s.statsCustomDates,
    week => s.week,
    month => s.month,
    year => s.year,
  };
}

class StatsPage extends StatefulWidget {
  const StatsPage({
    super.key,
    required this.store,
    required this.today,
    required this.onEdit,
    required this.revision,
    required this.showCalendar,
    required this.active,
    required this.onViewChanged,
    this.health,
    this.onGoals,
    this.onGoalsChanged,
    this.onGoal,
  });

  final JournalStore store;
  final HealthJournals? Function()? health;
  final DateTime today;
  final ValueChanged<DateTime> onEdit;
  final int revision;
  final bool showCalendar, active;
  final ValueChanged<bool> onViewChanged;
  final VoidCallback? onGoals, onGoalsChanged;
  final ValueChanged<int>? onGoal;

  @override
  State<StatsPage> createState() => _StatsPageState();
}

enum _StatsView { overview, calendar, areas, ai }

class _StatsPageState extends State<StatsPage> {
  late final _health = _StatsHealth(() => widget.health?.call());
  late DateTime _selected = widget.today;
  _Period _period = _Period.week;
  _MarkMode _mode = _MarkMode.dots;
  Set<String> _ids = const {};
  _StatsView _localView = _StatsView.overview;
  _StatsView get _view =>
      widget.showCalendar ? _StatsView.calendar : _localView;
  _RangeData? _data;
  StatsSnapshot? _snapshot;
  bool _firstEntry = false, _calendarOpened = false, _compare = true;
  bool _counterEnabled = false, _rangePicked = false;
  Map<DateTime, int> _noteCounts = const {};
  DateTime? _lastNoteDay, _anchor;
  DateTimeRange? _custom;
  _WeekData? _week;
  final _scroll = ScrollController();
  List<StatsMetric> _cards = StatsMetric.defaults;
  StatsMetric? _selectedMetric;

  bool get _showCounter =>
      _counterEnabled &&
      _view != _StatsView.ai &&
      (_ids.isEmpty
          ? _cards.contains(StatsMetric.counter)
          : _ids.contains('love'));

  List<StatsMetric> get _visibleCards {
    final pinned = _cards.contains(StatsMetric.counter);
    if (pinned == _showCounter) return _cards;
    if (_showCounter) return [StatsMetric.counter, ..._cards];
    if (_cards.length == 1) return StatsMetric.defaults;
    return _cards.where((m) => m != StatsMetric.counter).toList();
  }

  DateTime get _first => switch (_period) {
    _Period.custom => _custom!.start,
    _Period.all => widget.store.firstStatsDay(
      widget.today,
      includeCounter: _showCounter,
    ),
    _ => _period.start(_anchor ?? widget.today),
  };

  void _navigate(
    _Period period,
    DateTime date, {
    DateTimeRange? range,
    bool? compare,
  }) {
    if (date.isAfter(widget.today) || date.year < 1) return;
    if (_scroll.hasClients) _scroll.jumpTo(0);
    setState(() {
      _period = period;
      _rangePicked = true;
      _custom = range;
      _compare = compare ?? _compare;
      _anchor = period.start(date) == period.start(widget.today) ? null : date;
      _selected = range?.end ?? (_anchor == null ? widget.today : date);
      _selectedMetric = null;
      _read();
    });
  }

  void _switch(_StatsView view) {
    if (_view == view) return;
    if (_scroll.hasClients) _scroll.jumpTo(0);
    final calendar = view == _StatsView.calendar;
    if (calendar != widget.showCalendar) {
      _localView = calendar ? _StatsView.overview : view;
      widget.onViewChanged(calendar);
    } else {
      setState(() {
        _localView = view;
        _read();
      });
    }
  }

  void _openCalendarDay(DateTime day) {
    _selected = day;
    _switch(_StatsView.calendar);
  }

  Future<void> _openTaskDay(DateTime day, Set<String> areaIds) async {
    final openCalendar = await _statsModal<bool>(
      context,
      _TaskDay(store: widget.store, day: day, areaIds: areaIds),
    );
    if (mounted && openCalendar == true) _openCalendarDay(day);
  }

  void _listen(JournalStore store, bool listen) {
    for (final changes in [
      store.noteDaysRevision,
      store.workRevision,
      store.preferencesRevision,
    ]) {
      if (listen) {
        changes.addListener(_refresh);
      } else {
        changes.removeListener(_refresh);
      }
    }
  }

  void _refresh() {
    if (mounted && widget.active) setState(_read);
  }

  @override
  void dispose() {
    _listen(widget.store, false);
    _health.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _readNoteDates() {
    final first = _shortRange ? _first : _Period.month.start(_selected);
    _noteCounts = widget.store.noteCountsBetween(
      first,
      _shortRange ? _snapshot!.last : _Period.month.end(first),
      through: widget.today,
    );
    _lastNoteDay = widget.store.lastNoteDay;
    if (_lastNoteDay != null) _calendarOpened = true;
  }

  void _walkPlan(int? id) {
    if (id == null) {
      _addGoal(initialAreaId: 'sport');
    } else if (widget.onGoal != null) {
      widget.onGoal!(id);
    } else {
      widget.onGoals?.call();
    }
  }

  Future<void> _addGoal({String? initialAreaId}) async {
    final changed = await editWeeklyGoal(
      context,
      widget.store,
      () => widget.today,
      initialAreaId: initialAreaId,
    );
    if (!mounted || !changed) return;
    if (widget.onGoalsChanged != null) {
      widget.onGoalsChanged!();
    } else {
      setState(_read);
    }
  }

  bool get _shortRange =>
      _rangePicked &&
      (_period == _Period.week ||
          _period == _Period.day ||
          _period == _Period.custom &&
              dayDistance(_custom!.start, _custom!.end) < 7);

  StatsSnapshot _makeSnapshot(DateTime first, DateTime last) =>
      widget.store.statsSnapshot(
        first,
        last,
        areaIds: _ids,
        compare: _compare && _period != _Period.all,
        forExport: _view == _StatsView.ai,
        includeCounter: _showCounter,
        now: JournalClock.now(),
        healthSleep: _health.sleep,
        healthSport: _health.sport,
        healthWalks: _health.walks,
      );

  void _refreshHealth() {
    final current = _snapshot;
    final data = _data;
    if (!mounted ||
        !widget.active ||
        _view == _StatsView.ai ||
        current == null ||
        data == null) {
      return;
    }
    setState(() {
      try {
        _snapshot = _makeSnapshot(
          data.allTime ? data.localFirst : current.first,
          current.last,
        );
      } on Object {
        _snapshot = null;
        _health.stop();
      }
    });
  }

  void _read() {
    _data = null;
    _snapshot = null;
    _week = null;
    if (!widget.active) {
      _health.stop();
      return;
    }
    try {
      final store = widget.store;
      _cards = store.statsMetrics;
      _counterEnabled = store.trackerSettings.counter;
      final first = _first;
      final end = switch (_period) {
        _Period.custom => _custom!.end,
        _Period.all => widget.today,
        _ => _period.end(first),
      };
      final last = end.isAfter(widget.today) ? widget.today : end;
      final month = _Period.month.start(_selected);
      final monthEnd = _Period.month.end(month);
      final calendar = widget.showCalendar;
      final lightweight =
          _view == _StatsView.ai ||
          (calendar && month.isAfter(widget.today)) ||
          (_view == _StatsView.overview &&
              (_ids.isNotEmpty ||
                  _period == _Period.all ||
                  _period == _Period.custom ||
                  _period == _Period.day));
      final data = _RangeData(
        store,
        calendar && !_shortRange ? month : first,
        calendar && !_shortRange
            ? (monthEnd.isAfter(widget.today) ? widget.today : monthEnd)
            : last,
        _view == _StatsView.ai ? null : _health,
        lightweight: lightweight,
        allTime: !calendar && _period == _Period.all && _view != _StatsView.ai,
      );
      final available = data.areas.map((a) => a.id).toSet();
      // A remote deletion must not widen the user's selection to every area.
      final remaining = _ids.intersection(available);
      if (remaining.isNotEmpty) _ids = remaining;
      final prior = _offset(first, -dayDistance(first, last) - 1);
      if (_view == _StatsView.ai) {
        _health.stop();
      } else {
        _health.configure(
          data,
          areaIds: _ids,
          compareFrom:
              !calendar && _compare && _period != _Period.all && prior.year >= 1
              ? prior
              : null,
        );
      }
      final snapshot = _makeSnapshot(first, last);
      if (_period == _Period.week &&
          _view == _StatsView.overview &&
          _ids.isEmpty) {
        final week = _readWeek(data, first, widget.today);
        _week = _compare ? week : (goals: week.goals, change: null);
      }
      _firstEntry =
          !store.hasEntriesThrough(widget.today) &&
          snapshot.totals.activeDays == 0;
      _snapshot = snapshot;
      if (calendar) _readNoteDates();
      _data = data;
    } on Object {
      _data = null;
      _health.stop();
    }
  }

  @override
  void initState() {
    super.initState();
    _listen(widget.store, true);
    _health.addListener(_refreshHealth);
    _read();
  }

  @override
  void didUpdateWidget(StatsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.store != widget.store) {
      _listen(oldWidget.store, false);
      _listen(widget.store, true);
      _calendarOpened = false;
      _rangePicked = false;
      _selected = widget.today;
      _ids = const {};
      _anchor = null;
      _period = _Period.week;
      _localView = _StatsView.overview;
      _selectedMetric = null;
      _mode = _MarkMode.dots;
    }
    if (!widget.active && _localView == _StatsView.ai) {
      _localView = _StatsView.overview;
    }
    if (_selected == oldWidget.today && _period != _Period.custom) {
      _selected = widget.today;
    }
    if (_anchor?.isAfter(widget.today) == true) _anchor = null;
    if (_period == _Period.custom && _custom!.end.isAfter(widget.today)) {
      _period = _Period.week;
      _selected = widget.today;
    }
    if (oldWidget.active != widget.active ||
        oldWidget.showCalendar != widget.showCalendar ||
        oldWidget.revision != widget.revision ||
        oldWidget.today != widget.today ||
        (widget.active &&
            _view != _StatsView.ai &&
            _health.profile != widget.health?.call()?.profile) ||
        oldWidget.store != widget.store) {
      _read();
    }
  }

  void _month(int delta) {
    final first = DateTime(_selected.year, _selected.month + delta);
    final last = _Period.month.end(first);
    final target = first.isAfter(widget.today)
        ? first
        : last.isBefore(widget.today)
        ? last
        : widget.today;
    setState(() {
      _selected = target;
      _calendarOpened = true;
      if (!first.isAfter(widget.today) &&
          (_period != _Period.year &&
                  _period != _Period.all &&
                  _period != _Period.custom ||
              last.isBefore(_snapshot!.first) ||
              first.isAfter(_snapshot!.last))) {
        _period = _Period.month;
        _anchor = target == widget.today ? null : target;
      }
      _read();
    });
  }

  void _filter(String? id) => _filterIds({?id});
  void _filterIds(Set<String> ids) => setState(() {
    _ids = ids;
    _selectedMetric = null;
    _read();
  });

  void _selectDate(DateTime day) {
    setState(() {
      final newMonth = !DateUtils.isSameMonth(_selected, day);
      _selected = day;
      _calendarOpened = true;
      if (!day.isAfter(widget.today) &&
          (day.isBefore(_snapshot!.first) || day.isAfter(_snapshot!.last))) {
        _period = _Period.month;
        _anchor = DateUtils.isSameMonth(day, widget.today) ? null : day;
        _read();
      } else if (newMonth) {
        _read();
      }
    });
  }

  Future<void> _pickDate() async {
    final s = Strings.of(context);
    final first = DateTime(1900);
    final date = await showDatePicker(
      context: context,
      currentDate: JournalClock.now(),
      initialDate: _selected.isBefore(first) ? first : _selected,
      firstDate: first,
      lastDate: DateTime(9999, 12, 31),
      helpText: s.noteLinkDay,
      cancelText: s.cancel,
      confirmText: s.done,
    );
    if (mounted && date != null) _selectDate(date);
  }

  Future<void> _pickPeriod() async {
    final snapshot = _snapshot;
    if (snapshot == null) return;
    final choice = await _statsSheet<_Dates>(
      context,
      _DateFilter(
        period: _period,
        first: snapshot.first,
        last: snapshot.last,
        today: widget.today,
        compare: _compare,
      ),
    );
    if (mounted && choice != null) {
      _navigate(
        choice.period,
        choice.date,
        range: choice.range,
        compare: choice.compare,
      );
    }
  }

  Future<void> _pickArea() async {
    final ids = await _statsSheet<Set<String>>(
      context,
      _AreaFilter(data: _data!, ids: _ids),
    );
    if (mounted && ids != null) _filterIds(ids);
  }

  Future<void> _personalize() async {
    final selected = await _statsSheet<List<StatsMetric>>(
      context,
      _CardPicker(cards: _cards, counterEnabled: _counterEnabled),
    );
    if (!mounted || selected == null) return;
    try {
      final added =
          selected.contains(StatsMetric.counter) &&
          !_cards.contains(StatsMetric.counter);
      widget.store.setStatsMetrics(selected);
      if (added && _showCounter) {
        setState(() => _selectedMetric = StatsMetric.counter);
      }
    } on Object {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(Strings.of(context).saveError)));
    }
  }

  void _counterStats() {
    final data = _snapshot!;
    _openCounterStats(
      context,
      widget.store,
      data.first,
      data.last,
      _selected,
      allTime: _period == _Period.all,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.active) return const SizedBox.shrink();
    final palette = context.palette;
    final s = Strings.of(context);
    final data = _data;
    final snapshot = _snapshot;
    if (data == null || snapshot == null) {
      return Center(
        child: _panel(
          context,
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(s.readError, style: palette.sub),
              TextButton(onPressed: _refresh, child: Text(s.retry)),
            ],
          ),
        ),
      );
    }
    final area = _ids.length == 1
        ? data.areas.where((a) => a.id == _ids.single).firstOrNull
        : null;
    final calendar = widget.showCalendar;
    final emptyCalendar =
        calendar && _firstEntry && !_health.hasHistory && !_calendarOpened;
    final first = snapshot.first;
    final empty =
        !_showCounter &&
        snapshot.totals.activeDays == 0 &&
        snapshot.totals.goals == 0;
    final standard =
        _period == _Period.week ||
        _period == _Period.month ||
        _period == _Period.year;
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        key: PageStorageKey('stats-${_view.name}-scroll'),
        controller: _scroll,
        primary: false,
        padding: EdgeInsets.fromLTRB(
          18,
          4,
          18,
          JournalTabs.contentInset(context),
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1004),
            child: LayoutBuilder(
              builder: (context, box) {
                final wide =
                    box.maxWidth >= 800 &&
                    MediaQuery.textScalerOf(context).scale(14) <= 17;
                final overview = _Overview(
                  wideAreas: wide,
                  compare: _compare,
                  data: data,
                  today: widget.today,
                  onEdit: widget.onEdit,
                  period: _period,
                  first: first,
                  week: _week,
                  onWalkPlan: _walkPlan,
                  onGoals: _anchor != null || widget.onGoals == null
                      ? null
                      : _week?.goals.isEmpty == true
                      ? _addGoal
                      : widget.onGoals,
                  onMonth: (date) => _navigate(_Period.month, date),
                );
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _StatsHeader(
                      view: _view,
                      wide: wide,
                      period: _period,
                      snapshot: snapshot,
                      area: area,
                      allAreas: data.areas,
                      onPeriod: _pickPeriod,
                      onAreas: emptyCalendar ? null : _pickArea,
                      onView: _switch,
                      onCounter: _counterEnabled && _view != _StatsView.ai
                          ? _counterStats
                          : null,
                      onCards: _personalize,
                    ),
                    if (empty &&
                        !wide &&
                        _counterEnabled &&
                        _view == _StatsView.overview)
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: TextButton.icon(
                          key: const ValueKey('stats-customize'),
                          onPressed: _personalize,
                          icon: const Icon(Icons.tune_rounded, size: 18),
                          label: Text(s.statsCards),
                        ),
                      ),
                    const SizedBox(height: 14),
                    if (_view != _StatsView.ai && _health.hasIssue)
                      _health.status(context),
                    if (_view == _StatsView.ai)
                      StatsAiView(snapshot: snapshot, onFilters: _pickPeriod)
                    else if (_view == _StatsView.areas)
                      _StatsAreas(
                        snapshot: snapshot,
                        reportSnapshot: () =>
                            identical(_data, data) ? _snapshot : null,
                        data: data,
                        period: _period,
                        today: widget.today,
                        onEdit: widget.onEdit,
                        onCounter: _counterEnabled ? _counterStats : null,
                        onFilters: _pickArea,
                      )
                    else if (emptyCalendar)
                      _FirstEntry(
                        onStart: () => widget.onEdit(widget.today),
                        onPickDate: _pickDate,
                      )
                    else if (calendar)
                      _Calendar(
                        data: data,
                        snapshot: snapshot,
                        compact: _shortRange,
                        wide: wide,
                        onStep: _period == _Period.custom
                            ? null
                            : (step) => _navigate(
                                _period,
                                _period.shift(first, step),
                              ),
                        onCounter: _counterEnabled ? _counterStats : null,
                        noteCounts: _noteCounts,
                        lastNoteDay: _lastNoteDay,
                        area: area,
                        selected: _selected,
                        today: widget.today,
                        mode: _mode,
                        onMonth: _month,
                        onToday: () => _selectDate(widget.today),
                        onPickDate: _pickDate,
                        onSelect: _selectDate,
                        onFilter: _filter,
                        onMode: (m) => setState(() => _mode = m),
                        onEdit: widget.onEdit,
                      )
                    else if (_firstEntry &&
                        !_showCounter &&
                        !_health.hasHistory &&
                        _ids.isEmpty &&
                        _anchor == null &&
                        standard)
                      _FirstOverview(
                        period: _period,
                        goals: _week?.goals ?? const [],
                        onStart: () => widget.onEdit(widget.today),
                        onGoals: widget.onGoals,
                        onAddGoal: _addGoal,
                      )
                    else ...[
                      if (!empty)
                        _Dashboard(
                          snapshot: snapshot,
                          wide: wide,
                          period: _period,
                          cards: _visibleCards,
                          selected: _selectedMetric,
                          onMetric: (m) => setState(() => _selectedMetric = m),
                          onCards: _personalize,
                          onAreas: () => _switch(_StatsView.areas),
                          onDay: _openCalendarDay,
                          onTaskDay: (day) =>
                              _openTaskDay(day, snapshot.areaIds),
                          weekAreas:
                              wide && _ids.isEmpty && _period == _Period.week
                              ? overview.weekAreas(context)
                              : null,
                        ),
                      if (empty && (!standard || _ids.isNotEmpty))
                        _panel(
                          context,
                          Column(
                            children: [
                              Text(s.statsEmptyRange, style: palette.heading),
                              TextButton(
                                onPressed: _pickPeriod,
                                child: Text(s.statsPeriod),
                              ),
                              if (_ids.isNotEmpty)
                                TextButton(
                                  onPressed: () => _filter(null),
                                  child: Text(s.calendarClearFilter),
                                ),
                            ],
                          ),
                        ),
                      if (_period != _Period.custom && _period != _Period.all)
                        _PeriodNavigator(
                          period: _period,
                          first: first,
                          today: widget.today,
                          onDate: (date) => _navigate(_period, date),
                        ),
                      if (standard && _ids.isEmpty)
                        Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 620),
                            child: overview,
                          ),
                        ),
                    ],
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _Picker extends StatelessWidget {
  const _Picker({
    super.key,
    required this.label,
    required this.color,
    required this.icon,
    required this.onTap,
  });
  final String label;
  final Color color;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => OutlinedButton(
    style: OutlinedButton.styleFrom(
      foregroundColor: color,
      backgroundColor: context.palette.surface,
      minimumSize: Size(
        133,
        Theme.of(context).platform == TargetPlatform.android ? 48 : 44,
      ),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      side: BorderSide(color: context.palette.border),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
    ),
    onPressed: onTap,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 17),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
          ),
        ),
        const SizedBox(width: 6),
        const Icon(Icons.expand_more_rounded, size: 19),
      ],
    ),
  );
}

Widget _fit(
  BuildContext context,
  String text, {
  Color? color,
  double size = 13,
}) => Center(
  child: FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(
      text,
      style: TextStyle(
        fontSize: size,
        color: color ?? context.palette.muted,
        fontWeight: FontWeight.w700,
      ),
    ),
  ),
);

_RangeData _readRange(
  JournalStore store,
  DateTime first,
  DateTime last, {
  _StatsHealth? health,
}) => _RangeData(store, first, last, health);

Future<void> showArchiveDay(
  BuildContext context,
  JournalStore store,
  DateTime day,
  DateTime today,
  ValueChanged<DateTime> onEdit,
) async {
  try {
    final data = _readRange(store, day, day);
    await _showDayDetails(context, day, data, today, onEdit);
  } on Object {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(Strings.of(context).readError)));
    }
  }
}

Widget _preview(
  BuildContext context,
  Strings s,
  DateTime day,
  _RangeData data,
  NumberFormat number,
  DateTime today,
  ValueChanged<DateTime> edit, {
  String? empty,
  Area? filter,
  Set<String> filters = const {},
  _MarkMode mode = _MarkMode.dots,
  VoidCallback? onDetails,
}) {
  final palette = context.palette;
  final values = data.byDay[day];
  final media = data.attachments[day] ?? const <DayAttachment>[];
  final filtered = filters.isNotEmpty || filter != null;
  final hasMatch =
      !filtered ||
      (values?.entries.any(
            (e) =>
                !e.value.isEmpty &&
                (filter?.id == e.key || filters.contains(e.key)),
          ) ??
          false);
  final entry = hasMatch ? data.entries[day] : null;
  final compact = empty == null;
  final color = palette.mood(entry?.mood ?? 0);
  final hasDay = hasMatch && (entry != null || values?.isNotEmpty == true);
  final open = hasDay ? onDetails : null;
  return _panel(
    context,
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                compact
                    ? DateFormat.MMMEd(s.localeName).format(day)
                    : _dateLabel(
                        DateFormat.MMMMEEEEd(s.localeName).format(day),
                        s,
                      ),
                style: compact
                    ? palette.sub
                    : palette.heading.copyWith(fontSize: 17),
              ),
            ),
            if (open != null)
              Icon(Icons.chevron_right_rounded, color: palette.muted),
          ],
        ),
        if (compact)
          const SizedBox(height: 6)
        else
          Divider(color: palette.border, height: 20),
        if (!hasDay)
          Text(empty ?? s.noEntry, style: palette.sub)
        else ...[
          if (!filtered &&
              entry != null &&
              (entry.mood != null || values == null || values.isEmpty))
            Row(
              children: [
                Icon(Icons.circle, color: color, size: 10),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    mode == _MarkMode.scores && entry.mood != null
                        ? ratingLabel(s, AreaScale.points, entry.mood!)
                        : _mood(s, entry.mood),
                    style: palette.heading.copyWith(fontSize: 16, color: color),
                  ),
                ),
              ],
            ),
          if (!filtered && entry != null && entry.note.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              entry.note,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 16, height: 1.5, color: palette.text),
            ),
          ],
          if (!filtered && media.isNotEmpty)
            DayMedia(
              store: data.store,
              day: day,
              attachments: media,
              compact: true,
            ),
          if (values != null)
            for (final area in data.areas)
              if (values[area.id] case final value?
                  when !value.isEmpty &&
                      (!filtered ||
                          area.id == filter?.id ||
                          filters.contains(area.id)))
                _areaPreview(
                  context,
                  s,
                  number,
                  area,
                  value,
                  compact: compact,
                  full: false,
                  mode: !filtered ? _MarkMode.dots : mode,
                ),
        ],
        if (_editable(day, today))
          TextButton(
            key: compact ? null : const ValueKey('calendar-edit'),
            onPressed: () => edit(day),
            child: Text(s.editDay, style: TextStyle(color: palette.accent)),
          ),
      ],
    ),
    key: compact
        ? ValueKey('recent-${day.toIso8601String().split('T').first}')
        : const ValueKey('calendar-details'),
    onTap: open,
  );
}

String _answerSummary(Strings s, NumberFormat number, AreaAnswer answer) {
  final field = answer.field;
  final raw = answer.value;
  final display = switch (field.kind) {
    AreaFieldKind.number when answer.valid => number.format(
      num.parse(raw.replaceAll(',', '.')),
    ),
    AreaFieldKind.yesNo when answer.valid =>
      raw == 'yes' ? s.areaYes : s.areaNo,
    _ => raw,
  };
  return [
    fieldTitle(s, field),
    display,
    if (field.kind == AreaFieldKind.number) fieldUnit(s, field),
  ].where((part) => part.isNotEmpty).join(' ');
}

List<String> _areaDetails(
  Strings s,
  NumberFormat number,
  Area area,
  _AreaRecord value,
) => [
  if (value.imported case final imported?) ...[
    if (value.manual case final manual?) ...[
      if (area.id == 'sport')
        '${s.healthTotal} · ${_statsTime(s, number, area.id, value.duration!)}',
      '${s.healthManual} · ${_statsTime(s, number, area.id, manual)}',
    ],
    '${s.healthFrom} · ${_statsTime(s, number, area.id, imported)}',
  ] else if (value.duration case final duration?)
    _statsTime(s, number, area.id, duration),
  if (value.walk) s.walk,
  for (final answer in value.allAnswers) _answerSummary(s, number, answer),
];

Widget _areaPreview(
  BuildContext context,
  Strings s,
  NumberFormat number,
  Area area,
  _AreaRecord value, {
  required bool compact,
  required bool full,
  double top = 12,
  _MarkMode mode = _MarkMode.dots,
}) {
  final palette = context.palette;
  final color = areaColor(area.id, palette);
  final scale = value.scale == AreaScale.hearts
      ? value.scale
      : switch (mode) {
          _MarkMode.scores => AreaScale.points,
          _MarkMode.faces => AreaScale.faces,
          _MarkMode.dots || _MarkMode.hearts => value.scale,
        };
  final details = _areaDetails(s, number, area, value);
  return Padding(
    key: compact
        ? null
        : ValueKey('${full ? 'archive' : 'calendar'}-area-${area.id}'),
    padding: EdgeInsets.only(top: top),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AreaBadge(area.id, icon: area.icon),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 2,
                children: [
                  Text(
                    areaTitle(s, area),
                    style: palette.heading.copyWith(fontSize: 16),
                  ),
                  if (value.rating != null || !compact)
                    Text(
                      value.rating == null
                          ? s.calendarUnrated
                          : ratingLabel(
                              s,
                              scale,
                              value.rating!,
                              areaId: area.id,
                            ),
                      style: palette.sub.copyWith(
                        color: color,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                ],
              ),
              if (details.isNotEmpty)
                Text(
                  details.join(full ? '\n' : ' · '),
                  style: palette.sub.copyWith(color: color),
                  maxLines: compact ? 2 : null,
                  overflow: compact ? TextOverflow.ellipsis : null,
                ),
              if (value.note.trim().isNotEmpty)
                Text(
                  value.note,
                  style: palette.sub.copyWith(fontSize: 15),
                  maxLines: full ? null : 2,
                  overflow: full ? null : TextOverflow.ellipsis,
                ),
            ],
          ),
        ),
      ],
    ),
  );
}
