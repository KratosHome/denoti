part of 'insights.dart';

class _WalkMood {
  _WalkMood(_RangeData data) {
    for (final entry in data.entries.entries) {
      final mood = entry.value.mood;
      if (mood == null) continue;
      final marked = data.byDay[entry.key]?['sport']?.walk == true;
      (marked ? withWalk : withoutMark)[entry.key] = mood;
    }
  }

  final withWalk = <DateTime, int>{};
  final withoutMark = <DateTime, int>{};

  static double mean(Map<DateTime, int> ratings) =>
      ratings.values.reduce((a, b) => a + b) / ratings.length;

  // Missing walk marks aren't evidence that a person didn't go out.
  double? get difference => withWalk.isEmpty || withoutMark.isEmpty
      ? null
      : mean(withWalk) - mean(withoutMark);
}

class _WeekInsight extends StatelessWidget {
  const _WeekInsight({
    required this.data,
    required this.first,
    required this.today,
    required this.onDay,
    required this.onEdit,
    required this.onWalkPlan,
  });

  final _RangeData data;
  final DateTime first, today;
  final ValueChanged<DateTime> onDay, onEdit;
  final ValueChanged<int?>? onWalkPlan;

  Future<void> _details(BuildContext context) async {
    WeeklyGoal? goal;
    bool enabled;
    try {
      enabled = data.store.listAreas().any((a) => a.id == 'sport' && a.visible);
      if (enabled) {
        goal = data.store
            .weeklyGoals(today, through: today)
            .where((g) => g.rule.minimum > 0)
            .firstOrNull;
      }
    } on Object {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(Strings.of(context).readError)));
      return;
    }
    final edit = await Navigator.push<DateTime>(
      context,
      MaterialPageRoute(
        builder: (page) => data.live(
          (_) => _TipPage(
            data: data,
            first: first,
            today: today,
            mood: _WalkMood(data),
            goal: goal,
            enabled: enabled,
            onPlan: onWalkPlan == null
                ? null
                : () {
                    Navigator.pop(page);
                    onWalkPlan!(goal?.id);
                  },
          ),
        ),
      ),
    );
    if (context.mounted && edit != null) onEdit(edit);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final s = Strings.of(context);
    final best = data.entries.values.fold(
      0,
      (high, e) => (e.mood ?? 0) > high ? e.mood! : high,
    );
    final date = DateFormat.MMMEd(s.localeName);
    final number = NumberFormat.decimalPattern(s.localeName);
    final mood = _WalkMood(data);
    final decimal = NumberFormat('0.0', s.localeName);
    final walks = data.byDay.values
        .where((values) => values['sport']?.walk == true)
        .length;
    final detail = mood.difference == null
        ? '${s.statsWalkDays} · ${number.format(walks)}'
        : '${s.statsWithWalk} · ${decimal.format(_WalkMood.mean(mood.withWalk))}\n'
              '${s.statsNoWalkMark} · ${decimal.format(_WalkMood.mean(mood.withoutMark))}';
    return _panel(
      context,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(s.statsInsight, style: palette.heading.copyWith(fontSize: 16)),
          const SizedBox(height: 6),
          Text(s.statsPeak(number.format(best)), style: palette.sub),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            children: [
              for (final day in data.entries.keys)
                if (data.entries[day]?.mood == best)
                  ActionChip(
                    backgroundColor: palette.field,
                    side: BorderSide(color: palette.border),
                    labelStyle: palette.sub.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    avatar: FaceIcon(best, size: 20, color: palette.mood(best)),
                    label: Text(date.format(day)),
                    onPressed: () => onDay(day),
                  ),
            ],
          ),
          Divider(height: 22, color: palette.border),
          InkWell(
            key: const ValueKey('stats-tip'),
            borderRadius: BorderRadius.circular(12),
            onTap: () => _details(context),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  const AreaBadge('sport', icon: 'walk'),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.statsWalkMood,
                          style: palette.heading.copyWith(fontSize: 15),
                        ),
                        Text(detail, style: palette.sub.copyWith(fontSize: 13)),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: palette.accent),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TipPage extends StatelessWidget {
  const _TipPage({
    required this.data,
    required this.first,
    required this.today,
    required this.mood,
    required this.goal,
    required this.enabled,
    required this.onPlan,
  });
  final _RangeData data;
  final DateTime first, today;
  final _WalkMood mood;
  final WeeklyGoal? goal;
  final bool enabled;
  final VoidCallback? onPlan;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final s = Strings.of(context);
    final number = NumberFormat.decimalPattern(s.localeName);
    final date = DateFormat.MMMEd(s.localeName);
    final change = mood.difference;
    final rated = {...mood.withWalk, ...mood.withoutMark};
    final lowest = rated.values.reduce((a, b) => a < b ? a : b);
    final lowestDate = data.entries.keys.firstWhere(
      (day) => rated[day] == lowest,
    );
    final prefs = goal?.rule.preferences ?? const <String>{};
    final walk = areaColor('sport', palette);
    final idea = [
      s.statsWalkIdea(number.format(goal?.rule.minimum ?? 20)),
      if (prefs.contains('park')) s.goalParkHint,
      if (prefs.contains('music')) s.goalMusicHint,
      if (prefs.contains('friends')) s.goalFriendsHint,
    ].join(' ');

    void open(DateTime day) => _showDayDetails(
      context,
      day,
      data,
      today,
      (edit) => Navigator.pop(context, edit),
      allowWeek: false,
    );

    return _ReportPage(
      key: const ValueKey('walk-tip'),
      title: s.statsWalkMood,
      icon: const AreaBadge('sport', icon: 'walk'),
      backKey: 'tip-back',
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _panel(
            context,
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _Period.week.range(s, first),
                  style: palette.heading.copyWith(fontSize: 17),
                ),
                const SizedBox(height: 4),
                Text(
                  '${s.statsRatedDays} · ${number.format(rated.length)}',
                  style: palette.sub,
                ),
                const SizedBox(height: 16),
                _MoodGroup(
                  days: mood.withWalk,
                  marked: true,
                  compare: change != null,
                  onDay: open,
                ),
                Divider(height: 24, color: palette.border),
                _MoodGroup(
                  days: mood.withoutMark,
                  marked: false,
                  compare: change != null,
                  onDay: open,
                ),
                if (change != null) ...[
                  Divider(height: 24, color: palette.border),
                  Row(
                    children: [
                      Expanded(
                        child: Text(s.statsWalkDiff, style: palette.sub),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        _signed(s, change),
                        key: const ValueKey('tip-difference'),
                        style: palette.heading.copyWith(
                          color: change > 0
                              ? walk
                              : change < 0
                              ? palette.mood(1)
                              : palette.accent,
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 12),
                Text(
                  change == null ? s.statsWalkMissing : s.statsWalkCaution,
                  style: palette.sub,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _panel(
            context,
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.lock_outline_rounded,
                      size: 17,
                      color: palette.accent,
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        s.statsLocalTip,
                        style: palette.sub.copyWith(
                          color: palette.accent,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
                if (rated.values.any((v) => v != lowest)) ...[
                  const SizedBox(height: 12),
                  Text(
                    '${s.statsLowest} · ${date.format(lowestDate)} · ${number.format(lowest)} / ${number.format(5)}',
                    style: palette.sub,
                  ),
                ],
                const SizedBox(height: 10),
                Text(
                  idea,
                  style: palette.sub.copyWith(
                    color: palette.text,
                    fontSize: 16,
                  ),
                ),
                if (onPlan != null) ...[
                  const SizedBox(height: 16),
                  if (enabled)
                    FilledButton.icon(
                      key: const ValueKey('tip-plan'),
                      icon: const Icon(Icons.directions_walk_rounded, size: 20),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        backgroundColor: palette.accent,
                        foregroundColor: palette.onAccent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: onPlan,
                      label: Text(
                        goal == null ? s.statsCreateWalk : s.statsWalkPlan,
                        textAlign: TextAlign.center,
                      ),
                    )
                  else
                    Text(s.statsEnableSport, style: palette.sub),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MoodGroup extends StatelessWidget {
  const _MoodGroup({
    required this.days,
    required this.marked,
    required this.compare,
    required this.onDay,
  });
  final Map<DateTime, int> days;
  final bool marked, compare;
  final ValueChanged<DateTime> onDay;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final s = Strings.of(context);
    final number = NumberFormat.decimalPattern(s.localeName);
    final decimal = NumberFormat('0.0', s.localeName);
    final date = DateFormat.MMMEd(s.localeName);
    final weekday = DateFormat.E(s.localeName);
    final color = marked ? areaColor('sport', palette) : palette.accent;
    final id = marked ? 'with' : 'without';
    final average = compare ? _WalkMood.mean(days) : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 10,
          children: [
            Wrap(
              spacing: 7,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  marked ? s.statsWithWalk : s.statsNoWalkMark,
                  style: palette.heading.copyWith(fontSize: 15),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      number.format(days.length),
                      key: ValueKey('tip-$id-count'),
                      style: palette.heading.copyWith(
                        color: color,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      ' ${s.daysUnit}',
                      style: palette.sub.copyWith(color: color),
                    ),
                  ],
                ),
              ],
            ),
            if (average != null)
              Text(
                '${decimal.format(average)} / ${number.format(5)}',
                key: ValueKey('tip-$id-average'),
                style: palette.heading.copyWith(color: color),
              ),
          ],
        ),
        if (average != null) ...[
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: average / 5,
            color: color,
            backgroundColor: palette.border,
            minHeight: 7,
            borderRadius: BorderRadius.circular(4),
            stopIndicatorRadius: 0,
          ),
        ],
        if (days.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              for (final entry in days.entries)
                Tooltip(
                  message:
                      '${date.format(entry.key)} · ${_mood(s, entry.value)}',
                  child: InkWell(
                    key: ValueKey(
                      'tip-day-${entry.key.toIso8601String().split("T").first}',
                    ),
                    onTap: () => onDay(entry.key),
                    borderRadius: BorderRadius.circular(12),
                    child: Ink(
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: .10),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 10,
                      ),
                      child: Text(
                        '${weekday.format(entry.key)}  ${number.format(entry.value)}',
                        style: palette.sub.copyWith(
                          color: color,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
