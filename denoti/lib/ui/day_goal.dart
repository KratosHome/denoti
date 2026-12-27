import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../data/journal_store.dart';
import '../l10n/generated/strings.dart';
import 'app_theme.dart';
import 'area_style.dart';
import 'area_card.dart' show JournalCard;
import 'plans_page.dart' show editWeeklyGoal;

const _title = TextStyle(fontSize: 16, fontWeight: FontWeight.w700);
TextStyle _hint(BuildContext context) =>
    TextStyle(color: context.palette.muted, fontSize: 14, height: 1.4);
String goalName(Strings s, WeeklyGoal goal) {
  if (goal.rule.name.isNotEmpty) return goal.rule.name;
  return goal.rule.minimum > 0 ? s.dayGoalWalk : s.dayGoalWork;
}

String goalCount(Strings s, WeeklyGoal goal) {
  final n = NumberFormat.decimalPattern(s.localeName);
  return s.dayGoalProgress(
    n.format(goal.entries.length),
    n.format(goal.rule.target),
  );
}

String goalThreshold(Strings s, WeeklyGoal goal) =>
    '≥ ${NumberFormat.decimalPattern(s.localeName).format(goal.rule.minimum)} ${s.minutes}';

class GoalBar extends StatelessWidget {
  const GoalBar(this.goal, {super.key});
  final WeeklyGoal goal;

  @override
  Widget build(BuildContext context) => LinearProgressIndicator(
    semanticsLabel: goalName(Strings.of(context), goal),
    minHeight: 6,
    backgroundColor: context.palette.border,
    color: areaColor(goal.area.id, context.palette),
    value: (goal.entries.length / goal.rule.target).clamp(0.0, 1.0),
    borderRadius: BorderRadius.circular(6),
  );
}

class GoalSummaryCard extends StatelessWidget {
  const GoalSummaryCard({super.key, required this.goals, this.onTap});
  final List<WeeklyGoal> goals;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    return JournalCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        key: const ValueKey('stats-goals'),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.flag_outlined,
                    color: context.palette.accent,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      goals.isEmpty ? s.dayGoalAdd : s.goalsTitle,
                      style: _title,
                    ),
                  ),
                  if (onTap != null)
                    Icon(
                      Icons.chevron_right_rounded,
                      color: context.palette.accent,
                    ),
                ],
              ),
              for (final goal in goals) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(goalName(s, goal), style: _hint(context)),
                    ),
                    const SizedBox(width: 8),
                    if (goal.complete)
                      Icon(
                        Icons.check_circle_outline_rounded,
                        size: 18,
                        color: areaColor(goal.area.id, context.palette),
                        semanticLabel: s.planCompleted,
                      ),
                    const SizedBox(width: 4),
                    Text(
                      goalCount(s, goal),
                      style: _title.copyWith(
                        color: areaColor(goal.area.id, context.palette),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                GoalBar(goal),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

typedef DayGoalData = ({List<WeeklyGoal>? goals, List<Area> areas});

class DayGoalCard extends StatefulWidget {
  const DayGoalCard({
    super.key,
    required this.store,
    required this.day,
    this.initial,
    this.revision,
    this.onGoals,
    this.onChanged,
  });
  final JournalStore store;
  final DateTime day;
  final DayGoalData? initial;
  final Object? revision;
  final VoidCallback? onGoals, onChanged;

  @override
  State<DayGoalCard> createState() => _DayGoalCardState();
}

class _DayGoalCardState extends State<DayGoalCard> {
  List<WeeklyGoal>? _goals;
  List<DayGoalKind> _available = const [];

  @override
  void initState() {
    super.initState();
    _load(widget.initial);
  }

  @override
  void didUpdateWidget(DayGoalCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.day != widget.day ||
        oldWidget.store != widget.store ||
        oldWidget.revision != widget.revision ||
        widget.revision == null) {
      _load();
    }
  }

  DayGoalKind? _template(WeeklyGoal g) => g.rule.minimum > 0
      ? DayGoalKind.walk
      : g.area.id == 'work'
      ? DayGoalKind.work
      : null;

  void _load([DayGoalData? initial]) {
    try {
      final data =
          initial ??
          (
            goals: widget.store.weeklyGoals(widget.day),
            areas: widget.store.listAreas(),
          );
      final goals = data.goals;
      _goals = goals;
      if (goals == null) return;
      final visible = data.areas
          .where((a) => a.visible)
          .map((a) => a.id)
          .toSet();
      _available = [
        for (final k in DayGoalKind.values)
          if (visible.contains(k.areaId) &&
              !goals.any((g) => _template(g) == k))
            k,
      ];
    } on Object {
      _goals = null;
    }
  }

  Future<void> _edit([WeeklyGoal? goal]) async {
    final changed = await editWeeklyGoal(
      context,
      widget.store,
      () => widget.day,
      goal: goal,
      initialAreaId: goal == null ? _available.firstOrNull?.areaId : null,
    );
    if (!mounted || !changed) return;
    setState(_load);
    widget.onChanged?.call();
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final goals = _goals;
    if (goals == null) {
      return TextButton.icon(
        onPressed: () => setState(_load),
        icon: const Icon(Icons.refresh_rounded),
        label: Text('${s.dayGoalError} ${s.retry}'),
      );
    }
    final templates = <DayGoalKind>{};
    final keys = {
      for (final goal in goals)
        goal.id: switch (_template(goal)) {
          final k? when templates.add(k) => k.name,
          _ => goal.id.toString(),
        },
    };
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: JournalCard(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.onGoals != null)
              ListTile(
                key: const ValueKey('day-goals'),
                leading: Icon(
                  Icons.flag_outlined,
                  color: context.palette.accent,
                ),
                title: Text(s.goalsTitle, style: _title),
                trailing: Icon(
                  Icons.chevron_right_rounded,
                  color: context.palette.accent,
                ),
                onTap: widget.onGoals,
              ),
            for (final goal in goals.take(3))
              InkWell(
                onTap: widget.onGoals,
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 6, 12),
                  child: Row(
                    children: [
                      AreaBadge(goal.area.id, icon: goal.area.icon),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              goalName(s, goal),
                              style: _title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              [
                                goalCount(s, goal),
                                if (goal.rule.minimum > 0)
                                  goalThreshold(s, goal),
                                if (goal.complete) s.planCompleted,
                              ].join(' · '),
                              style: _hint(context),
                            ),
                            const SizedBox(height: 8),
                            GoalBar(goal),
                          ],
                        ),
                      ),
                      IconButton(
                        key: ValueKey('day-goal-edit-${keys[goal.id]}'),
                        onPressed: () => _edit(goal),
                        tooltip: s.dayGoalEdit,
                        icon: Icon(
                          Icons.tune_rounded,
                          color: context.palette.accent,
                          size: 21,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if (_available.isNotEmpty || goals.isEmpty)
              ListTile(
                key: const ValueKey('day-goal'),
                leading: Icon(Icons.add_rounded, color: context.palette.accent),
                title: Text(
                  s.dayGoalAdd,
                  style: _title.copyWith(color: context.palette.accent),
                ),
                subtitle: Text(switch (_available.firstOrNull) {
                  DayGoalKind.work => s.dayGoalWork,
                  DayGoalKind.walk => s.dayGoalHint,
                  null => s.goalEmptyHint,
                }, style: _hint(context)),
                onTap: () => _edit(),
              ),
          ],
        ),
      ),
    );
  }
}
