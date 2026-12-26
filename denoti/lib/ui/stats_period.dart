part of 'insights.dart';

class _PeriodNavigator extends StatelessWidget {
  const _PeriodNavigator({
    required this.period,
    required this.first,
    required this.today,
    required this.onDate,
  });

  final _Period period;
  final DateTime first, today;
  final ValueChanged<DateTime> onDate;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final s = Strings.of(context);
    final last = period.end(first);
    final past = last.isBefore(today);
    final previous = period.shift(first, -1);
    final title = period.range(s, first);
    final arrow = IconButton.styleFrom(
      foregroundColor: palette.accent,
      disabledForegroundColor: palette.muted.withValues(alpha: .53),
      minimumSize: Size.square(
        Theme.of(context).platform == TargetPlatform.android ? 48 : 44,
      ),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
    return Column(
      children: [
        Row(
          children: [
            IconButton(
              key: const ValueKey('stats-previous'),
              tooltip: s.statsPrevious,
              icon: const Icon(Icons.chevron_left_rounded),
              style: arrow,
              onPressed: previous.year < 1 ? null : () => onDate(previous),
            ),
            Expanded(
              child: Column(
                children: [
                  Text(
                    title,
                    style: palette.heading.copyWith(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (last.isAfter(today) && period != _Period.week)
                    Text(
                      s.statsThrough(
                        DateFormat.MMMMd(s.localeName).format(today),
                      ),
                      style: palette.sub.copyWith(fontSize: 13),
                      textAlign: TextAlign.center,
                    ),
                ],
              ),
            ),
            IconButton(
              key: const ValueKey('stats-next'),
              tooltip: s.statsNext,
              icon: const Icon(Icons.chevron_right_rounded),
              style: arrow,
              onPressed: past ? () => onDate(period.shift(first, 1)) : null,
            ),
          ],
        ),
        if (past)
          TextButton.icon(
            key: const ValueKey('stats-current'),
            onPressed: () => onDate(today),
            icon: const Icon(Icons.today_outlined, size: 17),
            label: Text(s.statsCurrent),
          ),
      ],
    );
  }
}

class _FirstOverview extends StatelessWidget {
  const _FirstOverview({
    required this.period,
    required this.goals,
    required this.onStart,
    required this.onGoals,
    required this.onAddGoal,
  });

  final _Period period;
  final List<WeeklyGoal> goals;
  final VoidCallback onStart, onAddGoal;
  final VoidCallback? onGoals;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final s = Strings.of(context);
    final number = NumberFormat.decimalPattern(s.localeName);
    final weekday = DateFormat.E(s.localeName);
    const example = [3, 4, 4, 4, 5, 4, 5];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _panel(
          context,
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.asset(
                  palette.cover,
                  height: 108,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                ),
              ),
              const SizedBox(height: 16),
              Text(s.statsStart, style: palette.heading.copyWith(fontSize: 21)),
              const SizedBox(height: 6),
              Text(
                period == _Period.week
                    ? s.statsHint
                    : period == _Period.month
                    ? s.monthEmpty
                    : s.weekEmpty,
                style: palette.sub,
              ),
              if (period == _Period.week) ...[
                Divider(height: 28, color: palette.border),
                Text(
                  s.statsSample,
                  key: const ValueKey('stats-sample'),
                  style: palette.heading.copyWith(
                    fontSize: 15,
                    color: palette.accent,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final (i, value) in example.indexed)
                      Expanded(
                        child: _MoodBar(
                          label: weekday.format(DateTime(2024, 1, i + 1)),
                          score: value,
                          number: number,
                          compact: true,
                        ),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 18),
              FilledButton(
                key: const ValueKey('stats-start'),
                style: FilledButton.styleFrom(
                  foregroundColor: palette.onAccent,
                  backgroundColor: palette.accent,
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: onStart,
                child: Text(s.calendarFirstAction, textAlign: TextAlign.center),
              ),
              if (goals.isEmpty)
                TextButton.icon(
                  key: const ValueKey('stats-add-goal'),
                  onPressed: onAddGoal,
                  icon: const Icon(Icons.add_rounded),
                  label: Text(s.dayGoalAdd),
                ),
            ],
          ),
        ),
        if (goals.isNotEmpty) ...[
          const SizedBox(height: 12),
          GoalSummaryCard(goals: goals, onTap: onGoals),
        ],
      ],
    );
  }
}

Future<void> _showMonthEntries(
  BuildContext context,
  _RangeData data,
  DateTime first,
  DateTime today,
  ValueChanged<DateTime> onEdit,
) async {
  final days = data.entries.keys.toList()..sort((a, b) => b.compareTo(a));
  final result = await Navigator.push<DateTime>(
    context,
    MaterialPageRoute(
      builder: (context) {
        final s = Strings.of(context);
        final number = NumberFormat.decimalPattern(s.localeName);
        void edit(DateTime day) => Navigator.pop(context, day);
        return Scaffold(
          appBar: AppBar(
            leading: BackButton(
              key: ValueKey('stats-entries-back'),
              color: context.palette.accent,
            ),
            title: Text(
              _dateLabel(DateFormat.yMMMM(s.localeName).format(first), s),
              style: context.palette.heading,
            ),
          ),
          body: SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                  itemCount: days.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, i) {
                    final day = days[i];
                    return _preview(
                      context,
                      s,
                      day,
                      data,
                      number,
                      today,
                      edit,
                      onDetails: () =>
                          _showDayDetails(context, day, data, today, edit),
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
  if (result != null && context.mounted) onEdit(result);
}
