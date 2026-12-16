import 'package:intl/intl.dart' show DateFormat, NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../data/journal_store.dart';
import '../l10n/generated/strings.dart';
import 'area_style.dart';

const _accent = Color(0xFFC2B0FF);
const _ink = Color(0xFF211A3F);
const _muted = Color(0xFFBDC4DD);
const _heading = TextStyle(
  fontSize: 19,
  fontWeight: FontWeight.w700,
  color: Color(0xFFF6F6FF),
);
const _sub = TextStyle(color: _muted, fontSize: 14, height: 1.45);
const _moodColors = [
  _muted,
  Color(0xFFFA97AE),
  Color(0xFFF8B286),
  Color(0xFFF8CD86),
  _accent,
  Color(0xFF76DDC1),
];

DateTime _offset(DateTime day, int delta) =>
    DateTime(day.year, day.month, day.day + delta);
bool _editable(DateTime day, DateTime today) =>
    !day.isBefore(_offset(today, -5)) && !day.isAfter(today);

String _mood(Strings s, int? mood) =>
    [s.noMood, s.mood1, s.mood2, s.mood3, s.mood4, s.mood5][mood ?? 0];

Widget _panel(Widget child) => Material(
  color: const Color(0xFF181D32),
  shape: RoundedRectangleBorder(
    side: const BorderSide(color: Color(0xFF2B314A)),
    borderRadius: BorderRadius.circular(20),
  ),
  child: Padding(padding: const EdgeInsets.all(16), child: child),
);

typedef _RangeData = ({
  Map<DateTime, Entry> entries,
  List<Area> areas,
  Map<DateTime, Map<String, AreaEntry>> byDay,
});

class _JournalRange extends StatefulWidget {
  const _JournalRange({
    required this.store,
    required this.revision,
    required this.first,
    required this.last,
    required this.title,
    required this.builder,
  });
  final JournalStore store;
  final int revision;
  final DateTime first, last;
  final String title;
  final Widget Function(_RangeData) builder;

  @override
  State<_JournalRange> createState() => _JournalRangeState();
}

class _JournalRangeState extends State<_JournalRange> {
  _RangeData? _data;

  void _read() {
    try {
      final store = widget.store;
      _data = (
        entries: store.readBetween(widget.first, widget.last),
        areas: store.listAreas(),
        byDay: store.readAreasBetween(widget.first, widget.last),
      );
    } on Object {
      _data = null;
    }
  }

  @override
  void initState() {
    super.initState();
    _read();
  }

