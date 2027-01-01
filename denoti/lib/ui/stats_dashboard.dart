part of 'insights.dart';

String _amount(Strings s, num value) => NumberFormat.decimalPatternDigits(
  locale: s.localeName,
  decimalDigits: value == value.round() ? 0 : 1,
).format(value);
String _ratio(Strings s, int count, int total) =>
    s.dayGoalProgress(_amount(s, count), _amount(s, total));
String _durationLabel(Strings s, num minutes) {
  if (minutes.abs() > 0 && minutes.abs() < 1) return '< 1 ${s.minutes}';
  final rounded = minutes.abs().round();
  return [
    if (rounded >= 60) '${_amount(s, rounded ~/ 60)} ${s.hours}',
    if (rounded < 60 || rounded % 60 != 0)
      '${_amount(s, rounded % 60)} ${s.minutes}',
  ].join(' ');
}

extension _DisplayMetric on StatsMetric {
  IconData get icon => switch (this) {
    StatsMetric.tasks => Icons.check_circle_outline_rounded,
    StatsMetric.goals => Icons.track_changes_rounded,
    StatsMetric.timer => Icons.timer_outlined,
    StatsMetric.mood => Icons.sentiment_satisfied_alt_rounded,
    StatsMetric.focus => Icons.center_focus_strong_rounded,
    StatsMetric.meetings => Icons.groups_outlined,
    StatsMetric.activity => Icons.fitness_center_rounded,
    StatsMetric.distance => Icons.route_outlined,
    StatsMetric.walks => Icons.directions_walk_rounded,
    StatsMetric.sleep => Icons.bedtime_outlined,
    StatsMetric.notes => Icons.edit_note_rounded,
    StatsMetric.entries => Icons.menu_book_rounded,
    StatsMetric.counter => Icons.numbers_rounded,
    StatsMetric.fields => Icons.bar_chart_rounded,
  };

  num? value(StatsTotals? v) {
    if (v == null) return null;
    return switch (this) {
      StatsMetric.tasks => v.tasks == 0 ? null : v.done,
      StatsMetric.timer =>
        v.timerSessions == 0
            ? null
            : v.timer.inMicroseconds / Duration.microsecondsPerHour,
      StatsMetric.goals => v.goals == 0 ? null : v.achieved,
      StatsMetric.mood => v.rating,
      StatsMetric.focus => v.focus,
      StatsMetric.meetings => v.meetings,
      StatsMetric.activity => v.activity == null ? null : v.activity! / 60,
      StatsMetric.distance => v.distance,
      StatsMetric.walks => v.walks == 0 ? null : v.walks,
      StatsMetric.sleep => v.sleep,
      StatsMetric.notes => v.notes == 0 ? null : v.notes,
      StatsMetric.entries => v.entries == 0 ? null : v.entries,
      StatsMetric.counter => v.counter,
      StatsMetric.fields =>
        v.fields.isEmpty
            ? null
            : v.fields.values.fold<int>(0, (n, f) => n + f.count),
    };
  }

  String unit(Strings s, num n) => switch (this) {
    StatsMetric.timer ||
    StatsMetric.focus ||
    StatsMetric.sleep ||
    StatsMetric.activity => _durationLabel(s, n * 60),
    StatsMetric.distance => '${_amount(s, n)} ${s.areaKm}',
    _ => _amount(s, n),
  };
  String display(Strings s, StatsTotals v) {
    final n = value(v);
    if (n == null) return '—';
    return switch (this) {
      StatsMetric.tasks => _ratio(s, v.done, v.tasks),
      StatsMetric.goals => _ratio(s, v.achieved, v.goals),
      StatsMetric.mood => '${NumberFormat('0.0', s.localeName).format(n)} / 5',
      _ => unit(s, n),
    };
  }
}

