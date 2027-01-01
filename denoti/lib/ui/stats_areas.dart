part of 'insights.dart';

bool _hasStats(StatsTotals t) => t.activeDays > 0 || t.goals > 0;

Widget _pair(BuildContext context, String title, String value) {
  final p = context.palette;
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      spacing: 10,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(title, style: p.sub),
        Text(value, style: p.heading.copyWith(fontSize: 16)),
      ],
    ),
  );
}

Iterable<Widget> _fieldRows(
  BuildContext context,
  StatsTotals t, {
  Area? area,
}) sync* {
  final s = Strings.of(context);
  for (final MapEntry(key: field, value: values) in t.fields.entries) {
    final label = [
      if (area != null) areaTitle(s, area),
      fieldTitle(s, field),
    ].join(' · ');
    final unit = fieldUnit(s, field);
    yield _pair(
      context,
      label,
      field.kind == AreaFieldKind.yesNo
          ? '${s.areaYes} · ${_ratio(s, values.total.toInt(), values.count)}'
          : '${_amount(s, values.total)} $unit · ${s.statsAverage} ${_amount(s, values.average)} $unit'
                .trim(),
    );
  }
}

class _GoalsProgress extends StatelessWidget {
  const _GoalsProgress({required this.snapshot, this.area});
  final StatsSnapshot snapshot;
  final Area? area;
  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final items = snapshot.goalProgress
        .where((e) => area == null || e.areaId == area!.id)
        .toList();
    if (items.isEmpty) return const SizedBox.shrink();
    final long = items.length > 7;
    return _panel(
      context,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(s.goalsTitle, style: context.palette.heading),
          SizedBox(
            height: long ? 280 : null,
            child: ListView.builder(
              shrinkWrap: !long,
              primary: false,
              physics: long ? null : const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              itemCount: items.length,
              itemBuilder: (context, i) {
                final g = items[i];
                return _pair(
                  context,
                  [
                    if (snapshot.dayCount > 7)
                      DateFormat.yMMMd(s.localeName).format(g.monday),
                    g.name,
                  ].join(' · '),
                  _ratio(s, g.progress, g.target),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.snapshot, this.area});
  final StatsSnapshot snapshot;
  final Area? area;
  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final p = context.palette;
    final t = snapshot.byArea[area?.id] ?? snapshot.totals;
    final before = snapshot.previous;
    final prev = before?.byArea[area?.id] ?? before?.totals;
    final hearts = t.togetherDays + t.difficultDays;
    return _panel(
      context,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            area == null ? s.totalCount : areaTitle(s, area!),
            style: p.heading,
          ),
          const SizedBox(height: 6),
          for (final m in [
            StatsMetric.tasks,
            StatsMetric.timer,
            StatsMetric.goals,
            StatsMetric.focus,
            StatsMetric.meetings,
            StatsMetric.activity,
            StatsMetric.walks,
            StatsMetric.distance,
            StatsMetric.sleep,
            StatsMetric.counter,
            StatsMetric.notes,
            StatsMetric.entries,
          ])
            if (m.value(t) != null &&
                (m != StatsMetric.walks || t.walks > 0 || area?.id == 'sport'))
              _pair(context, statsLabel(s, m), m.display(s, t)),
          if (t.rating != null) ...[
            _pair(
              context,
              area == null && snapshot.areaIds.isEmpty
                  ? s.mood
                  : s.statsAverage,
              StatsMetric.mood.display(s, t),
            ),
            _pair(
              context,
              s.statsRatedDays,
              _ratio(s, t.ratedDays, snapshot.dayCount),
            ),
          ],
          if (hearts > 0 || area?.scale == AreaScale.hearts) ...[
            _pair(context, s.heartHigh, _amount(s, t.togetherDays)),
            _pair(context, s.heartLow, _amount(s, t.difficultDays)),
            _pair(
              context,
              s.calendarUnrated,
              _amount(s, snapshot.dayCount - hearts),
            ),
          ],
          if (t.together != null)
            _pair(context, s.areaTogether, _durationLabel(s, t.together!)),
          if (t.sleep != null) ...[
            _pair(context, s.statsLow, _durationLabel(s, t.minSleep! * 60)),
            _pair(context, s.statsHigh, _durationLabel(s, t.maxSleep! * 60)),
            if (prev?.sleep != null)
              _pair(
                context,
                _dates(s, before!.first, before.last),
                StatsMetric.sleep.display(s, prev!),
              ),
          ],
          if (t.focus != null || t.timerSessions > 0)
            Text(s.statsSeparate, style: p.sub),
        ],
      ),
    );
  }
}

