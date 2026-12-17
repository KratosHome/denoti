import 'package:intl/intl.dart' show DateFormat, NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../data/journal_store.dart';
import '../l10n/generated/strings.dart';
import 'area_style.dart';

const _accent = Color(0xffc2b0ff);
const _panel = Color(0xff181d32);
const _edge = Color(0xff303854);
const _red = Color(0xffff93a7);
const _title = TextStyle(
  color: Color(0xfff6f6ff),
  fontSize: 16,
  fontWeight: FontWeight.w700,
);
const _hint = TextStyle(color: Color(0xffbdc4dd), fontSize: 14, height: 1.4);
const _shape = RoundedRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(18)),
  side: BorderSide(color: _edge),
);

String _name(Strings s, DayGoal g) => switch (g.kind) {
  DayGoalKind.walk => s.dayGoalWalk,
  DayGoalKind.work => s.dayGoalWork,
};

class DayGoalCard extends StatefulWidget {
  const DayGoalCard({
    super.key,
    required this.store,
    required this.day,
    this.revision,
  });
  final JournalStore store;
  final DateTime day;
  final Object? revision;

  @override
  State<DayGoalCard> createState() => _DayGoalCardState();
}

class _DayGoalCardState extends State<DayGoalCard> {
  List<DayGoal>? _goals;

  @override
  void initState() {
    super.initState();
    _load();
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

  void _load() {
    try {
      _goals = widget.store.dayGoals(widget.day);
    } on Object {
      _goals = null;
    }
  }

  Future<void> _edit(List<DayGoal> choices) async {
    FocusScope.of(context).unfocus();
    final store = widget.store;
    final day = widget.day;
    final changed = await showModalBottomSheet<bool>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 520),
      backgroundColor: const Color(0xff101528),
      builder: (_) => _GoalEditor(store: store, day: day, choices: choices),
    );
    if (mounted && changed == true) setState(_load);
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
    if (goals.isEmpty) return const SizedBox.shrink();
    final available = goals.where((g) => !g.active).toList();
    final number = NumberFormat.decimalPattern(s.localeName);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Material(
        color: _panel,
        shape: _shape,
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final g in goals.where((g) => g.active))
              _GoalTile(
                key: ValueKey('day-goal-edit-${g.kind.name}'),
                icon: g.kind == DayGoalKind.walk
                    ? Icons.directions_walk_rounded
                    : Icons.work_outline_rounded,
                color: areaColor(g.area.id),
                title: _name(s, g),
                detail: [
                  s.dayGoalProgress(
                    number.format(g.dates.length),
                    number.format(g.target),
                  ),
                  if (g.kind == DayGoalKind.walk)
                    '≥ ${number.format(g.minimum)} ${s.minutes}',
                ].join('  ·  '),
                progress: (g.dates.length / g.target).clamp(0.0, 1.0),
                onTap: () => _edit([g]),
              ),
            if (available.isNotEmpty)
              _GoalTile(
                key: const ValueKey('day-goal'),
                icon: Icons.outlined_flag_rounded,
                color: _accent,
                title: s.dayGoalAdd,
                detail: available.length > 1
                    ? s.dayGoalHint
                    : _name(s, available.single),
                onTap: () => _edit(available),
              ),
          ],
        ),
      ),
    );
  }
}

