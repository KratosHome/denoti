import 'package:flutter/foundation.dart' show Listenable, ValueListenable;
import 'package:intl/intl.dart' show DateFormat, NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../data/journal_store.dart';
import '../l10n/generated/strings.dart';
import 'alerts.dart' show AlertsWarning;
import 'app_theme.dart';
import 'area_style.dart';
import 'day_goal.dart';
import 'insights.dart' show showArchiveDay;
import 'native_services.dart';
import 'plans_page.dart' show editWeeklyGoal;
import 'sync_editor.dart';

part 'goal_progress.dart';

const _title = TextStyle(fontSize: 17, fontWeight: FontWeight.w700);
TextStyle _hint(BuildContext context) =>
    TextStyle(color: context.palette.muted, fontSize: 14, height: 1.4);

DateTime _offset(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

String _range(Strings s, DateTime monday) {
  final end = _offset(monday, 6);
  final day = DateFormat.d(s.localeName);
  final month = DateFormat.MMMMd(s.localeName);
  return '${(monday.month == end.month ? day : month).format(monday)}–${month.format(end)}';
}

String _when(BuildContext context, WeeklyGoal goal) {
  final rule = goal.rule;
  final day = DateFormat.E(Strings.of(context).localeName);
  final time = TimeOfDay(
    hour: rule.reminderMinutes ~/ 60,
    minute: rule.reminderMinutes % 60,
  );
  final days = [
    for (var i = 0; i < 7; i++)
      if (rule.weekdays & (1 << i) != 0) day.format(_offset(goal.monday, i)),
  ];
  return '${days.join(', ')}  ·  ${time.format(context)}';
}

String _condition(Strings s, WeeklyGoal g) => g.rule.minimum == 0
    ? s.goalNoteDays
    : '${s.goalWalkFrom} ${NumberFormat.decimalPattern(s.localeName).format(g.rule.minimum)} ${s.minutes}';

Future<DateTime?> showGoals(
  BuildContext context,
  JournalStore store,
  ValueListenable<DateTime> clock, {
  int? focusId,
}) {
  return Navigator.push<DateTime>(
    context,
    MaterialPageRoute(
      builder: (_) => ListenableBuilder(
        listenable: Listenable.merge([clock, syncUpdates(store)]),
        builder: (_, _) => _GoalsPage(
          store: store,
          today: clock.value,
          clock: clock,
          focusId: focusId,
        ),
      ),
    ),
  );
}

class _GoalsPage extends StatefulWidget {
  const _GoalsPage({
    required this.store,
    required this.today,
    required this.clock,
    this.focusId,
  });
  final ValueListenable<DateTime> clock;
  final JournalStore store;
  final DateTime today;
  final int? focusId;
  @override
  State<_GoalsPage> createState() => _GoalsPageState();
}

class _GoalsPageState extends State<_GoalsPage> {
  late List<WeeklyGoal> _current, _previous;
  late Set<String> _eligible;
  bool _failed = false;
  bool _reward = false;
  DateTime get _monday => DayGoal.monday(widget.today);
  @override
  void initState() {
    super.initState();
    _load();
    if (widget.focusId != null && !_failed) {
      final goal = _current
          .where((g) => g.id == widget.focusId && !g.ended)
          .firstOrNull;
      if (goal != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _details(goal);
        });
      }
    }
  }

  @override
  void didUpdateWidget(_GoalsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    _load();
  }

  void _load() {
    try {
      final store = widget.store;
      _eligible = store
          .listAreas()
          .where((a) => a.visible && a.id != 'cycle')
          .map((a) => a.id)
          .toSet();
      _current = store.weeklyGoals(_monday, includeEnded: true);
      _previous = store.weeklyGoals(_offset(_monday, -7), includeEnded: true);
      _reward = store.goalReward != null;
      _failed = false;
    } on Object {
      _failed = true;
    }
  }

  Future<void> _details(WeeklyGoal goal) async {
    final selected = await Navigator.push<DateTime>(
      context,
      MaterialPageRoute(
        builder: (_) => ListenableBuilder(
          listenable: Listenable.merge([
            widget.clock,
            syncUpdates(widget.store),
          ]),
          builder: (_, _) => _ProgressPage(
            store: widget.store,
            id: goal.id,
            monday: goal.monday,
            today: widget.clock.value,
          ),
        ),
      ),
    );
    if (!mounted) return;
    if (selected != null) {
      Navigator.pop(context, selected);
    } else {
      setState(_load);
    }
  }

  Future<void> _create([String? area]) async {
    final saved = await editWeeklyGoal(
      context,
      widget.store,
      () => widget.clock.value,
      initialAreaId: area,
    );
    if (!mounted || !saved) return;
    setState(_load);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(Strings.of(context).goalAdded),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  String? _suggestion() {
    if (_eligible.contains('work') &&
        !_current.any((g) => !g.ended && g.area.id == 'work')) {
      return 'work';
    }
    if (_eligible.contains('sport') &&
        !_current.any((g) => !g.ended && g.rule.minimum > 0)) {
      return 'sport';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    if (_failed) {
      return _Page(
        title: s.goalsTitle,
        children: [
          Text(s.readError, style: _hint(context)),
          TextButton(onPressed: () => setState(_load), child: Text(s.retry)),
        ],
      );
    }
    final active = _current.where((g) => !g.ended);
    final idea = _suggestion();
    return _Page(
      title: s.goalsTitle,
      children: [
        if (_eligible.isNotEmpty)
          FilledButton.icon(
            key: const ValueKey('goals-add'),
            onPressed: () => _create(),
            icon: const Icon(Icons.add_rounded),
            style: FilledButton.styleFrom(
              backgroundColor: context.palette.accent,
              foregroundColor: context.palette.onAccent,
              minimumSize: const Size.fromHeight(50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            label: Text(
              s.dayGoalAdd,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
        if (hasAppleServices && active.any((g) => g.rule.weekdays != 0))
          AlertsWarning(store: widget.store),
        _section(context, s.goalThisWeek, detail: _range(s, _monday)),
        if (active.isEmpty)
          _Box(
            child: Column(
              children: [
                Icon(
                  Icons.outlined_flag_rounded,
                  color: context.palette.accent,
                  size: 38,
                ),
                const SizedBox(height: 10),
                Text(s.goalEmpty, style: _title, textAlign: TextAlign.center),
                const SizedBox(height: 6),
                Text(
                  _eligible.isEmpty ? s.goalNoAreas : s.goalEmptyHint,
                  style: _hint(context),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        for (final g in active) _card(s, g),
        if (idea != null) ...[
          _section(context, s.goalIdea),
          _Box(
            key: const ValueKey('goal-idea'),
            color: context.palette.softAccent,
            onTap: () => _create(idea),
            child: Row(
              children: [
                AreaBadge(idea),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        idea == 'work' ? s.dayGoalWork : s.dayGoalWalk,
                        style: _title,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${s.dayGoalFrequency} · ${NumberFormat.decimalPattern(s.localeName).format(3)}',
                        style: _hint(context)
                            .copyWith(color: context.palette.accent),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        idea == 'work' ? s.goalWorkHint : s.dayGoalHint,
                        style: _hint(context),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.add_circle_outline_rounded,
                  color: context.palette.accent,
                ),
              ],
            ),
          ),
        ],
        for (final g in _current.where((g) => g.ended)) _card(s, g),
        _section(
          context,
          s.goalLastWeek,
          detail: _range(s, _offset(_monday, -7)),
        ),
        if (_previous.isEmpty) Text(s.goalHistoryEmpty, style: _hint(context)),
        for (final g in _previous) _card(s, g, previous: true),
        if (_reward) _rewardCard(context, s),
      ],
    );
  }

  Widget _card(Strings s, WeeklyGoal g, {bool previous = false}) {
    final status = g.ended
        ? (_eligible.contains(g.area.id) ? s.goalEnded : s.goalInactive)
        : g.complete
        ? s.planCompleted
        : null;
    return _Box(
      key: ValueKey('goal-${previous ? "previous" : "current"}-${g.id}'),
      onTap: () => _details(g),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AreaBadge(g.area.id, icon: g.area.icon),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      goalName(s, g),
                      style: _title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      areaTitle(s, g.area),
                      style: _hint(
                        context,
                      ).copyWith(color: areaColor(g.area.id, context.palette)),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: context.palette.accent),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            children: [
              Text(_condition(s, g), style: _hint(context)),
              Text(
                goalCount(s, g),
                style: _title.copyWith(
                  color: g.complete
                      ? context.palette.mint
                      : context.palette.accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          GoalBar(g),
          if (status != null ||
              (hasAppleServices && !previous && g.rule.weekdays != 0)) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  status == null
                      ? Icons.notifications_none_rounded
                      : g.ended
                      ? Icons.pause_circle_outline_rounded
                      : Icons.check_circle_outline_rounded,
                  size: 18,
                  color: g.complete && !g.ended
                      ? context.palette.mint
                      : context.palette.accent,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    status ?? _when(context, g),
                    style: _hint(context),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Page extends StatelessWidget {
  const _Page({required this.title, required this.children, this.action});
  final String title;
  final Widget? action;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.palette.background,
    body: SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 4, 8, 12),
                child: Row(
                  children: [
                    BackButton(color: context.palette.accent),
                    Expanded(
                      child: Text(
                        title,
                        style: _title.copyWith(fontSize: 24),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    ?action,
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: children,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

Widget _section(BuildContext context, String title, {String? detail}) =>
    Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 12),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 4,
        children: [
          Text(title, style: _title.copyWith(fontSize: 19)),
          if (detail != null) Text(detail, style: _hint(context)),
        ],
      ),
    );

class _Box extends StatelessWidget {
  const _Box({super.key, required this.child, this.onTap, this.color});
  final Widget child;
  final VoidCallback? onTap;
  final Color? color;
  @override
  Widget build(BuildContext context) {
    final content = Padding(padding: const EdgeInsets.all(16), child: child);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: color ?? context.palette.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(context.palette.radius),
          side: BorderSide(color: context.palette.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: onTap == null ? content : InkWell(onTap: onTap, child: content),
      ),
    );
  }
}
