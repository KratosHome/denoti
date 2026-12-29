import 'package:intl/intl.dart' show DateFormat, NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../data/journal_store.dart';
import '../l10n/generated/strings.dart';
import 'app_theme.dart';
import 'journal_clock.dart';
import 'cycle_card.dart';

part 'cycle_calendar.dart';

TextStyle _caption(BuildContext context) =>
    TextStyle(color: context.palette.muted, fontSize: 14, height: 1.45);
const _title = TextStyle(fontSize: 16, fontWeight: FontWeight.w700);
RoundedRectangleBorder _shape(BuildContext context) => RoundedRectangleBorder(
  borderRadius: BorderRadius.circular(context.palette.radius),
  side: BorderSide(color: context.palette.border),
);
ButtonStyle _button(BuildContext context) => FilledButton.styleFrom(
  backgroundColor: context.palette.accent,
  foregroundColor: context.palette.onAccent,
  minimumSize: const Size.fromHeight(52),
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  textStyle: _title.copyWith(fontFamily: 'Manrope'),
);

Future<void> showPeriodHistory(
  BuildContext context,
  JournalStore store,
  VoidCallback onChanged, {
  DateTime? initialDay,
}) {
  try {
    if (!store.trackerSettings.cycle) return Future.value();
  } on Object {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(Strings.of(context).readError)));
    return Future.value();
  }
  FocusManager.instance.primaryFocus?.unfocus();
  return _sheet(
    context,
    Strings.of(context).periodHistory,
    _History(store, onChanged, initialDay),
  );
}

Future<void> _sheet(BuildContext context, String title, Widget child) =>
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 520),
      backgroundColor: context.palette.background,
      builder: (context) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton.filledTonal(
                    style: IconButton.styleFrom(
                      backgroundColor: context.palette.surface,
                      foregroundColor: context.palette.muted,
                    ),
                    tooltip: Strings.of(context).close,
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Flexible(child: child),
            ],
          ),
        ),
      ),
    );

class _History extends StatefulWidget {
  const _History(this.store, this.onChanged, this.initialDay);
  final DateTime? initialDay;
  final JournalStore store;
  final VoidCallback onChanged;

  @override
  State<_History> createState() => _HistoryState();
}

