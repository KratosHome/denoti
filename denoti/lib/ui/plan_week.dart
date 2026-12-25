part of 'plans_page.dart';

final _earliest = DateTime(1900);
final _latest = DateTime(9999, 12, 31);
DateTime _offset(DateTime date, int delta) =>
    DateTime(date.year, date.month, date.day + delta);

class _PlanWeek extends StatelessWidget {
  const _PlanWeek({
    required this.onAdd,
    required this.start,
    required this.selected,
    required this.today,
    required this.week,
    required this.onSelect,
  });
  final VoidCallback onAdd;
  final DateTime start, selected, today;
  final Map<DateTime, List<PlanOccurrence>> week;
  final ValueChanged<DateTime> onSelect;

  Future<void> _chooseDate(BuildContext context) async {
    final result = await showDatePicker(
      context: context,
      currentDate: today,
      initialDate: selected,
      firstDate: _earliest,
      lastDate: _latest,
    );
    if (result != null && context.mounted) onSelect(result);
  }

  bool get _canBack => start.isAfter(_earliest);
  bool get _canForward => _offset(start, 6).isBefore(_latest);
  void _changeWeek(bool forward) {
    if (forward ? !_canForward : !_canBack) return;
    final target = _offset(selected, forward ? 7 : -7);
    onSelect(
      target.isBefore(_earliest)
          ? _earliest
          : target.isAfter(_latest)
          ? _latest
          : target,
    );
  }

  Widget header(BuildContext context, {required _PlansTab tab}) {
    final s = Strings.of(context);
    final target = Theme.of(context).platform == TargetPlatform.android
        ? 48.0
        : 44.0;
    final button = IconButton.styleFrom(
      minimumSize: Size.square(target),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
    return SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        runSpacing: 6,
        spacing: 8,
        children: [
          Text(s.plans, style: context.palette.pageTitle(31)),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (tab == _PlansTab.tasks && selected != today)
                IconButton(
                  key: const ValueKey('plan-today'),
                  tooltip: s.today,
                  style: button,
                  onPressed: () => onSelect(today),
                  color: context.palette.accent,
                  icon: const Icon(Icons.today_outlined, size: 21),
                ),
              if (tab == _PlansTab.tasks)
                IconButton(
                  key: const ValueKey('plan-prev-week'),
                  tooltip: s.planPrevWeek,
                  style: button,
                  onPressed: _canBack ? () => _changeWeek(false) : null,
                  color: context.palette.text,
                  icon: const Icon(Icons.chevron_left_rounded, size: 25),
                ),
              if (tab == _PlansTab.tasks)
                IconButton(
                  key: const ValueKey('plan-next-week'),
                  tooltip: s.planNextWeek,
                  style: button,
                  onPressed: _canForward ? () => _changeWeek(true) : null,
                  color: context.palette.text,
                  icon: const Icon(Icons.chevron_right_rounded, size: 25),
                ),
              const SizedBox(width: 18),
              IconButton.filled(
                key: ValueKey(switch (tab) {
                  _PlansTab.tasks => 'plan-add',
                  _PlansTab.reminders => 'reminder-add',
                  _PlansTab.alarms => 'alarm-add',
                }),
                tooltip: switch (tab) {
                  _PlansTab.tasks => s.planAdd,
                  _PlansTab.reminders => s.addReminder,
                  _PlansTab.alarms => s.alarmAdd,
                },
                style: IconButton.styleFrom(
                  backgroundColor: context.palette.accent,
                  foregroundColor: context.palette.onAccent,
                  minimumSize: Size.square(target),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: onAdd,
                icon: const Icon(Icons.add_rounded, size: 26),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final locale = s.localeName;
    final number = NumberFormat.decimalPattern(locale);
    final short = DateFormat.E(locale), long = DateFormat.yMMMMEEEEd(locale);
    final formatted =
        (selected.year == today.year
                ? DateFormat.MMMMd(locale)
                : DateFormat.yMMMd(locale))
            .format(selected);
    final title = selected == today ? '${s.today}, $formatted' : formatted;
    final tasks = week[selected] ?? const <PlanOccurrence>[];
    final count = tasks.where((p) => p.done).length;
    final ratio = tasks.isEmpty ? 0.0 : count / tasks.length;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Material(
      type: MaterialType.transparency,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: InkWell(
                    key: const ValueKey('plan-select-date'),
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => _chooseDate(context),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight:
                            Theme.of(context).platform == TargetPlatform.android
                            ? 48
                            : 44,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              title,
                              style: context._title.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.expand_more_rounded,
                            size: 21,
                            color: context.palette.accent,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (tasks.isNotEmpty) ...[
                const SizedBox(width: 8),
                Text(
                  '${number.format(count)} / ${number.format(tasks.length)}',
                  key: const ValueKey('plan-progress'),
                  style: context._title.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: context.palette.mint,
                  ),
                ),
                const SizedBox(width: 9),
                SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(
                    value: ratio,
                    strokeWidth: 3,
                    strokeCap: StrokeCap.round,
                    color: context.palette.mint,
                    backgroundColor: context.palette.border,
                    semanticsLabel: s.planCompleted,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragEnd: (details) {
              final speed = details.primaryVelocity ?? 0;
              if (speed.abs() > 80) _changeWeek(rtl ? speed > 0 : speed < 0);
            },
            child: Row(
              children: [
                for (int i = 0; i < 7; i++)
                  Expanded(
                    child: _day(
                      context,
                      _offset(start, i),
                      number,
                      short,
                      long,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _day(
    BuildContext context,
    DateTime date,
    NumberFormat number,
    DateFormat short,
    DateFormat long,
  ) {
    final isSelected = date == selected;
    final enabled = !date.isBefore(_earliest) && !date.isAfter(_latest);
    final items = week[date] ?? const <PlanOccurrence>[];
    final done = items.where((task) => task.done).length;
    final color = done == items.length
        ? context.palette.mint
        : context.palette.accent;
    final radius = BorderRadius.circular(context.palette.dateRadius);
    final id = date.toIso8601String().split('T').first;
    return Semantics(
      label: long.format(date),
      selected: isSelected,
      button: true,
      enabled: enabled,
      value: items.isEmpty
          ? null
          : '${number.format(done)} / ${number.format(items.length)}',
      child: InkWell(
        key: ValueKey('plan-day-$id'),
        borderRadius: radius,
        onTap: enabled ? () => onSelect(date) : null,
        child: ExcludeSemantics(
          child: Opacity(
            opacity: enabled ? 1 : .4,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Center(
                child: Ink(
                  width: 46,
                  padding: const EdgeInsets.fromLTRB(2, 6, 2, 7),
                  decoration: BoxDecoration(
                    color: isSelected ? context.palette.accent : null,
                    borderRadius: radius,
                  ),
                  child: Column(
                    children: [
                      SizedBox(
                        height: 17,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            short.format(date),
                            style: context._meta.copyWith(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: isSelected
                                  ? context.palette.onAccent
                                  : context.palette.muted,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 25,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            number.format(date.day),
                            style: context._title.copyWith(
                              fontSize: 18,
                              fontWeight: isSelected
                                  ? FontWeight.w800
                                  : FontWeight.w700,
                              color: isSelected
                                  ? context.palette.onAccent
                                  : date == today
                                  ? context.palette.accent
                                  : context.palette.text,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      SizedBox.square(
                        dimension: 5,
                        child: items.isEmpty
                            ? null
                            : DecoratedBox(
                                key: ValueKey('plan-dot-$id'),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isSelected
                                      ? context.palette.onAccent
                                      : color,
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
