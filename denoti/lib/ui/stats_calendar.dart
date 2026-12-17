part of 'insights.dart';

enum _MarkMode { dots, scores, faces }

class _Calendar extends StatelessWidget {
  const _Calendar({
    required this.data,
    required this.area,
    required this.selected,
    required this.today,
    required this.mode,
    required this.onMonth,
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
  final ValueChanged<DateTime> onSelect, onEdit;
  final ValueChanged<String> onFilter;
  final ValueChanged<_MarkMode> onMode;

  bool get hearts => area?.scale == AreaScale.hearts;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final first = DateTime(selected.year, selected.month);
    final last = DateTime(first.year, first.month + 1, 0);
    final leading =
        (first.weekday -
            MaterialLocalizations.of(context).firstDayOfWeekIndex) %
        7;
    final number = NumberFormat.decimalPattern(s.localeName);
    final date = DateFormat.MMMMEEEEd(s.localeName);
    final weekday = DateFormat.E(s.localeName);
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
                        DateFormat.yMMMM(s.localeName).format(first),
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
        const SizedBox(height: 7),
        _legend(s),
        const SizedBox(height: 8),
        _preview(
          s,
          selected,
          data,
          number,
          today,
          onEdit,
          empty: area != null
              ? s.calendarAreaEmpty
              : data.entries.isEmpty
              ? s.monthEmpty
              : s.noEntry,
          filter: area,
          onDetails: () =>
              _showDayDetails(context, selected, data, today, onEdit),
        ),
      ],
    );
  }

  Widget _legend(Strings s) {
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
        : hearts
        ? s.calendarHeartHint
        : [
            area == null ? s.calendarMood : s.calendarAreaScore,
            mode == _MarkMode.faces ? s.faces : s.points,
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
    if (mode == _MarkMode.faces && !hearts) {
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
