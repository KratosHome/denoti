part of 'insights.dart';

Future<void> _openAreaReport(
  BuildContext context,
  Area area,
  _RangeData data,
  _Period period,
  DateTime first,
  DateTime today,
  ValueChanged<DateTime> onEdit, {
  required bool allowWeek,
  StatsSnapshot? Function()? reportSnapshot,
  bool compare = true,
}) async {
  Map<DateTime, _AreaRecord> currentRecords() => {
    for (final day in data.days)
      if (data.byDay[day]?[area.id] case final value? when !value.isEmpty)
        day: value,
  };
  final snapshot = reportSnapshot?.call();
  final records = currentRecords();
  if ((records.isEmpty && snapshot == null) || area.id == 'cycle') return;
  final ratings = <AreaScale, List<int>>{};
  for (final value in records.values) {
    if (value.rating case final score?) {
      (ratings[value.scale] ??= []).add(score);
    }
  }
  _WeekChange? change;
  if (period == _Period.week &&
      compare &&
      (snapshot == null || snapshot.previous != null) &&
      ratings.length == 1 &&
      ratings.keys.single != AreaScale.hearts) {
    try {
      final scale = ratings.keys.single;
      final end = period.end(first);
      final previous = data.store.readAreasBetween(
        _offset(first, -7),
        _offset(end.isAfter(today) ? today : end, -7),
      );
      change = _compareWeeks(
        {for (final e in records.entries) e.key: ?e.value.rating},
        (day) {
          final entry = previous[day]?[area.id];
          return entry?.scale == scale ? entry?.rating : null;
        },
      );
    } on Object {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(Strings.of(context).readError)));
    }
  }

  final edit = await Navigator.push<DateTime>(
    context,
    MaterialPageRoute(
      builder: (_) => data.live((page) {
        final snapshot = reportSnapshot?.call();
        final records = currentRecords();
        final days = records.keys.toList()..sort((a, b) => b.compareTo(a));
        final s = Strings.of(page);
        final number = NumberFormat.decimalPattern(s.localeName);
        void open(DateTime day) => _showDayDetails(
          page,
          day,
          data,
          today,
          (edit) => Navigator.pop(page, edit),
          allowWeek: allowWeek,
        );
        return _ReportPage(
          key: ValueKey('report-${area.id}'),
          backKey: 'report-back',
          title: areaTitle(s, area),
          icon: AreaBadge(area.id, icon: area.icon),
          header: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (snapshot != null) ...[
                _Summary(snapshot: snapshot, area: area),
                if (snapshot.byArea[area.id]!.goals > 0)
                  _GoalsProgress(snapshot: snapshot, area: area),
                const SizedBox(height: 12),
              ],
              if ((area.id == 'sleep' || area.id == 'sport') &&
                  data.health?.hasIssue == true)
                data.health!.status(page),
              if (records.isEmpty && snapshot == null)
                Text(s.noEntry, style: page.palette.sub),
              if (records.isNotEmpty)
                _panel(
                  page,
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        snapshot == null
                            ? period.range(s, first)
                            : _dates(s, snapshot.first, snapshot.last),
                        style: page.palette.heading.copyWith(fontSize: 17),
                      ),
                      const SizedBox(height: 12),
                      _AreaRatings(
                        area: area,
                        records: records,
                        ratings: ratings,
                      ),
                      if (period == _Period.week) ...[
                        const SizedBox(height: 16),
                        _AreaChart(
                          area: area,
                          first: first,
                          today: today,
                          records: records,
                          onDay: open,
                        ),
                      ],
                      if (change case final delta?) ...[
                        Divider(height: 26, color: page.palette.border),
                        _changeRow(page, s, delta, 'report-change'),
                      ],
                    ],
                  ),
                ),
              if (area.id == 'sport' && records.isNotEmpty) ...[
                const SizedBox(height: 12),
                _WalkSummary(records: records.values),
              ],
              _FieldSummary(area: area, values: records.values),
              const SizedBox(height: 22),
              Text(
                '${s.statsRelated} · ${number.format(days.length)}',
                style: page.palette.heading,
              ),
            ],
          ),
          itemCount: days.length,
          itemBuilder: (context, i) {
            final day = days[i];
            final otherId = area.id == 'sleep' ? 'sport' : 'sleep';
            final other = data.byDay[day]?[otherId];
            final compare =
                (area.id == 'sleep' || area.id == 'sport') &&
                (records[day]!.imported != null || other?.imported != null);
            return _ReportEntry(
              day: day,
              area: area,
              entry: records[day]!,
              related: compare ? other : null,
              mood: compare ? data.entries[day]?.mood : null,
              onTap: () => open(day),
            );
          },
        );
      }),
    ),
  );
  if (context.mounted && edit != null) onEdit(edit);
}

