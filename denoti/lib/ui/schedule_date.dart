part of 'plans_page.dart';

Future<DateTime?> _pickScheduleDate(
  BuildContext context, {
  required DateTime start,
  required DateTime? until,
  required bool choosingEnd,
  DateTime? earliest,
  Recurrence? rule,
  List<int>? times,
}) {
  final first = choosingEnd ? start : earliest ?? _earliest;
  final s = Strings.of(context);
  if (!choosingEnd && rule?.repeating != true) {
    return showDatePicker(
      context: context,
      currentDate: JournalClock.now(),
      initialDate: start,
      firstDate: first,
      lastDate: _latest,
      helpText: s.startDate,
      cancelText: s.cancel,
      confirmText: s.done,
    );
  }
  var selected = choosingEnd ? until ?? start : start;
  final title = choosingEnd ? s.scheduleEndTitle : s.startDate;
  final format = DateFormat.yMMMMd(s.localeName);
  return Navigator.push<DateTime>(
    context,
    MaterialPageRoute(
      builder: (_) => StatefulBuilder(
        builder: (context, update) {
          final from = choosingEnd ? start : selected;
          DateTime? last = choosingEnd ? selected : until;
          if (!choosingEnd &&
              rule?.count != null &&
              rule!.onOrAfter(from, from) != null) {
            last = _repeatDates(
              rule,
              from,
              times,
              wholeSeries: true,
            ).lastOrNull;
          }
          final invalid =
              last != null && DateUtils.dateOnly(last).isBefore(from);
          Future<void> typeDate() async {
            final value = await showDatePicker(
              context: context,
              currentDate: JournalClock.now(),
              initialEntryMode: DatePickerEntryMode.input,
              initialDate: selected,
              firstDate: first,
              lastDate: _latest,
              helpText: title,
              cancelText: s.cancel,
              confirmText: s.done,
            );
            if (context.mounted && value != null) {
              update(() => selected = value);
            }
          }

          return _RepeatPage(
            title: title,
            action: s.done,
            actionKey: 'repeat-date-save',
            onApply: invalid ? null : () => Navigator.pop(context, selected),
            children: [
              Semantics(
                liveRegion: true,
                key: const ValueKey('repeat-date-bounds'),
                child: _RepeatGroup(
                  children: [
                    _ReminderLine(
                      id: 'repeat-date-start',
                      icon: choosingEnd
                          ? Icons.calendar_today_outlined
                          : Icons.edit_calendar_outlined,
                      label: s.startDate,
                      value: format.format(from),
                      color: choosingEnd
                          ? context.palette.muted
                          : context.palette.accent,
                      onTap: choosingEnd ? null : typeDate,
                    ),
                    _ReminderLine(
                      id: 'repeat-date-end',
                      icon: choosingEnd
                          ? Icons.edit_calendar_outlined
                          : Icons.event_available_outlined,
                      label: s.endDate,
                      value: last != null
                          ? format.format(last)
                          : rule?.count != null
                          ? s.repeatNoDates
                          : s.repeatUnlimited,
                      color: choosingEnd
                          ? context.palette.mint
                          : context.palette.muted,
                      onTap: choosingEnd ? typeDate : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Material(
                color: context.palette.surface,
                shape: context._shape,
                clipBehavior: Clip.antiAlias,
                child: CalendarDatePicker(
                  key: ValueKey(selected),
                  currentDate: JournalClock.now(),
                  initialDate: selected,
                  firstDate: first,
                  lastDate: _latest,
                  onDateChanged: (day) => update(() => selected = day),
                ),
              ),
              const SizedBox(height: 16),
              _RepeatNote(
                invalid
                    ? s.scheduleStartInvalid
                    : choosingEnd
                    ? s.scheduleEndHint
                    : s.scheduleStartHint,
                error: invalid,
              ),
            ],
          );
        },
      ),
    ),
  );
}
