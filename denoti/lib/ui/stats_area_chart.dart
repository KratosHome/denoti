part of 'insights.dart';

class _AreaChart extends StatelessWidget {
  const _AreaChart({
    required this.area,
    required this.first,
    required this.today,
    required this.records,
    required this.onDay,
  });

  final Area area;
  final DateTime first, today;
  final Map<DateTime, AreaEntry> records;
  final ValueChanged<DateTime> onDay;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final number = NumberFormat.decimalPattern(s.localeName);
    final date = DateFormat.yMMMMEEEEd(s.localeName);
    final color = areaColor(area.id, context.palette);
    final days = List.generate(7, (i) => _offset(first, i));
    final values = days
        .where((day) => !day.isAfter(today))
        .map((day) => records[day])
        .whereType<AreaEntry>();
    final bars = values.any(
      (v) => v.scale == AreaScale.points && v.rating != null,
    );
    final walks = area.id == 'sport' && values.any((v) => v.walk);

    Widget column(DateTime day) {
      final future = day.isAfter(today);
      final value = future ? null : records[day];
      final rating = value?.rating;
      final walk = walks && value?.walk == true;
      final iso = day.toIso8601String().split('T').first;
      final hint = [
        date.format(day),
        if (!future)
          if (value == null)
            s.calendarAreaEmpty
          else if (rating == null)
            s.calendarUnrated
          else
            ratingLabel(s, value.scale, rating, areaId: area.id),
        if (walk) s.walk,
        if (value?.duration case final duration?)
          '${number.format(duration)} ${area.id == 'sleep' ? s.hours : s.minutes}',
      ].join(' · ');
      return Tooltip(
        message: hint,
        child: InkWell(
          key: ValueKey('report-day-$iso'),
          borderRadius: BorderRadius.circular(10),
          onTap: value == null ? null : () => onDay(day),
          child: ExcludeSemantics(
            child: Column(
              children: [
                if (walks)
                  SizedBox(
                    height: 21,
                    child: walk
                        ? Icon(
                            Icons.directions_walk_rounded,
                            size: 18,
                            color: color,
                          )
                        : null,
                  ),
                SizedBox(
                  height: bars ? 106 : 44,
                  child: Center(
                    child: future
                        ? null
                        : _mark(context, value, number, color, bars),
                  ),
                ),
                const SizedBox(height: 6),
                _ArchiveDate(day: day, selected: day == today, future: future),
              ],
            ),
          ),
        ),
      );
    }

    return Row(
      children: [for (final day in days) Expanded(child: column(day))],
    );
  }

  Widget _mark(
    BuildContext context,
    AreaEntry? value,
    NumberFormat number,
    Color color,
    bool bars,
  ) {
    final rating = value?.rating;
    if (value != null && rating != null && value.scale == AreaScale.points) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Expanded(
            child: _fit(context, number.format(rating), color: color, size: 14),
          ),
          const SizedBox(height: 4),
          Container(
            height: 78,
            width: 22,
            alignment: Alignment.bottomCenter,
            decoration: BoxDecoration(
              color: context.palette.raised,
              borderRadius: BorderRadius.circular(8),
            ),
            child: FractionallySizedBox(
              heightFactor: rating / 5,
              widthFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [color, color.withValues(alpha: .4)],
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }
    final mark = switch (value) {
      null => Text('–', style: context.palette.sub),
      AreaEntry(rating: null) => Icon(
        Icons.edit_note_rounded,
        color: color,
        size: 21,
      ),
      AreaEntry(scale: AreaScale.hearts) => Icon(
        rating == 2 ? Icons.favorite_rounded : Icons.heart_broken_outlined,
        color: color,
        size: 23,
      ),
      AreaEntry(rating: final score?) => FaceIcon(
        score,
        color: color,
        size: 24,
      ),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Align(
        alignment: bars ? Alignment.bottomCenter : Alignment.center,
        child: Container(
          height: 40,
          width: 40,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: value == null
                ? context.palette.raised
                : color.withValues(alpha: .11),
            borderRadius: BorderRadius.circular(12),
          ),
          child: FittedBox(fit: BoxFit.scaleDown, child: mark),
        ),
      ),
    );
  }
}
