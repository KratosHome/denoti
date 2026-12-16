import 'package:intl/intl.dart' show DateFormat, NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../data/journal_store.dart';
import '../l10n/generated/strings.dart';

const _accent = Color(0xffc2b0ff);
const _pink = Color(0xffff93b2);
const _muted = Color(0xffb7bfd9);
const _caption = TextStyle(color: _muted, fontSize: 14, height: 1.45);
const _title = TextStyle(fontSize: 16, fontWeight: FontWeight.w700);
const _tile = Color(0xff1a2036);
const _shape = RoundedRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(16)),
  side: BorderSide(color: Color(0xff303854)),
);
final _button = FilledButton.styleFrom(
  backgroundColor: _accent,
  foregroundColor: const Color(0xff211a3f),
  minimumSize: const Size.fromHeight(52),
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  textStyle: _title.copyWith(fontFamily: 'Manrope'),
);

Future<void> showPeriodHistory(
  BuildContext context,
  JournalStore store,
  VoidCallback onChanged,
) {
  FocusManager.instance.primaryFocus?.unfocus();
  return _sheet(
    context,
    Strings.of(context).periodHistory,
    _History(store, onChanged),
  );
}

Future<void> _sheet(BuildContext context, String title, Widget child) =>
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 520),
      backgroundColor: const Color(0xff101528),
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
                      backgroundColor: _tile,
                      foregroundColor: _muted,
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
  const _History(this.store, this.onChanged);
  final JournalStore store;
  final VoidCallback onChanged;

  @override
  State<_History> createState() => _HistoryState();
}

class _HistoryState extends State<_History> {
  List<Period>? _periods;
  DateTime? _estimate;
  int? _usualLength;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    try {
      final store = widget.store;
      final periods = store.periods();
      final settings = store.trackerSettings;
      _estimate = nextPeriod(periods, settings);
      _usualLength = settings.periodLength;
      _periods = periods;
    } on Object {
      _periods = null;
    }
  }

  void _edit([Period? period]) {
    final s = Strings.of(context);
    _sheet(
      context,
      period == null ? s.addPeriod : s.editPeriod,
      _Editor(widget.store, period, _usualLength, () {
        if (!mounted) return;
        setState(_load);
        widget.onChanged();
      }),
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
    final today = DateUtils.dateOnly(DateTime.now());
    final estimate = _estimate;
    final showEstimate =
        estimate != null &&
        periods.isNotEmpty &&
        !estimate.isBefore(today) &&
        estimate.isAfter(periods.last.end ?? periods.last.start);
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
                Text(s.estimatedStart, style: _caption),
                Text(
                  date.format(estimate),
                  style: _title.copyWith(color: _pink, fontSize: 21),
                ),
                const SizedBox(height: 4),
                Text(s.estimateHint, style: _caption),
                const SizedBox(height: 16),
              ],
              if (periods.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(s.noPeriods, style: _caption),
                ),
              FilledButton.icon(
                key: const ValueKey('period-add'),
                style: _button,
                onPressed: _edit,
                icon: const Icon(Icons.add_rounded),
                label: Text(s.addPeriod, textAlign: TextAlign.center),
              ),
              const SizedBox(height: 6),
              TextButton.icon(
                key: const ValueKey('cycle-checkins'),
                icon: const Icon(Icons.event_note_rounded),
                onPressed: () =>
                    _sheet(context, s.cycleDetails, _CheckIns(widget.store)),
                label: Text(s.cycleDetails, textAlign: TextAlign.center),
              ),
            ],
          );
        }
        final index = periods.length - i;
        final period = periods[index];
        final start = period.start;
        final end = period.end;
        final duration = dayDistance(start, end ?? today) + 1;
        final cycleLength = index < periods.length - 1
            ? dayDistance(start, periods[index + 1].start)
            : null;
        final isoDay = start.toIso8601String().split('T').first;
        return Material(
          color: _tile,
          shape: _shape,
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
              style: _title.copyWith(color: end == null ? _pink : Colors.white),
            ),
            subtitle: Text(
              [
                '${s.periodLength} · ${numbers.format(duration)} ${s.daysUnit}',
                if (cycleLength != null)
                  '${s.cycleLength} · ${numbers.format(cycleLength)} ${s.daysUnit}',
              ].join('\n'),
              style: _caption,
            ),
            trailing: Icon(
              Icons.edit_outlined,
              color: _accent,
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
  const _CheckIns(this.store);
  final JournalStore store;

  @override
  State<_CheckIns> createState() => _CheckInsState();
}

class _CheckInsState extends State<_CheckIns> {
  final _today = DateTime.now();
  late DateTime _month = DateTime(_today.year, _today.month);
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
        shape: _shape,
        color: _tile,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(date.format(row.key), style: _title.copyWith(color: _pink)),
              const SizedBox(height: 6),
              if (flow.isNotEmpty) Text('${s.flow} · $flow', style: _caption),
              if (feeling.isNotEmpty)
                Text('${s.feeling} · $feeling', style: _caption),
              if (symptoms.isNotEmpty)
                Text(symptoms.join(' · '), style: _caption),
            ],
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
              style: _caption,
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
      widget.period?.start ?? DateUtils.dateOnly(DateTime.now());
  late DateTime? _selectedEnd = widget.period?.end;
  late bool _ongoing = widget.period?.end == null;
  String? _error;

  DateTime get _end {
    if (_selectedEnd case final value?) return value;
    final today = DateUtils.dateOnly(DateTime.now());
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
      initialDate: start ? _start : _end,
      firstDate: start ? DateTime(1900) : _start,
      lastDate: DateTime.now(),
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
            child: Text(s.removePeriod, style: const TextStyle(color: _pink)),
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
      title: Text(start ? s.startDate : s.endDate, style: _caption),
      subtitle: Text(
        date.format(start ? _start : _end),
        style: _title.copyWith(color: Colors.white),
      ),
      trailing: const Icon(Icons.calendar_month_outlined, color: _accent),
    );
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.only(bottom: 20),
      children: [
        Material(
          shape: _shape,
          color: _tile,
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              dateField(true),
              const Divider(height: 1, color: Color(0xff303854)),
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
                const Divider(height: 1, color: Color(0xff303854)),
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
              child: Text(_error!, style: const TextStyle(color: _pink)),
            ),
          ),
        const SizedBox(height: 18),
        FilledButton(
          key: const ValueKey('period-save'),
          style: _button,
          onPressed: _commit,
          child: Text(s.save),
        ),
        if (widget.period != null)
          TextButton.icon(
            key: const ValueKey('period-remove'),
            style: TextButton.styleFrom(foregroundColor: _pink),
            onPressed: _remove,
            icon: const Icon(Icons.delete_outline_rounded),
            label: Text(s.removePeriod),
          ),
      ],
    );
  }
}
