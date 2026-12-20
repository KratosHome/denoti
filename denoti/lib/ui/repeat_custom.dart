part of 'plans_page.dart';

class _CustomRepeat extends StatefulWidget {
  const _CustomRepeat({
    required this.start,
    required this.initial,
    required this.kind,
    this.times,
  });
  final _RepeatKind kind;
  final List<int>? times;
  final DateTime start;
  final Recurrence initial;
  @override
  State<_CustomRepeat> createState() => _CustomRepeatState();
}

class _CustomRepeatState extends State<_CustomRepeat> {
  late RepeatUnit _unit = widget.initial.repeating
      ? widget.initial.unit
      : RepeatUnit.week;
  late int _interval = widget.initial.interval;
  late final Set<int> _days = widget.initial.weekdays.isEmpty
      ? {widget.start.weekday}
      : {...widget.initial.weekdays};
  late int _monthDay = widget.initial.monthDay ?? widget.start.day;
  late int? _ordinal = widget.initial.ordinal;
  late Set<int>? _ordinalDays = widget.initial.ordinal == null
      ? null
      : widget.initial.weekdays;
  Set<int> get _monthWeekdays =>
      _ordinalDays ?? (_days.isEmpty ? {widget.start.weekday} : _days);
  late DateTime? _until = widget.initial.until;
  late int? _count = widget.initial.count;

  Recurrence? get _rule {
    if (_unit == RepeatUnit.week && _days.isEmpty) return null;
    final monthly = _unit == RepeatUnit.month;
    return Recurrence(
      unit: _unit,
      interval: _interval,
      weekdays: switch (_unit) {
        RepeatUnit.week => _days,
        RepeatUnit.month when _ordinal != null => _monthWeekdays,
        _ => const {},
      },
      monthDay: switch (_unit) {
        RepeatUnit.month when _ordinal == null => _monthDay,
        RepeatUnit.year when widget.initial.unit == RepeatUnit.year =>
          widget.initial.monthDay,
        _ => null,
      },
      ordinal: monthly ? _ordinal : null,
      until: _until,
      count: _count,
    );
  }

  Future<void> _chooseOrdinal() async {
    final value = await _pickOrdinal(context, _ordinal ?? 1, _monthWeekdays);
    if (!mounted || value == null) return;
    setState(() {
      _ordinal = value.ordinal;
      _ordinalDays = value.weekdays;
    });
  }

