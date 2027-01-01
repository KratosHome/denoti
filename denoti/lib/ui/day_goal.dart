import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../data/journal_store.dart';
import '../l10n/generated/strings.dart';
import 'app_theme.dart';
import 'area_style.dart';
import 'area_card.dart' show JournalCard;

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

String goalCondition(Strings s, WeeklyGoal g) => g.rule.minimum == 0
    ? s.goalNoteDays
    : '${s.goalWalkFrom} ${NumberFormat.decimalPattern(s.localeName).format(g.rule.minimum)} ${s.minutes}';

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
                  Expanded(child: Text(s.goalsTitle, style: _title)),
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
                      child: Text(
                        goalName(s, goal),
                        style: _title.copyWith(fontSize: 15),
                      ),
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
                const SizedBox(height: 2),
                Text(
                  '${areaTitle(s, goal.area)} · ${goalCondition(s, goal)}',
                  style: _hint(context).copyWith(fontSize: 13),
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
