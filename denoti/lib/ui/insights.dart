import 'package:intl/intl.dart'
    show DateFormat, NumberFormat, toBeginningOfSentenceCase;
import 'package:material_ui/material_ui.dart';

import '../data/journal_store.dart';
import '../l10n/generated/strings.dart';
import 'app_theme.dart';
import 'area_style.dart';
import 'day_media.dart';
import 'day_goal.dart' show GoalSummaryCard;
import 'notes_page.dart' show AreaNotesButton, DayNotesButton;
import 'plans_page.dart' show editWeeklyGoal;

part 'archive_day.dart';
part 'archive_week.dart';
part 'older_drafts.dart';
part 'stats_calendar.dart';
part 'stats_overview.dart';
part 'stats_period.dart';
part 'stats_week.dart';
part 'stats_area_chart.dart';
part 'stats_report.dart';
part 'stats_tip.dart';
part 'stats_fields.dart';
part 'stats_month.dart';
part 'stats_year.dart';

extension on AppTheme {
  TextStyle get heading =>
      TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: text);
  TextStyle get sub => TextStyle(color: muted, fontSize: 14, height: 1.45);

  Color mood(int value) => switch (value) {
    1 => pink,
    2 => light ? const Color(0xffa34b17) : const Color(0xfff8b286),
    3 => gold,
    4 when accent == mint || accent == pink || accent == gold => blue,
    4 => accent,
    5 => mint,
    _ => muted,
  };
}

DateTime _offset(DateTime day, int delta) =>
    DateTime(day.year, day.month, day.day + delta);
bool _editable(DateTime day, DateTime today) =>
    !day.isBefore(_offset(today, -5)) && !day.isAfter(today);

String _dateLabel(String value, Strings s) =>
    toBeginningOfSentenceCase(value.replaceAll('ʼ', '’'), s.localeName);

String _mood(Strings s, int? mood) =>
    [s.noMood, s.mood1, s.mood2, s.mood3, s.mood4, s.mood5][mood ?? 0];

