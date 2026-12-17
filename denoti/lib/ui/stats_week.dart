part of 'insights.dart';

typedef _WeekData = ({
  List<WeeklyGoal> goals,
  List<DateTime> matched,
  double? change,
});

_WeekData _readWeek(_RangeData data, DateTime monday, DateTime today) {
  final previous = _offset(monday, -7);
  final past = monday.isBefore(DayGoal.monday(today));
  final goals = data.store.weeklyGoals(
    monday,
    includeEnded: past,
    through: today,
  );
  final days = <DateTime>[];
  var difference = 0;
  if (data.entries.values.any((e) => e.mood != null)) {
    final last = past ? _offset(monday, -1) : _offset(today, -7);
    final ratings = data.store.readBetween(previous, last);
    // A missing rating in either week excludes that weekday from the delta.
    for (final entry in data.entries.entries) {
      final before = ratings[_offset(entry.key, -7)]?.mood;
      final now = entry.value.mood;
      if (before == null || now == null) continue;
      days.add(entry.key);
      difference += now - before;
    }
  }
  return (
    goals: goals,
    matched: days,
    change: days.isEmpty ? null : difference / days.length,
  );
}

class _WeekChart extends StatelessWidget {
  const _WeekChart({
    required this.days,
    required this.today,
    required this.entries,
    required this.week,
    required this.selected,
    required this.onDay,
  });

  final List<DateTime> days;
  final DateTime today;
  final DateTime? selected;
  final Map<DateTime, Entry> entries;
  final _WeekData week;
  final ValueChanged<DateTime> onDay;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final number = NumberFormat.decimalPattern(s.localeName);
    final date = DateFormat.yMMMMEEEEd(s.localeName);
    final change = week.change;
    final weekday = DateFormat.E(s.localeName);
    final decimal = NumberFormat('0.0', s.localeName);

    Widget bar(DateTime day) {
      final entry = entries[day];
      final future = day.isAfter(today);
      final description = entry == null ? s.noEntry : _mood(s, entry.mood);
      final current = day == (selected ?? today);
      return Semantics(
        label: future ? date.format(day) : '${date.format(day)} · $description',
        selected: current,
        button: entry != null,
        child: InkWell(
          key: ValueKey('stats-day-${day.toIso8601String().split('T').first}'),
          borderRadius: BorderRadius.circular(10),
          onTap: entry == null ? null : () => onDay(day),
          child: ExcludeSemantics(
            child: Column(
              children: [
                if (!future)
                  _MoodBar(
                    score: entry?.mood,
                    number: number,
                    hasEntry: entry != null,
                  ),
                const SizedBox(height: 8),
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
          const Divider(height: 26, color: Color(0xff303750)),
          Row(
            children: [
              Text(
                '${change > 0 ? "+" : ""}${decimal.format(change)}',
                key: const ValueKey('stats-change'),
                style: _heading.copyWith(
                  color: change > 0
                      ? _moodColors[5]
                      : change < 0
                      ? _moodColors[1]
                      : _accent,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '${s.statsChange} · ${week.matched.map(weekday.format).join(", ")}',
                  style: _sub.copyWith(fontSize: 13),
                ),
              ),
            ],
          ),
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
  });

  final int? score;
  final String? label;
  final bool compact, hasEntry;
  final NumberFormat number;

  @override
  Widget build(BuildContext context) {
    final value = score;
    final color = _moodColors[value ?? 0];
    return Column(
      children: [
        if (value == null && hasEntry)
          const Icon(Icons.edit_note_rounded, size: 17, color: _muted)
        else
          _fit(value == null ? '—' : number.format(value), color: color),
        const SizedBox(height: 5),
        Container(
          width: compact ? 17 : 22,
          height: value == null ? 3 : value * (compact ? 10.0 : 16.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                color.withValues(alpha: value == null ? .28 : 1),
                color.withValues(alpha: .36),
              ],
            ),
          ),
        ),
        if (label != null) ...[
          const SizedBox(height: 5),
          _fit(label!, color: _muted),
        ],
      ],
    );
  }
}

class _WeekInsight extends StatelessWidget {
  const _WeekInsight({required this.entries, required this.onDay});
  final Map<DateTime, Entry> entries;
  final ValueChanged<DateTime> onDay;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final best = entries.values.fold(
      0,
      (high, e) => (e.mood ?? 0) > high ? e.mood! : high,
    );
    final date = DateFormat.MMMEd(s.localeName);
    return _panel(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(s.statsInsight, style: _heading.copyWith(fontSize: 16)),
          const SizedBox(height: 6),
          Text(
            s.statsPeak(NumberFormat.decimalPattern(s.localeName).format(best)),
            style: _sub,
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            children: [
              for (final day in entries.keys)
                if (entries[day]?.mood == best)
                  ActionChip(
                    backgroundColor: const Color(0xff222942),
                    side: const BorderSide(color: Color(0xff394360)),
                    labelStyle: _sub.copyWith(fontWeight: FontWeight.w600),
                    avatar: FaceIcon(best, size: 20, color: _moodColors[best]),
                    label: Text(date.format(day)),
                    onPressed: () => onDay(day),
                  ),
            ],
          ),
        ],
      ),
    );
  }
}
