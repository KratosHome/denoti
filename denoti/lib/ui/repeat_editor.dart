part of 'plans_page.dart';

const _workdays = {1, 2, 3, 4, 5};
const _weekend = {6, 7};

// 1 January 2024 was a Monday. Formatting these dates keeps ISO order in all locales.
DateTime _isoWeekday(int day) => DateTime(2024, 1, day);

String _ordinalName(Strings s, int ordinal) => switch (ordinal) {
  1 => s.repeatFirst,
  2 => s.repeatSecond,
  3 => s.repeatThird,
  4 => s.repeatFourth,
  -1 => s.repeatLast,
  _ => throw ArgumentError.value(ordinal),
};

String _weekLabels(Strings s, Set<int> days) {
  final names = DateFormat.E(s.localeName);
  return (days.toList()..sort())
      .map((day) => names.format(_isoWeekday(day)))
      .join(', ');
}

String _ordinalLabel(Strings s, int ordinal, Set<int> days) =>
    '${_ordinalName(s, ordinal)} · ${_weekLabels(s, days)}';

String planScheduleLabel(Strings s, Recurrence rule, DateTime start) {
  final description = _ruleName(s, rule, start);
  return rule.repeating ? '$description · ${_endLabel(s, rule)}' : description;
}

String _ruleName(Strings s, Recurrence rule, DateTime start) {
  final number = NumberFormat.decimalPattern(s.localeName);
  final step = number.format(rule.interval);
  final every = rule.interval == 1;
  switch (rule.unit) {
    case RepeatUnit.once:
      return s.planOnce;
    case RepeatUnit.day:
      return every ? s.planDaily : s.repeatEveryDays(step);
    case RepeatUnit.week:
      final days = rule.weekdays;
      if (every) {
        if (days.length == 7) return s.planDaily;
        if (days.length == 5 && days.containsAll(_workdays)) {
          return s.planWeekdays;
        }
        if (days.length == 2 && days.containsAll(_weekend)) {
          return s.repeatWeekends;
        }
      }
      final labels = _weekLabels(s, days);
      if (every && days.length > 1) return labels;
      return '${every ? s.repeatWeekly : s.repeatEveryWeeks(step)} · $labels';
    case RepeatUnit.month:
      final which = rule.ordinal == null
          ? s.repeatOnDate(number.format(rule.monthDay ?? start.day))
          : _ordinalLabel(s, rule.ordinal!, rule.weekdays);
      return '${every ? s.repeatMonthly : s.repeatEveryMonths(step)} · $which';
    case RepeatUnit.year:
      // Format the original anniversary even when editing a non-leap year.
      final anniversary = DateTime(
        2000,
        start.month,
        rule.monthDay ?? start.day,
      );
      return '${every ? s.repeatYearly : s.repeatEveryYears(step)} · ${DateFormat.MMMd(s.localeName).format(anniversary)}';
  }
}

String _endLabel(Strings s, Recurrence rule) {
  return _endText(s, rule.until, rule.count);
}

String _endText(Strings s, DateTime? until, int? count) {
  if (count != null) {
    return s.repeatAfter(
      NumberFormat.decimalPattern(s.localeName).format(count),
    );
  }
  if (until != null) {
    return s.repeatUpTo(DateFormat.yMMMd(s.localeName).format(until));
  }
  return s.repeatUnlimited;
}

enum _Preset {
  none,
  daily,
  workdays,
  weekends,
  weekly,
  monthly,
  yearly;

  Recurrence rule(DateTime start, Recurrence previous) {
    final unit = switch (this) {
      none => RepeatUnit.once,
      daily => RepeatUnit.day,
      workdays || weekends || weekly => RepeatUnit.week,
      monthly => RepeatUnit.month,
      yearly => RepeatUnit.year,
    };
    return Recurrence(
      unit: unit,
      weekdays: switch (this) {
        workdays => _workdays,
        weekends => _weekend,
        weekly => {start.weekday},
        _ => const {},
      },
      until: this == none ? null : previous.until,
      count: this == none ? null : previous.count,
    );
  }
}

enum _RepeatKind {
  task,
  reminder,
  alarm;

  String shortMonth(Strings s) => switch (this) {
    task => s.repeatShortMonth,
    reminder => s.repeatReminderMonth,
    alarm => s.repeatAlarmMonth,
  };

  String countHint(Strings s) => switch (this) {
    task => s.repeatTaskCount,
    reminder => s.repeatReminderCount,
    alarm => s.repeatAlarmCount,
  };

  String noDates(Strings s) => switch (this) {
    task => s.repeatNoDates,
    reminder => s.noReminderTimes,
    alarm => s.alarmNoNext,
  };
}

// A counted reminder uses one slot per time, not per date. Use the
// scheduler for both the next slots and the last one in the whole series.
List<DateTime> _repeatDates(
  Recurrence rule,
  DateTime start,
  List<int>? times, {
  bool wholeSeries = false,
}) {
  final limit = wholeSeries ? rule.count! : 4;
  if (times == null) {
    return rule.datesBetween(start, start, _latest).take(limit).toList();
  }
  final draft = ReminderDraft(
    title: '',
    start: start,
    times: times,
    rule: rule,
  );
  return upcomingReminders(
    ReminderItem(id: 0, draft: draft),
    wholeSeries
        ? start.subtract(const Duration(seconds: 1))
        : JournalClock.now(),
    limit: limit,
  ).map((alert) => alert.date).toList();
}