  Future<void> _chooseEnd() async {
    final value = await _pickEnd(
      context,
      widget.start,
      _until,
      _count,
      rule: _rule,
      kind: widget.kind,
      times: widget.times,
    );
    if (!mounted || value == null) return;
    setState(() {
      _until = value.until;
      _count = value.count;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final rule = _rule;
    final start = widget.start;
    final date = DateFormat.yMMMEd(s.localeName);
    final valid = rule?.onOrAfter(start, start) != null;
    return _RepeatPage(
      title: s.repeatCustom,
      action: s.repeatApply,
      actionKey: 'repeat-apply',
      onApply: valid ? () => Navigator.pop(context, rule) : null,
      children: [
        JournalSegments<RepeatUnit>(
          prefix: 'repeat-unit',
          options: {
            RepeatUnit.day: s.repeatDays,
            RepeatUnit.week: s.repeatWeeks,
            RepeatUnit.month: s.repeatMonths,
            RepeatUnit.year: s.repeatYears,
          },
          selected: _unit,
          onChanged: (unit) => setState(() => _unit = unit),
        ),
        const SizedBox(height: 16),
        _RepeatGroup(
          children: [
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.repeatEvery,
                    style: context._meta.copyWith(fontSize: 15),
                  ),
                  const SizedBox(height: 7),
                  Row(
                    children: [
                      _Stepper(
                        id: 'repeat-interval',
                        value: _interval,
                        onChanged: (value) => setState(() => _interval = value),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(switch (_unit) {
                          RepeatUnit.day => s.repeatDayUnit,
                          RepeatUnit.week => s.repeatWeekUnit,
                          RepeatUnit.month => s.repeatMonthUnit,
                          RepeatUnit.year => s.repeatYearUnit,
                          RepeatUnit.once => throw StateError(
                            'Expected a repeating unit',
                          ),
                        }, style: context._title),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        if (_unit == RepeatUnit.week) ...[
          Text(s.repeatOnDays, style: context._title),
          const SizedBox(height: 12),
          _Weekdays(
            prefix: 'repeat-weekday',
            selected: _days,
            onTap: (day) => setState(() {
              if (!_days.remove(day)) _days.add(day);
            }),
          ),
          const SizedBox(height: 12),
          _RepeatNote(
            rule == null ? s.planChooseDays : s.repeatMonday,
            error: rule == null,
          ),
        ] else if (_unit == RepeatUnit.month) ...[
          Text(s.repeatDayOfMonth, style: context._title),
          const SizedBox(height: 12),
          _RepeatGroup(
            children: [
              _RepeatOption(
                id: 'repeat-by-date',
                label: s.repeatByDate,
                leadingRadio: true,
                selected: _ordinal == null,
                onTap: () => setState(() => _ordinal = null),
              ),
              if (_ordinal == null)
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: _Stepper(
                    id: 'repeat-month-day',
                    value: _monthDay,
                    max: 31,
                    onChanged: (value) => setState(() => _monthDay = value),
                  ),
                ),
              _RepeatOption(
                id: 'repeat-by-weekday',
                label: s.repeatByWeekday,
                leadingRadio: true,
                selected: _ordinal != null,
                arrow: true,
                detail: _ordinal == null
                    ? null
                    : _ordinalLabel(s, _ordinal!, _monthWeekdays),
                onTap: _chooseOrdinal,
              ),
            ],
          ),
        ] else
          _RepeatNote('${s.startDate} · ${date.format(start)}'),
        if (rule != null && _canClamp(rule, start)) ...[
          const SizedBox(height: 12),
          _RepeatNote(widget.kind.shortMonth(s)),
        ],
        const SizedBox(height: 20),
        _ScheduleLink(
          id: 'repeat-end',
          icon: Icons.event_available_rounded,
          label: s.repeatEnd,
          color: context.palette.mint,
          detail: _endText(s, _until, _count),
          onTap: _chooseEnd,
        ),
        if (rule != null) ...[
          const SizedBox(height: 16),
          if (valid)
            _upcomingSummary(context, rule, start, widget.kind, widget.times)
          else
            _RepeatNote(s.repeatNoDates, error: true),
        ],
      ],
    );
  }
}

Widget _upcomingSummary(
  BuildContext context,
  Recurrence rule,
  DateTime start,
  _RepeatKind kind,
  List<int>? times,
) {
  final s = Strings.of(context);
  final upcoming = _repeatDates(rule, start, times);
  final format =
      upcoming.isNotEmpty && upcoming.last.year != upcoming.first.year
      ? DateFormat.yMMMd(s.localeName)
      : DateFormat.MMMd(s.localeName);
  String preview(DateTime date) => times == null
      ? format.format(date)
      : '${format.format(date)} · ${_time(context, date.hour * 60 + date.minute)}';
  return _RepeatSummary(
    key: const ValueKey('repeat-upcoming'),
    label: s.repeatSchedule,
    value: _ruleName(s, rule, start),
    detail: upcoming.isEmpty
        ? kind.noDates(s)
        : '${s.repeatUpcoming}\n${upcoming.map(preview).join(times == null ? '  ·  ' : '\n')}',
  );
}

class _RepeatSummary extends StatelessWidget {
  const _RepeatSummary({
    super.key,
    required this.label,
    required this.value,
    this.detail,
  });
  final String label, value;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          context.palette.mint.withValues(alpha: .08),
          context.palette.surface,
        ),
        border: Border.all(color: context.palette.mint.withValues(alpha: .3)),
        borderRadius: BorderRadius.circular(19),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.sync_rounded, color: context.palette.mint, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: context._meta.copyWith(color: context.palette.mint),
                  ),
                  const SizedBox(height: 5),
                  Text(value, style: context._title),
                  if (detail case final text?) ...[
                    const SizedBox(height: 6),
                    Text(
                      text,
                      style: context._meta.copyWith(
                        color: context.palette.mint,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