class _HistoryState extends State<_History> {
  final _today = DateUtils.dateOnly(JournalClock.now());
  late DateTime _month;
  Set<DateTime> _marks = {};
  Set<DateTime> _drafts = {};
  List<Period>? _periods;
  DateTime? _estimate;
  int? _usualLength;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialDay ?? _today;
    _month = DateTime(initial.year, initial.month);
    _load();
  }

  void _load() {
    try {
      final store = widget.store;
      final settings = store.trackerSettings;
      if (!settings.cycle) {
        _periods = null;
        return;
      }
      final periods = store.periods();
      _estimate = nextPeriod(periods, settings);
      if (_month.isAfter(_today) && _month.isAfter(_estimate ?? _today)) {
        _month = DateTime(_today.year, _today.month);
      }
      final last = DateTime(_month.year, _month.month + 1, 0);
      final saved = store.readTracking(_month, last);
      _marks = {
        for (final e in saved.entries)
          if (e.value.hasCycleData) e.key,
      };
      _drafts = {
        for (final e in store.readTrackingDrafts(_month, last).entries)
          if (e.value.copyWith(count: 0) !=
              (saved[e.key] ?? const TrackDay()).copyWith(count: 0))
            e.key,
      };
      _usualLength = settings.periodLength;
      _periods = periods;
    } on Object {
      _periods = null;
    }
  }

  void _changed() {
    if (!mounted) return;
    setState(_load);
    widget.onChanged();
  }

  void _move(DateTime month) {
    setState(() {
      _month = DateTime(month.year, month.month);
      _load();
    });
  }

  Future<void> _editDay(BuildContext context, DateTime date) async {
    final s = Strings.of(context);
    final TrackDay saved;
    final TrackDay initial;
    final store = widget.store;
    try {
      if (!store.trackerSettings.cycle || date.isAfter(_today)) return;
      saved = store.readTracking(date, date)[date] ?? const TrackDay();
      initial = store.readTrackingDrafts(date, date)[date] ?? saved;
    } on Object {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(s.readError)));
      return;
    }
    await _sheet(
      context,
      s.editCheckIn,
      _CycleDayEditor(
        store: store,
        date: date,
        initial: initial.copyWith(count: 0),
        saved: saved.copyWith(count: 0),
        onSaved: _changed,
      ),
    );
  }

  void _edit([Period? period]) {
    final s = Strings.of(context);
    _sheet(
      context,
      period == null ? s.addPeriod : s.editPeriod,
      _Editor(widget.store, period, _usualLength, _changed),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final periods = _periods;
    if (periods == null) {
      return ListView(
        shrinkWrap: true,
        children: [
          Text(s.readError),
          TextButton(onPressed: () => setState(_load), child: Text(s.retry)),
        ],
      );
    }
    final date = DateFormat.yMMMd(s.localeName);
    final numbers = NumberFormat.decimalPattern(s.localeName);
    final estimate = _estimate;
    final open = periods.isNotEmpty && periods.last.end == null;
    final showEstimate =
        estimate != null &&
        !estimate.isBefore(_today) &&
        !(open && estimate == _today);
    return ListView.separated(
      shrinkWrap: true,
      padding: const EdgeInsets.only(bottom: 20),
      itemCount: periods.length + 1,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        if (i == 0) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showEstimate) ...[
                Material(
                  color: context.palette.surface,
                  shape: _shape(context),
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    key: const ValueKey('cycle-forecast'),
                    title: Text(s.estimatedStart, style: _caption(context)),
                    subtitle: Text(
                      date.format(estimate),
                      style: _title.copyWith(
                        color: context.palette.accent,
                        fontSize: 20,
                      ),
                    ),
                    trailing: Icon(
                      Icons.calendar_month_outlined,
                      color: context.palette.accent,
                    ),
                    onTap: () => _move(estimate),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  s.estimateHint,
                  style: _caption(context).copyWith(fontSize: 12),
                ),
              ],
              if (open || !showEstimate)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    periods.isEmpty
                        ? s.noPeriods
                        : open
                        ? s.cycleOpen
                        : estimate == null
                        ? s.cycleNoEstimate
                        : s.cycleMissed,
                    style: _caption(context),
                  ),
                ),
              const SizedBox(height: 12),
              _CycleCalendar(
                month: _month,
                today: _today,
                periods: periods,
                marks: _marks,
                drafts: _drafts,
                estimate: showEstimate ? estimate : null,
                onMove: _move,
                onSelect: (date) => _editDay(context, date),
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                key: const ValueKey('period-add'),
                style: _button(context),
                onPressed: _edit,
                icon: const Icon(Icons.add_rounded),
                label: Text(s.addPeriod, textAlign: TextAlign.center),
              ),
              const SizedBox(height: 6),
              TextButton.icon(
                key: const ValueKey('cycle-checkins'),
                icon: const Icon(Icons.event_note_rounded),
                onPressed: () => _sheet(
                  context,
                  s.cycleDetails,
                  _CheckIns(
                    widget.store,
                    _month.isAfter(_today) ? _today : _month,
                    _editDay,
                  ),
                ),
                label: Text(s.cycleDetails, textAlign: TextAlign.center),
              ),
            ],
          );
        }
        final index = periods.length - i;
        final period = periods[index];
        final start = period.start;
        final end = period.end;
        final duration = dayDistance(start, end ?? _today) + 1;
        final cycleLength = index < periods.length - 1
            ? dayDistance(start, periods[index + 1].start)
            : null;
        final isoDay = start.toIso8601String().split('T').first;
        return Material(
          color: context.palette.surface,
          shape: _shape(context),
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            key: ValueKey('period-edit-$isoDay'),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 6,
            ),
            onTap: () => _edit(period),
            title: Text(
              '${date.format(start)} – ${end == null ? s.ongoing : date.format(end)}',
              style: _title.copyWith(
                color: end == null
                    ? context.palette.pink
                    : context.palette.text,
              ),
            ),
            subtitle: Text(
              [
                '${s.periodLength} · ${numbers.format(duration)} ${s.daysUnit}',
                if (cycleLength != null)
                  '${s.cycleLength} · ${numbers.format(cycleLength)} ${s.daysUnit}',
              ].join('\n'),
              style: _caption(context),
            ),
            trailing: Icon(
              Icons.edit_outlined,
              color: context.palette.accent,
              size: 20,
              semanticLabel: s.editPeriod,
            ),
          ),
        );
      },
    );
  }
}

