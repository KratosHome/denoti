import 'package:intl/intl.dart' show NumberFormat;

import '../data/journal_store.dart';
import '../l10n/generated/strings.dart';

enum StatsAiMetric {
  tasks,
  timer,
  focus,
  goals,
  rating,
  meetings,
  distance,
  activity,
  walks,
  sleep,
  hearts,
  areaRatings,
  notes,
}

typedef StatsAiRow = ({StatsAiMetric? metric, String label, String value});

/// Only allowlisted numbers and localized labels enter the report. The user's
/// explicit question is the only free-form string in any delivery format.
class StatsAiReport {
  StatsAiReport(
    this.snapshot,
    this.strings, {
    this.daily = false,
    this.onlyDaysWithData = false,
    this.compare = true,
    this.question = '',
    Set<StatsAiMetric>? selection,
  }) {
    if (!snapshot.forExport || snapshot.previous?.forExport == false) {
      throw ArgumentError('An export snapshot is required.');
    }
    available = [
      for (final key in StatsAiMetric.values)
        if (_available(key, snapshot)) key,
    ];
    selected = [
      for (final key in available)
        if (selection?.contains(key) ?? key != StatsAiMetric.notes) key,
    ];
  }

  final StatsSnapshot snapshot;
  final Strings strings;
  final bool daily, onlyDaysWithData, compare;
  final String question;
  late final List<StatsAiMetric> available, selected;
  late final _number = NumberFormat('#,##0.###', strings.localeName);
  late final _rating = NumberFormat('0.0', strings.localeName);
  late final _percent = NumberFormat.percentPattern(strings.localeName);

  static String date(DateTime day) => day.toIso8601String().split('T').first;

  String range(StatsSnapshot data) => data.first == data.last
      ? date(data.first)
      : '${date(data.first)} – ${date(data.last)}';

  late final _areas = <String, String>{
    for (final (index, area) in snapshot.areas.indexed)
      if (area.id != 'cycle')
        area.id: switch (area.id) {
          'work' => strings.work,
          'sport' => strings.sport,
          'love' => strings.love,
          'sleep' => strings.sleep,
          _ => '${strings.customArea} ${index + 1}',
        },
  };

  String get title => snapshot.areaIds.isEmpty
      ? strings.calendarAll
      : _areas.values.join(' · ');

  // Other areas can use a heart scale too. Their answers are not about a partner.
  bool get _relationship =>
      snapshot.areaIds.length != 1 || snapshot.areaIds.contains('love');
  String get _high => _relationship ? strings.heartHigh : strings.areaGood;

  String label(StatsAiMetric key) => switch (key) {
    StatsAiMetric.tasks => strings.tasks,
    StatsAiMetric.goals => strings.statsAiWeeklyGoals,
    StatsAiMetric.notes => strings.statsAiNoteCount,
    StatsAiMetric.timer => strings.statsSavedTimers,
    StatsAiMetric.rating =>
      snapshot.areaIds.isEmpty ? strings.mood : strings.calendarAreaScore,
    StatsAiMetric.focus => strings.statsShortFocus,
    StatsAiMetric.meetings => strings.statsShortMeetings,
    StatsAiMetric.distance => strings.areaDistance,
    StatsAiMetric.activity => '${strings.sport} · ${strings.duration}',
    StatsAiMetric.walks => strings.statsWalks,
    StatsAiMetric.sleep => '${strings.sleep} · ${strings.statsAverage}',
    StatsAiMetric.hearts => _relationship ? strings.love : strings.hearts,
    StatsAiMetric.areaRatings => strings.calendarAreaScore,
  };

  static bool _available(StatsAiMetric key, StatsSnapshot data) =>
      key == StatsAiMetric.areaRatings
      ? data.areaIds.length != 1 &&
            data.byArea.values.any((t) => t.rating != null)
      : _present(key, data.totals);

  static bool _present(StatsAiMetric key, StatsTotals t) => switch (key) {
    StatsAiMetric.tasks => t.tasks > 0,
    StatsAiMetric.goals => t.goals > 0,
    StatsAiMetric.notes => t.notes > 0,
    StatsAiMetric.timer => t.timerSessions > 0,
    StatsAiMetric.rating || StatsAiMetric.areaRatings => t.rating != null,
    StatsAiMetric.focus => t.focus != null,
    StatsAiMetric.meetings => t.meetings != null,
    StatsAiMetric.distance => t.distance != null,
    StatsAiMetric.activity => t.activity != null,
    StatsAiMetric.walks => t.walks > 0,
    StatsAiMetric.sleep => t.sleep != null,
    StatsAiMetric.hearts => t.togetherDays + t.difficultDays > 0,
  };

