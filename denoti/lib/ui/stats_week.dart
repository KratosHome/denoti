part of 'insights.dart';

typedef _WeekData = ({List<WeeklyGoal> goals, _WeekChange? change});
typedef _WeekChange = ({double value, List<DateTime> days});

_WeekChange? _compareWeeks(
  Map<DateTime, int> ratings,
  int? Function(DateTime) previous,
) {
  final days = <DateTime>[];
  var difference = 0;
  for (final entry in ratings.entries) {
    final before = previous(_offset(entry.key, -7));
    if (before == null) continue;
    days.add(entry.key);
    difference += entry.value - before;
  }
  return days.isEmpty ? null : (value: difference / days.length, days: days);
}

_WeekData _readWeek(_RangeData data, DateTime monday, DateTime today) {
  final past = monday.isBefore(DayGoal.monday(today));
  final goals = data.store.weeklyGoals(
    monday,
    includeEnded: past,
    through: today,
  );
  final ratings = {
    for (final day in data.entries.entries) day.key: ?day.value.mood,
  };
  if (ratings.isEmpty) return (goals: goals, change: null);
  final before = data.store.readBetween(
    _offset(monday, -7),
    past ? _offset(monday, -1) : _offset(today, -7),
  );
  return (
    goals: goals,
    change: _compareWeeks(ratings, (day) => before[day]?.mood),
  );
}

String _signed(Strings s, double value) =>
    '${value > 0 ? "+" : ""}${NumberFormat("0.0", s.localeName).format(value)}';

Widget _changeRow(
  BuildContext context,
  Strings s,
  _WeekChange change,
  String key,
) {
  final palette = context.palette;
  final weekday = DateFormat.E(s.localeName);
  return Row(
    children: [
      Text(
        _signed(s, change.value),
        key: ValueKey(key),
        style: palette.heading.copyWith(
          color: change.value > 0
              ? palette.mood(5)
              : change.value < 0
              ? palette.mood(1)
              : palette.accent,
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Text(
          '${s.statsChange} · ${change.days.map(weekday.format).join(", ")}',
          style: palette.sub.copyWith(fontSize: 13),
        ),
      ),
    ],
  );
}

class _WeekChart extends StatelessWidget {
  const _WeekChart({
    required this.days,
    required this.today,
    required this.data,
    required this.week,
    required this.selected,
    required this.onDay,
  });

  final List<DateTime> days;
  final DateTime today;
  final DateTime? selected;
  final _RangeData data;
  final _WeekData week;
  final ValueChanged<DateTime> onDay;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final number = NumberFormat.decimalPattern(s.localeName);
    final date = DateFormat.yMMMMEEEEd(s.localeName);
    final change = week.change;

    Widget bar(DateTime day) {
      final entry = data.entries[day];
      final hasDay = data.hasDay(day);
      final future = day.isAfter(today);
      final description = !hasDay ? s.noEntry : _mood(s, entry?.mood);
      final current = day == (selected ?? today);
      return Semantics(
        label: future ? date.format(day) : '${date.format(day)} · $description',
        selected: current,
        button: hasDay,
        child: InkWell(
          key: ValueKey('stats-day-${day.toIso8601String().split('T').first}'),
          borderRadius: BorderRadius.circular(10),
          onTap: hasDay ? () => onDay(day) : null,
          child: ExcludeSemantics(
            child: Column(
              children: [
                _MoodBar(
                  score: entry?.mood,
                  number: number,
                  hasEntry: hasDay,
                  highlighted: current,
                ),
                const SizedBox(height: 5),
                _ArchiveDate(day: day, selected: current, future: future),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [for (final day in days) Expanded(child: bar(day))],
        ),
        if (change != null) ...[
          Divider(height: 26, color: context.palette.border),
          _changeRow(context, s, change, 'stats-change'),
        ],
      ],
    );
  }
}

class _MoodBar extends StatelessWidget {
  const _MoodBar({
    required this.score,
    required this.number,
    this.label,
    this.compact = false,
    this.hasEntry = false,
    this.highlighted = false,
  });

  final int? score;
  final String? label;
  final bool compact, hasEntry, highlighted;
  final NumberFormat number;

  @override
  Widget build(BuildContext context) {
    final value = score;
    final p = context.palette;
    final radius = switch (p) {
      AppTheme.porcelain || AppTheme.afterglow => 5.0,
      _ => 11.0,
    };
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: compact ? 0 : 104),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (value != null) ...[
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                number.format(value),
                style: TextStyle(
                  color: highlighted ? p.accent : p.muted,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 2),
          ] else if (hasEntry) ...[
            Icon(Icons.edit_note_rounded, size: 17, color: p.muted),
            const SizedBox(height: 2),
          ],
          Container(
            width: value == null
                ? 16
                : compact
                ? 17
                : 22,
            height: value == null ? 3 : value * (compact ? 10.0 : 17.0),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              color: value == null
                  ? p.border
                  : highlighted
                  ? p.accent
                  : p.accent.withValues(alpha: .55),
            ),
          ),
          if (label != null) ...[
            const SizedBox(height: 5),
            _fit(context, label!, color: p.muted),
          ],
        ],
      ),
    );
  }
}