class _Dashboard extends StatelessWidget {
  const _Dashboard({
    required this.snapshot,
    required this.wide,
    required this.period,
    required this.cards,
    required this.selected,
    required this.onMetric,
    required this.onCards,
    required this.onAreas,
    required this.onDay,
    required this.onTaskDay,
    required this.weekAreas,
  });
  final StatsSnapshot snapshot;
  final bool wide;
  final _Period period;
  final List<StatsMetric> cards;
  final StatsMetric? selected;
  final ValueChanged<StatsMetric> onMetric;
  final VoidCallback onCards, onAreas;
  final ValueChanged<DateTime> onDay, onTaskDay;
  final Widget? weekAreas;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final p = context.palette;
    final data = snapshot.totals;
    final ids = snapshot.areaIds;
    final byArea = ids.length == 1;
    final defaults =
        cards.length == StatsMetric.defaults.length &&
        cards.indexed.every((e) => StatsMetric.defaults[e.$1] == e.$2);
    final metrics = defaults
        ? [
            StatsMetric.tasks,
            if (byArea && data.focus != null)
              StatsMetric.focus
            else
              StatsMetric.timer,
            StatsMetric.goals,
            if (ids.length > 1 || (byArea && data.rating == null))
              StatsMetric.entries
            else
              StatsMetric.mood,
          ]
        : cards;
    final metric = metrics.contains(selected)
        ? selected!
        : defaults && period == _Period.month && data.rating != null
        ? StatsMetric.mood
        : metrics.where((item) => item.value(data) != null).firstOrNull ??
              metrics.first;
    String title(StatsMetric m) => m == StatsMetric.mood && byArea
        ? s.calendarAreaScore
        : statsLabel(s, m);
    final active = snapshot.areas
        .where((a) => _hasStats(snapshot.byArea[a.id]!))
        .toList();
    Widget card(StatsMetric m) {
      final current = m == metric;
      return Semantics(
        selected: current,
        button: true,
        child: Material(
          color: current ? p.softAccent : p.surface,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: current ? BorderSide(color: p.accent) : BorderSide.none,
          ),
          child: InkWell(
            key: ValueKey('stats-card-${m.name}'),
            onTap: () => onMetric(m),
            child: Padding(
              padding: EdgeInsets.symmetric(
                vertical: wide ? 17 : 10,
                horizontal: wide ? 18 : 13,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        m.icon,
                        size: 18,
                        color: current ? p.accent : p.muted,
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          title(m),
                          style: p.sub.copyWith(
                            color: current ? p.accent : p.muted,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    m.display(s, data),
                    style: p.heading.copyWith(
                      fontSize: wide ? 25 : 21,
                      fontWeight: FontWeight.w800,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Trend(
          key: ValueKey((metric, snapshot.first, snapshot.last, ids.join(','))),
          snapshot: snapshot,
          metric: metric,
          wide: wide,
          title: title(metric),
          onDay: metric == StatsMetric.tasks ? onTaskDay : onDay,
          period: period,
        ),
        if (wide && snapshot.dayCount > 1 && snapshot.days.isNotEmpty) ...[
          const SizedBox(height: 12),
          _DayLink(snapshot: snapshot, onDay: onDay),
        ],
        if (metric == StatsMetric.goals &&
            snapshot.goalProgress.isNotEmpty) ...[
          const SizedBox(height: 12),
          _GoalsProgress(snapshot: snapshot),
        ],
        if (metric == StatsMetric.timer ||
            metric == StatsMetric.fields ||
            metric == StatsMetric.sleep) ...[
          const SizedBox(height: 12),
          _panel(
            context,
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (metric == StatsMetric.sleep && data.sleep != null) ...[
                  _pair(
                    context,
                    s.statsLow,
                    _durationLabel(s, data.minSleep! * 60),
                  ),
                  _pair(
                    context,
                    s.statsHigh,
                    _durationLabel(s, data.maxSleep! * 60),
                  ),
                ],
                for (final a in active)
                  if (metric == StatsMetric.fields)
                    ..._fieldRows(context, snapshot.byArea[a.id]!, area: a)
                  else if (metric.value(snapshot.byArea[a.id]) != null)
                    _pair(
                      context,
                      areaTitle(s, a),
                      metric.display(s, snapshot.byArea[a.id]!),
                    ),
                if (metric == StatsMetric.timer)
                  Text(s.statsTimerHint, style: p.sub),
                if (metric.value(data) == null)
                  Text(s.statsEmptyRange, style: p.sub),
              ],
            ),
          ),
        ],
      ],
    );
    final areas = _panel(
      context,
      Row(
        children: [
          Icon(Icons.grid_view_rounded, size: 19, color: p.accent),
          const SizedBox(width: 9),
          Expanded(
            child: Text(s.statsByArea, style: p.heading.copyWith(fontSize: 15)),
          ),
          Text(_amount(s, active.length), style: p.sub),
          Icon(Icons.chevron_right_rounded, color: p.muted, size: 20),
        ],
      ),
      key: const ValueKey('stats-area-details'),
      onTap: onAreas,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, box) {
            final cols = wide
                ? 4
                : box.maxWidth < 270 ||
                      MediaQuery.textScalerOf(context).scale(14) > 21
                ? 1
                : 2;
            final gap = wide ? 16.0 : 9.0;
            return Column(
              children: [
                for (int i = 0; i < metrics.length; i += cols) ...[
                  if (i > 0) const SizedBox(height: 8),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (int j = 0; j < cols; j++) ...[
                          if (j > 0) SizedBox(width: gap),
                          Expanded(
                            child: i + j < metrics.length
                                ? card(metrics[i + j])
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            );
          },
        ),
        SizedBox(height: wide ? 18 : 14),
        if (wide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 57, child: details),
              const SizedBox(width: 16),
              Expanded(
                flex: 42,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (weekAreas != null)
                      weekAreas!
                    else
                      _Summary(snapshot: snapshot),
                    const SizedBox(height: 12),
                    areas,
                  ],
                ),
              ),
            ],
          )
        else ...[
          details,
          const SizedBox(height: 12),
          areas,
          Center(
            child: TextButton.icon(
              key: const ValueKey('stats-customize'),
              onPressed: onCards,
              icon: const Icon(Icons.tune_rounded, size: 18),
              label: Text(s.statsCards),
            ),
          ),
        ],
      ],
    );
  }
}

