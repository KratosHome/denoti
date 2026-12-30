part of 'insights.dart';

Future<void> showOlderDrafts(
  BuildContext context,
  JournalStore store,
  List<DateTime> dates,
) {
  final s = Strings.of(context);
  final format = DateFormat.yMMMMEEEEd(s.localeName);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: context.palette.raised,
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (sheet) => SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            title: Text(s.dayOlderDrafts, style: sheet.palette.heading),
            subtitle: Text(s.dayReadOnlyHint, style: sheet.palette.sub),
            trailing: IconButton(
              tooltip: s.close,
              icon: const Icon(Icons.close_rounded),
              onPressed: () => Navigator.pop(sheet),
            ),
          ),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
              itemCount: dates.length,
              itemBuilder: (_, i) => ListTile(
                key: ValueKey(('older-draft', dates[i])),
                title: Text(format.format(dates[i])),
                leading: Icon(
                  Icons.edit_note_rounded,
                  color: sheet.palette.gold,
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => _viewDraft(sheet, store, dates[i]),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

Future<void> _viewDraft(
  BuildContext context,
  JournalStore store,
  DateTime date,
) {
  final s = Strings.of(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: context.palette.raised,
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (sheet) => SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    DateFormat.yMMMMd(s.localeName).format(date),
                    style: sheet.palette.heading,
                  ),
                ),
                IconButton(
                  tooltip: s.close,
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(sheet),
                ),
              ],
            ),
            Text(
              s.dayReadOnly,
              style: sheet.palette.sub.copyWith(color: sheet.palette.accent),
            ),
            const SizedBox(height: 16),
            _DraftContent(store: store, day: date),
          ],
        ),
      ),
    ),
  );
}

class _DraftContent extends StatelessWidget {
  const _DraftContent({required this.store, required this.day});
  final JournalStore store;
  final DateTime day;
  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final s = Strings.of(context);
    final number = NumberFormat.decimalPattern(s.localeName);
    final DaySnapshot? draft;
    final List<Area> areas;
    try {
      draft = store.readDraft(day);
      areas = store.listAreas();
    } on Object {
      return Text(s.readError, style: palette.sub);
    }
    if (draft == null) return Text(s.noEntry, style: palette.sub);
    return SelectionArea(
      child: _panel(
        context,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (draft.entry.mood case final mood?)
              Text(
                _mood(s, mood),
                style: palette.heading.copyWith(color: palette.mood(mood)),
              ),
            if (draft.entry.note.isNotEmpty)
              Text(draft.entry.note, style: palette.sub.copyWith(fontSize: 16)),
            if (draft.attachments.isNotEmpty)
              DayMedia(store: store, day: day, attachments: draft.attachments),
            for (final area in areas.where((a) => a.visible))
              if (draft.areas[area.id] case final value? when !value.isEmpty)
                _areaPreview(
                  context,
                  s,
                  number,
                  area,
                  _AreaRecord(area.id, value),
                  compact: false,
                  full: true,
                ),
            if (!draft.hasJournalEntry) Text(s.noEntry, style: palette.sub),
          ],
        ),
      ),
    );
  }
}