class _CheckIns extends StatefulWidget {
  const _CheckIns(this.store, this.initial, this.onEdit);
  final DateTime initial;
  final Future<void> Function(BuildContext, DateTime) onEdit;
  final JournalStore store;

  @override
  State<_CheckIns> createState() => _CheckInsState();
}

class _CheckInsState extends State<_CheckIns> {
  final _today = JournalClock.now();
  late DateTime _month = DateTime(widget.initial.year, widget.initial.month);
  List<MapEntry<DateTime, TrackDay>>? _days;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load([int delta = 0]) {
    _month = DateTime(_month.year, _month.month + delta);
    final last = DateTime(_month.year, _month.month + 1, 0);
    try {
      final rows = widget.store.readTracking(_month, last);
      _days = rows.entries
          .where((e) => e.value.hasCycleData)
          .toList()
          .reversed
          .toList();
    } on Object {
      _days = null;
    }
  }

  Widget _details(
    Strings s,
    DateFormat date,
    MapEntry<DateTime, TrackDay> row,
  ) {
    final isoDay = row.key.toIso8601String().split('T').first;
    final entry = row.value;
    final flow = ['', s.lightFlow, s.mediumFlow, s.heavyFlow][entry.flow];
    final feeling = ['', s.mood2, s.mood3, s.mood4][entry.feeling];
    final symptoms = [
      if (entry.pain) s.pain,
      if (entry.tired) s.tired,
      if (entry.bloating) s.bloating,
    ];
    return Padding(
      key: ValueKey('cycle-checkin-$isoDay'),
      padding: const EdgeInsets.only(top: 10),
      child: Material(
        shape: _shape(context),
        color: context.palette.surface,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () async {
            await widget.onEdit(context, row.key);
            if (mounted) setState(_load);
          },
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        date.format(row.key),
                        style: _title.copyWith(color: context.palette.pink),
                      ),
                    ),
                    Icon(
                      Icons.edit_outlined,
                      color: context.palette.accent,
                      size: 18,
                      semanticLabel: s.editCheckIn,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                if (flow.isNotEmpty)
                  Text('${s.flow} · $flow', style: _caption(context)),
                if (feeling.isNotEmpty)
                  Text('${s.feeling} · $feeling', style: _caption(context)),
                if (symptoms.isNotEmpty)
                  Text(symptoms.join(' · '), style: _caption(context)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final days = _days;
    final date = DateFormat.MMMEd(s.localeName);
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.only(bottom: 20),
      children: [
        Row(
          children: [
            IconButton(
              key: const ValueKey('cycle-prev-month'),
              tooltip: s.previousMonth,
              icon: const Icon(Icons.chevron_left_rounded),
              onPressed: _month.isAfter(DateTime(1900))
                  ? () => setState(() => _load(-1))
                  : null,
            ),
            Expanded(
              child: Text(
                DateFormat.yMMMM(s.localeName).format(_month),
                textAlign: TextAlign.center,
                style: _title,
              ),
            ),
            IconButton(
              key: const ValueKey('cycle-next-month'),
              tooltip: s.nextMonth,
              icon: const Icon(Icons.chevron_right_rounded),
              onPressed: DateUtils.isSameMonth(_month, _today)
                  ? null
                  : () => setState(() => _load(1)),
            ),
          ],
        ),
        if (days == null) ...[
          Text(s.readError),
          TextButton(onPressed: () => setState(_load), child: Text(s.retry)),
        ] else if (days.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(
              s.monthEmpty,
              textAlign: TextAlign.center,
              style: _caption(context),
            ),
          )
        else
          for (final row in days) _details(s, date, row),
      ],
    );
  }
}

class _Editor extends StatefulWidget {
  const _Editor(this.store, this.period, this.usualLength, this.onChanged);
  final JournalStore store;
  final Period? period;
  final int? usualLength;
  final VoidCallback onChanged;

