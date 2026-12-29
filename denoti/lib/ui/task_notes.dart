part of 'notes_page.dart';

Future<void> showTaskNotes(
  BuildContext context,
  JournalStore store,
  PlanOccurrence item,
) => _showNotes(context, store, _NoteScope.task(_TaskTarget(item)));

class _TaskTarget {
  _TaskTarget(PlanOccurrence occurrence)
    : id = occurrence.id,
      series = occurrence.series,
      item = occurrence;

  // An ended series can have no remaining unskipped dates. Keep its notes
  // readable and detachable without inventing an occurrence.
  _TaskTarget.ended(this.id, this.series) : item = null;

  final int id;
  final PlanDraft series;
  final PlanOccurrence? item;

  bool get repeating => item?.supportsNoteOccurrences ?? true;
  PlanDraft get plan => item?.plan ?? series;
}

Future<PlanOccurrence?> _pickOccurrence(
  BuildContext context,
  JournalStore store,
  PlanOccurrence item,
) async {
  final s = Strings.of(context);
  final months = <DateTime, Set<DateTime>>{};
  bool scheduled(DateTime date) {
    final start = DateTime(date.year, date.month);
    final dates = months.putIfAbsent(
      start,
      () => store.noteTaskDates(
        item.id,
        start,
        DateTime(date.year, date.month + 1, 0),
      ),
    );
    return dates.contains(date);
  }

  final date = await showDatePicker(
    context: context,
    currentDate: JournalClock.now(),
    initialDate: item.date,
    firstDate: DateTime(item.date.year < 1900 ? item.date.year : 1900),
    lastDate: DateTime(9999, 12, 31),
    selectableDayPredicate: scheduled,
    helpText: s.notesTaskCalendarHint,
    confirmText: s.done,
    cancelText: s.cancel,
  );
  if (date == null || !context.mounted) return null;
  return store.noteTaskOccurrence((planId: item.id, day: date));
}

class _TaskHeader extends StatelessWidget {
  const _TaskHeader({
    required this.target,
    required this.series,
    required this.choosing,
    required this.onPickDate,
    required this.onPickTask,
  });

  final _TaskTarget target;
  final bool series, choosing;
  final VoidCallback onPickDate, onPickTask;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final s = Strings.of(context);
    final item = target.item;
    final plan = series ? target.series : target.plan;
    final time = TimeOfDay(hour: plan.minutes ~/ 60, minute: plan.minutes % 60);
    final date = item == null
        ? null
        : DateFormat.yMMMd(s.localeName).format(item.date);
    final detail = [
      if (series) s.noteLinkSeries else ?date,
      if (item != null) time.format(context),
    ].join('  ·  ');
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: InkWell(
                  key: const ValueKey('task-notes-change'),
                  onTap: choosing ? null : onPickTask,
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(11),
                            color: palette.softAccent,
                          ),
                          child: SizedBox.square(
                            dimension: 36,
                            child: Icon(
                              target.repeating
                                  ? Icons.repeat_rounded
                                  : Icons.check_circle_outline_rounded,
                              size: 21,
                              color: palette.accent,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Tooltip(
                                message: plan.title,
                                child: Text(
                                  plan.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: palette.label.copyWith(
                                    color: palette.accent,
                                    fontSize: 18,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(detail, style: palette.meta),
                            ],
                          ),
                        ),
                        if (!choosing)
                          Icon(
                            Icons.expand_more_rounded,
                            color: palette.faint,
                            size: 20,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              if (!choosing && item != null && target.repeating)
                IconButton(
                  key: const ValueKey('task-notes-date'),
                  tooltip: '${s.noteLinkDay} · $date',
                  onPressed: onPickDate,
                  icon: Icon(
                    Icons.calendar_month_outlined,
                    color: palette.blue,
                  ),
                ),
            ],
          ),
          if (item == null || (choosing && target.repeating)) ...[
            const SizedBox(height: 8),
            Text(
              item == null
                  ? s.notesTaskUnavailable
                  : series
                  ? s.notesAttachSeriesHint
                  : s.notesAttachOccurrenceHint,
              style: palette.meta,
            ),
          ],
        ],
      ),
    );
  }
}
