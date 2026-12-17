import 'package:intl/intl.dart' show DateFormat, NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../data/journal_store.dart';
import '../l10n/generated/strings.dart';
import 'area_style.dart';
import 'day_media.dart';
import 'day_goal.dart' show GoalSummaryCard;

part 'older_drafts.dart';
part 'stats_calendar.dart';
part 'stats_overview.dart';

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

Widget _panel(Widget child, {Key? key, VoidCallback? onTap}) {
  final body = Padding(padding: const EdgeInsets.all(16), child: child);
  return Material(
    color: const Color(0xFF181D32),
    shape: RoundedRectangleBorder(
      side: const BorderSide(color: Color(0xFF2B314A)),
      borderRadius: BorderRadius.circular(20),
    ),
    child: onTap == null
        ? body
        : InkWell(
            key: key,
            borderRadius: BorderRadius.circular(20),
            onTap: onTap,
            child: body,
          ),
  );
}

typedef _RangeData = ({
  JournalStore store,
  Map<DateTime, List<DayAttachment>> attachments,
  Map<DateTime, Entry> entries,
  List<Area> areas,
  Map<DateTime, Map<String, AreaEntry>> byDay,
});

enum _Period {
  week,
  month,
  year;

  String title(Strings s) => switch (this) {
    week => s.week,
    month => s.month,
    year => s.year,
  };
}

class StatsPage extends StatefulWidget {
  const StatsPage({
    super.key,
    required this.store,
    required this.today,
    required this.onEdit,
    required this.revision,
    required this.showCalendar,
    required this.active,
    required this.onViewChanged,
    this.onGoals,
  });

  final JournalStore store;
  final DateTime today;
  final ValueChanged<DateTime> onEdit;
  final int revision;
  final bool showCalendar, active;
  final ValueChanged<bool> onViewChanged;
  final VoidCallback? onGoals;

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  late DateTime _selected = widget.today;
  _Period _period = _Period.week;
  _MarkMode _mode = _MarkMode.dots;
  String? _areaId;
  _RangeData? _data;

  DateTime get _first {
    if (widget.showCalendar) return DateTime(_selected.year, _selected.month);
    final today = widget.today;
    return switch (_period) {
      _Period.week => _offset(today, -6),
      _Period.month => DateTime(today.year, today.month),
      _Period.year => DateTime(today.year),
    };
  }