class _GoalTile extends StatelessWidget {
  const _GoalTile({
    required super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.detail,
    required this.onTap,
    this.progress,
    this.selected,
  });
  final IconData icon;
  final Color color;
  final String title, detail;
  final VoidCallback? onTap;
  final double? progress;
  final bool? selected;
  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      button: onTap != null,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        child: Container(
          color: selected == true ? color.withValues(alpha: .09) : null,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 21, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: _title),
                    const SizedBox(height: 3),
                    Text(detail, style: _hint),
                    if (progress != null) ...[
                      const SizedBox(height: 9),
                      LinearProgressIndicator(
                        value: progress,
                        color: color,
                        backgroundColor: _edge,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                switch (selected) {
                  true => Icons.check_circle_rounded,
                  false => Icons.circle_outlined,
                  null => Icons.chevron_right_rounded,
                },
                color: selected == true ? color : const Color(0xff9fa9c7),
                size: 21,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _GoalEditor extends StatefulWidget {
  const _GoalEditor({
    required this.store,
    required this.day,
    required this.choices,
  });
  final JournalStore store;
  final DateTime day;
  final List<DayGoal> choices;
  @override
  State<_GoalEditor> createState() => _GoalEditorState();
}

class _GoalEditorState extends State<_GoalEditor> {
  late DayGoal _goal = widget.choices.first;
  late int _target = _goal.active ? _goal.target : 3;
  late int _minutes = _goal.kind == DayGoalKind.walk ? _goal.minimum : 20;
  bool _error = false;

  void _commit({bool remove = false}) {
    try {
      if (remove) {
        widget.store.removeDayGoal(widget.day, _goal.kind);
      } else {
        widget.store.saveDayGoal(
          widget.day,
          _goal.kind,
          _target,
          minutes: _minutes,
        );
      }
    } on Object {
      setState(() => _error = true);
      return;
    }
    Navigator.pop(context, true);
  }

  Future<void> _confirmRemoval() async {
    final s = Strings.of(context);
    final yes = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        backgroundColor: _panel,
        title: Text(s.dayGoalRemove),
        content: Text(_name(s, _goal)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(s.cancel),
          ),
          TextButton(
            key: const ValueKey('day-goal-confirm-remove'),
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(s.dayGoalRemove, style: const TextStyle(color: _red)),
          ),
        ],
      ),
    );
    if (mounted && yes == true) _commit(remove: true);
  }

  Widget _choice(String id, String label, bool selected, VoidCallback onTap) =>
      ChoiceChip(
        key: ValueKey('day-goal-$id'),
        selected: selected,
        onSelected: (_) => onTap(),
        showCheckmark: false,
        label: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 20),
          child: Text(label, textAlign: TextAlign.center),
        ),
        labelStyle: _title.copyWith(
          fontSize: 15,
          color: selected ? const Color(0xff211a3f) : _hint.color,
        ),
        backgroundColor: _panel,
        selectedColor: _accent,
        side: BorderSide(color: selected ? _accent : _edge),
        padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 10),
        labelPadding: const EdgeInsets.symmetric(horizontal: 9),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
      );

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final number = NumberFormat.decimalPattern(s.localeName);
    final date = DateFormat.MMMd(s.localeName);
    final start = DayGoal.monday(widget.day);
    final end = DateTime(start.year, start.month, start.day + 6);
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          18,
          0,
          18,
          18 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    _goal.active ? s.dayGoalEdit : s.dayGoalAdd,
                    style: _title.copyWith(
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: s.close,
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${s.dayGoalWeek}  ·  ${date.format(start)} – ${date.format(end)}',
              style: _hint,
            ),
            const SizedBox(height: 16),
            Material(
              color: _panel,
              shape: _shape,
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (final item in widget.choices)
                    _GoalTile(
                      key: ValueKey('day-goal-${item.kind.name}'),
                      icon: item.kind == DayGoalKind.walk
                          ? Icons.directions_walk_rounded
                          : Icons.work_outline_rounded,
                      color: areaColor(item.area.id),
                      title: _name(s, item),
                      detail: areaTitle(s, item.area),
                      selected: item == _goal,
                      onTap: widget.choices.length == 1
                          ? null
                          : () => setState(() => _goal = item),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(s.dayGoalFrequency, style: _title),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              children: [
                for (var n = 1; n <= 7; n++)
                  _choice(
                    'days-$n',
                    number.format(n),
                    _target == n,
                    () => setState(() => _target = n),
                  ),
              ],
            ),
            if (_goal.kind == DayGoalKind.walk) ...[
              const SizedBox(height: 14),
              Text(s.dayGoalMinutes, style: _title),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                children: [
                  for (final m in DayGoal.thresholds)
                    _choice(
                      'minutes-$m',
                      '${number.format(m)} ${s.minutes}',
                      _minutes == m,
                      () => setState(() => _minutes = m),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            Text(s.dayGoalRule, style: _hint),
            if (_error) ...[
              const SizedBox(height: 12),
              Text(s.dayGoalError, style: _hint.copyWith(color: _red)),
            ],
            const SizedBox(height: 18),
            FilledButton(
              key: const ValueKey('day-goal-save'),
              onPressed: () => _commit(),
              style: FilledButton.styleFrom(
                backgroundColor: _accent,
                foregroundColor: const Color(0xff211a3f),
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(
                s.dayGoalSave,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (_goal.active)
              TextButton(
                key: const ValueKey('day-goal-remove'),
                onPressed: _confirmRemoval,
                child: Text(
                  s.dayGoalRemove,
                  style: const TextStyle(color: _red),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
