part of 'goals.dart';

class _ProgressPage extends StatefulWidget {
  const _ProgressPage({
    required this.store,
    required this.id,
    required this.monday,
    required this.today,
  });
  final JournalStore store;
  final int id;
  final DateTime monday, today;
  @override
  State<_ProgressPage> createState() => _ProgressPageState();
}

class _ProgressPageState extends State<_ProgressPage> {
  late DateTime _monday = widget.monday;
  WeeklyGoal? get _current => widget.store
      .weeklyGoals(_monday, includeEnded: true)
      .where((goal) => goal.id == widget.id)
      .firstOrNull;

  Future<void> _edit(WeeklyGoal goal) async {
    final changed = await editWeeklyGoal(
      context,
      widget.store,
      () => widget.today,
      goal: goal,
    );
    if (!mounted || !changed) return;
    _monday = DayGoal.monday(widget.today);
    if (_current?.ended != false) {
      Navigator.pop(context);
    } else {
      setState(() {});
    }
  }

  String _duration(Strings s, int minutes) {
    final n = NumberFormat.decimalPattern(s.localeName);
    return [
      if (minutes >= 60) '${n.format(minutes ~/ 60)} ${s.hours}',
      if (minutes == 0 || minutes % 60 != 0)
        '${n.format(minutes % 60)} ${s.minutes}',
    ].join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final g = _current;
    if (g == null) {
      return _Page(title: s.goalsTitle, children: [Text(s.goalEnded)]);
    }
    final past = _monday != DayGoal.monday(widget.today);
    final editable = !past && !g.ended;
    final walk = g.rule.minimum > 0;
    final color = areaColor(g.area.id, context.palette);
    final reward = widget.store.goalReward;
    final earned = reward?.id == g.id && reward?.monday == g.monday;
    final prefs = g.rule.preferences;
    return _Page(
      title: goalName(s, g),
      action: editable
          ? IconButton(
              key: const ValueKey('goal-edit'),
              tooltip: s.dayGoalEdit,
              icon: Icon(Icons.tune_rounded, color: context.palette.accent),
              onPressed: () => _edit(g),
            )
          : null,
      children: [
        _Box(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 10,
                runSpacing: 6,
                children: [
                  Text(_range(s, g.monday), style: _title),
                  Text(
                    g.complete ? s.planCompleted : areaTitle(s, g.area),
                    style: _title.copyWith(
                      color: g.complete ? context.palette.mint : color,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                children: [
                  Text(
                    goalCount(s, g),
                    style: _title.copyWith(fontSize: 30, color: color),
                  ),
                  if (walk)
                    Text(
                      _duration(s, g.minutes),
                      style: _title.copyWith(fontSize: 20),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              GoalBar(g),
              const SizedBox(height: 12),
              Text(
                '${s.dayGoalWeek} · ${goalCondition(s, g)}',
                style: _hint(context),
              ),
              const SizedBox(height: 16),
              _WeekStrip(goal: g),
              if (editable && g.rule.weekdays != 0) ...[
                const SizedBox(height: 14),
                Row(
                  children: [
                    Icon(
                      Icons.notifications_none_rounded,
                      color: context.palette.accent,
                      size: 18,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(_when(context, g), style: _hint(context)),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        if (g.ended)
          Text(
            widget.store.listAreas().any((a) => a.id == g.area.id && a.visible)
                ? s.goalEnded
                : s.goalInactive,
            style: _hint(context),
          )
        else if (past)
          Text(s.goalArchived, style: _hint(context))
        else if (g.entries.containsKey(widget.today))
          Text(
            s.goalCountedToday,
            style: _hint(context).copyWith(color: context.palette.mint),
          ),
        _section(context, s.goalCounted),
        if (g.entries.isEmpty)
          _Box(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.goalNoEntries, style: _title),
                if (editable) ...[
                  const SizedBox(height: 6),
                  Text(
                    walk ? s.goalWalkRule : s.goalNoteRule,
                    style: _hint(context),
                  ),
                ],
              ],
            ),
          ),
        for (final e in g.entries.entries) _entry(s, e.key, e.value, walk),
        if (earned) _rewardCard(context, s),
        if (editable && !g.complete && prefs.isNotEmpty)
          _Box(
            color: context.palette.softAccent,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.lightbulb_outline_rounded,
                  color: context.palette.gold,
                  size: 21,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    [
                      if (prefs.contains('park')) s.goalParkHint,
                      if (prefs.contains('music')) s.goalMusicHint,
                      if (prefs.contains('friends')) s.goalFriendsHint,
                    ].join(' '),
                    style: _hint(context),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _entry(Strings s, DateTime day, AreaEntry entry, bool walk) {
    final text = entry.note.trim();
    final n = NumberFormat.decimalPattern(s.localeName);
    return _Box(
      key: ValueKey('goal-entry-${day.day}'),
      onTap: () => showArchiveDay(
        context,
        widget.store,
        day,
        widget.today,
        (date) => Navigator.pop(context, date),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateFormat.MMMEd(s.localeName).format(day),
                  style: _hint(context),
                ),
                const SizedBox(height: 3),
                Text(
                  text.isEmpty ? s.walk : text,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: _title.copyWith(fontSize: 15),
                ),
              ],
            ),
          ),
          if (walk) ...[
            const SizedBox(width: 6),
            Text(
              '${n.format(entry.duration)} ${s.minutes}',
              style: _title.copyWith(color: context.palette.mint, fontSize: 14),
            ),
          ],
          Icon(
            Icons.chevron_right_rounded,
            color: context.palette.accent,
            semanticLabel: s.goalOpenEntry,
          ),
        ],
      ),
    );
  }
}

class _WeekStrip extends StatelessWidget {
  const _WeekStrip({required this.goal});
  final WeeklyGoal goal;
  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final dow = DateFormat.E(s.localeName);
    final n = NumberFormat.decimalPattern(s.localeName);
    final color = areaColor(goal.area.id, context.palette);
    return Row(
      children: List.generate(7, (i) {
        final date = _offset(goal.monday, i);
        final credited = goal.entries.containsKey(date);
        return Expanded(
          child: Semantics(
            selected: credited,
            label: DateFormat.MMMMEEEEd(s.localeName).format(date),
            excludeSemantics: true,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Column(
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      dow.format(date),
                      style: _hint(context).copyWith(fontSize: 12),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: credited ? color : context.palette.raised,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(maxWidth: 36),
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            n.format(date.day),
                            style: _title.copyWith(
                              fontSize: 14,
                              color: credited ? context.palette.onAccent : null,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}

Widget _rewardCard(BuildContext context, Strings s) => _Box(
  key: const ValueKey('goal-reward'),
  color: context.palette.softAccent,
  child: Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(Icons.emoji_events_outlined, color: context.palette.gold, size: 28),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.goalReward,
              style: _title.copyWith(color: context.palette.gold),
            ),
            const SizedBox(height: 4),
            Text(s.goalRewardItems, style: _title.copyWith(fontSize: 15)),
            const SizedBox(height: 6),
            Text(
              s.goalRewardHint,
              style: _hint(context).copyWith(fontSize: 13),
            ),
          ],
        ),
      ),
    ],
  ),
);
