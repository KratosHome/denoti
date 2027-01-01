part of 'insights.dart';

Future<void> _openCounterStats(
  BuildContext context,
  JournalStore store,
  DateTime first,
  DateTime last,
  DateTime selected, {
  bool allTime = false,
}) => _statsSheet<void>(
  context,
  _CounterStats(store, first, last, selected, allTime),
);

class _CounterStats extends StatefulWidget {
  const _CounterStats(
    this.store,
    this.first,
    this.last,
    this.selected,
    this.allTime,
  );
  final bool allTime;
  final JournalStore store;
  final DateTime first, last, selected;

  @override
  State<_CounterStats> createState() => _CounterStatsState();
}

class _CounterStatsState extends State<_CounterStats>
    with WidgetsBindingObserver {
  late DateTime _first = widget.first;
  late DateTime _day =
      widget.selected.isBefore(widget.first) ||
          widget.selected.isAfter(widget.last)
      ? widget.last
      : widget.selected;
  Map<DateTime, int>? _counts;
  String _emoji = '';
  bool _blocked = false, _disabled = false;
  bool _active = true;
  final _with = <int>[], _without = <int>[];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    syncUpdates(widget.store).addListener(_sync);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    syncUpdates(widget.store).removeListener(_sync);
    super.dispose();
  }

  void _hide() {
    _first = widget.first;
    _counts = null;
    _emoji = '';
    _with.clear();
    _without.clear();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _blocked =
        context
            .dependOnInheritedWidgetOfExactType<ProtectionScope>()
            ?.notifier
            ?.blocked ==
        true;
    _read();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final active = state == AppLifecycleState.resumed;
    if (active == _active) return;
    _active = active;
    setState(_read);
  }

  void _sync() {
    setState(_read);
    if (_disabled && ModalRoute.of(context)?.isCurrent == true) {
      Navigator.pop(context);
    }
  }

  void _read() {
    _hide();
    if (!_active || _blocked) return;
    try {
      final store = widget.store;
      final settings = store.trackerSettings;
      _disabled = !settings.counter;
      if (_disabled) return;
      _emoji = settings.emoji;
      final counts = {
        for (final e
            in store
                .readTracking(
                  widget.allTime ? DateTime(1) : widget.first,
                  widget.last,
                )
                .entries)
          if (e.value.count > 0) e.key: e.value.count,
      };
      if (widget.allTime &&
          counts.isNotEmpty &&
          counts.keys.first.isBefore(_first)) {
        _first = counts.keys.first;
      }
      if (_day.isBefore(_first)) _day = _first;
      _counts = counts;
      if (dayDistance(_first, widget.last) < 7) {
        for (final e in store.readBetween(_first, widget.last).entries) {
          if (e.value.mood case final mood?) {
            (counts.containsKey(e.key) ? _with : _without).add(mood);
          }
        }
      }
    } on Object {
      _hide();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context), p = context.palette;
    if (_blocked || !_active) return const SizedBox.shrink();
    final counts = _counts;
    final number = NumberFormat.decimalPattern(s.localeName);
    final range = widget.allTime && counts == null
        ? s.statsAllTime
        : _dates(s, _first, widget.last);
    Widget metric(String id, String label, int value) => Expanded(
      child: Column(
        children: [
          Text(label, style: p.sub, textAlign: TextAlign.center),
          Text(
            number.format(value),
            key: ValueKey('stats-private-$id'),
            style: p.heading.copyWith(fontSize: 24, color: p.pink),
          ),
        ],
      ),
    );
    Widget average(String label, List<int> values) => Wrap(
      alignment: WrapAlignment.spaceBetween,
      spacing: 8,
      children: [
        Text(label, style: p.sub),
        Text(
          NumberFormat(
            '0.0',
            s.localeName,
          ).format(values.reduce((a, b) => a + b) / values.length),
          style: p.heading,
        ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(s.counterStats, style: p.pageTitle(22))),
            IconButton(
              key: const ValueKey('stats-private-close'),
              tooltip: s.close,
              onPressed: () => Navigator.pop(context),
              icon: Icon(Icons.close_rounded, color: p.muted),
            ),
          ],
        ),
        Text(range, style: p.sub),
        const SizedBox(height: 16),
        if (_disabled)
          Text(s.privateRestore, style: p.sub)
        else if (counts == null) ...[
          Text(s.readError, style: p.sub, textAlign: TextAlign.center),
          TextButton(onPressed: _sync, child: Text(s.retry)),
        ] else ...[
          JournalCard(
            child: Row(
              children: [
                Text(_emoji, style: const TextStyle(fontSize: 25)),
                metric(
                  'total',
                  s.totalCount,
                  counts.values.fold<int>(0, (a, b) => a + b),
                ),
                metric('active', s.activeDays, counts.length),
              ],
            ),
          ),
          if (counts.isEmpty)
            Text(s.noEvents, style: p.sub, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          _calendar(s, number, counts),
          const SizedBox(height: 12),
          JournalCard(
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 12,
              children: [
                Text(
                  _dateLabel(
                    DateFormat.MMMMEEEEd(s.localeName).format(_day),
                    s,
                  ),
                  style: p.heading.copyWith(fontSize: 16),
                ),
                Text(
                  counts.containsKey(_day)
                      ? '$_emoji  ${number.format(counts[_day])}'
                      : s.privateNoData,
                  key: const ValueKey('stats-private-selected'),
                  style: p.sub.copyWith(
                    color: p.pink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          if (_with.isNotEmpty && _without.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(s.averageMood, style: p.heading),
            average(s.withEvents, _with),
            average(s.withoutEvents, _without),
          ],
        ],
      ],
    );
  }

  Widget _calendar(Strings s, NumberFormat number, Map<DateTime, int> counts) {
    final p = context.palette;
    final month = DateTime(_day.year, _day.month);
    final end = DateTime(month.year, month.month + 1, 0);
    final short = dayDistance(_first, widget.last) < 7;
    final from = short || month.isBefore(_first) ? _first : month;
    final to = short || end.isAfter(widget.last) ? widget.last : end;
    final start = _offset(from, 1 - from.weekday);
    final weekday = DateFormat.E(s.localeName);
    final date = DateFormat.yMMMMd(s.localeName);
    Widget cell(DateTime day) {
      if (day.isBefore(from) || day.isAfter(to)) return const SizedBox.shrink();
      final count = counts[day];
      return Semantics(
        selected: day == _day,
        button: true,
        excludeSemantics: true,
        label:
            '${date.format(day)}, ${count == null ? s.privateNoData : number.format(count)}',
        onTap: () => setState(() => _day = day),
        child: InkWell(
          key: ValueKey(
            'stats-private-day-${day.toIso8601String().split('T').first}',
          ),
          onTap: () => setState(() => _day = day),
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.symmetric(vertical: 4),
            decoration: BoxDecoration(
              color: day == _day ? p.softAccent : null,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  number.format(day.day),
                  style: p.sub.copyWith(
                    color: p.text,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (count != null)
                  Wrap(
                    alignment: WrapAlignment.center,
                    children: [
                      Text(_emoji, style: const TextStyle(fontSize: 13)),
                      Text(
                        number.format(count),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: p.pink,
                        ),
                      ),
                    ],
                  )
                else
                  const SizedBox(height: 19),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        if (!short)
          Row(
            children: [
              IconButton(
                key: const ValueKey('stats-private-prev'),
                tooltip: s.previousMonth,
                onPressed: month.isAfter(_first)
                    ? () => setState(() => _day = _offset(month, -1))
                    : null,
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              Expanded(
                child: Text(
                  _dateLabel(DateFormat.yMMMM(s.localeName).format(_day), s),
                  textAlign: TextAlign.center,
                  style: p.heading,
                ),
              ),
              IconButton(
                key: const ValueKey('stats-private-next'),
                tooltip: s.nextMonth,
                onPressed: end.isBefore(widget.last)
                    ? () => setState(() => _day = _offset(end, 1))
                    : null,
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
        Table(
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          children: [
            TableRow(
              children: [
                for (var i = 0; i < 7; i++)
                  Text(
                    weekday.format(_offset(start, i)),
                    style: p.sub,
                    textAlign: TextAlign.center,
                  ),
              ],
            ),
            for (var row = 0; row <= dayDistance(start, to); row += 7)
              TableRow(
                children: [
                  for (var i = 0; i < 7; i++) cell(_offset(start, row + i)),
                ],
              ),
          ],
        ),
      ],
    );
  }
}
