part of 'insights.dart';

Future<DateTime?> _showArchiveWeek(
  BuildContext context,
  JournalStore store,
  DateTime selected,
  DateTime today,
  _StatsHealth? health,
) => Navigator.push<DateTime>(
  context,
  MaterialPageRoute(
    builder: (_) => _ArchiveWeek(
      store: store,
      selected: selected,
      today: today,
      health: health,
    ),
  ),
);

class _ArchiveWeek extends StatefulWidget {
  const _ArchiveWeek({
    required this.store,
    required this.selected,
    required this.today,
    required this.health,
  });

  final JournalStore store;
  final _StatsHealth? health;
  final DateTime selected;
  final DateTime today;

  @override
  State<_ArchiveWeek> createState() => _ArchiveWeekState();
}

class _ArchiveWeekState extends State<_ArchiveWeek> {
  late final DateTime _monday = DayGoal.monday(widget.selected);
  _RangeData? _data;
  _WeekData? _week;

  @override
  void initState() {
    super.initState();
    widget.store.noteSourcesRevision.addListener(_sourceChanged);
    syncUpdates(widget.store).addListener(_sourceChanged);
    _read();
  }

  @override
  void dispose() {
    widget.store.noteSourcesRevision.removeListener(_sourceChanged);
    syncUpdates(widget.store).removeListener(_sourceChanged);
    super.dispose();
  }

  void _sourceChanged() => setState(_read);

  void _read() {
    final sunday = _offset(_monday, 6);
    final last = sunday.isAfter(widget.today) ? widget.today : sunday;
    try {
      final data = _readRange(
        widget.store,
        _monday,
        last,
        health: widget.health,
      );
      _week = _readWeek(data, _monday, widget.today);
      _data = data;
    } on Object {
      _data = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final data = _data;
    return Scaffold(
      key: const ValueKey('archive-week-page'),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 4, 16, 12),
                  child: Row(
                    children: [
                      BackButton(
                        key: ValueKey('archive-week-back'),
                        color: context.palette.accent,
                      ),
                      Expanded(
                        child: Text(
                          s.archiveWeek,
                          style: context.palette.heading.copyWith(fontSize: 23),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                    child: data == null
                        ? _panel(
                            context,
                            Column(
                              children: [
                                Text(s.readError, style: context.palette.sub),
                                TextButton(
                                  onPressed: () => setState(_read),
                                  child: Text(s.retry),
                                ),
                              ],
                            ),
                          )
                        : data.live(
                            (context) => _Overview(
                              data: data,
                              first: _monday,
                              today: widget.today,
                              period: _Period.week,
                              archiveDate: widget.selected,
                              week: _week,
                              onEdit: (day) => Navigator.pop(context, day),
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String _archiveRange(Strings s, DateTime monday, DateTime sunday) {
  final withYear = DateFormat.yMMMd(s.localeName);
  final start = monday.year == sunday.year
      ? DateFormat.MMMd(s.localeName)
      : withYear;
  return '${start.format(monday)} – ${withYear.format(sunday)}';
}

class _ArchiveDate extends StatelessWidget {
  const _ArchiveDate({
    required this.day,
    required this.selected,
    required this.future,
  });

  final DateTime day;
  final bool selected;
  final bool future;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final locale = Strings.of(context).localeName;
    final color = future ? palette.faint : palette.muted;
    return Semantics(
      key: selected ? const ValueKey('archive-week-selected') : null,
      label: DateFormat.yMMMMEEEEd(locale).format(day),
      selected: selected,
      excludeSemantics: true,
      child: Column(
        children: [
          _fit(
            context,
            DateFormat.E(locale).format(day),
            size: 12,
            color: selected ? palette.accent : color,
          ),
          const SizedBox(height: 4),
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: selected ? palette.accent : null,
              shape: BoxShape.circle,
            ),
            padding: const EdgeInsets.all(3),
            child: _fit(
              context,
              NumberFormat.decimalPattern(locale).format(day.day),
              size: 14,
              color: selected ? palette.onAccent : color,
            ),
          ),
        ],
      ),
    );
  }
}