class _Trend extends StatefulWidget {
  const _Trend({
    super.key,
    required this.snapshot,
    required this.metric,
    required this.title,
    required this.onDay,
    required this.wide,
    required this.period,
  });
  final StatsSnapshot snapshot;
  final StatsMetric metric;
  final String title;
  final bool wide;
  final ValueChanged<DateTime> onDay;
  final _Period period;
  @override
  State<_Trend> createState() => _TrendState();
}

class _TrendState extends State<_Trend> {
  late int offset = ((widget.snapshot.dayCount - 1) ~/ 7) * 7;
  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = Strings.of(context);
    final data = widget.snapshot;
    final m = widget.metric;
    final tasks = m == StatsMetric.tasks;
    final v = data.totals;
    final color = tasks ? p.mint : p.accent;
    final previous = data.previous;
    final old = m.value(previous?.totals), now = m.value(v);
    final delta = now == null || old == null ? null : now - old;
    final week = widget.period == _Period.week;
    final count = week ? 7 : (data.dayCount - offset).clamp(1, 7);
    final days = List.generate(count, (i) => _offset(data.first, offset + i));
    final start = days.first, end = days.last;
    final max = days.fold<num>(m == StatsMetric.mood ? 5 : 1, (a, d) {
      final n = (tasks ? data.days[d]?.tasks : m.value(data.days[d])) ?? 0;
      return n > a ? n : a;
    });
    String completion(StatsTotals total) =>
        NumberFormat.percentPattern(s.localeName)
            .format(total.done / total.tasks);

    final headline = tasks && v.tasks > 0 ? completion(v) : m.display(s, v);
    final heading = tasks
        ? s.statsCompletedDaily
        : '${widget.title} · ${s.statsDaily}';

    String comparison(StatsSnapshot prior, num change) {
      final dates = _dates(s, prior.first, prior.last);
      if (tasks) {
        final totals = prior.totals;
        return '$dates · ${completion(totals)} (${m.display(s, totals)})';
      }
      final sign = change > 0
          ? '+'
          : change < 0
          ? '−'
          : '';
      return '$sign${m.unit(s, change.abs())} · $dates';
    }

