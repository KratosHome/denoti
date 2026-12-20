part of 'insights.dart';

class _MonthOverview extends StatelessWidget {
  const _MonthOverview({
    required this.first,
    required this.today,
    required this.data,
    required this.onDay,
    required this.onEntries,
  });

  final DateTime first, today;
  final _RangeData data;
  final ValueChanged<DateTime> onDay;
  final VoidCallback onEntries;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final s = Strings.of(context);
    final number = NumberFormat.decimalPattern(s.localeName);
    final weekday = DateFormat.E(s.localeName);
    final date = DateFormat.yMMMMEEEEd(s.localeName);
    final leading = first.weekday - DateTime.monday;
    final last = DateTime(first.year, first.month + 1, 0);
    final elapsed = last.isAfter(today) ? today.day : last.day;
    final scores = List.filled(6, 0);
    var rated = 0;
    for (final entry in data.entries.values) {
      if (entry.mood case final mood?) {
        scores[mood]++;
        rated++;
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _panel(
          context,
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                s.statsRatedOf(number.format(rated), number.format(elapsed)),
                style: palette.heading.copyWith(fontSize: 16),
              ),
              const SizedBox(height: 12),
              Table(
                children: [
                  TableRow(
                    children: [
                      for (var i = 0; i < 7; i++)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: _fit(
                            context,
                            weekday.format(_offset(first, i - leading)),
                            color: i >= 5 ? palette.accent : palette.muted,
                          ),
                        ),
                    ],
                  ),
                  for (var row = -leading; row < last.day; row += 7)
                    TableRow(
                      children: [
                        for (var i = row; i < row + 7; i++)
                          if (i < 0 || i >= last.day)
                            const SizedBox.shrink()
                          else
                            _cell(context, _offset(first, i), s, date, number),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                runSpacing: 6,
                spacing: 16,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(number.format(1), style: palette.sub),
                      for (var score = 1; score <= 5; score++)
                        _swatch(context, palette.mood(score)),
                      Text(number.format(5), style: palette.sub),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _swatch(context, null),
                      Flexible(
                        child: Text(s.calendarUnrated, style: palette.sub),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _panel(
          context,
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(s.calendarScores, style: palette.heading),
                  ),
                  if (rated > 0) Text(s.repeatDays, style: palette.sub),
                ],
              ),
              if (rated > 0) ...[
                const SizedBox(height: 8),
                for (var score = 1; score <= 5; score++)
                  _score(context, s, number, score, scores[score], rated),
                const SizedBox(height: 8),
                Text(
                  s.statsHighDays(
                    number.format(scores[4] + scores[5]),
                    number.format(rated),
                  ),
                  style: palette.sub,
                ),
              ] else ...[
                const SizedBox(height: 6),
                Text(s.noMood, style: palette.sub),
              ],
              const SizedBox(height: 12),
              FilledButton.icon(
                key: const ValueKey('stats-month-entries'),
                onPressed: onEntries,
                icon: const Icon(Icons.calendar_month_outlined, size: 20),
                label: Text(s.statsViewEntries, textAlign: TextAlign.center),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _cell(
    BuildContext context,
    DateTime day,
    Strings s,
    DateFormat date,
    NumberFormat number,
  ) {
    final palette = context.palette;
    final future = day.isAfter(today);
    final entry = data.entries[day];
    final mood = entry?.mood;
    final color = mood == null ? null : palette.mood(mood);
    final iso = day.toIso8601String().split('T').first;
    final radius = BorderRadius.circular(10);
    return Semantics(
      label: date.format(day),
      value: future
          ? null
          : entry == null
          ? s.noEntry
          : mood == null
          ? s.calendarUnrated
          : '${_mood(s, mood)} · ${number.format(mood)}',
      button: entry != null,
      child: InkWell(
        key: ValueKey('stats-month-$iso'),
        onTap: entry == null ? null : () => onDay(day),
        borderRadius: radius,
        child: ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsets.all(2),
            child: Ink(
              height: 38,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                borderRadius: radius,
                color: future ? null : color ?? palette.raised,
                border: entry != null && mood == null
                    ? Border.all(color: palette.muted)
                    : null,
              ),
              child: _fit(
                context,
                number.format(day.day),
                color: future
                    ? palette.faint
                    : color == null
                    ? palette.muted
                    : palette.onAccent,
                size: 15,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _swatch(BuildContext context, Color? color) => Container(
    width: 13,
    height: 13,
    margin: const EdgeInsets.symmetric(horizontal: 3),
    decoration: BoxDecoration(
      color: color ?? context.palette.raised,
      borderRadius: BorderRadius.circular(4),
      border: color == null ? Border.all(color: context.palette.muted) : null,
    ),
  );

  Widget _score(
    BuildContext context,
    Strings s,
    NumberFormat number,
    int score,
    int count,
    int rated,
  ) {
    final color = context.palette.mood(score);
    final label = number.format(count);
    return Semantics(
      key: ValueKey('stats-month-score-$score'),
      label: '${_mood(s, score)} · ${number.format(score)}',
      value: '${s.repeatDays} · $label',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            SizedBox(
              width: 26,
              child: _fit(
                context,
                number.format(score),
                color: color,
                size: 15,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: LinearProgressIndicator(
                value: count / rated,
                minHeight: 8,
                stopIndicatorRadius: 0,
                color: color,
                borderRadius: BorderRadius.circular(6),
                backgroundColor: context.palette.border,
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(width: 32, child: _fit(context, label, size: 15)),
          ],
        ),
      ),
    );
  }
}