class _StatsAreas extends StatelessWidget {
  const _StatsAreas({
    required this.snapshot,
    required this.reportSnapshot,
    required this.data,
    required this.period,
    required this.today,
    required this.onEdit,
    required this.onCounter,
    required this.onFilters,
  });
  final StatsSnapshot snapshot;
  final StatsSnapshot? Function() reportSnapshot;
  final _RangeData data;
  final _Period period;
  final DateTime today;
  final ValueChanged<DateTime> onEdit;
  final VoidCallback? onCounter;
  final VoidCallback onFilters;

  Widget _area(BuildContext context, Area area) {
    final s = Strings.of(context);
    final p = context.palette;
    final t = snapshot.byArea[area.id]!;
    final custom = t.fields.entries
        .where((f) => f.key.name.isNotEmpty)
        .firstOrNull;
    final amount = switch (area.id) {
      'work' when t.focus != null => StatsMetric.focus.display(s, t),
      'sport' when t.activity != null => StatsMetric.activity.display(s, t),
      'sleep' when t.sleep != null => StatsMetric.sleep.display(s, t),
      'love' when t.together != null => _durationLabel(s, t.together!),
      _ when custom != null =>
        custom.key.kind == AreaFieldKind.yesNo
            ? _ratio(s, custom.value.total.toInt(), custom.value.count)
            : '${_amount(s, custom.value.total)} ${fieldUnit(s, custom.key)}'
                  .trim(),
      _ when t.timerSessions > 0 => StatsMetric.timer.display(s, t),
      _ when t.rating != null => StatsMetric.mood.display(s, t),
      _ => '${_amount(s, t.activeDays)} ${s.daysUnit}',
    };
    final details = [
      if (t.counter != null) '${s.emojiCounter} · ${_amount(s, t.counter!)}',
      if (t.focus != null) statsLabel(s, StatsMetric.focus),
      if (t.meetings != null)
        '${statsLabel(s, StatsMetric.meetings)} · ${t.meetings}',
      if (t.tasks > 0) '${s.tasks} · ${StatsMetric.tasks.display(s, t)}',
      if (t.distance != null) StatsMetric.distance.display(s, t),
      if (t.walks > 0) '${s.statsWalks} · ${t.walks}',
      if (t.sleep != null)
        '${s.statsAverage} · ${_ratio(s, t.sleepDays, snapshot.dayCount)}',
      if (t.togetherDays + t.difficultDays > 0)
        '${s.heartHigh} · ${t.togetherDays}   ${s.heartLow} · ${t.difficultDays}',
      if (custom != null) fieldTitle(s, custom.key),
    ];
    return _panel(
      context,
      Row(
        children: [
          AreaBadge(area.id, icon: area.icon),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 8,
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    Text(
                      areaTitle(s, area),
                      style: p.heading.copyWith(fontSize: 17),
                    ),
                    Text(
                      amount,
                      style: p.heading.copyWith(
                        color: areaColor(area.id, p),
                        fontSize: 17,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  details.isEmpty
                      ? '${s.activeDays} · ${t.activeDays}'
                      : details.join('  ·  '),
                  style: p.sub,
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, size: 20, color: p.muted),
        ],
      ),
      key: ValueKey('stats-area-${area.id}'),
      onTap: () => _openAreaReport(
        context,
        area,
        data,
        period,
        snapshot.first,
        today,
        onEdit,
        allowWeek: true,
        reportSnapshot: reportSnapshot,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final areas = snapshot.areas.where(
      (a) => _hasStats(snapshot.byArea[a.id]!),
    );
    final cards = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final area in areas) ...[
          _area(context, area),
          const SizedBox(height: 10),
        ],
        if (areas.isEmpty)
          _panel(
            context,
            Column(
              children: [
                Text(s.statsEmptyRange, style: context.palette.heading),
                TextButton(onPressed: onFilters, child: Text(s.calendarAll)),
              ],
            ),
          ),
      ],
    );
    final summary = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_hasStats(snapshot.totals)) _Summary(snapshot: snapshot),
        if (onCounter != null)
          TextButton.icon(
            onPressed: onCounter,
            icon: const Icon(Icons.numbers_rounded),
            label: Text(s.counterStats),
          ),
      ],
    );
    return LayoutBuilder(
      builder: (context, box) => box.maxWidth > 760
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 6, child: cards),
                const SizedBox(width: 16),
                Expanded(flex: 4, child: summary),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [cards, const SizedBox(height: 6), summary],
            ),
    );
  }
}