  String _duration(Duration time) {
    if (time.inMinutes == 0 && time.inSeconds > 0) {
      return '< 1 ${strings.minutes}';
    }
    time = Duration(minutes: (time.inSeconds / 60).round());
    return [
      if (time.inHours > 0) '${time.inHours} ${strings.hours}',
      if (time.inMinutes % 60 != 0 || time.inHours == 0)
        '${time.inMinutes % 60} ${strings.minutes}',
    ].join(' ');
  }

  String value(
    StatsAiMetric key,
    StatsTotals? t, {
    bool day = false,
    Map<String, StatsTotals>? areas,
  }) {
    // Daily totals can hold the user's mood, even when no area was rated.
    if (key == StatsAiMetric.areaRatings && (day || areas != null)) {
      final ratings = [
        for (final area in _areas.entries)
          if (areas?[area.key] case final total? when total.rating != null)
            '${area.value} · ${value(StatsAiMetric.rating, total, day: day)}',
      ];
      return ratings.isEmpty ? '—' : ratings.join(', ');
    }
    if (t == null || !_present(key, t)) return '—';
    final s = strings;
    final n = _number.format;
    return switch (key) {
      StatsAiMetric.tasks =>
        '${s.notesChecklistProgress(t.done, t.tasks)} · ${_percent.format(t.done / t.tasks)}',
      StatsAiMetric.goals => s.notesChecklistProgress(t.achieved, t.goals),
      StatsAiMetric.notes => n(t.notes),
      StatsAiMetric.timer => _duration(t.timer),
      StatsAiMetric.rating || StatsAiMetric.areaRatings =>
        '${_rating.format(t.rating)} / 5${day ? "" : " · ${t.ratedDays} ${s.daysUnit}"}',
      StatsAiMetric.focus => '${n(t.focus)} ${s.hours}',
      StatsAiMetric.meetings => n(t.meetings),
      StatsAiMetric.distance => '${n(t.distance)} ${s.areaKm}',
      StatsAiMetric.activity => '${n(t.activity)} ${s.minutes}',
      StatsAiMetric.walks => n(t.walks),
      StatsAiMetric.sleep => '${n(t.sleep)} ${s.hours}',
      StatsAiMetric.hearts when day => t.togetherDays > 0 ? _high : s.heartLow,
      StatsAiMetric.hearts =>
        '$_high ${t.togetherDays} · ${s.heartLow} ${t.difficultDays}',
    };
  }

  Iterable<DateTime> _daysWithData(StatsSnapshot data) sync* {
    for (final day in data.days.entries) {
      if (selected.any(
        (key) => key == StatsAiMetric.areaRatings
            ? data.dailyAreas[day.key]?.values.any((t) => t.rating != null) ==
                  true
            : _present(key, day.value),
      )) {
        yield day.key;
      }
    }
  }

  late final _filteredDays = _daysWithData(snapshot).toList(growable: false);
  late final _currentCoverage = onlyDaysWithData
      ? _filteredDays.length
      : _daysWithData(snapshot).length;

  int get dailyRowCount =>
      onlyDaysWithData ? _filteredDays.length : snapshot.dayCount;

  String coverage(StatsSnapshot data) => strings.notesChecklistProgress(
    data == snapshot ? _currentCoverage : _daysWithData(data).length,
    data.dayCount,
  );

  List<StatsAiRow> summary(StatsSnapshot data) {
    final s = strings;
    final t = data.totals;
    final heartDays = t.togetherDays + t.difficultDays;
    return [
      for (final key in selected)
        if (key != StatsAiMetric.hearts || heartDays == 0)
          (
            metric: key,
            label: label(key),
            value: value(key, t, areas: data.byArea),
          )
        else ...[
          (
            metric: key,
            label: '${label(key)} · $_high',
            value: '${t.togetherDays} ${s.daysUnit}',
          ),
          (
            metric: null,
            label: '${label(key)} · ${s.heartLow}',
            value: '${t.difficultDays} ${s.daysUnit}',
          ),
          (
            metric: null,
            label: s.calendarUnrated,
            value: '${data.dayCount - heartDays} ${s.daysUnit}',
          ),
          (
            metric: null,
            label: s.statsRatedDays,
            value: s.notesChecklistProgress(heartDays, data.dayCount),
          ),
        ],
      (metric: null, label: s.activeDays, value: coverage(data)),
      if (snapshot.areaIds.length > 1)
        for (final area in _areas.entries)
          if (data.byArea[area.key] case final totals?)
            for (final key in selected)
              if (_present(key, totals) &&
                  key != StatsAiMetric.hearts &&
                  key != StatsAiMetric.areaRatings)
                (
                  metric: null,
                  label: '${area.value} · ${label(key)}',
                  value: value(key, totals),
                ),
    ];
  }