  void _read() {
    if (!widget.active) {
      _data = null;
      return;
    }
    final first = _first;
    final last = widget.showCalendar
        ? DateTime(first.year, first.month + 1, 0)
        : widget.today;
    try {
      final store = widget.store;
      final data = _readRange(store, first, last);
      _data = data;
      if (!data.areas.any((a) => a.id == _areaId)) _areaId = null;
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
  void didUpdateWidget(StatsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_selected == oldWidget.today || _selected.isAfter(widget.today)) {
      _selected = widget.today;
    }
    if (oldWidget.active != widget.active ||
        oldWidget.showCalendar != widget.showCalendar ||
        oldWidget.revision != widget.revision ||
        oldWidget.today != widget.today ||
        oldWidget.store != widget.store) {
      _read();
    }
  }

  void _month(int delta) {
    final last = DateTime(_selected.year, _selected.month + delta + 1, 0);
    setState(() {
      _selected = last.isAfter(widget.today) ? widget.today : last;
      _read();
    });
  }

  void _filter(String? id) => setState(() => _areaId = id);

  Future<void> _pickPeriod() async {
    final s = Strings.of(context);
    final value = await _choose<_Period>(context, s.statsOverview, [
      for (final p in _Period.values)
        _choice('stats-period-${p.name}', p.title(s), p, p == _period),
    ]);
    if (!mounted || value == null || value == _period) return;
    setState(() {
      _period = value;
      _read();
    });
  }

  Future<void> _pickArea(_RangeData data) async {
    final s = Strings.of(context);
    final value = await _choose<String>(context, s.calendarFilter, [
      _choice(
        'calendar-filter-all',
        s.calendarAll,
        '',
        _areaId == null,
        subtitle: s.calendarMood,
        icon: Icons.tune_rounded,
      ),
      for (final a in data.areas)
        _choice(
          'calendar-filter-${a.id}',
          areaTitle(s, a),
          a.id,
          a.id == _areaId,
          subtitle: scaleTitle(s, a.scale),
          icon: areaIcon(a.id, icon: a.icon),
          color: areaColor(a.id),
        ),
    ], hint: s.calendarFilterHint);
    if (!mounted || value == null) return;
    _filter(value.isEmpty ? null : value);
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.active) return const SizedBox.shrink();
    final s = Strings.of(context);
    final data = _data;
    final area = data?.areas.where((a) => a.id == _areaId).firstOrNull;
    final calendar = widget.showCalendar;
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        key: PageStorageKey(calendar ? 'calendar-scroll' : 'overview-scroll'),
        primary: false,
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 116),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            s.stats,
                            style: _heading.copyWith(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: _Picker(
                        key: ValueKey(
                          calendar ? 'calendar-filter' : 'stats-period',
                        ),
                        label: calendar
                            ? (area == null
                                  ? s.calendarAll
                                  : areaTitle(s, area))
                            : _period.title(s),
                        color: area == null || !calendar
                            ? _accent
                            : areaColor(area.id),
                        icon: calendar
                            ? (area == null
                                  ? Icons.tune_rounded
                                  : areaIcon(area.id, icon: area.icon))
                            : Icons.date_range_outlined,
                        onTap: calendar
                            ? (data == null ? null : () => _pickArea(data))
                            : _pickPeriod,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _SwitchBar(
                  selected: calendar,
                  options: [
                    (
                      id: 'stats-overview',
                      value: false,
                      label: s.statsOverview,
                      icon: null,
                    ),
                    (
                      id: 'stats-calendar',
                      value: true,
                      label: s.calendar,
                      icon: null,
                    ),
                  ],
                  onSelect: widget.onViewChanged,
                ),
                const SizedBox(height: 14),
                if (data == null)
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
                  )
                else if (calendar)
                  _Calendar(
                    data: data,
                    area: area,
                    selected: _selected,
                    today: widget.today,
                    mode: _mode,
                    onMonth: _month,
                    onSelect: (d) => setState(() => _selected = d),
                    onFilter: _filter,
                    onMode: (m) => setState(() => _mode = m),
                    onEdit: widget.onEdit,
                  )
                else ...[
                  if (widget.onGoals != null && widget.active)
                    GoalSummaryCard(
                      store: widget.store,
                      today: widget.today,
                      onTap: widget.onGoals!,
                    ),
                  _Overview(
                    data: data,
                    today: widget.today,
                    onEdit: widget.onEdit,
                    period: _period,
                    first: _first,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Picker extends StatelessWidget {
  const _Picker({
    super.key,
    required this.label,
    required this.color,
    required this.icon,
    required this.onTap,
  });
  final String label;
  final Color color;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => OutlinedButton(
    style: OutlinedButton.styleFrom(
      foregroundColor: color,
      backgroundColor: const Color(0xff181d32),
      minimumSize: const Size(0, 44),
      padding: const EdgeInsets.symmetric(horizontal: 11),
      side: const BorderSide(color: Color(0xff2b314a)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    onPressed: onTap,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 17),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(width: 4),
        const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
      ],
    ),
  );
}

class _SwitchBar<T> extends StatelessWidget {
  const _SwitchBar({
    required this.selected,
    required this.options,
    required this.onSelect,
  });
  final T selected;
  final List<({String id, T value, String label, IconData? icon})> options;
  final ValueChanged<T> onSelect;
  @override
  Widget build(BuildContext context) => Material(
    shape: RoundedRectangleBorder(
      side: const BorderSide(color: Color(0xff2b314a)),
      borderRadius: BorderRadius.circular(15),
    ),
    color: const Color(0xff12172c),
    child: Padding(
      padding: const EdgeInsets.all(3),
      child: Row(
        children: [
          for (final item in options)
            Expanded(
              child: Builder(
                builder: (context) {
                  final on = item.value == selected;
                  final tint = on ? const Color(0xffd6c7ff) : _muted;
                  return Semantics(
                    button: true,
                    selected: on,
                    child: Ink(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: on ? const Color(0xff3b355d) : null,
                      ),
                      child: InkWell(
                        key: ValueKey(item.id),
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => onSelect(item.value),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 40),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 5,
                            ),
                            child: LayoutBuilder(
                              builder: (context, box) {
                                final style = TextStyle(
                                  fontSize: item.icon == null ? 15 : 14,
                                  color: tint,
                                  fontWeight: FontWeight.w700,
                                );
                                final painter = TextPainter(
                                  text: TextSpan(
                                    text: item.label,
                                    style: DefaultTextStyle.of(context).style
                                        .merge(style),
                                  ),
                                  textDirection: Directionality.of(context),
                                  textScaler: MediaQuery.textScalerOf(context),
                                )..layout();
                                final fits = painter.width + 22 <= box.maxWidth;
                                painter.dispose();
                                return Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    if (item.icon != null && fits) ...[
                                      Icon(item.icon, size: 17, color: tint),
                                      const SizedBox(width: 4),
                                    ],
                                    Flexible(
                                      child: Text(
                                        item.label,
                                        textAlign: TextAlign.center,
                                        style: style,
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    ),
  );
}

Widget _choice<T>(
  String key,
  String title,
  T value,
  bool selected, {
  String? subtitle,
  IconData? icon,
  Color color = _accent,
}) => Builder(
  builder: (sheet) => ListTile(
    key: ValueKey(key),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
    selected: selected,
    selectedColor: color,
    leading: icon == null
        ? null
        : DecoratedBox(
            decoration: BoxDecoration(
              color: color.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: SizedBox.square(
              dimension: 38,
              child: Icon(icon, color: color, size: 21),
            ),
          ),
    title: Text(title, style: _heading.copyWith(fontSize: 16)),
    subtitle: subtitle == null
        ? null
        : Text(subtitle, style: _sub.copyWith(fontSize: 13)),
    trailing: selected ? const Icon(Icons.check_rounded, color: _accent) : null,
    onTap: () => Navigator.pop(sheet, value),
  ),
);

Future<T?> _choose<T>(
  BuildContext context,
  String title,
  List<Widget> choices, {
  String? hint,
}) => showModalBottomSheet<T>(
  context: context,
  useSafeArea: true,
  isScrollControlled: true,
  showDragHandle: true,
  constraints: const BoxConstraints(maxWidth: 520),
  backgroundColor: const Color(0xff181d32),
  builder: (sheet) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: _heading.copyWith(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              IconButton(
                tooltip: Strings.of(sheet).close,
                icon: const Icon(Icons.close_rounded, color: _muted),
                onPressed: () => Navigator.pop(sheet),
              ),
            ],
          ),
          if (hint != null) Text(hint, style: _sub),
          const SizedBox(height: 16),
          Flexible(
            child: Material(
              color: const Color(0xff111629),
              borderRadius: BorderRadius.circular(18),
              clipBehavior: Clip.antiAlias,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final item in choices) ...[
                      if (item != choices.first)
                        const Divider(
                          height: 1,
                          indent: 16,
                          endIndent: 16,
                          color: Color(0xff2b314a),
                        ),
                      item,
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  ),
);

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

_RangeData _readRange(JournalStore store, DateTime first, DateTime last) => (
  store: store,
  attachments: store.readAttachments(first, last),
  entries: store.readBetween(first, last),
  areas: store.historyAreas(),
  byDay: store.readAreasBetween(first, last),
);

Future<void> showGoalEntry(
  BuildContext context,
  JournalStore store,
  DateTime day,
  DateTime today,
  ValueChanged<DateTime> onEdit,
) async {
  try {
    final data = _readRange(store, day, day);
    await _showDayDetails(context, day, data, today, onEdit);
  } on Object {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(Strings.of(context).readError)));
    }
  }
}

Future<void> _showDayDetails(
  BuildContext context,
  DateTime selected,
  _RangeData data,
  DateTime today,
  ValueChanged<DateTime> onEdit,
) async {
  final s = Strings.of(context);
  final edit = await showModalBottomSheet<DateTime>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    constraints: const BoxConstraints(maxWidth: 560),
    showDragHandle: true,
    backgroundColor: const Color(0xff101528),
    builder: (sheet) => SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(child: Text(s.calendarDayDetails, style: _heading)),
                IconButton(
                  key: const ValueKey('archive-close'),
                  tooltip: s.close,
                  onPressed: () => Navigator.pop(sheet),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Flexible(
              child: SingleChildScrollView(
                child: _preview(
                  s,
                  selected,
                  data,
                  NumberFormat.decimalPattern(s.localeName),
                  today,
                  (day) => Navigator.pop(sheet, day),
                  empty: s.noEntry,
                  full: true,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
  if (edit != null &&
      context.mounted &&
      _editable(edit, DateUtils.dateOnly(DateTime.now()))) {
    onEdit(edit);
  }
}

Widget _preview(
  Strings s,
  DateTime day,
  _RangeData data,
  NumberFormat number,
  DateTime today,
  ValueChanged<DateTime> edit, {
  String? empty,
  Area? filter,
  VoidCallback? onDetails,
  bool full = false,
}) {
  final values = data.byDay[day];
  final media = data.attachments[day] ?? const <DayAttachment>[];
  final hasMatch = filter == null || values?[filter.id]?.isEmpty == false;
  final entry = hasMatch ? data.entries[day] : null;
  final compact = empty == null;
  final color = _moodColors[entry?.mood ?? 0];
  final open = entry == null ? null : onDetails;
  return _panel(
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                (compact
                        ? DateFormat.MMMEd(s.localeName)
                        : DateFormat.MMMMEEEEd(s.localeName))
                    .format(day),
                style: compact ? _sub : _heading.copyWith(fontSize: 17),
              ),
            ),
            if (open != null)
              const Icon(Icons.chevron_right_rounded, color: _muted),
          ],
        ),
        if (compact)
          const SizedBox(height: 6)
        else
          const Divider(color: Color(0xff303750), height: 20),
        if (entry == null)
          Text(empty ?? s.noEntry, style: _sub)
        else ...[
          if (filter == null &&
              (entry.mood != null || values == null || values.isEmpty))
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
          if (filter == null && entry.note.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              entry.note,
              maxLines: full ? null : 3,
              overflow: full ? null : TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 16,
                height: 1.5,
                color: Color(0xFFEEF0FC),
              ),
            ),
          ],
          if (filter == null && media.isNotEmpty)
            DayMedia(
              store: data.store,
              day: day,
              attachments: media,
              compact: !full,
            ),
          if (values != null)
            for (final area in data.areas)
              if (values[area.id] case final value?
                  when !value.isEmpty &&
                      (filter == null || area.id == filter.id))
                _areaPreview(
                  s,
                  number,
                  area,
                  value,
                  compact: compact,
                  full: full,
                ),
        ],
        if (_editable(day, today))
          TextButton(
            key: compact
                ? null
                : ValueKey(full ? 'archive-edit' : 'calendar-edit'),
            onPressed: () => edit(day),
            child: Text(s.editDay, style: const TextStyle(color: _accent)),
          )
        else if (full)
          Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Text(s.dayReadOnly, style: _sub.copyWith(color: _muted)),
          ),
      ],
    ),
    key: compact
        ? ValueKey('recent-${day.toIso8601String().split('T').first}')
        : const ValueKey('calendar-details'),
    onTap: open,
  );
}

String _answerSummary(Strings s, NumberFormat number, AreaAnswer answer) {
  final field = answer.field;
  final raw = answer.value;
  final display = switch (field.kind) {
    AreaFieldKind.number when answer.valid => number.format(
      num.parse(raw.replaceAll(',', '.')),
    ),
    AreaFieldKind.yesNo when answer.valid =>
      raw == 'yes' ? s.areaYes : s.areaNo,
    _ => raw,
  };
  return [
    fieldTitle(s, field),
    display,
    if (field.kind == AreaFieldKind.number) fieldUnit(s, field),
  ].where((part) => part.isNotEmpty).join(' ');
}

Widget _areaPreview(
  Strings s,
  NumberFormat number,
  Area area,
  AreaEntry value, {
  required bool compact,
  required bool full,
}) {
  final color = areaColor(area.id);
  final details = [
    if (value.duration case final minutesOrHours?)
      '${number.format(minutesOrHours)} ${area.id == 'sleep' ? s.hours : s.minutes}',
    if (value.walk) s.walk,
    for (final answer in value.allAnswers) _answerSummary(s, number, answer),
  ];
  return Padding(
    key: compact
        ? null
        : ValueKey('${full ? 'archive' : 'calendar'}-area-${area.id}'),
    padding: const EdgeInsets.only(top: 12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AreaBadge(area.id, icon: area.icon),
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
                  if (value.rating != null || !compact)
                    Text(
                      value.rating == null
                          ? s.calendarUnrated
                          : ratingLabel(
                              s,
                              value.scale,
                              value.rating!,
                              areaId: area.id,
                            ),
                      style: _sub.copyWith(
                        color: color,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                ],
              ),
              if (details.isNotEmpty)
                Text(
                  details.join(full ? '\n' : ' · '),
                  style: _sub.copyWith(color: color),
                  maxLines: compact ? 2 : null,
                  overflow: compact ? TextOverflow.ellipsis : null,
                ),
              if (value.note.trim().isNotEmpty)
                Text(
                  value.note,
                  style: _sub.copyWith(fontSize: 15),
                  maxLines: full ? null : 2,
                  overflow: full ? null : TextOverflow.ellipsis,
                ),
            ],
          ),
        ),
      ],
    ),
  );
}