  @override
  void didUpdateWidget(_JournalRange oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.store != oldWidget.store ||
        widget.revision != oldWidget.revision ||
        widget.first != oldWidget.first ||
        widget.last != oldWidget.last) {
      _read();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        primary: false,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 108),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  widget.title,
                  style: _heading.copyWith(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 18),
                if (_data case final data?)
                  widget.builder(data)
                else
                  _panel(
                    Column(
                      children: [
                        Text(s.readError, style: _sub),
                        TextButton(
                          onPressed: () => setState(_read),
                          child: Text(s.retry),
                        ),
                      ],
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

class CalendarPage extends StatefulWidget {
  const CalendarPage({
    super.key,
    required this.store,
    required this.today,
    required this.onEdit,
    required this.revision,
  });
  final JournalStore store;
  final DateTime today;
  final ValueChanged<DateTime> onEdit;
  final int revision;

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  late DateTime _selected = widget.today;

  @override
  void didUpdateWidget(CalendarPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_selected == oldWidget.today || _selected.isAfter(widget.today)) {
      _selected = widget.today;
    }
  }

  void _changeMonth(int delta) {
    final end = DateTime(_selected.year, _selected.month + delta + 1, 0);
    setState(() => _selected = end.isAfter(widget.today) ? widget.today : end);
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final first = DateTime(_selected.year, _selected.month);
    final last = DateTime(first.year, first.month + 1, 0);
    final firstWeekday = MaterialLocalizations.of(context).firstDayOfWeekIndex;
    final leading = (first.weekday - firstWeekday) % 7;
    final weekday = DateFormat.E(s.localeName);
    final date = DateFormat.MMMMEEEEd(s.localeName);
    final number = NumberFormat.decimalPattern(s.localeName);
    return _JournalRange(
      title: s.calendar,
      store: widget.store,
      revision: widget.revision,
      first: first,
      last: last,
      builder: (data) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _panel(
            Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        DateFormat.yMMMM(s.localeName).format(first),
                        style: _heading,
                      ),
                    ),
                    IconButton(
                      tooltip: s.previousMonth,
                      onPressed: first.year == 1 && first.month == 1
                          ? null
                          : () => _changeMonth(-1),
                      icon: const Icon(Icons.chevron_left_rounded),
                    ),
                    IconButton(
                      tooltip: s.nextMonth,
                      onPressed: last.isBefore(widget.today)
                          ? () => _changeMonth(1)
                          : null,
                      icon: const Icon(Icons.chevron_right_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Table(
                  children: [
                    TableRow(
                      children: [
                        for (var i = 0; i < 7; i++)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(2, 0, 2, 8),
                            child: _fit(
                              weekday.format(_offset(first, i - leading)),
                            ),
                          ),
                      ],
                    ),
                    for (int row = -leading; row < last.day; row += 7)
                      TableRow(
                        children: [
                          for (var i = row; i < row + 7; i++)
                            if (i < 0 || i >= last.day)
                              const SizedBox.shrink()
                            else
                              _day(
                                _offset(first, i),
                                data.entries,
                                date,
                                number,
                                s,
                              ),
                        ],
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Text(date.format(_selected), style: _heading),
          const SizedBox(height: 12),
          _preview(
            s,
            _selected,
            data,
            number,
            widget.today,
            widget.onEdit,
            empty: data.entries.isEmpty ? s.monthEmpty : s.noEntry,
          ),
        ],
      ),
    );
  }

  Widget _day(
    DateTime day,
    Map<DateTime, Entry> data,
    DateFormat date,
    NumberFormat number,
    Strings s,
  ) {
    final entry = data[day];
    final active = day == _selected;
    final enabled = !day.isAfter(widget.today);
    final radius = BorderRadius.circular(13);
    return Semantics(
      button: true,
      selected: active,
      enabled: enabled,
      label: date.format(day),
      value: entry == null ? null : _mood(s, entry.mood),
      child: Ink(
        decoration: BoxDecoration(
          color: active ? _accent : null,
          borderRadius: radius,
          border: !active && day == widget.today
              ? Border.all(color: _accent)
              : null,
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: enabled ? () => setState(() => _selected = day) : null,
          child: ExcludeSemantics(
            child: SizedBox(
              height: 46,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: _fit(
                      number.format(day.day),
                      color: active
                          ? _ink
                          : enabled
                          ? const Color(0xFFF6F6FF)
                          : const Color(0xFF737C99),
                      size: 15,
                    ),
                  ),
                  const SizedBox(height: 3),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: entry == null
                          ? Colors.transparent
                          : active
                          ? _ink
                          : _moodColors[entry.mood ?? 0],
                    ),
                    child: const SizedBox.square(dimension: 5),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Widget _fit(String text, {Color color = _muted, double size = 13}) => Center(
  child: FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(
      text,
      style: TextStyle(
        fontSize: size,
        color: color,
        fontWeight: FontWeight.w600,
      ),
    ),
  ),
);

Widget _preview(
  Strings s,
  DateTime day,
  _RangeData data,
  NumberFormat number,
  DateTime today,
  ValueChanged<DateTime> edit, {
  String? empty,
}) {
  final entry = data.entries[day];
  final values = data.byDay[day];
  final compact = empty == null;
  final color = _moodColors[entry?.mood ?? 0];
  return _panel(
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (compact) ...[
          Text(DateFormat.MMMEd(s.localeName).format(day), style: _sub),
          const SizedBox(height: 6),
        ],
        if (entry == null)
          Text(empty ?? s.noEntry, style: _sub)
        else ...[
          if (entry.mood != null || values == null || values.isEmpty)
            Row(
              children: [
                Icon(Icons.circle, color: color, size: 10),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _mood(s, entry.mood),
                    style: _heading.copyWith(fontSize: 16, color: color),
                  ),
                ),
              ],
            ),
          if (entry.note.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              entry.note,
              maxLines: compact ? 3 : null,
              overflow: compact ? TextOverflow.ellipsis : null,
              style: const TextStyle(
                fontSize: 16,
                height: 1.5,
                color: Color(0xFFEEF0FC),
              ),
            ),
          ],
          if (values != null)
            for (final area in data.areas)
              if (values[area.id] case final value? when !value.isEmpty)
                _areaPreview(s, number, area, value, compact: compact),
        ],
        if (_editable(day, today))
          TextButton(
            onPressed: () => edit(day),
            child: Text(s.editDay, style: const TextStyle(color: _accent)),
          ),
      ],
    ),
  );
}

Widget _areaPreview(
  Strings s,
  NumberFormat number,
  Area area,
  AreaEntry value, {
  required bool compact,
}) {
  final color = areaColor(area.id);
  final details = [
    if (value.duration case final minutesOrHours?)
      '${number.format(minutesOrHours)} ${area.id == 'sleep' ? s.hours : s.minutes}',
    if (value.walk) s.walk,
    if (value.metric case final metric?)
      [
        value.field,
        number.format(metric),
        value.unit,
      ].where((part) => part.isNotEmpty).join(' '),
  ];
  return Padding(
    key: compact ? null : ValueKey('calendar-area-${area.id}'),
    padding: const EdgeInsets.only(top: 12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AreaBadge(area.id),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 2,
                children: [
                  Text(
                    areaTitle(s, area),
                    style: _heading.copyWith(fontSize: 16),
                  ),
                  if (value.rating case final rating?)
                    Text(
                      ratingLabel(s, value.scale, rating),
                      style: _sub.copyWith(
                        color: color,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                ],
              ),
              if (details.isNotEmpty)
                Text(details.join(' · '), style: _sub.copyWith(color: color)),
              if (value.note.trim().isNotEmpty)
                Text(
                  value.note,
                  style: _sub.copyWith(fontSize: 15),
                  maxLines: compact ? 2 : null,
                  overflow: compact ? TextOverflow.ellipsis : null,
                ),
            ],
          ),
        ),
      ],
    ),
  );
}