    final caption = delta != null && previous != null
        ? comparison(previous, delta)
        : now == null
        ? s.statsEmptyRange
        : m == StatsMetric.mood
        ? '${s.statsRatedDays} · ${_ratio(s, v.ratedDays, data.dayCount)}'
        : m == StatsMetric.focus || m == StatsMetric.timer
        ? s.statsSeparate
        : _dates(s, data.first, data.last);
    final height = widget.wide ? 124.0 : 82.0;
    Widget bar(DateTime day) {
      final item = data.days[day];
      final n = m.value(item);
      final total = tasks ? item?.tasks : n;
      final label = switch (n) {
        null => '—',
        _ when tasks => '${item!.done}/${item.tasks}',
        > 0 && < 1 when m == StatsMetric.timer => m.unit(s, n),
        _ => _amount(s, n),
      };
      final name = DateFormat.E(s.localeName).format(day);
      final fullDate = DateFormat.yMMMMEEEEd(s.localeName).format(day);
      final future = day.isAfter(data.last);
      final value = item == null ? '—' : m.display(s, item);
      return Semantics(
        label: '$fullDate · ${widget.title} · $value',
        button: !future,
        child: InkWell(
          key: ValueKey(
            'stats-trend-${day.toIso8601String().substring(0, 10)}',
          ),
          onTap: future ? null : () => widget.onDay(day),
          borderRadius: BorderRadius.circular(12),
          child: ExcludeSemantics(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                SizedBox(
                  height:
                      height +
                      MediaQuery.textScalerOf(context).scale(12) * 1.8 +
                      6,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      _fit(
                        context,
                        label,
                        size: 12,
                        color: n == null ? p.muted : p.text,
                      ),
                      const SizedBox(height: 4),
                      if (total != null && total > 0)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(7),
                          child: Container(
                            width: widget.wide ? 32 : 23,
                            height: height * total / max,
                            color: tasks ? p.border : color,
                            alignment: Alignment.bottomCenter,
                            child: FractionallySizedBox(
                              heightFactor: ((n ?? 0) / total).clamp(0.0, 1.0),
                              widthFactor: 1,
                              child: ColoredBox(color: color),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                _fit(context, _dateLabel(name, s), size: 13),
              ],
            ),
          ),
        ),
      );
    }

    Widget legend(Color tint, String text) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: tint,
            borderRadius: BorderRadius.circular(3),
          ),
          child: const SizedBox.square(dimension: 10),
        ),
        const SizedBox(width: 6),
        Flexible(child: Text(text, style: p.sub.copyWith(fontSize: 12))),
      ],
    );
    return _panel(
      context,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 6,
            children: [
              Text(
                heading,
                style: p.heading.copyWith(
                  fontSize: widget.wide ? 19 : 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                headline,
                style: p.heading.copyWith(
                  fontSize: 21,
                  color: color,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            caption,
            key: const ValueKey('stats-trend-caption'),
            style: p.sub.copyWith(fontSize: 13),
          ),
          if (data.dayCount > 7 && now != null) ...[
            const SizedBox(height: 12),
            _RangeStrip(
              data: data,
              metric: m,
              offset: offset,
              color: color,
              onPick: (value) => setState(() => offset = value),
            ),
            Row(
              children: [
                IconButton(
                  onPressed: offset == 0
                      ? null
                      : () => setState(() => offset -= 7),
                  tooltip: s.statsPrevious,
                  icon: const Icon(Icons.chevron_left),
                ),
                Expanded(
                  child: Text(
                    _dates(s, start, end),
                    style: p.sub,
                    textAlign: TextAlign.center,
                  ),
                ),
                IconButton(
                  onPressed: offset + 7 >= data.dayCount
                      ? null
                      : () => setState(() => offset += 7),
                  tooltip: s.statsNext,
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
          ],
          if (now != null) ...[
            const SizedBox(height: 10),
            Row(children: [for (final day in days) Expanded(child: bar(day))]),
            if (tasks) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 18,
                runSpacing: 6,
                children: [
                  legend(color, s.planCompleted),
                  legend(p.border, s.statsRemaining),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _DayLink extends StatelessWidget {
  const _DayLink({required this.snapshot, required this.onDay});
  final StatsSnapshot snapshot;
  final ValueChanged<DateTime> onDay;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final p = context.palette;
    final day = snapshot.days.keys.last;
    final t = snapshot.days[day]!;
    final count = snapshot.dailyAreas[day]?.length ?? 0;
    final summary = [
      if (t.tasks > 0) '${s.tasks} · ${StatsMetric.tasks.display(s, t)}',
      if (count > 0) '${s.statsAreas} · ${_amount(s, count)}',
      if (t.notes > 0) '${s.notes} · ${_amount(s, t.notes)}',
      if (t.rating != null)
        '${snapshot.areaIds.isEmpty ? s.mood : s.calendarAreaScore} · ${StatsMetric.mood.display(s, t)}',
    ];
    return _panel(
      context,
      Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _dateLabel(DateFormat.MMMMEEEEd(s.localeName).format(day), s),
                  style: p.heading.copyWith(fontSize: 16),
                ),
                if (summary.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(summary.join('   ·   '), style: p.sub),
                ],
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: p.muted),
        ],
      ),
      key: const ValueKey('stats-latest-day'),
      onTap: () => onDay(day),
    );
  }
}

// One bar per date for a month. Longer ranges use a fixed number of
// buckets, so paging through years never builds a widget for every day.
class _RangeStrip extends StatelessWidget {
  const _RangeStrip({
    required this.data,
    required this.metric,
    required this.offset,
    required this.color,
    required this.onPick,
  });
  final StatsSnapshot data;
  final StatsMetric metric;
  final int offset;
  final Color color;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = Strings.of(context);
    final step = (data.dayCount / 42).ceil();
    final length = (data.dayCount / step).ceil();
    final values = List<num?>.filled(length, null);
    final samples = List<int>.filled(length, 0);
    final average = metric == StatsMetric.sleep || metric == StatsMetric.mood;
    for (final item in data.days.entries) {
      final value = metric.value(item.value);
      if (value == null) continue;
      final i = dayDistance(data.first, item.key) ~/ step;
      if (metric == StatsMetric.goals) {
        values[i] = value;
      } else {
        values[i] = (values[i] ?? 0) + value;
      }
      samples[i]++;
    }
    num max = metric == StatsMetric.mood ? 5 : 1;
    for (var i = 0; i < length; i++) {
      if (values[i] == null) continue;
      if (average) values[i] = values[i]! / samples[i];
      if (values[i]! > max) max = values[i]!;
    }
    Widget column(int index) {
      final start = index * step;
      final end = (start + step - 1).clamp(0, data.dayCount - 1);
      final selected = start < offset + 7 && end >= offset;
      final n = values[index];
      final date = _dates(
        s,
        _offset(data.first, start),
        _offset(data.first, end),
        year: false,
      );
      final amount = n == null ? '—' : metric.unit(s, n);
      return Expanded(
        child: Tooltip(
          message: '$date · $amount',
          child: InkWell(
            key: ValueKey('stats-range-$index'),
            onTap: () => onPick(start ~/ 7 * 7),
            child: Container(
              height: 58,
              color: selected ? p.softAccent : null,
              padding: const EdgeInsets.symmetric(horizontal: 1, vertical: 4),
              alignment: Alignment.bottomCenter,
              child: Container(
                height: n == null ? 1 : (n / max * 50).clamp(3.0, 50.0),
                decoration: BoxDecoration(
                  color: n == null
                      ? p.border
                      : color.withValues(alpha: selected ? 1 : .65),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        Row(children: [for (var i = 0; i < length; i++) column(i)]),
        const SizedBox(height: 4),
        Row(
          children: [
            for (final i in [0, 1, 2, 3, 4])
              Expanded(
                child: _fit(
                  context,
                  DateFormat(
                    data.dayCount <= 31
                        ? 'd'
                        : data.dayCount <= 366
                        ? 'MMM'
                        : 'yMMM',
                    s.localeName,
                  ).format(
                    _offset(data.first, ((data.dayCount - 1) * i / 4).round()),
                  ),
                  size: 11,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
