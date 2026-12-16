part of 'plans_page.dart';

class _CustomRepeat extends StatefulWidget {
  const _CustomRepeat({required this.start, required this.initial, this.times});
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
    final value = await _pickEnd(context, widget.start, _until, _count);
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
    final times = widget.times;
    final upcoming = !valid || rule == null
        ? <DateTime>[]
        : times == null
        ? rule.datesBetween(start, start, _latest).take(4).toList()
        : upcomingReminders(
            ReminderItem(
              id: 0,
              draft: ReminderDraft(
                title: s.reminderLabel,
                start: start,
                times: times,
                rule: rule,
              ),
            ),
            DateTime.now(),
          ).map((alert) => alert.date).toList();
    String preview(DateFormat format, DateTime date) => times == null
        ? format.format(date)
        : '${format.format(date)} · ${_time(context, date.hour * 60 + date.minute)}';
    final format =
        upcoming.isNotEmpty && upcoming.last.year != upcoming.first.year
        ? DateFormat.yMMMd(s.localeName)
        : DateFormat.MMMd(s.localeName);
    return _RepeatPage(
      title: s.repeatCustom,
      action: s.repeatApply,
      actionKey: 'repeat-apply',
      onApply: valid ? () => Navigator.pop(context, rule) : null,
      children: [
        _Segments<RepeatUnit>(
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
                  Text(s.repeatEvery, style: _meta.copyWith(fontSize: 15)),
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
                        }, style: _title),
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
          Text(s.repeatOnDays, style: _title),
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
          Text(s.repeatDayOfMonth, style: _title),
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
          _RepeatNote(s.repeatShortMonth),
        ],
        const SizedBox(height: 20),
        _ScheduleLink(
          id: 'repeat-end',
          icon: Icons.event_available_rounded,
          label: s.repeatEnd,
          color: _mint,
          detail: _endText(s, _until, _count),
          onTap: _chooseEnd,
        ),
        if (rule != null) ...[
          const SizedBox(height: 16),
          if (valid)
            _RepeatSummary(
              label: s.repeatSchedule,
              value: _ruleName(s, rule, start),
              detail: upcoming.isEmpty
                  ? s.noReminderTimes
                  : '${s.repeatUpcoming}\n${upcoming.map((d) => preview(format, d)).join(times == null ? '  ·  ' : '\n')}',
            )
          else
            _RepeatNote(s.repeatNoDates, error: true),
        ],
      ],
    );
  }
}

class _RepeatSummary extends StatelessWidget {
  const _RepeatSummary({required this.label, required this.value, this.detail});
  final String label, value;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xff142d33),
        border: Border.all(color: const Color(0xff24504e)),
        borderRadius: BorderRadius.circular(19),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.sync_rounded, color: _mint, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: _meta.copyWith(color: _mint)),
                  const SizedBox(height: 5),
                  Text(value, style: _title),
                  if (detail case final text?) ...[
                    const SizedBox(height: 6),
                    Text(text, style: _meta.copyWith(color: _mint)),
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
