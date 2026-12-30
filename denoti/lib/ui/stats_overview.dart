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
    this.onWalkPlan,
    this.archiveDate,
    this.wideAreas = false,
    this.compare = true,
  });

  final _RangeData data;
  final bool wideAreas, compare;
  Widget? weekAreas(BuildContext context) {
    final s = Strings.of(context);
    final active = <String, List<_AreaRecord>>{};
    for (final day in data.byDay.values) {
      for (final item in day.entries) {
        if (!item.value.isEmpty) (active[item.key] ??= []).add(item.value);
      }
    }
    final areas = data.areas.where((a) => active.containsKey(a.id)).toList();
    if (areas.isEmpty) return null;
    return _panel(
      context,
      _areaWeek(
        context,
        s,
        areas,
        List.generate(7, (i) => _offset(first, i)),
        data.byDay,
        DateFormat.E(s.localeName),
        NumberFormat.decimalPattern(s.localeName),
        active,
        NumberFormat('0.0', s.localeName),
        (a) => _openAreaReport(
          context,
          a,
          data,
          period,
          first,
          today,
          onEdit,
          allowWeek: true,
          compare: compare,
        ),
      ),
    );
  }

  final DateTime today;
  final ValueChanged<DateTime> onEdit;
  final ValueChanged<DateTime>? onMonth;
  final VoidCallback? onGoals;
  final ValueChanged<int?>? onWalkPlan;
  final _Period period;
  final DateTime first;
  final DateTime? archiveDate;
  final _WeekData? week;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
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
    final active = <String, List<_AreaRecord>>{};
    for (final values in data.byDay.values) {
      for (final item in values.entries) {
        if (!item.value.isEmpty) (active[item.key] ??= []).add(item.value);
      }
    }
    final areas = data.areas
        .where((area) => active.containsKey(area.id))
        .toList();
    final recent = data.days.toList()..sort((a, b) => b.compareTo(a));
    void open(DateTime day) =>
        _showDayDetails(context, day, data, today, onEdit, allowWeek: !archive);

    void report(Area area) => _openAreaReport(
      context,
      area,
      data,
      period,
      first,
      today,
      onEdit,
      allowWeek: !archive,
      compare: compare,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (archive) ...[
          Text(
            _archiveRange(s, first, days.last),
            key: const ValueKey('archive-week-range'),
            style: palette.heading,
          ),
          const SizedBox(height: 12),
        ],
        if (recent.isEmpty)
          _panel(
            context,
            Column(
              children: [
                Icon(
                  Icons.event_note_outlined,
                  color: palette.accent,
                  size: 36,
                ),
                const SizedBox(height: 12),
                Text(
                  switch (period) {
                    _Period.week => s.archiveWeekEmpty,
                    _Period.month => s.monthEmpty,
                    _Period.year => s.statsYearEmpty,
                    _ => s.statsEmptyRange,
                  },
                  style: palette.heading.copyWith(fontSize: 16),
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
        else if (entries.isNotEmpty) ...[
          _panel(
            context,
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: _metric(
                        context,
                        'stats-average',
                        s.averageMood,
                        average == null ? '—' : decimal.format(average),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: _metric(
                        context,
                        'stats-entries',
                        s.entries,
                        number.format(entries.length),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: _metric(
                        context,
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
                    style: palette.sub,
                  ),
                ],
                if (week case final review?) ...[
                  const SizedBox(height: 8),
                  _WeekChart(
                    days: days,
                    today: today,
                    data: data,
                    week: review,
                    selected: archiveDate,
                    onDay: open,
                  ),
                ],
              ],
            ),
          ),
        ],
        if (recent.isNotEmpty && period == _Period.month) ...[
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
        if (recent.isNotEmpty && period == _Period.year) ...[
          const SizedBox(height: 12),
          _YearOverview(
            first: first,
            today: today,
            data: data,
            onMonth: onMonth!,
          ),
        ],
        if (goals.isNotEmpty || onGoals != null && period == _Period.week) ...[
          const SizedBox(height: 12),
          GoalSummaryCard(goals: goals, onTap: onGoals),
        ],
        if (areas.isNotEmpty &&
            (archive || period != _Period.week || !wideAreas)) ...[
          const SizedBox(height: 12),
          _panel(
            context,
            period == _Period.week
                ? _areaWeek(
                    context,
                    s,
                    areas,
                    days,
                    data.byDay,
                    DateFormat.E(s.localeName),
                    number,
                    active,
                    decimal,
                    report,
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        s.areas,
                        style: palette.heading.copyWith(fontSize: 16),
                      ),
                      for (final area in areas)
                        _areaSummary(
                          context,
                          s,
                          area,
                          active[area.id]!,
                          number,
                          decimal,
                          () => report(area),
                        ),
                    ],
                  ),
          ),
        ],
        if (period == _Period.week && ratings.isNotEmpty) ...[
          const SizedBox(height: 12),
          _WeekInsight(
            data: data,
            first: first,
            today: today,
            onDay: open,
            onEdit: onEdit,
            onWalkPlan: onWalkPlan,
          ),
        ],
        if (recent.isNotEmpty) ...[
          const SizedBox(height: 22),
          Text(archive ? s.entries : s.recentEntries, style: palette.heading),
          for (final day in recent.take(7)) ...[
            const SizedBox(height: 12),
            _preview(
              context,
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
    List<_AreaRecord> values,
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
    Area area,
    List<_AreaRecord> values,
    NumberFormat number,
    NumberFormat decimal,
  ) {
    final duration = values.fold(
      Duration.zero,
      (sum, value) => sum + (value.duration ?? Duration.zero),
    );
    return [
      if (duration > Duration.zero) _statsTime(s, number, area.id, duration),
      if (_score(s, values, number, decimal) case final score?)
        score
      else if (duration == Duration.zero)
        '${number.format(values.length)} ${s.daysUnit}',
    ].join(' · ');
  }

  Widget _areaSummary(
    BuildContext context,
    Strings s,
    Area area,
    List<_AreaRecord> values,
    NumberFormat number,
    NumberFormat decimal,
    VoidCallback onTap,
  ) {
    final palette = context.palette;
    final details = [
      '${s.activeDays} · ${number.format(values.length)}',
      if (values.any((value) => value.imported != null))
        _statsTime(
          s,
          number,
          area.id,
          values.fold(
            Duration.zero,
            (sum, value) => sum + (value.duration ?? Duration.zero),
          ),
        ),
      ?_score(s, values, number, decimal),
    ];
    return InkWell(
      key: ValueKey('overview-area-${area.id}'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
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
                    style: palette.sub.copyWith(
                      color: areaColor(area.id, palette),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Wrap(
                    spacing: 12,
                    children: [
                      for (final detail in details)
                        Text(detail, style: palette.sub),
                    ],
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: palette.muted, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _areaWeek(
    BuildContext context,
    Strings s,
    List<Area> areas,
    List<DateTime> days,
    Map<DateTime, Map<String, _AreaRecord>> byDay,
    DateFormat weekday,
    NumberFormat number,
    Map<String, List<_AreaRecord>> active,
    NumberFormat decimal,
    ValueChanged<Area> onReport,
  ) {
    final palette = context.palette;
    final date = DateFormat.MMMEd(s.localeName);
    Widget line(Widget label, Widget Function(DateTime) mark, {Area? area}) =>
        Row(
          children: [
            Expanded(flex: 6, child: label),
            for (final day in days) Expanded(child: mark(day)),
            SizedBox(
              width: 17,
              child: area == null
                  ? null
                  : Icon(
                      Icons.chevron_right_rounded,
                      color: palette.muted,
                      size: 17,
                    ),
            ),
          ],
        );
    return Column(
      children: [
        line(
          Text(
            s.areas,
            style: palette.heading.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          (day) => _fit(
            context,
            weekday.format(day),
            size: 11,
            color: day == (archiveDate ?? today)
                ? palette.accent
                : palette.muted,
          ),
        ),
        const SizedBox(height: 4),
        for (final area in areas)
          InkWell(
            key: ValueKey('weekly-area-${area.id}'),
            onTap: () => onReport(area),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: line(
                Row(
                  children: [
                    Icon(
                      areaIcon(area.id, icon: area.icon),
                      color: areaColor(area.id, palette),
                      size: 19,
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            areaTitle(s, area),
                            style: palette.sub.copyWith(
                              color: palette.text,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            _weekDetails(
                              s,
                              area,
                              active[area.id]!,
                              number,
                              decimal,
                            ),
                            style: palette.sub.copyWith(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: areaColor(area.id, palette),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                (day) => _weekMark(
                  context,
                  s,
                  area,
                  byDay[day]?[area.id],
                  date.format(day),
                  number,
                  highlighted: day == (archiveDate ?? today),
                ),
                area: area,
              ),
            ),
          ),
      ],
    );
  }

  Widget _weekMark(
    BuildContext context,
    Strings s,
    Area area,
    _AreaRecord? value,
    String date,
    NumberFormat number, {
    required bool highlighted,
  }) {
    if (value == null || value.isEmpty) {
      return Center(
        child: Icon(Icons.circle, size: 5, color: context.palette.faint),
      );
    }
    final rating = value.rating;
    final color = areaColor(area.id, context.palette);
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
              style: context.palette.heading.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: highlighted
                    ? context.palette.accent
                    : context.palette.text,
              ),
            ),
          };
    return Tooltip(
      message: [
        areaTitle(s, area),
        date,
        summary,
        if (value.imported != null)
          _statsTime(s, number, area.id, value.duration!),
      ].join(' · '),
      child: ExcludeSemantics(
        child: Center(
          child: FittedBox(fit: BoxFit.scaleDown, child: mark),
        ),
      ),
    );
  }

  Widget _metric(
    BuildContext context,
    String key,
    String title,
    String value,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: context.palette.sub.copyWith(
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          value,
          key: ValueKey(key),
          style: context.palette.heading.copyWith(
            color: context.palette.accent,
            fontSize: 30,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    ],
  );
}