class _RepeatEditor extends StatefulWidget {
  const _RepeatEditor({
    required this.start,
    required this.initial,
    this.kind = _RepeatKind.task,
    this.times,
  }) : assert((kind == _RepeatKind.task) == (times == null));
  final _RepeatKind kind;
  final List<int>? times;
  final DateTime start;
  final Recurrence initial;
  @override
  State<_RepeatEditor> createState() => _RepeatEditorState();
}

class _RepeatEditorState extends State<_RepeatEditor> {
  late Recurrence _rule = widget.initial;

  Future<void> _custom() async {
    final result = await Navigator.push<Recurrence>(
      context,
      MaterialPageRoute(
        builder: (_) => _CustomRepeat(
          start: widget.start,
          initial: _rule,
          kind: widget.kind,
          times: widget.times,
        ),
      ),
    );
    if (mounted && result != null) Navigator.pop(context, result);
  }

  Future<void> _end() async {
    final value = await _pickEnd(
      context,
      widget.start,
      _rule.until,
      _rule.count,
      rule: _rule,
      kind: widget.kind,
      times: widget.times,
    );
    if (!mounted || value == null) return;
    setState(() => _rule = _withEnd(_rule, value));
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final start = widget.start;
    final options = [
      (
        _Preset.none,
        s.repeatNone,
        Icons.schedule_rounded,
        context.palette.muted,
      ),
      (
        _Preset.daily,
        s.planDaily,
        Icons.wb_sunny_outlined,
        context.palette.gold,
      ),
      (
        _Preset.workdays,
        s.planWeekdays,
        Icons.work_outline_rounded,
        context.palette.blue,
      ),
      (
        _Preset.weekends,
        s.repeatWeekends,
        Icons.nights_stay_outlined,
        context.palette.mint,
      ),
      (
        _Preset.weekly,
        s.repeatWeekly,
        Icons.event_available_outlined,
        context.palette.blue,
      ),
      (
        _Preset.monthly,
        s.repeatMonthly,
        Icons.calendar_month_rounded,
        context.palette.accent,
      ),
      (
        _Preset.yearly,
        s.repeatYearly,
        Icons.history_rounded,
        context.palette.pink,
      ),
    ];
    final preset = _Preset.values
        .where((p) => p.rule(start, _rule) == _rule)
        .firstOrNull;
    final next = _rule.onOrAfter(start, start);
    final valid = next != null && !next.isAfter(_latest);
    return _RepeatPage(
      title: s.planRepeat,
      action: s.repeatApply,
      actionKey: 'repeat-apply',
      onApply: valid ? () => Navigator.pop(context, _rule) : null,
      children: [
        _RepeatGroup(
          children: [
            for (final (choice, label, icon, color) in options)
              _RepeatOption(
                id: 'repeat-preset-${choice.name}',
                label: label,
                icon: icon,
                color: color,
                selected: choice == preset,
                onTap: () => setState(() => _rule = choice.rule(start, _rule)),
              ),
          ],
        ),
        const SizedBox(height: 14),
        _ScheduleLink(
          id: 'repeat-custom',
          icon: Icons.tune_rounded,
          label: s.repeatCustom,
          detail: preset == null
              ? _ruleName(s, _rule, start)
              : s.repeatCustomHint,
          highlight: true,
          onTap: _custom,
        ),
        const SizedBox(height: 14),
        if (_rule.repeating) ...[
          _ScheduleLink(
            id: 'repeat-end',
            icon: Icons.event_available_rounded,
            label: s.repeatEnd,
            detail: _endLabel(s, _rule),
            color: context.palette.mint,
            onTap: _end,
          ),
          const SizedBox(height: 14),
          if (valid && _canClamp(_rule, start)) ...[
            _RepeatNote(widget.kind.shortMonth(s)),
            const SizedBox(height: 14),
          ],
          if (valid)
            _upcomingSummary(context, _rule, start, widget.kind, widget.times)
          else
            _RepeatNote(s.repeatNoDates, error: true),
        ] else if (widget.kind == _RepeatKind.task)
          _RepeatNote(s.planOnceHint),
      ],
    );
  }
}

bool _canClamp(Recurrence rule, DateTime start) => switch (rule.unit) {
  RepeatUnit.month => rule.ordinal == null && (rule.monthDay ?? start.day) > 28,
  RepeatUnit.year => start.month == 2 && (rule.monthDay ?? start.day) == 29,
  _ => false,
};

class _ScheduleLink extends StatelessWidget {
  const _ScheduleLink({
    required this.id,
    required this.icon,
    required this.label,
    required this.detail,
    required this.onTap,
    this.highlight = false,
    this.color,
    this.end,
  });

  final String id, label, detail;
  final String? end;
  final IconData icon;
  final bool highlight;
  final Color? color;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final color = this.color ?? context.palette.accent;
    return Material(
      color: highlight ? context.palette.softAccent : context.palette.surface,
      shape: highlight
          ? context._shape.copyWith(
              side: BorderSide(
                color: context.palette.accent.withValues(alpha: .40),
              ),
            )
          : context._shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: ValueKey(id),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
          child: Row(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: SizedBox.square(
                  dimension: 36,
                  child: Icon(icon, size: 20, color: color),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: highlight
                          ? context._title.copyWith(color: color)
                          : context._meta,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      detail,
                      style: highlight
                          ? context._meta.copyWith(fontSize: 14)
                          : context._title.copyWith(fontSize: 15),
                    ),
                    if (end != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        end!,
                        style: context._meta.copyWith(
                          color: context.palette.accent,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_rounded,
                color: context.palette.muted,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
