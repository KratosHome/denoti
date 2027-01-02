part of 'insights.dart';

enum _MarkMode { dots, scores, faces, hearts }

// An area may have used more than one scale during the displayed month.
Set<AreaScale> _calendarScales(_RangeData data, Area area) {
  final scales = {
    for (final day in data.byDay.values)
      if (day[area.id] case final entry? when entry.rating != null) entry.scale,
  };
  return scales.isEmpty ? {area.scale} : scales;
}

class _FirstEntry extends StatelessWidget {
  const _FirstEntry({required this.onStart, required this.onPickDate});
  final VoidCallback onStart, onPickDate;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final s = Strings.of(context);
    return JournalCard(
      key: const ValueKey('calendar-first'),
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            alignment: Alignment.bottomCenter,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 26),
                child: AspectRatio(
                  aspectRatio: 2.05,
                  child: palette.headerImage(),
                ),
              ),
              Container(
                width: 62,
                height: 62,
                decoration: BoxDecoration(
                  color: palette.softAccent,
                  border: Border.all(color: palette.border),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.calendar_month_outlined,
                  color: palette.accent,
                  size: 30,
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  s.calendarFirstTitle,
                  style: palette.heading.copyWith(fontSize: 22),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  s.calendarFirstHint,
                  style: palette.sub.copyWith(fontSize: 16),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  key: const ValueKey('calendar-first-action'),
                  style: FilledButton.styleFrom(
                    backgroundColor: palette.accent,
                    foregroundColor: palette.onAccent,
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: onStart,
                  child: Text(
                    s.calendarFirstAction,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                TextButton.icon(
                  key: const ValueKey('calendar-pick-date'),
                  onPressed: onPickDate,
                  icon: const Icon(Icons.event_note_outlined),
                  label: Text(s.notesForDay, textAlign: TextAlign.center),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyPeriod extends StatelessWidget {
  const _EmptyPeriod({
    super.key,
    required this.title,
    required this.icon,
    required this.action,
    required this.onPressed,
  });
  final String title, action;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => _panel(
    context,
    Column(
      children: [
        Icon(icon, color: context.palette.accent, size: 26),
        const SizedBox(height: 8),
        Text(
          title,
          style: context.palette.sub.copyWith(fontSize: 15),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        TextButton(
          key: const ValueKey('calendar-empty-action'),
          onPressed: onPressed,
          child: Text(
            action,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: context.palette.accent,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );
}

class _Calendar extends StatelessWidget {
  const _Calendar({
    required this.data,
    required this.snapshot,
    required this.compact,
    required this.wide,
    required this.onStep,
    required this.onCounter,
    required this.noteCounts,
    required this.lastNoteDay,
    required this.area,
    required this.selected,
    required this.today,
    required this.mode,
    required this.onMonth,
    required this.onToday,
    required this.onPickDate,
    required this.onSelect,
    required this.onFilter,
    required this.onMode,
    required this.onEdit,
  });

  final _RangeData data;
  final StatsSnapshot snapshot;
  final bool compact, wide;
  final ValueChanged<int>? onStep;
  final VoidCallback? onCounter;
  Set<String> get ids => snapshot.areaIds;
  bool _matches(Map<String, _AreaRecord> values) => values.entries.any(
    (e) => !e.value.isEmpty && (ids.isEmpty || ids.contains(e.key)),
  );
  bool _inRange(DateTime date) =>
      !date.isBefore(snapshot.first) && !date.isAfter(snapshot.last);
  bool get _hasHeartArea => data.areas.any((a) => a.id == 'love');
  final Map<DateTime, int> noteCounts;
  final DateTime? lastNoteDay;
  final Area? area;
  final DateTime selected, today;
  final _MarkMode mode;
  final ValueChanged<int> onMonth;
  final VoidCallback onToday, onPickDate;
  final ValueChanged<DateTime> onSelect, onEdit;
  final ValueChanged<String?> onFilter;
  final ValueChanged<_MarkMode> onMode;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final s = Strings.of(context);
    final first = compact
        ? snapshot.first
        : DateTime(selected.year, selected.month);
    final last = compact
        ? snapshot.last
        : DateTime(first.year, first.month + 1, 0);
    final span = dayDistance(first, last) + 1;
    final leading = compact && span == 7 ? 0 : first.weekday - DateTime.monday;
    final scales = area == null
        ? const <AreaScale>{}
        : _calendarScales(data, area!);
    final hearts =
        area?.scale == AreaScale.hearts &&
        scales.every((scale) => scale == AreaScale.hearts);
    final number = NumberFormat.decimalPattern(s.localeName);
    final date = DateFormat.MMMMEEEEd(s.localeName);
    final weekday = DateFormat.E(s.localeName);
    final hasNext =
        last.isBefore(today) || (lastNoteDay?.isAfter(last) ?? false);
    final noMatches =
        ids.isNotEmpty &&
        !data.byDay.values.any(_matches) &&
        snapshot.totals.tasks == 0 &&
        snapshot.totals.timerSessions == 0 &&
        (snapshot.totals.counter ?? 0) == 0;
    final selectedTotals = snapshot.days[selected];
    final selectedHearts = hearts && mode != _MarkMode.dots;
    final showHearts = hearts || (area == null && ids.isEmpty && _hasHeartArea);
    final options = JournalSegmentBar<_MarkMode>(
      selected: selectedHearts
          ? _MarkMode.hearts
          : mode == _MarkMode.hearts
          ? _MarkMode.scores
          : mode,
      onSelect: (value) {
        if (value == _MarkMode.hearts && area == null) onFilter('love');
        onMode(value == _MarkMode.hearts ? _MarkMode.scores : value);
      },
      options: [
        (
          id: 'calendar-mode-dots',
          label: s.calendarDots,
          icon: Icons.more_horiz_rounded,
          value: _MarkMode.dots,
        ),
        if (!hearts) ...[
          (
            id: 'calendar-mode-faces',
            label: s.calendarFaces,
            icon: Icons.sentiment_satisfied_alt_rounded,
            value: _MarkMode.faces,
          ),
          (
            id: 'calendar-mode-scores',
            label: s.calendarScores,
            icon: Icons.star_border_rounded,
            value: _MarkMode.scores,
          ),
        ],
        if (showHearts)
          (
            id: 'calendar-mode-hearts',
            label: s.hearts,
            icon: Icons.favorite_border_rounded,
            value: _MarkMode.hearts,
          ),
      ],
    );
    final grid = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        options,
        const SizedBox(height: 10),
        JournalCard(
          padding: const EdgeInsets.fromLTRB(11, 6, 11, 12),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      key: const ValueKey('calendar-pick-date'),
                      onPressed: onPickDate,
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        alignment: AlignmentDirectional.centerStart,
                        minimumSize: const Size(0, 48),
                      ),
                      child: Row(
                        children: [
                          Flexible(
                            child: Text(
                              compact
                                  ? _dates(s, first, last, year: false)
                                  : _dateLabel(
                                      DateFormat.yMMMM(s.localeName)
                                          .format(first),
                                      s,
                                    ),
                              style: palette.heading,
                            ),
                          ),
                          const SizedBox(width: 2),
                          Icon(
                            Icons.expand_more_rounded,
                            color: palette.accent,
                            size: 19,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (!compact || onStep != null)
                    IconButton(
                      key: const ValueKey('calendar-previous'),
                      tooltip: compact ? s.statsPrevious : s.previousMonth,
                      color: palette.accent,
                      icon: const Icon(Icons.chevron_left_rounded),
                      onPressed: first.year == 1 && first.month == 1
                          ? null
                          : () => compact ? onStep!(-1) : onMonth(-1),
                    ),
                  if (!compact || onStep != null)
                    IconButton(
                      key: const ValueKey('calendar-next'),
                      tooltip: compact ? s.statsNext : s.nextMonth,
                      color: palette.accent,
                      icon: const Icon(Icons.chevron_right_rounded),
                      onPressed: (compact ? last.isBefore(today) : hasNext)
                          ? () => compact ? onStep!(1) : onMonth(1)
                          : null,
                    ),
                ],
              ),
              const SizedBox(height: 3),
              Table(
                children: [
                  TableRow(
                    children: [
                      for (int i = 0; i < 7; i++)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(2, 0, 2, 6),
                          child: _fit(
                            context,
                            weekday.format(_offset(first, i - leading)),
                            color:
                                _offset(first, i - leading).weekday >=
                                    DateTime.saturday
                                ? palette.accent
                                : palette.muted,
                          ),
                        ),
                    ],
                  ),
                  for (int row = -leading; row < span; row += 7)
                    TableRow(
                      children: [
                        for (int i = row; i < row + 7; i++)
                          if (i < 0 || i >= span)
                            const SizedBox.shrink()
                          else
                            _day(context, _offset(first, i), date, number, s),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
        if (selectedHearts) ...[
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.spaceEvenly,
            spacing: 8,
            runSpacing: 6,
            children: [
              Text(
                '${s.heartHigh} · ${number.format(snapshot.totals.togetherDays)}',
                style: palette.sub.copyWith(
                  color: areaColor(area!.id, palette),
                ),
              ),
              Text(
                '${s.heartLow} · ${number.format(snapshot.totals.difficultDays)}',
                style: palette.sub,
              ),
              Text(
                '${s.calendarUnrated} · ${number.format(snapshot.dayCount - snapshot.totals.togetherDays - snapshot.totals.difficultDays)}',
                style: palette.sub,
              ),
            ],
          ),
        ] else if (data.entries.isNotEmpty && !noMatches) ...[
          const SizedBox(height: 7),
          _legend(context, s, scales),
        ],
      ],
    );
    final detail = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (selectedTotals != null) ...[
          const SizedBox(height: 8),
          _dayMetrics(context, s, selectedTotals),
        ],
        if (selected.year >= 1900) ...[
          const SizedBox(height: 12),
          DayNotesButton(
            store: data.store,
            day: selected,
            sourceThrough: today,
            count: noteCounts[selected] ?? 0,
          ),
        ],
        if (selected.isAfter(today)) ...[
          TextButton(
            key: const ValueKey('calendar-today'),
            onPressed: onToday,
            child: Text(s.calendarToday),
          ),
        ] else if (data.days.isEmpty && selectedTotals?.counter == null) ...[
          const SizedBox(height: 16),
          _EmptyPeriod(
            key: const ValueKey('calendar-month-empty'),
            title: noteCounts.isEmpty ? s.monthEmpty : s.noEntry,
            icon: Icons.calendar_month_outlined,
            action: _editable(selected, today) ? s.editDay : s.calendarToday,
            onPressed: _editable(selected, today)
                ? () => onEdit(selected)
                : onToday,
          ),
        ] else if (noMatches) ...[
          const SizedBox(height: 16),
          _EmptyPeriod(
            key: const ValueKey('calendar-no-matches'),
            title: s.calendarNoMatches,
            icon: Icons.filter_alt_off_outlined,
            action: s.calendarClearFilter,
            onPressed: () => onFilter(null),
          ),
        ] else ...[
          const SizedBox(height: 8),
          _preview(
            context,
            s,
            selected,
            data,
            number,
            today,
            onEdit,
            empty: ids.isNotEmpty ? s.calendarAreaEmpty : s.noEntry,
            filters: ids,
            filter: area,
            mode: mode,
            onDetails: () =>
                _showDayDetails(context, selected, data, today, onEdit),
          ),
        ],
        if (area?.id == 'love' && onCounter != null)
          TextButton.icon(
            key: const ValueKey('calendar-private'),
            onPressed: onCounter,
            icon: const Icon(Icons.numbers_rounded),
            label: Text(s.counterStats),
          ),
      ],
    );
    return wide
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 57, child: grid),
              const SizedBox(width: 16),
              Expanded(flex: 42, child: detail),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [grid, detail],
          );
  }

  Widget _dayMetrics(BuildContext context, Strings s, StatsTotals totals) {
    final metrics = [
      for (final m in [
        StatsMetric.tasks,
        StatsMetric.timer,
        StatsMetric.focus,
        StatsMetric.meetings,
        StatsMetric.activity,
        StatsMetric.distance,
        StatsMetric.sleep,
        StatsMetric.counter,
      ])
        if (m.value(totals) != null) m,
    ];
    if (metrics.isEmpty) return const SizedBox.shrink();
    return _panel(
      context,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _dateLabel(DateFormat.MMMMEEEEd(s.localeName).format(selected), s),
            style: context.palette.heading,
          ),
          for (final m in metrics)
            _pair(context, statsLabel(s, m), m.display(s, totals)),
          if (totals.timerSessions > 0 && totals.focus != null)
            Text(s.statsSeparate, style: context.palette.sub),
        ],
      ),
    );
  }

  Widget _legend(BuildContext context, Strings s, Set<AreaScale> scales) {
    final palette = context.palette;
    final active = data.areas.where(
      (a) =>
          (ids.isEmpty || ids.contains(a.id)) &&
          data.byDay.values.any((v) => v[a.id]?.isEmpty == false),
    );
    if ((mode == _MarkMode.dots || ids.length > 1) &&
        area == null &&
        active.isNotEmpty) {
      return Wrap(
        alignment: WrapAlignment.center,
        spacing: 4,
        children: [
          for (final a in active)
            TextButton(
              key: ValueKey('calendar-legend-${a.id}'),
              onPressed: () => onFilter(a.id),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                minimumSize: const Size(0, 36),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _dot(context, areaColor(a.id, palette)),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      areaTitle(s, a),
                      style: palette.sub.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      );
    }
    final caption = mode == _MarkMode.dots
        ? s.calendarDotsHint
        : scales.length == 1 && scales.contains(AreaScale.hearts)
        ? s.calendarHeartHint
        : [
            area == null ? s.calendarMood : s.calendarAreaScore,
            mode == _MarkMode.faces ? s.faces : s.points,
            if (scales.contains(AreaScale.hearts)) s.hearts,
          ].join(' · ');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 12,
        children: [
          Text(
            caption,
            textAlign: TextAlign.center,
            style: palette.sub.copyWith(fontSize: 13),
          ),
          if (mode != _MarkMode.dots)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _dot(
                  context,
                  area == null ? palette.accent : areaColor(area!.id, palette),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    s.calendarUnrated,
                    style: palette.sub.copyWith(fontSize: 13),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _day(
    BuildContext context,
    DateTime day,
    DateFormat date,
    NumberFormat number,
    Strings s,
  ) {
    final palette = context.palette;
    final filter = area;
    final entry = data.entries[day];
    final value = filter == null ? null : data.byDay[day]?[filter.id];
    final selectedDay = day == selected;
    final count = noteCounts[day] ?? 0;
    final future = day.isAfter(today);
    final enabled = !future || count > 0 || selected.isAfter(today);
    final hasRecord =
        !future &&
        (ids.isEmpty
            ? data.hasDay(day)
            : _matches(data.byDay[day] ?? const {}));
    final rating = ids.isEmpty ? entry?.mood : value?.rating;
    final scale = value?.scale ?? AreaScale.faces;
    final iso = day.toIso8601String().split('T').first;
    final color = selectedDay
        ? palette.onAccent
        : filter == null
        ? palette.accent
        : areaColor(filter.id, palette);
    final radius = BorderRadius.circular(palette.dateRadius);
    final summary = !hasRecord
        ? s.noEntry
        : rating == null
        ? s.calendarUnrated
        : ratingLabel(s, scale, rating, areaId: filter?.id);
    return Semantics(
      button: true,
      selected: selectedDay,
      enabled: enabled,
      label: date.format(day),
      value: enabled
          ? [
              if (!future) summary,
              if (count > 0) '${s.notes} · ${number.format(count)}',
            ].join(', ')
          : null,
      child: InkWell(
        key: ValueKey('calendar-day-$iso'),
        onTap: enabled ? () => onSelect(day) : null,
        borderRadius: radius,
        child: ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 1, horizontal: 2),
            child: Ink(
              height: wide ? 58 : 46,
              decoration: BoxDecoration(
                color: selectedDay
                    ? palette.accent
                    : _inRange(day) && snapshot.dayCount < 28
                    ? palette.softAccent
                    : null,
                borderRadius: radius,
                border: !selectedDay && day == today
                    ? Border.all(color: palette.accent)
                    : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: _fit(
                      context,
                      number.format(day.day),
                      size: 15,
                      color: selectedDay
                          ? palette.onAccent
                          : !enabled
                          ? palette.faint
                          : hasRecord
                          ? palette.text
                          : palette.muted,
                    ),
                  ),
                  SizedBox(
                    height: 21,
                    child: hasRecord || count > 0
                        ? Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (hasRecord)
                                    KeyedSubtree(
                                      key: ValueKey('calendar-mark-$iso'),
                                      child: _mark(
                                        context,
                                        day,
                                        scale,
                                        rating,
                                        number,
                                        color,
                                      ),
                                    ),
                                  if (hasRecord && count > 0)
                                    const SizedBox(width: 3),
                                  if (count > 0)
                                    Icon(
                                      Icons.note_alt_outlined,
                                      key: ValueKey('calendar-note-$iso'),
                                      color: selectedDay
                                          ? palette.onAccent
                                          : palette.blue,
                                      size: 15,
                                    ),
                                ],
                              ),
                            ),
                          )
                        : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _mark(
    BuildContext context,
    DateTime day,
    AreaScale scale,
    int? rating,
    NumberFormat number,
    Color color,
  ) {
    if (area == null && (mode == _MarkMode.dots || ids.length > 1)) {
      final points = (data.byDay[day] ?? const <String, _AreaRecord>{}).entries
          .where(
            (e) => !e.value.isEmpty && (ids.isEmpty || ids.contains(e.key)),
          )
          .toList();
      if (mode != _MarkMode.dots) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final e in points.take(3))
              _rating(
                context,
                e.value.scale,
                e.value.rating,
                number,
                day == selected ? color : areaColor(e.key, context.palette),
              ),
            if (points.length > 3)
              Icon(Icons.add_rounded, size: 12, color: color),
          ],
        );
      }
      final markers = points.map((e) => e.key).toList();
      if (markers.length > 1) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final id in markers.take(3))
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 1),
                child: _dot(
                  context,
                  areaColor(id, context.palette),
                  outlined: day == selected,
                ),
              ),
            if (markers.length > 3)
              Icon(Icons.add_rounded, size: 12, color: color),
          ],
        );
      }
      if (markers.isNotEmpty) {
        return _dot(
          context,
          areaColor(markers.first, context.palette),
          outlined: day == selected,
        );
      }
    }
    return _rating(context, scale, rating, number, color);
  }

  Widget _rating(
    BuildContext context,
    AreaScale scale,
    int? rating,
    NumberFormat number,
    Color color,
  ) {
    if (mode == _MarkMode.dots || rating == null) return _dot(context, color);
    // A saved two-state rating never becomes a 1/5 or 2/5 mood.
    if (scale == AreaScale.hearts) {
      return Icon(
        rating == 1 ? Icons.heart_broken_outlined : Icons.favorite_rounded,
        size: 17,
        color: color,
      );
    }
    if (mode == _MarkMode.faces) {
      return FaceIcon(rating, color: color, size: 18);
    }
    return Text(
      number.format(rating),
      style: context.palette.heading.copyWith(
        fontSize: 13,
        color: color,
        height: 1.15,
      ),
    );
  }
}

Widget _dot(BuildContext context, Color color, {bool outlined = false}) =>
    DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: outlined
            ? Border.all(
                color: context.palette.onAccent.withValues(alpha: .6),
                width: .7,
              )
            : null,
      ),
      child: const SizedBox.square(dimension: 6),
    );
