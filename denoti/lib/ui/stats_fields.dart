part of 'insights.dart';

class _FieldSummary extends StatelessWidget {
  const _FieldSummary({required this.area, required this.values});

  final Area area;
  final Iterable<_AreaRecord> values;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final s = Strings.of(context);
    final number = NumberFormat.decimalPattern(s.localeName);
    // AreaField equality includes the original name, type and unit as well as ID.
    final fields = <AreaField, List<String>>{};
    final hasImport = values.any((value) => value.imported != null);
    final times = <Duration>[];
    for (final value in values) {
      if ((area.id == 'sleep' || hasImport) && value.duration != null) {
        times.add(value.duration!);
      }
      for (final answer in value.allAnswers) {
        if (answer.valid) (fields[answer.field] ??= []).add(answer.value);
      }
    }
    if (fields.isEmpty && times.isEmpty) return const SizedBox.shrink();

    List<String> measurements(Iterable<num> readings, String unit) {
      final total = readings.fold<num>(0, (a, b) => a + b);
      String format(num value) =>
          [number.format(value), if (unit.isNotEmpty) unit].join(' ');
      return [
        '${s.totalCount} · ${format(total)}',
        '${s.statsAverage} · ${format(total / readings.length)}',
      ];
    }

    List<String> timeSummary() {
      if (!hasImport) {
        return measurements(times.map((time) => time.inHours), s.hours);
      }
      final total = times.reduce((a, b) => a + b);
      return [
        '${s.totalCount} · ${_statsTime(s, number, area.id, total)}',
        '${s.statsAverage} · ${_statsTime(s, number, area.id, total ~/ times.length)}',
        '${s.healthTitle} · ${s.localOnly}',
      ];
    }

    List<String> results(
      AreaField field,
      List<String> answers,
    ) => switch (field.kind) {
      AreaFieldKind.number => measurements(
        answers.map((v) => num.parse(v.replaceAll(',', '.'))),
        fieldUnit(s, field),
      ),
      AreaFieldKind.yesNo => [
        '${s.areaYes} · ${number.format(answers.where((v) => v == 'yes').length)}',
        '${s.areaNo} · ${number.format(answers.where((v) => v == 'no').length)}',
      ],
      AreaFieldKind.text => [s.areaFieldText],
    };

    Widget row(String label, int count, List<String> items) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Divider(height: 22, color: palette.border),
        Wrap(
          spacing: 12,
          runSpacing: 2,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              label,
              style: palette.heading.copyWith(
                fontSize: 15,
                color: areaColor(area.id, palette),
              ),
            ),
            Text(
              '${s.entries} · ${number.format(count)}',
              style: palette.sub.copyWith(fontSize: 13),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 18,
          runSpacing: 2,
          children: [for (final item in items) Text(item, style: palette.sub)],
        ),
      ],
    );

    return Padding(
      key: const ValueKey('stats-fields'),
      padding: const EdgeInsets.only(top: 12),
      child: _panel(
        context,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              s.statsFieldSummary,
              style: palette.heading.copyWith(fontSize: 16),
            ),
            if (times.isNotEmpty) row(s.duration, times.length, timeSummary()),
            for (final entry in fields.entries)
              row(
                fieldTitle(s, entry.key),
                entry.value.length,
                results(entry.key, entry.value),
              ),
          ],
        ),
      ),
    );
  }
}
