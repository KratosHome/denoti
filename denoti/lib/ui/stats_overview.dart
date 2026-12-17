part of 'insights.dart';

class _Overview extends StatelessWidget {
  const _Overview({
    required this.data,
    required this.today,
    required this.onEdit,
    required this.period,
    required this.first,
    this.archiveDate,
  });

  final _RangeData data;
  final DateTime today;
  final ValueChanged<DateTime> onEdit;
  final _Period period;
  final DateTime first;
  final DateTime? archiveDate;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final archive = archiveDate != null;
    final last = archive ? _offset(first, 6) : today;
    final title = switch (period) {
      _Period.week when archive => _archiveRange(s, first, last),
      _Period.week => s.lastWeek,
      _Period.month => DateFormat.yMMMM(s.localeName).format(first),
      _Period.year => DateFormat.y(s.localeName).format(first),
    };
    final entries = data.entries;
    final header = Text(
      title,
      key: archive ? const ValueKey('archive-week-range') : null,
      style: _heading,
    );
    if (entries.isEmpty) {
      if (archive) {
        return _panel(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              header,
              const SizedBox(height: 12),
              Text(s.archiveWeekEmpty, style: _sub),
            ],
          ),
        );
      }
      return _panel(
        Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.asset(
                'assets/landscape.png',
                fit: BoxFit.cover,
                width: double.infinity,
                height: 140,
                excludeFromSemantics: true,
              ),
            ),
            const SizedBox(height: 20),
            header,
            const SizedBox(height: 8),
            Text(
              period == _Period.month ? s.monthEmpty : s.weekEmpty,
              style: _sub,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => onEdit(today),
              child: Text(s.editDay),
            ),
          ],
        ),
      );
    }

    final number = NumberFormat.decimalPattern(s.localeName);
    final decimal = NumberFormat('0.0', s.localeName);
    final weekday = DateFormat.E(s.localeName);
    final days = [for (var d = first; !d.isAfter(last); d = _offset(d, 1)) d];
    final average = _mean(entries.values.map((e) => e.mood).whereType<int>());
    final active = <String, List<AreaEntry>>{};
    for (final values in data.byDay.values) {
      for (final item in values.entries) {
        if (!item.value.isEmpty) (active[item.key] ??= []).add(item.value);
      }
    }
    final areas = data.areas
        .where((area) => active.containsKey(area.id))
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _panel(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              header,
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _metric(
                      s.averageMood,
                      average == null ? '—' : decimal.format(average),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _metric(s.entries, number.format(entries.length)),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              if (average == null)
                Text(s.noMood, style: _sub)
              else
                _chart(s, days, weekday, number, decimal),
              if (archive) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    for (final day in days)
                      Expanded(
                        child: _ArchiveDate(
                          day: day,
                          selected: day == archiveDate,
                          future: day.isAfter(today),
                        ),
                      ),
                  ],
                ),
              ],
              if (areas.isNotEmpty) ...[
                const Divider(color: Color(0xFF303750), height: 30),
                if (period == _Period.week)
                  _areaWeek(s, areas, days, data.byDay, weekday, number)
                else ...[
                  Text(s.areas, style: _heading.copyWith(fontSize: 16)),
                  for (final area in areas)
                    _areaSummary(s, area, active[area.id]!, number, decimal),
                ],
              ],
            ],
          ),
        ),
        const SizedBox(height: 22),
        Text(archive ? s.entries : s.recentEntries, style: _heading),
        for (final day in days.reversed.where(entries.containsKey).take(7)) ...[
          const SizedBox(height: 12),
          _preview(
            s,
            day,
            data,
            number,
            today,
            onEdit,
            onDetails: () => _showDayDetails(
              context,
              day,
              data,
              today,
              onEdit,
              allowWeek: !archive,
            ),
          ),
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

  Widget _chart(
    Strings s,
    List<DateTime> days,
    DateFormat weekday,
    NumberFormat number,
    NumberFormat decimal,
  ) {
    final date = DateFormat.MMMEd(s.localeName);
    final month = DateFormat.MMMM(s.localeName);
    final groups = <int, List<DateTime>>{};
    for (final day in days) {
      final index = switch (period) {
        _Period.week => day.weekday,
        _Period.month => (day.day - 1) ~/ 7,
        _Period.year => day.month,
      };
      (groups[index] ??= []).add(day);
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final group in groups.values)
          Expanded(
            child: _bar(
              s,
              group,
              switch (period) {
                _Period.week => weekday.format(group.first),
                _Period.month =>
                  group.length == 1
                      ? number.format(group.first.day)
                      : '${number.format(group.first.day)}–${number.format(group.last.day)}',
                _Period.year => number.format(group.first.month),
              },
              switch (period) {
                _Period.week => date.format(group.first),
                _Period.month =>
                  group.length == 1
                      ? date.format(group.first)
                      : '${date.format(group.first)} – ${date.format(group.last)}',
                _Period.year => month.format(group.first),
              },
              period == _Period.week ? number : decimal,
            ),
          ),
      ],
    );
  }

  Widget _areaSummary(
    Strings s,
    Area area,
    List<AreaEntry> values,
    NumberFormat number,
    NumberFormat decimal,
  ) {
    final rated = values.where((value) => value.rating != null).toList();
    final scales = rated.map((value) => value.scale).toSet();
    final details = ['${s.activeDays} · ${number.format(values.length)}'];
    // Only aggregate scores that use a single scale throughout the period.
    if (scales.length == 1) {
      if (scales.single == AreaScale.hearts) {
        final high = rated.where((v) => v.rating == 2).length;
        details.add(
          '${s.heartHigh} · ${number.format(high)} / ${number.format(rated.length)}',
        );
      } else {
        final mean = _mean(rated.map((v) => v.rating!))!;
        details.add('${decimal.format(mean)} / ${number.format(5)}');
      }
    }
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
                      child: Text(
                        areaTitle(s, area),
                        style: _sub.copyWith(fontWeight: FontWeight.w600),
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

  Widget _metric(String title, String value) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: _sub),
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          value,
          style: _heading.copyWith(
            color: _accent,
            fontSize: 31,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    ],
  );

  Widget _bar(
    Strings s,
    List<DateTime> group,
    String label,
    String date,
    NumberFormat format,
  ) {
    if (archiveDate != null && group.first.isAfter(today)) {
      return const SizedBox.shrink();
    }
    final entries = group.map((day) => data.entries[day]).whereType<Entry>();
    final mood = _mean(entries.map((entry) => entry.mood).whereType<int>());
    final color = _moodColors[mood?.round() ?? 0];
    final value = mood == null ? '—' : format.format(mood);
    final description = switch (mood) {
      null => entries.isEmpty ? s.noEntry : s.noMood,
      _ when period == _Period.week => _mood(s, mood.toInt()),
      _ => '${s.averageMood} · $value',
    };
    return Tooltip(
      message: '$date · $description',
      child: ExcludeSemantics(
        child: Column(
          children: [
            _fit(value, color: color),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Container(
                width: 22,
                height: mood == null ? 3 : mood * 19.0,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      color.withValues(alpha: mood == null ? .28 : 1),
                      color.withValues(alpha: .36),
                    ],
                  ),
                ),
              ),
            ),
            if (archiveDate == null) ...[
              const SizedBox(height: 8),
              _fit(label, color: group.last == today ? _accent : _muted),
            ],
          ],
        ),
      ),
    );
  }
}