class _ReportPage extends StatelessWidget {
  const _ReportPage({
    super.key,
    required this.backKey,
    required this.icon,
    required this.title,
    required this.header,
    this.itemCount = 0,
    this.itemBuilder,
  });
  final String backKey, title;
  final Widget icon, header;
  final int itemCount;
  final IndexedWidgetBuilder? itemBuilder;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(4, 6, 18, 10),
                  child: Row(
                    children: [
                      BackButton(
                        key: ValueKey(backKey),
                        color: context.palette.accent,
                      ),
                      icon,
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: context.palette.heading.copyWith(fontSize: 22),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                    itemCount: itemCount + 1,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) =>
                        index == 0 ? header : itemBuilder!(context, index - 1),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AreaRatings extends StatelessWidget {
  const _AreaRatings({
    required this.area,
    required this.records,
    required this.ratings,
  });
  final Area area;
  final Map<DateTime, _AreaRecord> records;
  final Map<AreaScale, List<int>> ratings;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final s = Strings.of(context);
    final number = NumberFormat.decimalPattern(s.localeName);
    final decimal = NumberFormat('0.0', s.localeName);
    final color = areaColor(area.id, palette);
    final scales = records.values.map((v) => v.scale).toSet();
    Widget heart(int score, List<int> scores) {
      final count = scores.where((v) => v == score).length;
      return Row(
        children: [
          Icon(
            score == 2 ? Icons.favorite_rounded : Icons.heart_broken_outlined,
            color: color,
            size: 20,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              ratingLabel(s, AreaScale.hearts, score, areaId: area.id),
              style: palette.sub,
            ),
          ),
          Text(
            number.format(count),
            key: ValueKey('report-heart-${score == 2 ? "high" : "low"}'),
            style: palette.heading.copyWith(color: color, fontSize: 23),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (ratings.isEmpty) ...[
          Text(s.statsNoAreaScore, style: palette.sub),
          const SizedBox(height: 8),
          Text(
            '${s.areaScale} · ${scales.map((v) => scaleTitle(s, v)).join(" · ")}',
            style: palette.sub,
          ),
        ],
        for (final (index, group) in ratings.entries.indexed) ...[
          if (index > 0) Divider(height: 24, color: palette.border),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            runSpacing: 4,
            children: [
              Text(
                scaleTitle(s, group.key),
                style: palette.sub.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '${s.statsRatedDays} · ${number.format(group.value.length)}',
                style: palette.sub,
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (group.key == AreaScale.hearts) ...[
            heart(2, group.value),
            heart(1, group.value),
          ] else
            Text(
              '${decimal.format(group.value.reduce((a, b) => a + b) / group.value.length)} / ${number.format(5)}',
              key: ValueKey('report-average-${group.key.name}'),
              style: palette.heading.copyWith(
                color: color,
                fontSize: 30,
                fontWeight: FontWeight.w800,
              ),
            ),
        ],
        if (scales.length > 1) ...[
          const SizedBox(height: 6),
          Text(s.statsScaleNote, style: palette.sub),
        ],
      ],
    );
  }
}

class _WalkSummary extends StatelessWidget {
  const _WalkSummary({required this.records});
  final Iterable<_AreaRecord> records;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final s = Strings.of(context);
    final number = NumberFormat.decimalPattern(s.localeName);
    final walks = records.where((value) => value.walk).toList();
    final times = walks.map((v) => v.walkTime).nonNulls.toList();
    final total = times.fold(Duration.zero, (a, b) => a + b);
    String duration(Duration time) =>
        '${number.format(time.inMicroseconds / Duration.microsecondsPerMinute)} ${s.minutes}';
    Widget line(String key, String label, String value) => Wrap(
      alignment: WrapAlignment.spaceBetween,
      spacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(label, style: palette.sub),
        Text(
          value,
          key: ValueKey('report-walk-$key'),
          style: palette.heading.copyWith(
            fontSize: 17,
            color: areaColor('sport', palette),
          ),
        ),
      ],
    );
    return _panel(
      context,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          line(
            'count',
            walks.any((item) => item.importedWalk != null)
                ? s.statsWalkDays
                : s.statsWalks,
            number.format(walks.length),
          ),
          if (walks.length != times.length) ...[
            const SizedBox(height: 8),
            line('timed', s.statsTimedWalks, number.format(times.length)),
          ],
          if (times.isNotEmpty) ...[
            Divider(height: 20, color: palette.border),
            line('total', s.statsWalkTime, duration(total)),
            const SizedBox(height: 8),
            line('average', s.statsAverage, duration(total ~/ times.length)),
          ],
        ],
      ),
    );
  }
}

class _ReportEntry extends StatelessWidget {
  const _ReportEntry({
    required this.day,
    required this.area,
    required this.entry,
    required this.related,
    required this.mood,
    required this.onTap,
  });
  final DateTime day;
  final Area area;
  final _AreaRecord entry;
  final _AreaRecord? related;
  final int? mood;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final s = Strings.of(context);
    final number = NumberFormat.decimalPattern(s.localeName);
    final color = areaColor(area.id, palette);
    final label = _dateLabel(DateFormat.MMMMEEEEd(s.localeName).format(day), s);
    final details = _areaDetails(s, number, area, entry);
    final comparison = [
      if (related case _AreaRecord(:final id, duration: final time?))
        '${id == 'sport' ? s.sport : s.sleep} · ${_statsTime(s, number, id, time)}',
      if (mood case final score?)
        '${s.mood} · ${number.format(score)} / ${number.format(5)}',
    ];
    return _panel(
      context,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: palette.heading.copyWith(fontSize: 16),
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: palette.muted, size: 20),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            [
              if (entry.rating case final rating?)
                ratingLabel(s, entry.scale, rating, areaId: area.id),
              ...details,
              if (entry.rating == null && details.isEmpty) s.calendarUnrated,
            ].join(' · '),
            style: palette.sub.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
          ),
          if (comparison.isNotEmpty) ...[
            const SizedBox(height: 6),
            Wrap(
              spacing: 16,
              children: [
                for (final line in comparison) Text(line, style: palette.sub),
              ],
            ),
          ],
          if (entry.note.trim().isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              entry.note,
              style: palette.sub.copyWith(color: palette.text),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
      key: ValueKey('report-entry-${day.toIso8601String().split("T").first}'),
      onTap: onTap,
    );
  }
}
