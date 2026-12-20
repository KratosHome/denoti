part of 'plans_page.dart';

typedef _EndChoice = ({DateTime? until, int? count});
typedef _OrdinalChoice = ({int ordinal, Set<int> weekdays});

enum _EndMode { never, until, count }

Recurrence _withEnd(Recurrence rule, _EndChoice end) => Recurrence(
  unit: rule.unit,
  interval: rule.interval,
  weekdays: rule.weekdays,
  monthDay: rule.monthDay,
  ordinal: rule.ordinal,
  until: end.until,
  count: end.count,
);

Future<_EndChoice?> _pickEnd(
  BuildContext context,
  DateTime start,
  DateTime? until,
  int? count, {
  required Recurrence? rule,
  required _RepeatKind kind,
  required List<int>? times,
}) {
  var mode = switch ((until, count)) {
    (DateTime(), _) => _EndMode.until,
    (_, int()) => _EndMode.count,
    _ => _EndMode.never,
  };
  var limit = count ?? 10;
  final firstDate = DateUtils.dateOnly(start);
  var date = until == null ? null : DateUtils.dateOnly(until);
  if (date != null && (date.isBefore(firstDate) || date.isAfter(_latest))) {
    date = null;
  }
  return Navigator.of(context).push<_EndChoice>(
    MaterialPageRoute(
      builder: (_) => StatefulBuilder(
        builder: (context, update) {
          final s = Strings.of(context);
          final selectedDate = date;
          Future<void> chooseDate() async {
            final selected = await _pickScheduleDate(
              context,
              start: firstDate,
              until: selectedDate,
              choosingEnd: true,
            );
            if (selected == null || !context.mounted) return;
            update(() {
              mode = _EndMode.until;
              date = selected;
            });
          }

          final choice = (
            until: mode == _EndMode.until ? selectedDate : null,
            count: mode == _EndMode.count ? limit : null,
          );
          final candidate = rule == null ? null : _withEnd(rule, choice);
          final invalid =
              (mode == _EndMode.until && selectedDate == null) ||
              (candidate != null &&
                  candidate.onOrAfter(firstDate, firstDate) == null);
          return _RepeatPage(
            title: s.repeatEnd,
            action: s.done,
            actionKey: 'repeat-end-done',
            onApply: invalid
                ? null
                : () => Navigator.pop<_EndChoice>(context, choice),
            children: [
              Text(
                s.repeatEndTitle,
                style: context._title.copyWith(fontSize: 19),
              ),
              const SizedBox(height: 16),
              _RepeatGroup(
                children: [
                  _RepeatOption(
                    id: 'repeat-end-never',
                    label: s.repeatNever,
                    leadingRadio: true,
                    selected: mode == _EndMode.never,
                    onTap: () => update(() => mode = _EndMode.never),
                  ),
                  KeyedSubtree(
                    key: const ValueKey('repeat-until-date'),
                    child: _RepeatOption(
                      id: 'repeat-end-until',
                      label: s.repeatUntil,
                      detail: selectedDate != null
                          ? DateFormat.yMMMMd(s.localeName).format(selectedDate)
                          : s.scheduleChooseEnd,
                      selected: mode == _EndMode.until,
                      arrow: true,
                      onTap: chooseDate,
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _RepeatOption(
                        id: 'repeat-end-count',
                        label: s.repeatCount,
                        leadingRadio: true,
                        selected: mode == _EndMode.count,
                        onTap: () => update(() => mode = _EndMode.count),
                      ),
                      Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          50,
                          0,
                          16,
                          16,
                        ),
                        child: _Stepper(
                          id: 'repeat-count',
                          value: limit,
                          onChanged: (value) => update(() {
                            mode = _EndMode.count;
                            limit = value;
                          }),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (invalid)
                _RepeatNote(s.repeatNoDates, error: true)
              else
                _RepeatNote(switch (mode) {
                  _EndMode.until => s.repeatInclusive,
                  _EndMode.count => kind.countHint(s),
                  _EndMode.never => s.repeatUnlimited,
                }),
              if (!invalid && mode == _EndMode.count && candidate != null) ...[
                const SizedBox(height: 16),
                _countSummary(context, candidate, firstDate, kind, times),
              ],
            ],
          );
        },
      ),
    ),
  );
}

Widget _countSummary(
  BuildContext context,
  Recurrence rule,
  DateTime start,
  _RepeatKind kind,
  List<int>? times,
) {
  final s = Strings.of(context);
  final dates = _repeatDates(rule, start, times, wholeSeries: true);
  if (dates.isEmpty) return _RepeatNote(kind.noDates(s), error: true);
  final last = dates.last;
  final day = DateFormat.yMMMMd(s.localeName).format(last);
  final number = NumberFormat.decimalPattern(s.localeName);
  return Semantics(
    liveRegion: true,
    child: _RepeatSummary(
      key: const ValueKey('repeat-count-summary'),
      label: switch (kind) {
        _RepeatKind.task => s.repeatEnd,
        _RepeatKind.reminder => s.repeatLastAlert,
        _RepeatKind.alarm => s.repeatLastAlarm,
      },
      value: times == null
          ? day
          : '$day · ${_time(context, last.hour * 60 + last.minute)}',
      detail: kind == _RepeatKind.reminder
          ? s.repeatSlotsPerDay(
              number.format(times!.length),
              number.format(dates.map(DateUtils.dateOnly).toSet().length),
            )
          : null,
    ),
  );
}

Future<_OrdinalChoice?> _pickOrdinal(
  BuildContext context,
  int ordinal,
  Set<int> weekdays,
) {
  var position = ordinal;
  final days = {...weekdays};
  return Navigator.of(context).push<_OrdinalChoice>(
    MaterialPageRoute(
      builder: (_) => StatefulBuilder(
        builder: (context, update) {
          final s = Strings.of(context);
          return _RepeatPage(
            title: s.repeatDayOfMonth,
            action: s.done,
            actionKey: 'repeat-ordinal-done',
            onApply: days.isEmpty
                ? null
                : () => Navigator.pop<_OrdinalChoice>(context, (
                    ordinal: position,
                    weekdays: days,
                  )),
            children: [
              Text(s.repeatOrdinal, style: context._title),
              const SizedBox(height: 14),
              _RepeatGroup(
                children: [
                  for (final index in const [1, 2, 3, 4, -1])
                    _RepeatOption(
                      id: 'repeat-ordinal-$index',
                      label: _ordinalName(s, index),
                      selected: position == index,
                      onTap: () => update(() => position = index),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              Text(s.repeatOnDays, style: context._title),
              const SizedBox(height: 12),
              _Weekdays(
                prefix: 'repeat-month-weekday',
                selected: days,
                onTap: (day) => update(() {
                  if (!days.remove(day)) days.add(day);
                }),
              ),
              const SizedBox(height: 24),
              if (days.isEmpty)
                _RepeatNote(s.planChooseDays, error: true)
              else
                _RepeatSummary(
                  label: s.repeatDayOfMonth,
                  value: _ordinalLabel(s, position, days),
                ),
            ],
          );
        },
      ),
    ),
  );
}
