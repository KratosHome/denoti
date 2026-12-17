part of 'insights.dart';

enum _MarkMode { dots, scores, faces }

// An area may have used more than one scale during the displayed month.
Set<AreaScale> _calendarScales(_RangeData data, Area area) {
  final scales = {
    for (final day in data.byDay.values)
      if (day[area.id] case final entry? when entry.rating != null) entry.scale,
  };
  return scales.isEmpty ? {area.scale} : scales;
}

class _FirstEntry extends StatelessWidget {
  const _FirstEntry({required this.onStart});
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    return Material(
      key: const ValueKey('calendar-first'),
      color: const Color(0xff181d32),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: Color(0xff303750)),
      ),
      clipBehavior: Clip.antiAlias,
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
                  child: Image.asset(
                    'assets/landscape.png',
                    fit: BoxFit.cover,
                    excludeFromSemantics: true,
                  ),
                ),
              ),
              Container(
                width: 62,
                height: 62,
                decoration: BoxDecoration(
                  color: const Color(0xff312d4c),
                  border: Border.all(color: const Color(0xff514867)),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.calendar_month_outlined,
                  color: _accent,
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
                  style: _heading.copyWith(fontSize: 22),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  s.calendarFirstHint,
                  style: _sub.copyWith(fontSize: 16),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  key: const ValueKey('calendar-first-action'),
                  style: FilledButton.styleFrom(
                    backgroundColor: _accent,
                    foregroundColor: _ink,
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
    Column(
      children: [
        Icon(icon, color: _accent, size: 26),
        const SizedBox(height: 8),
        Text(
          title,
          style: _sub.copyWith(fontSize: 15),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        TextButton(
          key: const ValueKey('calendar-empty-action'),
          onPressed: onPressed,
          child: Text(
            action,
            textAlign: TextAlign.center,
            style: const TextStyle(color: _accent, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    ),
  );
}

class _Calendar extends StatelessWidget {
  const _Calendar({
    required this.data,
    required this.area,
    required this.selected,
    required this.today,
    required this.mode,
    required this.onMonth,
    required this.onToday,
    required this.onSelect,
    required this.onFilter,
    required this.onMode,
    required this.onEdit,
  });

  final _RangeData data;
  final Area? area;
  final DateTime selected, today;
  final _MarkMode mode;
  final ValueChanged<int> onMonth;
  final VoidCallback onToday;
  final ValueChanged<DateTime> onSelect, onEdit;
  final ValueChanged<String?> onFilter;
  final ValueChanged<_MarkMode> onMode;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final first = DateTime(selected.year, selected.month);
    final last = DateTime(first.year, first.month + 1, 0);
    final leading = first.weekday - DateTime.monday;
    final scales = area == null
        ? const <AreaScale>{}
        : _calendarScales(data, area!);
    final hearts =
        area?.scale == AreaScale.hearts &&
        scales.every((scale) => scale == AreaScale.hearts);
    final number = NumberFormat.decimalPattern(s.localeName);
    final date = DateFormat.MMMMEEEEd(s.localeName);
    final weekday = DateFormat.E(s.localeName);
    final noMatches =
        area != null &&
        !data.byDay.values.any((values) => values[area!.id]?.isEmpty == false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Material(
          color: const Color(0xff181d32),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(21),
            side: const BorderSide(color: Color(0xff2b314a)),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(11, 6, 11, 12),
            child: Column(
              children: [
                Row(
                  children: [
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        _dateLabel(
                          DateFormat.yMMMM(s.localeName).format(first),
                          s,
                        ),
                        style: _heading,
                      ),
                    ),
                    IconButton(
                      key: const ValueKey('calendar-previous'),
                      tooltip: s.previousMonth,
                      color: _accent,
                      icon: const Icon(Icons.chevron_left_rounded),
                      onPressed: first.year == 1 && first.month == 1
                          ? null
                          : () => onMonth(-1),
                    ),
                    IconButton(
                      key: const ValueKey('calendar-next'),
                      tooltip: s.nextMonth,
                      color: _accent,
                      icon: const Icon(Icons.chevron_right_rounded),
                      onPressed: last.isBefore(today) ? () => onMonth(1) : null,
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
                              weekday.format(_offset(first, i - leading)),
                              color:
                                  _offset(first, i - leading).weekday >=
                                      DateTime.saturday
                                  ? _accent
                                  : _muted,
                            ),
                          ),
                      ],
                    ),
                    for (int row = -leading; row < last.day; row += 7)
                      TableRow(
                        children: [
                          for (int i = row; i < row + 7; i++)
                            if (i < 0 || i >= last.day)
                              const SizedBox.shrink()
                            else
                              _day(_offset(first, i), date, number, s),
                        ],
                      ),
                  ],
                ),
                const Divider(height: 18, color: Color(0xff323954)),
                _SwitchBar<_MarkMode>(
                  selected: hearts && mode != _MarkMode.dots
                      ? _MarkMode.scores
                      : mode,
                  onSelect: onMode,
                  options: [
                    (
                      id: 'calendar-mode-dots',
                      label: s.calendarDots,
                      icon: Icons.more_horiz_rounded,
                      value: _MarkMode.dots,
                    ),
                    if (hearts)
                      (
                        id: 'calendar-mode-hearts',
                        label: s.hearts,
                        icon: Icons.favorite_border_rounded,
                        value: _MarkMode.scores,
                      )
                    else ...[
                      (
                        id: 'calendar-mode-scores',
                        label: s.calendarScores,
                        icon: Icons.star_border_rounded,
                        value: _MarkMode.scores,
                      ),
                      (
                        id: 'calendar-mode-faces',
                        label: s.calendarFaces,
                        icon: Icons.sentiment_satisfied_alt_rounded,
                        value: _MarkMode.faces,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
        if (data.entries.isEmpty) ...[
          const SizedBox(height: 16),
          _EmptyPeriod(
            key: const ValueKey('calendar-month-empty'),
            title: s.monthEmpty,
            icon: Icons.calendar_month_outlined,
            action: last.isBefore(today) ? s.calendarToday : s.editDay,
            onPressed: last.isBefore(today) ? onToday : () => onEdit(today),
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
          const SizedBox(height: 7),
          _legend(s, scales),
          const SizedBox(height: 8),
          _preview(
            s,
            selected,
            data,
            number,
            today,
            onEdit,
            empty: area != null ? s.calendarAreaEmpty : s.noEntry,
            filter: area,
            mode: mode,
            onDetails: () =>
                _showDayDetails(context, selected, data, today, onEdit),
          ),
        ],
      ],
    );
  }

  Widget _legend(Strings s, Set<AreaScale> scales) {
    final active = data.areas.where(
      (a) => data.byDay.values.any((v) => v[a.id]?.isEmpty == false),
    );
    if (mode == _MarkMode.dots && area == null && active.isNotEmpty) {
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
                  _dot(areaColor(a.id)),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      areaTitle(s, a),
                      style: _sub.copyWith(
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
            style: _sub.copyWith(fontSize: 13),
          ),
          if (mode != _MarkMode.dots)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _dot(area == null ? _accent : areaColor(area!.id)),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    s.calendarUnrated,
                    style: _sub.copyWith(fontSize: 13),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _day(DateTime day, DateFormat date, NumberFormat number, Strings s) {
    final filter = area;
    final entry = data.entries[day];
    final value = filter == null ? null : data.byDay[day]?[filter.id];
    final selectedDay = day == selected;
    final enabled = !day.isAfter(today);
    final hasRecord =
        enabled && (filter == null ? entry != null : value?.isEmpty == false);
    final rating = filter == null ? entry?.mood : value?.rating;
    final scale = value?.scale ?? AreaScale.faces;
    final iso = day.toIso8601String().split('T').first;
    final color = selectedDay
        ? _ink
        : filter == null
        ? _accent
        : areaColor(filter.id);
    final radius = BorderRadius.circular(13);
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
      value: enabled ? summary : null,
      child: InkWell(
        key: ValueKey('calendar-day-$iso'),
        onTap: enabled ? () => onSelect(day) : null,
        borderRadius: radius,
        child: ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 1, horizontal: 2),
            child: Ink(
              height: 46,
              decoration: BoxDecoration(
                color: selectedDay ? _accent : null,
                borderRadius: radius,
                border: !selectedDay && day == today
                    ? Border.all(color: const Color(0xff9283bf))
                    : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: _fit(
                      number.format(day.day),
                      size: 15,
                      color: selectedDay
                          ? _ink
                          : !enabled
                          ? const Color(0xff78829e)
                          : hasRecord
                          ? const Color(0xfff6f6ff)
                          : _muted,
                    ),
                  ),
                  SizedBox(
                    height: 21,
                    child: hasRecord
                        ? Center(
                            child: FittedBox(
                              key: ValueKey('calendar-mark-$iso'),
                              fit: BoxFit.scaleDown,
                              child: _mark(day, scale, rating, number, color),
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
    DateTime day,
    AreaScale scale,
    int? rating,
    NumberFormat number,
    Color color,
  ) {
    if (mode == _MarkMode.dots && area == null) {
      final ids = data.byDay[day]?.keys.toList() ?? const <String>[];
      if (ids.length > 1) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final id in ids.take(3))
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 1),
                child: _dot(areaColor(id), outlined: day == selected),
              ),
            if (ids.length > 3) Icon(Icons.add_rounded, size: 12, color: color),
          ],
        );
      }
      if (ids.isNotEmpty) {
        return _dot(areaColor(ids.first), outlined: day == selected);
      }
    }
    if (mode == _MarkMode.dots || rating == null) return _dot(color);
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
      style: _heading.copyWith(fontSize: 13, color: color, height: 1.15),
    );
  }
}

Widget _dot(Color color, {bool outlined = false}) => DecoratedBox(
  decoration: BoxDecoration(
    color: color,
    shape: BoxShape.circle,
    border: outlined
        ? Border.all(color: _ink.withValues(alpha: .6), width: .7)
        : null,
  ),
  child: const SizedBox.square(dimension: 6),
);
