part of 'insights.dart';

Future<void> _showDayDetails(
  BuildContext context,
  DateTime selected,
  _RangeData data,
  DateTime today,
  ValueChanged<DateTime> onEdit, {
  bool allowWeek = true,
}) async {
  final local = data.store.noteSourcesRevision;
  final remote = syncUpdates(data.store);
  final changes = Listenable.merge([local, remote, data.health]);
  var revision = (local.value, remote.value);
  final edit = await Navigator.push<DateTime>(
    context,
    MaterialPageRoute(
      builder: (_) => ListenableBuilder(
        listenable: changes,
        builder: (context, _) {
          final current = (local.value, remote.value);
          if (revision != current) {
            try {
              data = _readRange(
                data.store,
                selected,
                selected,
                health: data.health,
              );
              revision = current;
            } on Object {
              return Scaffold(
                appBar: AppBar(),
                body: Center(child: Text(Strings.of(context).readError)),
              );
            }
          }
          return _ArchiveDay(
            day: selected,
            data: data,
            today: today,
            allowWeek: allowWeek,
          );
        },
      ),
    ),
  );
  if (edit != null &&
      context.mounted &&
      _editable(edit, DateUtils.dateOnly(JournalClock.now()))) {
    onEdit(edit);
  }
}

class _ArchiveDay extends StatelessWidget {
  const _ArchiveDay({
    required this.day,
    required this.today,
    required this.data,
    required this.allowWeek,
  });

  final DateTime day, today;
  final _RangeData data;
  final bool allowWeek;

  Future<void> _week(BuildContext context) async {
    data.health?.archiveWeek(day, today);
    try {
      final edit = await _showArchiveWeek(
        context,
        data.store,
        day,
        today,
        data.health,
      );
      if (context.mounted && edit != null) Navigator.pop(context, edit);
    } finally {
      data.health?.archiveWeek(null, today);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final s = Strings.of(context);
    final entry = data.entries[day];
    final media = data.attachments[day] ?? const <DayAttachment>[];
    final values = data.byDay[day];
    final number = NumberFormat.decimalPattern(s.localeName);
    final areas = [
      for (final area in data.areas)
        if (values?[area.id] case final value? when !value.isEmpty)
          (area, value),
    ];
    final editable = _editable(day, today);
    return Scaffold(
      key: const ValueKey('archive-day'),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 4, 8, 10),
                  child: Row(
                    children: [
                      BackButton(
                        key: ValueKey('archive-close'),
                        color: palette.accent,
                      ),
                      Expanded(
                        child: Text(
                          s.calendarDayDetails,
                          style: palette.heading.copyWith(fontSize: 23),
                        ),
                      ),
                      if (editable)
                        IconButton(
                          key: const ValueKey('archive-edit'),
                          tooltip: s.editDay,
                          onPressed: () => Navigator.pop(context, day),
                          icon: Icon(
                            Icons.edit_outlined,
                            color: palette.accent,
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(18, 2, 18, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _DayHeader(day: day, mood: entry?.mood),
                        if (day.year >= 1900) ...[
                          const SizedBox(height: 14),
                          DayNotesButton(
                            store: data.store,
                            day: day,
                            showDate: false,
                          ),
                        ],
                        if (entry != null && entry.note.trim().isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(3, 16, 3, 0),
                            child: Text(
                              entry.note,
                              style: TextStyle(
                                fontSize: 16,
                                height: 1.55,
                                color: palette.text,
                              ),
                            ),
                          ),
                        if (media.isNotEmpty)
                          DayMedia(
                            store: data.store,
                            day: day,
                            attachments: media,
                          ),
                        if (areas.isNotEmpty) ...[
                          const SizedBox(height: 20),
                          Text(s.areas, style: palette.heading),
                          const SizedBox(height: 10),
                          ValueListenableBuilder(
                            valueListenable: data.store.noteAreasRevision,
                            builder: (_, _, _) =>
                                _areas(context, s, number, areas),
                          ),
                        ],
                        if (!editable)
                          Padding(
                            padding: const EdgeInsets.only(top: 18),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.visibility_outlined,
                                  color: palette.muted,
                                  size: 18,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    s.dayReadOnly,
                                    style: palette.sub,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                if (allowWeek)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 8, 18, 14),
                    child: FilledButton.icon(
                      key: const ValueKey('archive-week'),
                      style: FilledButton.styleFrom(
                        backgroundColor: palette.accent,
                        foregroundColor: palette.onAccent,
                        minimumSize: const Size.fromHeight(50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: () => _week(context),
                      icon: const Icon(Icons.bar_chart_rounded),
                      label: Text(
                        s.archiveWeek,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _areas(
    BuildContext context,
    Strings s,
    NumberFormat number,
    List<(Area, _AreaRecord)> areas,
  ) {
    Map<String, int> counts;
    try {
      counts = data.store.noteCountsByArea();
    } on Object {
      counts = const {};
    }
    return _panel(
      context,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, (area, value)) in areas.indexed) ...[
            if (index > 0) Divider(height: 24, color: context.palette.border),
            _areaPreview(
              context,
              s,
              number,
              area,
              value,
              compact: false,
              full: true,
              top: 0,
            ),
            if (area.id != 'cycle') ...[
              const SizedBox(height: 10),
              AreaNotesButton(
                store: data.store,
                area: area,
                day: day,
                count: counts[area.id] ?? 0,
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({required this.day, required this.mood});
  final DateTime day;
  final int? mood;
  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final s = Strings.of(context);
    final color = palette.mood(mood ?? 0);
    final locale = s.localeName;
    final weekday = DateFormat.EEEE(locale).format(day);
    return Container(
      constraints: const BoxConstraints(minHeight: 150),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: palette.background,
        image: palette.headerDecoration(opacity: palette.light ? .32 : .4),
        borderRadius: BorderRadius.circular(palette.radius),
      ),
      foregroundDecoration: BoxDecoration(
        border: Border.all(color: palette.border),
        borderRadius: BorderRadius.circular(palette.radius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            DateFormat.yMMMMd(locale).format(day),
            style: palette.heading.copyWith(
              fontSize: 22,
              shadows: palette.light
                  ? null
                  : const [Shadow(color: Colors.black87, blurRadius: 8)],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _dateLabel(weekday, s),
            style: palette.sub.copyWith(
              color: palette.text,
              shadows: palette.light
                  ? null
                  : const [Shadow(color: Colors.black87, blurRadius: 6)],
            ),
          ),
          const SizedBox(height: 20),
          DecoratedBox(
            decoration: BoxDecoration(
              color: palette.raised.withValues(alpha: .90),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (mood case final value?) ...[
                    FaceIcon(value, color: color, size: 23),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      _mood(s, mood),
                      style: palette.heading.copyWith(
                        fontSize: 15,
                        color: color,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
