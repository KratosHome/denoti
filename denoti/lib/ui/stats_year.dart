part of 'insights.dart';

class _YearMonth {
  _YearMonth(this.start);

  final DateTime start;
  int entries = 0, ratings = 0, total = 0;

  double? get mean => ratings == 0 ? null : total / ratings;
}

class _YearOverview extends StatelessWidget {
  const _YearOverview({
    required this.first,
    required this.today,
    required this.data,
    required this.onMonth,
  });

  final DateTime first, today;
  final _RangeData data;
  final ValueChanged<DateTime> onMonth;

  ({List<_YearMonth> months, int longest, int unrated, _YearMonth? winner})
  _summary() {
    final months = [
      for (var m = 1; m <= 12; m++) _YearMonth(DateTime(first.year, m)),
    ];
    var streak = 0, longest = 0, unrated = 0;
    // Advance by calendar days, including leap day and daylight saving changes.
    for (
      var day = first;
      day.year == first.year && !day.isAfter(today);
      day = _offset(day, 1)
    ) {
      final entry = data.entries[day];
      if (entry == null) {
        // A local measurement opens its month but never advances a diary streak.
        if (data.hasDay(day)) months[day.month - 1].entries++;
        streak = 0;
        continue;
      }
      streak++;
      if (streak > longest) longest = streak;
      final month = months[day.month - 1];
      month.entries++;
      if (entry.mood case final mood?) {
        month.ratings++;
        month.total += mood;
      } else {
        unrated++;
      }
    }

    _YearMonth? best;
    for (final month in months) {
      final mean = month.mean;
      if (mean == null) continue;
      // Compare before rounding. Prefer more ratings, then the earlier month.
      if (best == null ||
          mean > best.mean! ||
          (mean == best.mean && month.ratings > best.ratings)) {
        best = month;
      }
    }
    return (months: months, longest: longest, unrated: unrated, winner: best);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final s = Strings.of(context);
    final number = NumberFormat.decimalPattern(s.localeName);
    final decimal = NumberFormat('0.0', s.localeName);
    final short = DateFormat.LLL(s.localeName);
    final full = DateFormat.LLLL(s.localeName);
    final (:months, :longest, :unrated, :winner) = _summary();
    final bestLabel = winner == null
        ? '—'
        : '${_dateLabel(full.format(winner.start), s)} · ${decimal.format(winner.mean!)}';

    return _panel(
      context,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, box) {
              final split =
                  box.maxWidth <
                  26 * MediaQuery.textScalerOf(context).scale(12);
              final columns = split ? 6 : 12;
              return Table(
                children: [
                  for (var row = 0; row < 12; row += columns)
                    TableRow(
                      children: [
                        for (var i = row; i < row + columns; i++)
                          _monthBar(
                            context,
                            months[i],
                            height: split ? 72 : 108,
                            best: months[i] == winner,
                            name: _dateLabel(full.format(months[i].start), s),
                            label: _dateLabel(
                              short
                                  .format(months[i].start)
                                  .replaceFirst(RegExp(r'\.$'), ''),
                              s,
                            ),
                            summary: switch (months[i].mean) {
                              final mean? =>
                                '${s.averageMood} ${decimal.format(mean)} · ${s.statsRatings} ${number.format(months[i].ratings)}',
                              null =>
                                months[i].entries == 0
                                    ? s.monthEmpty
                                    : s.noMood,
                            },
                          ),
                      ],
                    ),
                ],
              );
            },
          ),
          Divider(color: palette.border, height: 28),
          _detail(
            context,
            Icons.local_fire_department_outlined,
            palette.mood(3),
            s.statsStreak,
            number.format(longest),
            'stats-year-streak',
          ),
          Divider(color: palette.border, height: 24),
          _detail(
            context,
            Icons.edit_note_rounded,
            palette.mood(4),
            s.statsUnrated,
            number.format(unrated),
            'stats-year-unrated',
          ),
          Divider(color: palette.border, height: 24),
          _detail(
            context,
            Icons.trending_up_rounded,
            palette.mood(5),
            s.statsBestMonth,
            bestLabel,
            'stats-year-best',
            subtitle: winner == null
                ? null
                : '${s.statsRatings} · ${number.format(winner.ratings)}',
          ),
        ],
      ),
    );
  }

  Widget _monthBar(
    BuildContext context,
    _YearMonth month, {
    required double height,
    required bool best,
    required String name,
    required String label,
    required String summary,
  }) {
    final palette = context.palette;
    final future = month.start.isAfter(today);
    final mean = month.mean;
    final color = best ? palette.mood(5) : palette.mood(4);
    final hint = future ? name : '$name · $summary';
    return Tooltip(
      message: hint,
      child: InkWell(
        key: ValueKey('stats-year-${month.start.month}'),
        onTap: future ? null : () => onMonth(month.start),
        borderRadius: BorderRadius.circular(8),
        child: ExcludeSemantics(
          child: Column(
            children: [
              Container(
                height: height,
                margin: const EdgeInsets.only(top: 8),
                width: 17,
                alignment: Alignment.bottomCenter,
                decoration: BoxDecoration(
                  color: future ? palette.field : palette.raised,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: mean != null
                    ? FractionallySizedBox(
                        heightFactor: mean / 5,
                        widthFactor: 1,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [color, color.withValues(alpha: .46)],
                            ),
                          ),
                        ),
                      )
                    : month.entries > 0
                    ? Icon(
                        Icons.edit_note_rounded,
                        size: 16,
                        color: palette.accent,
                      )
                    : null,
              ),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: _fit(
                  context,
                  label,
                  size: 12,
                  color: future
                      ? palette.faint
                      : best
                      ? color
                      : palette.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detail(
    BuildContext context,
    IconData icon,
    Color color,
    String label,
    String value,
    String key, {
    String? subtitle,
  }) => Row(
    children: [
      Icon(icon, color: color, size: 21),
      const SizedBox(width: 10),
      Expanded(
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            Text(label, style: context.palette.sub),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  value,
                  key: ValueKey(key),
                  style: context.palette.heading.copyWith(fontSize: 16),
                ),
                if (subtitle != null)
                  Text(
                    subtitle,
                    style: context.palette.sub.copyWith(fontSize: 13),
                  ),
              ],
            ),
          ],
        ),
      ),
    ],
  );
}