Widget _panel(
  BuildContext context,
  Widget child, {
  Key? key,
  VoidCallback? onTap,
}) {
  final palette = context.palette;
  final body = Padding(padding: const EdgeInsets.all(16), child: child);
  return Material(
    color: palette.surface,
    shape: RoundedRectangleBorder(
      side: BorderSide(color: palette.border),
      borderRadius: BorderRadius.circular(palette.radius),
    ),
    child: onTap == null
        ? body
        : InkWell(
            key: key,
            borderRadius: BorderRadius.circular(palette.radius),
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

  DateTime start(DateTime date) => switch (this) {
    week => DayGoal.monday(date),
    month => DateTime(date.year, date.month),
    year => DateTime(date.year),
  };

  DateTime shift(DateTime first, int delta) => switch (this) {
    week => _offset(first, delta * 7),
    month => DateTime(first.year, first.month + delta),
    year => DateTime(first.year + delta),
  };

  DateTime end(DateTime first) => _offset(shift(first, 1), -1);

  String range(Strings s, DateTime first) {
    final last = end(first);
    return switch (this) {
      week when first.month == last.month && s.localeName == 'uk' =>
        '${first.day}–${DateFormat.yMMMMd(s.localeName).format(last)}',
      week => _archiveRange(s, first, last),
      month => _dateLabel(DateFormat.yMMMM(s.localeName).format(first), s),
      year => DateFormat.y(s.localeName).format(first),
    };
  }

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
    this.onGoalsChanged,
    this.onGoal,
  });

  final JournalStore store;
  final DateTime today;
  final ValueChanged<DateTime> onEdit;
  final int revision;
  final bool showCalendar, active;
  final ValueChanged<bool> onViewChanged;
  final VoidCallback? onGoals, onGoalsChanged;
  final ValueChanged<int>? onGoal;

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  late DateTime _selected = widget.today;
  _Period _period = _Period.week;
  _MarkMode _mode = _MarkMode.dots;
  String? _areaId;
  _RangeData? _data;
  bool _firstEntry = false;
  bool _calendarOpened = false;
  Map<DateTime, int> _noteCounts = const {};
  DateTime? _lastNoteDay;

  final _overviewScroll = ScrollController();
  DateTime? _anchor;
  _WeekData? _week;

  DateTime get _first => widget.showCalendar
      ? _Period.month.start(_selected)
      : _period.start(_anchor ?? widget.today);

  void _navigate(_Period period, DateTime date) {
    if (date.isAfter(widget.today) || date.year < 1) return;
    if (_overviewScroll.hasClients) _overviewScroll.jumpTo(0);
    setState(() {
      _period = period;
      _anchor = period.start(date) == period.start(widget.today) ? null : date;
      _read();
    });
  }

  @override
  void dispose() {
    widget.store.noteDaysRevision.removeListener(_notesChanged);
    _overviewScroll.dispose();
    super.dispose();
  }

  void _notesChanged() {
    if (widget.active && widget.showCalendar) setState(_readNoteDates);
  }

  void _readNoteDates() {
    final first = _first;
    _noteCounts = widget.store.noteCountsBetween(
      first,
      _Period.month.end(first),
    );
    _lastNoteDay = widget.store.lastNoteDay;
    if (_lastNoteDay != null) _calendarOpened = true;
  }

  void _walkPlan(int? id) {
    if (id == null) {
      _addGoal(initialAreaId: 'sport');
    } else if (widget.onGoal != null) {
      widget.onGoal!(id);
    } else {
      widget.onGoals?.call();
    }
  }

  Future<void> _addGoal({String? initialAreaId}) async {
    final changed = await editWeeklyGoal(
      context,
      widget.store,
      () => widget.today,
      initialAreaId: initialAreaId,
    );
    if (!mounted || !changed) return;
    if (widget.onGoalsChanged != null) {
      widget.onGoalsChanged!();
    } else {
      setState(_read);
    }
  }

  void _read() {
    if (!widget.active) {
      _data = null;
      _week = null;
      return;
    }
    final first = _first;
    final period = widget.showCalendar ? _Period.month : _period;
    final last = period.end(first);
    try {
      final store = widget.store;
      final data = _readRange(
        store,
        first,
        last.isAfter(widget.today) ? widget.today : last,
      );
      _week = period == _Period.week
          ? _readWeek(data, first, widget.today)
          : null;
      _firstEntry =
          data.entries.isEmpty && !store.hasEntriesThrough(widget.today);
      if (widget.showCalendar) _readNoteDates();
      _data = data;
      if (!data.areas.any((a) => a.id == _areaId)) _areaId = null;
    } on Object {
      _data = null;
    }
  }

  @override
  void initState() {
    super.initState();
    widget.store.noteDaysRevision.addListener(_notesChanged);
    _read();
  }

  @override
  void didUpdateWidget(StatsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.store != widget.store) {
      oldWidget.store.noteDaysRevision.removeListener(_notesChanged);
      widget.store.noteDaysRevision.addListener(_notesChanged);
      _calendarOpened = false;
      _selected = widget.today;
    }
    if (_selected == oldWidget.today) {
      _selected = widget.today;
    }
    if (_anchor?.isAfter(widget.today) == true) _anchor = null;
    if (oldWidget.active != widget.active ||
        oldWidget.showCalendar != widget.showCalendar ||
        oldWidget.revision != widget.revision ||
        oldWidget.today != widget.today ||
        oldWidget.store != widget.store) {
      _read();
    }
  }

  void _month(int delta) {
    final first = DateTime(_selected.year, _selected.month + delta);
    final last = _Period.month.end(first);
    _selectDate(
      first.isAfter(widget.today)
          ? first
          : last.isBefore(widget.today)
          ? last
          : widget.today,
    );
  }

  void _filter(String? id) => setState(() => _areaId = id);

  void _selectDate(DateTime day) {
    setState(() {
      final newMonth = !DateUtils.isSameMonth(_selected, day);
      _selected = day;
      _calendarOpened = true;
      if (newMonth) _read();
    });
  }

  Future<void> _pickDate() async {
    final s = Strings.of(context);
    final first = DateTime(1900);
    final date = await showDatePicker(
      context: context,
      initialDate: _selected.isBefore(first) ? first : _selected,
      firstDate: first,
      lastDate: DateTime(9999, 12, 31),
      helpText: s.noteLinkDay,
      cancelText: s.cancel,
      confirmText: s.done,
    );
    if (mounted && date != null) _selectDate(date);
  }

  Future<void> _pickPeriod() async {
    final s = Strings.of(context);
    final value = await _choose<_Period>(context, s.statsPeriod, [
      for (final p in _Period.values)
        _choice('stats-period-${p.name}', p.title(s), p, p == _period),
    ]);
    if (!mounted || value == null || value == _period) return;
    _navigate(value, _anchor ?? widget.today);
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
          subtitle: _calendarScales(
            data,
            a,
          ).map((scale) => scaleTitle(s, scale)).join(' · '),
          icon: areaIcon(a.id, icon: a.icon),
          color: areaColor(a.id, context.palette),
        ),
    ], hint: s.calendarFilterHint);
    if (!mounted || value == null) return;
    _filter(value.isEmpty ? null : value);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    if (!widget.active) return const SizedBox.shrink();
    final s = Strings.of(context);
    final data = _data;
    final area = data?.areas.where((a) => a.id == _areaId).firstOrNull;
    final calendar = widget.showCalendar;
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        key: PageStorageKey(calendar ? 'calendar-scroll' : 'overview-scroll'),
        controller: calendar ? null : _overviewScroll,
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
                            style: palette.heading.copyWith(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (!calendar || !_firstEntry || data == null)
                      const SizedBox(width: 10),
                    if (!calendar || !_firstEntry || data == null)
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
                              ? palette.accent
                              : areaColor(area.id, palette),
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
                    context,
                    Column(
                      children: [
                        Text(s.readError, style: palette.sub),
                        TextButton(
                          onPressed: () => setState(_read),
                          child: Text(s.retry),
                        ),
                      ],
                    ),
                  )
                else if (calendar && _firstEntry && !_calendarOpened)
                  _FirstEntry(
                    onStart: () => widget.onEdit(widget.today),
                    onPickDate: _pickDate,
                  )
                else if (calendar)
                  _Calendar(
                    data: data,
                    noteCounts: _noteCounts,
                    lastNoteDay: _lastNoteDay,
                    area: area,
                    selected: _selected,
                    today: widget.today,
                    mode: _mode,
                    onMonth: _month,
                    onToday: () => _selectDate(widget.today),
                    onPickDate: _pickDate,
                    onSelect: _selectDate,
                    onFilter: _filter,
                    onMode: (m) => setState(() => _mode = m),
                    onEdit: widget.onEdit,
                  )
                else if (_firstEntry)
                  _FirstOverview(
                    period: _period,
                    goals: _week?.goals ?? const [],
                    onStart: () => widget.onEdit(widget.today),
                    onGoals: widget.onGoals,
                    onAddGoal: _addGoal,
                  )
                else ...[
                  _PeriodNavigator(
                    period: _period,
                    first: _first,
                    today: widget.today,
                    onDate: (date) => _navigate(_period, date),
                  ),
                  const SizedBox(height: 10),
                  _Overview(
                    data: data,
                    today: widget.today,
                    onEdit: widget.onEdit,
                    period: _period,
                    first: _first,
                    week: _week,
                    onWalkPlan: _walkPlan,
                    onGoals: _anchor != null || widget.onGoals == null
                        ? null
                        : _week?.goals.isEmpty == true
                        ? _addGoal
                        : widget.onGoals,
                    onMonth: (date) => _navigate(_Period.month, date),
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
      backgroundColor: context.palette.surface,
      minimumSize: const Size(0, 44),
      padding: const EdgeInsets.symmetric(horizontal: 11),
      side: BorderSide(color: context.palette.border),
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
      side: BorderSide(color: context.palette.border),
      borderRadius: BorderRadius.circular(15),
    ),
    color: context.palette.field,
    child: Padding(
      padding: const EdgeInsets.all(3),
      child: Row(
        children: [
          for (final item in options)
            Expanded(
              child: Builder(
                builder: (context) {
                  final on = item.value == selected;
                  final tint = on
                      ? context.palette.accent
                      : context.palette.muted;
                  return Semantics(
                    button: true,
                    selected: on,
                    child: Ink(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: on ? context.palette.softAccent : null,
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
  Color? color,
}) => Builder(
  builder: (context) {
    final tint = color ?? context.palette.accent;
    return ListTile(
      key: ValueKey(key),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      selected: selected,
      selectedColor: tint,
      leading: icon == null
          ? null
          : DecoratedBox(
              decoration: BoxDecoration(
                color: tint.withValues(alpha: .12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: SizedBox.square(
                dimension: 38,
                child: Icon(icon, color: tint, size: 21),
              ),
            ),
      title: Text(title, style: context.palette.heading.copyWith(fontSize: 16)),
      subtitle: subtitle == null
          ? null
          : Text(subtitle, style: context.palette.sub.copyWith(fontSize: 13)),
      trailing: selected
          ? Icon(Icons.check_rounded, color: context.palette.accent)
          : null,
      onTap: () => Navigator.pop(context, value),
    );
  },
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
  backgroundColor: context.palette.surface,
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
                  style: sheet.palette.heading.copyWith(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              IconButton(
                tooltip: Strings.of(sheet).close,
                icon: Icon(Icons.close_rounded, color: sheet.palette.muted),
                onPressed: () => Navigator.pop(sheet),
              ),
            ],
          ),
          if (hint != null) Text(hint, style: sheet.palette.sub),
          const SizedBox(height: 16),
          Flexible(
            child: Material(
              color: sheet.palette.field,
              borderRadius: BorderRadius.circular(18),
              clipBehavior: Clip.antiAlias,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final item in choices) ...[
                      if (item != choices.first)
                        Divider(
                          height: 1,
                          indent: 16,
                          endIndent: 16,
                          color: sheet.palette.border,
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

Widget _fit(
  BuildContext context,
  String text, {
  Color? color,
  double size = 13,
}) => Center(
  child: FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(
      text,
      style: TextStyle(
        fontSize: size,
        color: color ?? context.palette.muted,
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

Future<void> showArchiveDay(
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

Widget _preview(
  BuildContext context,
  Strings s,
  DateTime day,
  _RangeData data,
  NumberFormat number,
  DateTime today,
  ValueChanged<DateTime> edit, {
  String? empty,
  Area? filter,
  _MarkMode mode = _MarkMode.dots,
  VoidCallback? onDetails,
}) {
  final palette = context.palette;
  final values = data.byDay[day];
  final media = data.attachments[day] ?? const <DayAttachment>[];
  final hasMatch = filter == null || values?[filter.id]?.isEmpty == false;
  final entry = hasMatch ? data.entries[day] : null;
  final compact = empty == null;
  final color = palette.mood(entry?.mood ?? 0);
  final open = entry == null ? null : onDetails;
  return _panel(
    context,
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                compact
                    ? DateFormat.MMMEd(s.localeName).format(day)
                    : _dateLabel(
                        DateFormat.MMMMEEEEd(s.localeName).format(day),
                        s,
                      ),
                style: compact
                    ? palette.sub
                    : palette.heading.copyWith(fontSize: 17),
              ),
            ),
            if (open != null)
              Icon(Icons.chevron_right_rounded, color: palette.muted),
          ],
        ),
        if (compact)
          const SizedBox(height: 6)
        else
          Divider(color: palette.border, height: 20),
        if (entry == null)
          Text(empty ?? s.noEntry, style: palette.sub)
        else ...[
          if (filter == null &&
              (entry.mood != null || values == null || values.isEmpty))
            Row(
              children: [
                Icon(Icons.circle, color: color, size: 10),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    mode == _MarkMode.scores && entry.mood != null
                        ? ratingLabel(s, AreaScale.points, entry.mood!)
                        : _mood(s, entry.mood),
                    style: palette.heading.copyWith(fontSize: 16, color: color),
                  ),
                ),
              ],
            ),
          if (filter == null && entry.note.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              entry.note,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 16, height: 1.5, color: palette.text),
            ),
          ],
          if (filter == null && media.isNotEmpty)
            DayMedia(
              store: data.store,
              day: day,
              attachments: media,
              compact: true,
            ),
          if (values != null)
            for (final area in data.areas)
              if (values[area.id] case final value?
                  when !value.isEmpty &&
                      (filter == null || area.id == filter.id))
                _areaPreview(
                  context,
                  s,
                  number,
                  area,
                  value,
                  compact: compact,
                  full: false,
                  mode: filter == null ? _MarkMode.dots : mode,
                ),
        ],
        if (_editable(day, today))
          TextButton(
            key: compact ? null : const ValueKey('calendar-edit'),
            onPressed: () => edit(day),
            child: Text(s.editDay, style: TextStyle(color: palette.accent)),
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

List<String> _areaDetails(
  Strings s,
  NumberFormat number,
  Area area,
  AreaEntry value,
) => [
  if (value.duration case final minutesOrHours?)
    '${number.format(minutesOrHours)} ${area.id == 'sleep' ? s.hours : s.minutes}',
  if (value.walk) s.walk,
  for (final answer in value.allAnswers) _answerSummary(s, number, answer),
];

Widget _areaPreview(
  BuildContext context,
  Strings s,
  NumberFormat number,
  Area area,
  AreaEntry value, {
  required bool compact,
  required bool full,
  double top = 12,
  _MarkMode mode = _MarkMode.dots,
}) {
  final palette = context.palette;
  final color = areaColor(area.id, palette);
  final scale = value.scale == AreaScale.hearts
      ? value.scale
      : switch (mode) {
          _MarkMode.scores => AreaScale.points,
          _MarkMode.faces => AreaScale.faces,
          _MarkMode.dots => value.scale,
        };
  final details = _areaDetails(s, number, area, value);
  return Padding(
    key: compact
        ? null
        : ValueKey('${full ? 'archive' : 'calendar'}-area-${area.id}'),
    padding: EdgeInsets.only(top: top),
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
                    style: palette.heading.copyWith(fontSize: 16),
                  ),
                  if (value.rating != null || !compact)
                    Text(
                      value.rating == null
                          ? s.calendarUnrated
                          : ratingLabel(
                              s,
                              scale,
                              value.rating!,
                              areaId: area.id,
                            ),
                      style: palette.sub.copyWith(
                        color: color,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                ],
              ),
              if (details.isNotEmpty)
                Text(
                  details.join(full ? '\n' : ' · '),
                  style: palette.sub.copyWith(color: color),
                  maxLines: compact ? 2 : null,
                  overflow: compact ? TextOverflow.ellipsis : null,
                ),
              if (value.note.trim().isNotEmpty)
                Text(
                  value.note,
                  style: palette.sub.copyWith(fontSize: 15),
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
