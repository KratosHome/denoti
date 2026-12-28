part of 'notes_page.dart';

class DayNotesButton extends StatelessWidget {
  const DayNotesButton({
    super.key,
    required this.store,
    required this.day,
    this.count,
    this.sourceThrough,
    this.showDate = true,
    this.inline = false,
  });

  final JournalStore store;
  final DateTime day;
  final DateTime? sourceThrough;
  final int? count;
  final bool showDate;
  final bool inline;

  @override
  Widget build(BuildContext context) {
    if (count != null) return _row(context, count);
    return ValueListenableBuilder(
      valueListenable: store.noteDaysRevision,
      builder: (context, _, _) {
        int? total;
        try {
          total =
              store.noteCountsBetween(
                day,
                day,
                through: sourceThrough,
              )[DateUtils.dateOnly(day)] ??
              0;
        } on Object {
          // The list can retry the read without blocking the journal.
        }
        return _row(context, total);
      },
    );
  }

  Widget _row(BuildContext context, int? total) {
    final palette = context.palette;
    final s = Strings.of(context);
    final iso = day.toIso8601String().split('T').first;
    final row = InkWell(
      key: ValueKey('day-notes-$iso'),
      onTap: () => _showNotes(
        context,
        store,
        _NoteScope(day, sourceThrough: sourceThrough),
      ),
      child: Padding(
        padding: inline
            ? const EdgeInsetsDirectional.fromSTEB(16, 15, 10, 15)
            : const EdgeInsetsDirectional.fromSTEB(15, 12, 10, 12),
        child: Row(
          children: [
            Icon(Icons.note_alt_outlined, color: palette.blue, size: 21),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.notesForDay,
                    style: palette.label.copyWith(fontSize: 15),
                  ),
                  if (showDate) ...[
                    const SizedBox(height: 3),
                    Text(
                      DateFormat.yMMMMd(s.localeName).format(day),
                      style: palette.meta,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (total != null)
              Container(
                key: ValueKey('day-notes-count-$iso'),
                alignment: Alignment.center,
                constraints: const BoxConstraints(minWidth: 26, minHeight: 26),
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(13),
                  color: palette.softAccent,
                ),
                child: Text(
                  MaterialLocalizations.of(context).formatDecimal(total),
                  style: palette.label.copyWith(
                    color: palette.accent,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            const SizedBox(width: 4),
            Icon(Icons.chevron_right_rounded, size: 22, color: palette.muted),
          ],
        ),
      ),
    );
    if (inline) return row;
    return Material(
      color: palette.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(palette.radius),
        side: BorderSide(color: palette.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: row,
    );
  }
}