  bool get canCompare {
    final prior = snapshot.previous;
    return prior != null && selected.any((key) => _available(key, prior));
  }

  StatsSnapshot? get previous =>
      compare && canCompare ? snapshot.previous : null;

  List<String> get dailyHeader => [strings.day, ...selected.map(label)];

  List<String> dailyRow(int index) {
    final start = snapshot.first;
    final day = onlyDaysWithData
        ? _filteredDays[index]
        : DateTime(start.year, start.month, start.day + index);
    final t = snapshot.days[day];
    return [
      date(day),
      for (final key in selected)
        value(key, t, day: true, areas: snapshot.dailyAreas[day]),
    ];
  }

  Iterable<String> _lines({required bool markdown}) sync* {
    yield strings.statsAiPrompt;
    yield '';
    yield '${markdown ? "# " : ""}Denoti · $title';
    yield range(snapshot);
    if (question.trim().isNotEmpty) {
      yield '';
      yield markdown
          ? question.replaceAllMapped(
              RegExp(r'[\\`*_{}\[\]()<>#+.!|~-]'),
              (m) => '\\${m[0]}',
            )
          : question;
    }
    yield '';
    for (final row in summary(snapshot)) {
      yield '- ${row.label} · ${row.value}';
    }
    if (previous case final prior?) {
      yield '';
      yield '${markdown ? "## " : ""}${strings.statsPrevious} · ${range(prior)}';
      for (final row in summary(prior)) {
        yield '- ${row.label} · ${row.value}';
      }
    }
    if (selected.contains(StatsAiMetric.timer)) {
      yield '';
      yield strings.statsTimerHint;
    }
    if (daily) {
      yield '';
      yield dailyHeader.join(' | ');
      if (markdown) yield List.filled(selected.length + 1, '---').join(' | ');
      for (var index = 0; index < dailyRowCount; index++) {
        yield dailyRow(index).join(' | ');
      }
    }
  }

  String text({bool markdown = false}) => _lines(markdown: markdown).join('\n');

  static final _formula = RegExp(r'^[\s\u0000-\u001f\ufeff]*[=+@-]');
  static String _cell(String value) {
    // Quoting alone does not stop spreadsheets evaluating a question as a formula.
    final prefix = _formula.hasMatch(value) ? "'" : '';
    return '"$prefix${value.replaceAll('"', '""')}"';
  }

  String csv() {
    final buffer = StringBuffer();
    void line(List<String> row) =>
        buffer.write('${row.map(_cell).join(",")}\r\n');
    String optional(String value) => value == '—' ? '' : value;
    line([
      strings.statsPeriod,
      strings.calendarFilter,
      strings.day,
      strings.activeDays,
      strings.statsAiQuestion,
      ...selected.map(label),
    ]);
    void summaryLine(StatsSnapshot data) {
      line([
        range(data),
        title,
        '',
        coverage(data),
        data == snapshot ? question : '',
        for (final key in selected)
          optional(value(key, data.totals, areas: data.byArea)),
      ]);
      if (snapshot.areaIds.length > 1) {
        for (final area in _areas.entries) {
          final t = data.byArea[area.key];
          if (t == null) continue;
          // In a multi-area report the hearts column belongs only to
          // Relationships, already shown in the period total.
          final cells = [
            for (final key in selected)
              key == StatsAiMetric.hearts ? '' : optional(value(key, t)),
          ];
          if (cells.any((cell) => cell.isNotEmpty)) {
            line([range(data), area.value, '', '', '', ...cells]);
          }
        }
      }
    }

    summaryLine(snapshot);
    if (previous case final prior?) summaryLine(prior);
    if (daily) {
      final period = range(snapshot);
      final scope = title;
      for (var i = 0; i < dailyRowCount; i++) {
        final row = dailyRow(i);
        line([period, scope, row.first, '', '', ...row.skip(1).map(optional)]);
      }
    }
    return buffer.toString();
  }
}
