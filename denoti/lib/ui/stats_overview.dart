part of 'insights.dart';

class _Overview extends StatelessWidget {
  const _Overview({
    required this.data,
    required this.today,
    required this.onEdit,
    required this.period,
    required this.first,
    required this.week,
    this.onMonth,
    this.onGoals,
    this.archiveDate,
  });

  final _RangeData data;
  final DateTime today;
  final ValueChanged<DateTime> onEdit;
  final ValueChanged<DateTime>? onMonth;
  final VoidCallback? onGoals;
  final _Period period;
  final DateTime first;
  final DateTime? archiveDate;
  final _WeekData? week;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final archive = archiveDate != null;
    final entries = data.entries;
    final number = NumberFormat.decimalPattern(s.localeName);
    final decimal = NumberFormat('0.0', s.localeName);
    final ratings = entries.values.map((e) => e.mood).whereType<int>().toList();
    final average = _mean(ratings);
    final days = period == _Period.week
        ? List.generate(7, (i) => _offset(first, i))
        : const <DateTime>[];
    final goals = week?.goals ?? const <WeeklyGoal>[];
    final active = <String, List<AreaEntry>>{};
    for (final values in data.byDay.values) {
      for (final item in values.entries) {
        if (!item.value.isEmpty) (active[item.key] ??= []).add(item.value);
      }
    }
    final areas = data.areas
        .where((area) => active.containsKey(area.id))
        .toList();
    final recent = entries.keys.toList()..sort((a, b) => b.compareTo(a));
    void open(DateTime day) =>
        _showDayDetails(context, day, data, today, onEdit, allowWeek: !archive);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (archive) ...[
          Text(
            _archiveRange(s, first, days.last),
            key: const ValueKey('archive-week-range'),
            style: _heading,
          ),
          const SizedBox(height: 12),
        ],
        if (entries.isEmpty)
          _panel(
            Column(
              children: [
                const Icon(Icons.event_note_outlined, color: _accent, size: 36),
                const SizedBox(height: 12),
                Text(
                  switch (period) {
                    _Period.week => s.archiveWeekEmpty,
                    _Period.month => s.monthEmpty,
                    _Period.year => s.statsYearEmpty,
                  },
                  style: _heading.copyWith(fontSize: 16),
                  textAlign: TextAlign.center,
                ),
                if (!period.end(first).isBefore(today) && !archive) ...[
                  const SizedBox(height: 14),
                  FilledButton(
                    onPressed: () => onEdit(today),
                    child: Text(s.editDay),
                  ),
                ],
              ],
            ),
          )
        else ...[
          _panel(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: _metric(
                        'stats-average',
                        s.averageMood,
                        average == null ? '—' : decimal.format(average),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: _metric(
                        'stats-entries',
                        s.entries,
                        number.format(entries.length),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: _metric(
                        'stats-ratings',
                        s.statsRatings,
                        number.format(ratings.length),
                      ),
                    ),
                  ],
                ),
                if (average == null) ...[
                  const SizedBox(height: 8),
                  Text(
                    period.end(first).isBefore(today)
                        ? s.noMood
                        : s.statsNoRatings,
                    style: _sub,
                  ),
                ],
                if (week case final review?) ...[
                  const SizedBox(height: 14),
                  _WeekChart(
                    days: days,
                    today: today,
                    entries: entries,
                    week: review,
                    selected: archiveDate,
                    onDay: open,
                  ),
                ],
              ],
            ),
          ),
          if (period == _Period.month) ...[
            const SizedBox(height: 12),
            _MonthOverview(
              first: first,
              today: today,
              data: data,
              onDay: open,
              onEntries: () =>
                  _showMonthEntries(context, data, first, today, onEdit),
            ),
          ],
          if (period == _Period.year) ...[
            const SizedBox(height: 12),
            _YearOverview(
              first: first,
              today: today,
              data: data,
              onMonth: onMonth!,
            ),
          ],
        ],
        if (goals.isNotEmpty || onGoals != null && period == _Period.week) ...[
          const SizedBox(height: 12),
          GoalSummaryCard(goals: goals, onTap: onGoals),
        ],
        if (areas.isNotEmpty) ...[
          const SizedBox(height: 12),
          _panel(
            period == _Period.week
                ? _areaWeek(
                    s,
                    areas,
                    days,
                    data.byDay,
                    DateFormat.E(s.localeName),
                    number,
                    active,
                    decimal,
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(s.areas, style: _heading.copyWith(fontSize: 16)),
                      for (final area in areas)
                        _areaSummary(
                          s,
                          area,
                          active[area.id]!,
                          number,
                          decimal,
                        ),
                    ],
                  ),
          ),
        ],
        if (period == _Period.week && ratings.isNotEmpty) ...[
          const SizedBox(height: 12),
          _WeekInsight(entries: entries, onDay: open),
        ],
        if (entries.isNotEmpty) ...[
          const SizedBox(height: 22),
          Text(archive ? s.entries : s.recentEntries, style: _heading),
          for (final day in recent.take(7)) ...[
            const SizedBox(height: 12),
            _preview(
              s,
              day,
              data,
              number,
              today,
              onEdit,
              onDetails: () => open(day),
            ),
          ],
        ],
      ],
    );
  }

  double? _mean(Iterable<int> values) {
    var total = 0, count = 0;
    for (final value in values) {
      total += value;
      count++;
    }
    return count == 0 ? null : total / count;
  }

  String? _score(
    Strings s,
    List<AreaEntry> values,
    NumberFormat number,
    NumberFormat decimal,
  ) {
    final rated = values.where((value) => value.rating != null).toList();
    final scales = rated.map((value) => value.scale).toSet();
    // The meaning of a score is the scale saved on that day.
    if (scales.length != 1) return null;
    if (scales.single == AreaScale.hearts) {
      final high = rated.where((v) => v.rating == 2).length;
      return '${s.heartHigh} · ${number.format(high)} / ${number.format(rated.length)}';
    }
    final mean = _mean(rated.map((v) => v.rating!))!;
    return '${decimal.format(mean)} / ${number.format(5)}';
  }

  String _weekDetails(
    Strings s,
    List<AreaEntry> values,
    NumberFormat number,
    NumberFormat decimal,
  ) {
    final minutes = values.fold(0, (sum, value) => sum + (value.duration ?? 0));
    return [
      if (minutes > 0) '${number.format(minutes)} ${s.minutes}',
      if (_score(s, values, number, decimal) case final score?)
        score
      else if (minutes == 0)
        '${number.format(values.length)} ${s.daysUnit}',
    ].join(' · ');
  }

  Widget _areaSummary(
    Strings s,
    Area area,
    List<AreaEntry> values,
    NumberFormat number,
    NumberFormat decimal,
  ) {
    final details = [
      '${s.activeDays} · ${number.format(values.length)}',
      ?_score(s, values, number, decimal),
    ];
    return Padding(
      key: ValueKey('overview-area-${area.id}'),
      padding: const EdgeInsets.only(top: 14),
      child: Row(
        children: [
          AreaBadge(area.id, icon: area.icon),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  areaTitle(s, area),
                  style: _sub.copyWith(
                    color: areaColor(area.id),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Wrap(
                  spacing: 12,
                  children: [
                    for (final detail in details) Text(detail, style: _sub),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _areaWeek(
    Strings s,
    List<Area> areas,
    List<DateTime> days,
    Map<DateTime, Map<String, AreaEntry>> byDay,
    DateFormat weekday,
    NumberFormat number,
    Map<String, List<AreaEntry>> active,
    NumberFormat decimal,
  ) {
    final date = DateFormat.MMMEd(s.localeName);
    return Table(
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      columnWidths: const {0: FlexColumnWidth(6)},
      children: [
        TableRow(
          children: [
            Text(s.areas, style: _heading.copyWith(fontSize: 15)),
            for (final day in days)
              _fit(
                weekday.format(day),
                size: 11,
                color: day == (archiveDate ?? today) ? _accent : _muted,
              ),
          ],
        ),
        for (final area in areas)
          TableRow(
            children: [
              Padding(
                key: ValueKey('weekly-area-${area.id}'),
                padding: const EdgeInsetsDirectional.fromSTEB(0, 8, 4, 8),
                child: Row(
                  children: [
                    Icon(
                      areaIcon(area.id, icon: area.icon),
                      color: areaColor(area.id),
                      size: 17,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            areaTitle(s, area),
                            style: _sub.copyWith(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            _weekDetails(s, active[area.id]!, number, decimal),
                            style: _sub.copyWith(
                              fontSize: 11,
                              color: areaColor(area.id),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              for (final day in days)
                _weekMark(
                  s,
                  area,
                  byDay[day]?[area.id],
                  date.format(day),
                  number,
                ),
            ],
          ),
      ],
    );
  }

  Widget _weekMark(
    Strings s,
    Area area,
    AreaEntry? value,
    String date,
    NumberFormat number,
  ) {
    if (value == null || value.isEmpty) {
      return const Center(
        child: Icon(Icons.circle, size: 5, color: Color(0xFF434A65)),
      );
    }
    final rating = value.rating;
    final color = areaColor(area.id);
    final summary = rating == null
        ? s.savedState
        : ratingLabel(s, value.scale, rating, areaId: area.id);
    // Use the scale saved with each score, even if it changed during the week.
    final mark = rating == null
        ? Icon(Icons.check_rounded, size: 17, color: color)
        : switch (value.scale) {
            AreaScale.hearts => Icon(
              rating == 1
                  ? Icons.heart_broken_outlined
                  : Icons.favorite_rounded,
              color: color,
              size: 17,
            ),
            AreaScale.faces => FaceIcon(rating, color: color, size: 18),
            AreaScale.points => Text(
              number.format(rating),
              style: _heading.copyWith(fontSize: 14, color: color),
            ),
          };
    return Tooltip(
      message: '${areaTitle(s, area)} · $date · $summary',
      child: ExcludeSemantics(
        child: Center(
          child: FittedBox(fit: BoxFit.scaleDown, child: mark),
        ),
      ),
    );
  }

  Widget _metric(String key, String title, String value) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: _sub),
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          value,
          key: ValueKey(key),
          style: _heading.copyWith(
            color: _accent,
            fontSize: 31,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    ],
  );
}
