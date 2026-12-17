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
    final s = Strings.of(context);
    final last = period.end(first);
    final past = last.isBefore(today);
    final previous = period.shift(first, -1);
    final title = switch (period) {
      _Period.week when first.month == last.month && s.localeName == 'uk' =>
        '${first.day}–${DateFormat.yMMMMd(s.localeName).format(last)}',
      _Period.week => _archiveRange(s, first, last),
      _Period.month => _dateLabel(
        DateFormat.yMMMM(s.localeName).format(first),
        s,
      ),
      _Period.year => DateFormat.y(s.localeName).format(first),
    };
    return Column(
      children: [
        Row(
          children: [
            IconButton(
              key: const ValueKey('stats-previous'),
              tooltip: s.statsPrevious,
              icon: const Icon(Icons.chevron_left_rounded),
              color: _accent,
              onPressed: previous.year < 1 ? null : () => onDate(previous),
            ),
            Expanded(
              child: Column(
                children: [
                  Text(
                    title,
                    style: _heading.copyWith(fontSize: 17),
                    textAlign: TextAlign.center,
                  ),
                  if (last.isAfter(today) && period != _Period.week)
                    Text(
                      s.statsThrough(
                        DateFormat.MMMMd(s.localeName).format(today),
                      ),
                      style: _sub.copyWith(fontSize: 13),
                      textAlign: TextAlign.center,
                    ),
                ],
              ),
            ),
            IconButton(
              key: const ValueKey('stats-next'),
              tooltip: s.statsNext,
              icon: const Icon(Icons.chevron_right_rounded),
              color: _accent,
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
    final s = Strings.of(context);
    final number = NumberFormat.decimalPattern(s.localeName);
    final weekday = DateFormat.E(s.localeName);
    const example = [3, 4, 4, 4, 5, 4, 5];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _panel(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.asset(
                  'assets/landscape.png',
                  height: 108,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                ),
              ),
              const SizedBox(height: 16),
              Text(s.statsStart, style: _heading.copyWith(fontSize: 21)),
              const SizedBox(height: 6),
              Text(
                period == _Period.week
                    ? s.statsHint
                    : period == _Period.month
                    ? s.monthEmpty
                    : s.weekEmpty,
                style: _sub,
              ),
              if (period == _Period.week) ...[
                const Divider(height: 28, color: Color(0xff303750)),
                Text(
                  s.statsSample,
                  key: const ValueKey('stats-sample'),
                  style: _heading.copyWith(fontSize: 15, color: _accent),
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
                  foregroundColor: _ink,
                  backgroundColor: _accent,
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
            leading: const BackButton(
              key: ValueKey('stats-entries-back'),
              color: _accent,
            ),
            title: Text(
              _dateLabel(DateFormat.yMMMM(s.localeName).format(first), s),
              style: _heading,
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