  @override
  State<_Editor> createState() => _EditorState();
}

class _EditorState extends State<_Editor> {
  late DateTime _start =
      widget.period?.start ?? DateUtils.dateOnly(JournalClock.now());
  late DateTime? _selectedEnd = widget.period?.end;
  late bool _ongoing = widget.period?.end == null;
  String? _error;

  DateTime get _end {
    if (_selectedEnd case final value?) return value;
    final today = DateUtils.dateOnly(JournalClock.now());
    final length = widget.usualLength ?? 1;
    final suggested = DateTime(
      _start.year,
      _start.month,
      _start.day + length - 1,
    );
    return suggested.isAfter(today) ? today : suggested;
  }

  Future<void> _pick(bool start) async {
    final s = Strings.of(context);
    final day = await showDatePicker(
      context: context,
      currentDate: JournalClock.now(),
      initialDate: start ? _start : _end,
      firstDate: start ? DateTime(1900) : _start,
      lastDate: JournalClock.now(),
      helpText: start ? s.startDate : s.endDate,
      cancelText: s.cancel,
      confirmText: s.done,
    );
    if (!mounted || day == null) return;
    setState(() {
      if (start) {
        _start = day;
        if (_selectedEnd?.isBefore(day) ?? false) _selectedEnd = null;
      } else {
        _selectedEnd = day;
      }
      _error = null;
    });
  }

  Future<void> _remove() async {
    final s = Strings.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(s.removePeriod),
        content: Text(s.removePeriodHint),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(s.cancel),
          ),
          TextButton(
            key: const ValueKey('period-remove-confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              s.removePeriod,
              style: TextStyle(color: context.palette.pink),
            ),
          ),
        ],
      ),
    );
    if (mounted && confirmed == true) _commit(remove: true);
  }

  void _commit({bool remove = false}) {
    final s = Strings.of(context);
    try {
      if (remove) {
        widget.store.removePeriod(widget.period!.start);
      } else {
        widget.store.putPeriod(
          Period(start: _start, end: _ongoing ? null : _end),
          replacing: widget.period?.start,
        );
      }
    } on ArgumentError {
      setState(() => _error = s.periodOverlap);
      return;
    } on Object {
      setState(() => _error = s.saveError);
      return;
    }
    widget.onChanged();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final date = DateFormat.yMMMd(s.localeName);
    Widget dateField(bool start) => ListTile(
      key: ValueKey(start ? 'period-start-date' : 'period-end-date'),
      onTap: () => _pick(start),
      title: Text(start ? s.startDate : s.endDate, style: _caption(context)),
      subtitle: Text(
        date.format(start ? _start : _end),
        style: _title.copyWith(color: context.palette.text),
      ),
      trailing: Icon(
        Icons.calendar_month_outlined,
        color: context.palette.accent,
      ),
    );
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.only(bottom: 20),
      children: [
        Material(
          shape: _shape(context),
          color: context.palette.surface,
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              dateField(true),
              Divider(height: 1, color: context.palette.border),
              SwitchListTile.adaptive(
                key: const ValueKey('period-ongoing'),
                title: Text(s.ongoing, style: _title),
                value: _ongoing,
                onChanged: (value) => setState(() {
                  _ongoing = value;
                  _error = null;
                }),
              ),
              if (!_ongoing) ...[
                Divider(height: 1, color: context.palette.border),
                dateField(false),
              ],
            ],
          ),
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Semantics(
              liveRegion: true,
              child: Text(
                _error!,
                style: TextStyle(color: context.palette.pink),
              ),
            ),
          ),
        const SizedBox(height: 18),
        FilledButton(
          key: const ValueKey('period-save'),
          style: _button(context),
          onPressed: _commit,
          child: Text(s.save),
        ),
        if (widget.period != null)
          TextButton.icon(
            key: const ValueKey('period-remove'),
            style: TextButton.styleFrom(foregroundColor: context.palette.pink),
            onPressed: _remove,
            icon: const Icon(Icons.delete_outline_rounded),
            label: Text(s.removePeriod),
          ),
      ],
    );
  }
}