class StatsPage extends StatelessWidget {
  const StatsPage({
    super.key,
    required this.store,
    required this.today,
    required this.onEdit,
    required this.revision,
  });
  final JournalStore store;
  final DateTime today;
  final ValueChanged<DateTime> onEdit;
  final int revision;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final number = NumberFormat.decimalPattern(s.localeName);
    final weekday = DateFormat.E(s.localeName);
    final days = List.generate(7, (i) => _offset(today, i - 6));
    return _JournalRange(
      title: s.stats,
      store: store,
      revision: revision,
      first: days.first,
      last: today,
      builder: (data) {
        final entries = data.entries;
        if (entries.isEmpty) {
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
                Text(s.lastWeek, style: _heading),
                const SizedBox(height: 8),
                Text(s.weekEmpty, style: _sub, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => onEdit(today),
                  child: Text(s.editDay),
                ),
              ],
            ),
          );
        }
        final moods = entries.values
            .map((e) => e.mood)
            .whereType<int>()
            .toList();
        final activeAreas = data.areas
            .where(
              (area) => data.byDay.values.any(
                (values) => values[area.id]?.isEmpty == false,
              ),
            )
            .toList();
        final average = moods.isEmpty
            ? '—'
            : NumberFormat(
                '0.0',
                s.localeName,
              ).format(moods.reduce((a, b) => a + b) / moods.length);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _panel(
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(s.lastWeek, style: _heading),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _metric(s.averageMood, average)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _metric(
                          s.entries,
                          number.format(entries.length),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (final date in days)
                        Expanded(
                          child: _bar(s, date, entries[date], weekday, number),
                        ),
                    ],
                  ),
                  if (activeAreas.isNotEmpty) ...[
                    const Divider(color: Color(0xFF303750), height: 30),
                    _areaWeek(
                      s,
                      activeAreas,
                      days,
                      data.byDay,
                      weekday,
                      number,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 22),
            Text(s.recentEntries, style: _heading),
            for (final day in days.reversed)
              if (entries.containsKey(day)) ...[
                const SizedBox(height: 12),
                _preview(s, day, data, number, today, onEdit),
              ],
          ],
        );
      },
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
                color: day == today ? _accent : _muted,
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
                      areaIcon(area.id),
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
        : ratingLabel(s, value.scale, rating);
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
      Text(
        value,
        style: _heading.copyWith(
          color: _accent,
          fontSize: 31,
          fontWeight: FontWeight.w800,
        ),
      ),
    ],
  );

  Widget _bar(
    Strings s,
    DateTime date,
    Entry? entry,
    DateFormat weekday,
    NumberFormat number,
  ) {
    final mood = entry?.mood;
    final color = _moodColors[mood ?? 0];
    return Semantics(
      label: DateFormat.MMMEd(s.localeName).format(date),
      value: entry == null ? s.noEntry : _mood(s, mood),
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Column(
            children: [
              _fit(mood == null ? '—' : number.format(mood), color: color),
              const SizedBox(height: 6),
              Container(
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
              const SizedBox(height: 8),
              _fit(
                weekday.format(date),
                color: date == today ? _accent : _muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
