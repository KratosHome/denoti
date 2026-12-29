part of 'notes_page.dart';

class _NoteScope {
  _NoteScope(
    DateTime date, {
    this.area,
    this.sourceThrough,
    this.allDates = false,
  }) : day = DateUtils.dateOnly(date),
       task = null;

  _NoteScope.task(_TaskTarget target, {bool series = false})
    : task = target,
      area = null,
      sourceThrough = null,
      day = target.item?.date ?? target.series.firstDate,
      allDates = series || target.item == null;

  final DateTime day;
  final DateTime? sourceThrough;
  final Area? area;
  final _TaskTarget? task;
  final bool allDates;

  String get prefix => task != null
      ? 'task-notes'
      : area != null
      ? 'area-notes'
      : 'day-notes';
  bool get isDay => area == null && task == null;
  bool get canFilter =>
      task == null || task!.item?.supportsNoteOccurrences == true;
  // An occurrence's schedule date is independent of an explicit calendar link.
  DateTime? get filterDay => allDates || task != null ? null : day;
  NoteTaskLink? get taskLink {
    final target = task;
    if (target == null) return null;
    return (planId: target.id, day: target.repeating && !allDates ? day : null);
  }

  NoteLinks get initialLinks =>
      NoteLinks(areas: [?area?.id], days: [?filterDay], tasks: [?taskLink]);

  _NoteScope withFilter(bool all) => task == null
      ? _NoteScope(day, area: area, allDates: all, sourceThrough: sourceThrough)
      : _NoteScope.task(task!, series: all);

  bool matches(JournalNote note) {
    if (taskLink case final link?) return note.links.tasks.contains(link);
    return (area == null || note.links.areas.contains(area!.id)) &&
        (allDates || note.links.days.contains(day));
  }

  void setLinked(JournalStore store, int noteId, {required bool linked}) {
    if (taskLink case final link?) {
      store.setNoteTask(noteId, link, linked: linked);
    } else if (area != null) {
      store.setNoteArea(
        noteId,
        area!.id,
        linked: linked,
        day: linked ? filterDay : null,
      );
    } else {
      store.setNoteDay(noteId, day, linked: linked);
    }
  }
}

Future<void> _showNotes(
  BuildContext context,
  JournalStore store,
  _NoteScope scope, {
  int? returnToNote,
}) {
  FocusScope.of(context).unfocus();
  return Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) => Scaffold(
        body: NotesPage._scoped(
          store: store,
          scope: scope,
          returnToNote: returnToNote,
        ),
      ),
    ),
  );
}

class _NotesFilter extends StatelessWidget {
  const _NotesFilter({
    required this.scope,
    required this.counts,
    required this.onChanged,
  });
  final _NoteScope scope;
  final ({int first, int second})? counts;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final s = Strings.of(context);
    final all = scope.allDates;
    final (first, second) = switch ((scope.task, scope.area)) {
      (_TaskTarget(), _) => (s.notesThisOccurrence, s.noteLinkSeries),
      (_, Area()) => (
        s.notesOnDate(
          (scope.day.year == JournalClock.now().year
                  ? DateFormat.MMMMd(s.localeName)
                  : DateFormat.yMMMd(s.localeName))
              .format(scope.day),
        ),
        s.notesAllInArea,
      ),
      _ => (s.notesForDayFilter, s.notesAll),
    };
    Widget label(bool allDates) {
      final counts = this.counts;
      final text = Text(
        allDates ? second : first,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      );
      if (counts == null) return text;
      final count = allDates ? counts.second : counts.first;
      final key = scope.task != null
          ? (allDates ? 'task-series-count' : 'task-occurrence-count')
          : (allDates ? 'area-total' : 'area-for-day');
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: text),
          const SizedBox(width: 6),
          DecoratedBox(
            decoration: BoxDecoration(
              color: palette.blue.withValues(alpha: .13),
              borderRadius: BorderRadius.circular(7),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              child: Text(
                MaterialLocalizations.of(context).formatDecimal(count),
                key: ValueKey(key),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      );
    }

    return Material(
      color: palette.surface,
      borderRadius: BorderRadius.circular(15),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          children: [
            for (final value in [false, true])
              Expanded(
                child: Semantics(
                  selected: value == all,
                  child: TextButton(
                    key: ValueKey(
                      '${scope.prefix}-${value ? 'all' : 'filter'}',
                    ),
                    style: TextButton.styleFrom(
                      backgroundColor: value == all ? palette.softAccent : null,
                      foregroundColor: value == all
                          ? palette.accent
                          : palette.muted,
                      minimumSize: const Size(0, 40),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 8,
                      ),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => onChanged(value),
                    child: label(value),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

Future<bool> _confirmUnlink(BuildContext context, _NoteScope scope) async {
  final s = Strings.of(context);
  final date = DateFormat.yMMMd(s.localeName).format(scope.day);
  final (target, hint) = switch ((scope.task, scope.area)) {
    (final task?, _) when scope.allDates => (
      '${task.series.title} · ${s.noteLinkSeries}',
      s.notesUnlinkSeriesHint,
    ),
    (final task?, _) => ('${task.plan.title} · $date', s.notesUnlinkTaskHint),
    (_, final area?) => (areaTitle(s, area), s.notesUnlinkAreaHint),
    _ => (date, s.notesUnlinkDayHint),
  };
  return await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          scrollable: true,
          backgroundColor: dialog.palette.surface,
          title: Text('${s.noteUnlink} · $target'),
          content: Text(hint),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog),
              child: Text(s.cancel),
            ),
            TextButton(
              key: ValueKey('${scope.prefix}-unlink-confirm'),
              onPressed: () => Navigator.pop(dialog, true),
              child: Text(s.noteUnlink),
            ),
          ],
        ),
      ) ??
      false;
}

class _LinkedNoteActions extends StatelessWidget {
  const _LinkedNoteActions({
    required this.scope,
    required this.onCreate,
    required this.onLink,
  });
  final _NoteScope scope;
  final VoidCallback onCreate, onLink;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final s = Strings.of(context);
    Widget button(bool create) => FilledButton(
      key: ValueKey(create ? 'note-create' : '${scope.prefix}-existing'),
      onPressed: create ? onCreate : onLink,
      style: FilledButton.styleFrom(
        backgroundColor: create ? palette.accent : palette.field,
        foregroundColor: create ? palette.onAccent : palette.accent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        minimumSize: const Size(0, 50),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        textStyle: palette.label.copyWith(fontFamily: 'Manrope'),
      ),
      child: Text(
        create ? s.notesCreateHere : s.notesLinkExisting,
        textAlign: TextAlign.center,
      ),
    );
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(20, 8, 20, 14),
      child: LayoutBuilder(
        builder: (context, bounds) => bounds.maxWidth >= 480
            ? Row(
                children: [
                  Expanded(child: button(false)),
                  const SizedBox(width: 12),
                  Expanded(child: button(true)),
                ],
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  button(false),
                  const SizedBox(height: 10),
                  button(true),
                ],
              ),
      ),
    );
  }
}
