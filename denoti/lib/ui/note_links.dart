import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../data/journal_store.dart';
import '../l10n/generated/strings.dart';
import 'app_theme.dart';
import 'journal_clock.dart';
import 'area_style.dart';
import 'note_folder_color.dart';

const _bold = TextStyle(fontWeight: FontWeight.w800);

enum _Target {
  task(Icons.check_circle_outline_rounded),
  area(Icons.layers_outlined),
  day(Icons.calendar_month_outlined);

  const _Target(this.icon);
  final IconData icon;

  Color color(AppPalette palette) => switch (this) {
    task => palette.accent,
    area => palette.mint,
    day => palette.blue,
  };

  String title(Strings s) => switch (this) {
    task => s.noteLinkTask,
    area => s.noteLinkArea,
    day => s.noteLinkDay,
  };
}

Future<PlanOccurrence?> pickJournalTask(
  BuildContext context,
  JournalStore store, {
  DateTime? day,
  bool Function(PlanOccurrence)? include,
}) => Navigator.push<PlanOccurrence>(
  context,
  MaterialPageRoute(
    builder: (_) => _Picker(
      store: store,
      links: const NoteLinks(),
      target: _Target.task,
      browsingTasks: true,
      initialDate: day,
      include: include,
    ),
  ),
);

class NoteLinksBar extends StatelessWidget {
  const NoteLinksBar({
    super.key,
    required this.store,
    required this.links,
    required this.onChanged,
    this.onOpenDay,
    this.onOpenArea,
    this.onOpenTask,
    this.folder,
    this.onFolder,
  });

  final JournalStore store;
  final NoteLinks links;
  final ValueChanged<NoteLinks> onChanged;
  final ValueChanged<DateTime>? onOpenDay;
  final ValueChanged<Area>? onOpenArea;
  final ValueChanged<NoteTaskLink>? onOpenTask;
  final NoteFolder? folder;
  final VoidCallback? onFolder;

  Future<NoteLinks?> _pick(
    BuildContext context,
    _Target target, {
    String? area,
    DateTime? day,
    NoteTaskLink? task,
  }) {
    FocusScope.of(context).unfocus();
    return Navigator.push<NoteLinks>(
      context,
      MaterialPageRoute(
        builder: (_) => _Picker(
          store: store,
          links: links,
          target: target,
          oldArea: area,
          oldDay: day,
          oldTask: task,
        ),
      ),
    );
  }

  Future<void> _edit(
    BuildContext context,
    _Target target, {
    String? area,
    DateTime? day,
    NoteTaskLink? task,
  }) async {
    final next = await _pick(context, target, area: area, day: day, task: task);
    if (context.mounted && next != null) onChanged(next);
  }

  Future<void> _add(BuildContext context) async {
    FocusScope.of(context).unfocus();
    final s = Strings.of(context);
    final next = await showModalBottomSheet<NoteLinks>(
      context: context,
      backgroundColor: context.palette.surface,
      constraints: const BoxConstraints(maxWidth: 560),
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      s.noteLinkTitle,
                      style: _bold.copyWith(fontSize: 22),
                    ),
                  ),
                  IconButton(
                    tooltip: s.close,
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(sheet),
                  ),
                ],
              ),
              Text(
                s.noteLinkHint,
                style: TextStyle(color: sheet.palette.muted, fontSize: 15),
              ),
              const SizedBox(height: 20),
              for (final target in _Target.values)
                _Tile(
                  key: ValueKey('note-link-${target.name}'),
                  title: target.title(s),
                  leading: Icon(
                    target.icon,
                    color: target.color(sheet.palette),
                  ),
                  onTap: () async {
                    final result = await _pick(sheet, target);
                    if (result != null && sheet.mounted) {
                      Navigator.pop(sheet, result);
                    }
                  },
                ),
            ],
          ),
        ),
      ),
    );
    if (context.mounted && next != null) onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final s = Strings.of(context);
    final areas = {
      if (links.areas.isNotEmpty)
        for (final area in store.listAreas(includeRemoved: true))
          if (area.id != 'cycle') area.id: area,
    };
    final date = DateFormat.yMMMd(s.localeName);
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: [
        for (final task in links.tasks)
          Builder(
            builder: (context) {
              final plan = store.noteTask(task);
              return _Chip(
                key: ValueKey(('note-task', task)),
                label: [
                  plan?.title ?? s.tasks,
                  if (task.day != null)
                    date.format(task.day!)
                  else if (plan?.repeating == true ||
                      store.noteTaskIsSeries(task.planId))
                    s.noteLinkSeries,
                ].join(' · '),
                icon: _Target.task.icon,
                color: _Target.task.color(palette),
                onTap: onOpenTask == null
                    ? () => _edit(context, _Target.task, task: task)
                    : () => onOpenTask!(task),
              );
            },
          ),
        for (final id in links.areas)
          if (areas[id] case final area?)
            _Chip(
              key: ValueKey('note-area-$id'),
              label: areaTitle(s, area),
              icon: areaIcon(id, icon: area.icon),
              color: areaColor(id, palette),
              onTap: onOpenArea == null
                  ? () => _edit(context, _Target.area, area: id)
                  : () => onOpenArea!(area),
            ),
        for (final day in links.days)
          _Chip(
            key: ValueKey(('note-day', day)),
            label: date.format(day),
            icon: _Target.day.icon,
            color: _Target.day.color(palette),
            onTap: onOpenDay == null
                ? () => _edit(context, _Target.day, day: day)
                : () => onOpenDay!(day),
          ),
        if (onFolder != null)
          _Chip(
            key: const ValueKey('note-folder'),
            label: folder?.name ?? s.notesUnfiled,
            icon: Icons.folder_outlined,
            color: folder?.tint(palette) ?? palette.accent,
            onTap: onFolder!,
          ),
        _Chip(
          key: const ValueKey('note-link'),
          label: links.isEmpty ? s.noteLink : null,
          icon: links.isEmpty ? Icons.attach_file_rounded : Icons.add_rounded,
          color: palette.accent,
          onTap: () => _add(context),
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String? label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label ?? Strings.of(context).noteLinkTitle,
      child: TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          backgroundColor: color.withValues(alpha: .13),
          foregroundColor: color,
          minimumSize: const Size(44, 40),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 19),
            if (label != null) ...[
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  label!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: _bold,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Picker extends StatefulWidget {
  const _Picker({
    required this.store,
    required this.links,
    required this.target,
    this.oldArea,
    this.oldTask,
    this.oldDay,
    this.browsingTasks = false,
    this.initialDate,
    this.include,
  });

  final JournalStore store;
  final NoteLinks links;
  final _Target target;
  final String? oldArea;
  final DateTime? oldDay;
  final NoteTaskLink? oldTask;
  final bool browsingTasks;
  final DateTime? initialDate;
  final bool Function(PlanOccurrence)? include;

  @override
  State<_Picker> createState() => _PickerState();
}

class _PickerState extends State<_Picker> {
  static final _first = DateTime(1900);
  static final _last = DateTime(9999, 12, 31);
  final _search = TextEditingController();
  late DateTime _day;
  late List<PlanOccurrence> _tasks;
  late final _areas = widget.store
      .listAreas()
      .where((a) => a.visible && a.id != 'cycle')
      .toList();
  late String? _areaId = widget.oldArea;
  PlanOccurrence? _task;
  bool _series = false;

  bool get _editing =>
      widget.oldDay != null || widget.oldTask != null || widget.oldArea != null;

  @override
  void initState() {
    super.initState();
    final old = widget.oldTask;
    _day =
        widget.initialDate ??
        widget.oldDay ??
        old?.day ??
        (old != null
            ? widget.store.noteTaskOccurrence(old)?.date
            : widget.links.days.firstOrNull) ??
        DateUtils.dateOnly(JournalClock.now());
    if (widget.target == _Target.task) {
      _tasks = widget.store.plansBetween(_day, _day);
      _task = _tasks.where((t) => t.id == old?.planId).firstOrNull;
      _series = old?.day == null && _task?.supportsNoteOccurrences == true;
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _changeDate(DateTime next) {
    setState(() {
      _day = next;
      if (widget.target == _Target.task) {
        _tasks = widget.store.plansBetween(_day, _day);
        _task = null;
        _series = false;
      }
    });
  }

  Future<void> _chooseDate() async {
    final selected = await showDatePicker(
      context: context,
      currentDate: JournalClock.now(),
      initialDate: _day,
      firstDate: _day.isBefore(_first) ? _day : _first,
      confirmText: Strings.of(context).done,
      cancelText: Strings.of(context).cancel,
      lastDate: _last,
    );
    if (mounted && selected != null && selected != _day) _changeDate(selected);
  }

  NoteTaskLink? get _taskLink {
    final item = _task;
    if (item == null) return null;
    return (
      planId: item.id,
      day: item.supportsNoteOccurrences && !_series ? item.date : null,
    );
  }

  void _apply({bool unlink = false}) {
    final old = widget.links;
    List<T> replace<T extends Object>(List<T> values, T? before, T? after) => [
      for (final value in values)
        if (value != before) value,
      if (!unlink && after != null) after,
    ];
    Navigator.pop(
      context,
      NoteLinks(
        areas: replace(old.areas, widget.oldArea, _areaId),
        tasks: replace(old.tasks, widget.oldTask, _taskLink),
        days: replace(
          old.days,
          widget.oldDay,
          widget.target == _Target.day ? _day : null,
        ),
      ),
    );
  }

  Future<void> _unlink() async {
    final s = Strings.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        backgroundColor: context.palette.surface,
        title: Text(s.noteUnlink),
        content: Text(switch (widget.target) {
          _Target.day => DateFormat.yMMMMd(s.localeName).format(widget.oldDay!),
          _Target.task => [
            widget.store.noteTask(widget.oldTask!)?.title ?? s.tasks,
            if (widget.oldTask!.day case final date?)
              DateFormat.yMMMMd(s.localeName).format(date)
            else if (widget.store.noteTaskIsSeries(widget.oldTask!.planId))
              s.noteLinkSeries,
          ].join(' · '),
          _Target.area =>
            widget.store
                    .listAreas(includeRemoved: true)
                    .where((a) => a.id == widget.oldArea)
                    .map((a) => areaTitle(s, a))
                    .firstOrNull ??
                s.goalArea,
        }),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(s.cancel),
          ),
          TextButton(
            key: const ValueKey('note-unlink-confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(s.noteUnlink),
          ),
        ],
      ),
    );
    if (mounted && confirmed == true) _apply(unlink: true);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final s = Strings.of(context);
    final canSave = switch (widget.target) {
      _Target.task => _task != null && !widget.links.tasks.contains(_taskLink),
      _Target.area => _areaId != null && !widget.links.areas.contains(_areaId),
      _Target.day => !widget.links.days.contains(_day),
    };
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(6, 4, 12, 8),
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: s.back,
                        onPressed: () => Navigator.pop(context),
                        icon: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 20,
                          color: palette.accent,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          widget.target.title(s),
                          style: _bold.copyWith(fontSize: 22),
                        ),
                      ),
                      if (_editing)
                        IconButton(
                          key: const ValueKey('note-unlink'),
                          tooltip: s.noteUnlink,
                          icon: Icon(
                            Icons.link_off_rounded,
                            color: palette.danger,
                          ),
                          onPressed: _unlink,
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                    children: [
                      if (widget.target == _Target.day)
                        ..._calendar(s)
                      else
                        ..._choices(s),
                    ],
                  ),
                ),
                if (!widget.browsingTasks &&
                    MediaQuery.viewInsetsOf(context).bottom == 0)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                    child: FilledButton(
                      key: const ValueKey('note-link-save'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        foregroundColor: palette.onAccent,
                        backgroundColor: palette.accent,
                      ),
                      onPressed: canSave ? _apply : null,
                      child: Text(
                        widget.target == _Target.day
                            ? '${s.noteLink} · ${DateFormat.yMMMd(s.localeName).format(_day)}'
                            : s.noteLink,
                        textAlign: TextAlign.center,
                        style: _bold.copyWith(fontSize: 16),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _calendar(Strings s) => [
    Material(
      color: context.palette.surface,
      borderRadius: BorderRadius.circular(context.palette.radius),
      child: CalendarDatePicker(
        key: ValueKey(_day),
        currentDate: JournalClock.now(),
        initialDate: _day,
        firstDate: _first,
        lastDate: _last,
        onDateChanged: _changeDate,
      ),
    ),
    const SizedBox(height: 18),
    Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.info_outline_rounded, color: context.palette.blue, size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            s.noteLinkDayHint,
            style: TextStyle(color: context.palette.muted),
          ),
        ),
      ],
    ),
    TextButton(
      onPressed: () => _changeDate(DateUtils.dateOnly(JournalClock.now())),
      child: Text(s.today),
    ),
  ];

  List<Widget> _choices(Strings s) {
    final m = MaterialLocalizations.of(context);
    final query = _search.text.trim().toLowerCase();
    bool matches(String value) => value.toLowerCase().contains(query);
    final area = widget.target == _Target.area;
    final rows = [
      if (area)
        for (final a in _areas)
          if (matches(areaTitle(s, a)))
            _Tile(
              key: ValueKey('note-link-area-${a.id}'),
              title: areaTitle(s, a),
              leading: AreaBadge(a.id, icon: a.icon),
              selected: _areaId == a.id,
              onTap: () {
                FocusScope.of(context).unfocus();
                setState(() => _areaId = a.id);
              },
            ),
      if (!area)
        for (final item in _tasks)
          if ((widget.include?.call(item) ?? true) &&
              matches(item.plan.title)) ...[
            _Tile(
              key: ValueKey('note-link-task-${item.id}'),
              title: item.plan.title,
              subtitle: TimeOfDay(
                hour: item.plan.minutes ~/ 60,
                minute: item.plan.minutes % 60,
              ).format(context),
              leading: Icon(
                item.supportsNoteOccurrences
                    ? Icons.repeat_rounded
                    : Icons.check_circle_outline_rounded,
                color: context.palette.accent,
              ),
              selected: widget.browsingTasks ? null : item == _task,
              onTap: () {
                FocusScope.of(context).unfocus();
                if (widget.browsingTasks) {
                  Navigator.pop(context, item);
                  return;
                }
                setState(() {
                  _task = item;
                  _series = false;
                });
              },
            ),
            if (item == _task && item.supportsNoteOccurrences) ...[
              const SizedBox(height: 8),
              Text(s.planRepeat, style: _bold.copyWith(fontSize: 18)),
              const SizedBox(height: 10),
              for (final all in [false, true])
                _Tile(
                  key: ValueKey(all ? 'note-link-series' : 'note-link-once'),
                  title: all ? s.noteLinkSeries : s.noteLinkOnce,
                  selected: all == _series,
                  onTap: () => setState(() => _series = all),
                ),
            ],
          ],
    ];
    return [
      if (!area)
        Row(
          children: [
            _stepDay(-1, Icons.chevron_left_rounded, s),
            Expanded(
              child: TextButton(
                key: const ValueKey('note-link-task-date'),
                onPressed: _chooseDate,
                child: Text(
                  DateFormat.yMMMd(s.localeName).format(_day),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            _stepDay(1, Icons.chevron_right_rounded, s),
          ],
        ),
      TextField(
        key: const ValueKey('note-link-search'),
        controller: _search,
        onChanged: (_) => setState(() {
          _task = null;
          _areaId = null;
          _series = false;
        }),
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: m.searchFieldLabel,
          filled: true,
          fillColor: context.palette.surface,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
          prefixIcon: const Icon(Icons.search_rounded),
          suffixIcon: query.isEmpty
              ? null
              : IconButton(
                  tooltip: m.clearButtonTooltip,
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => setState(_search.clear),
                ),
        ),
      ),
      const SizedBox(height: 18),
      if (rows.isEmpty)
        Text(
          !area && query.isEmpty && _tasks.isEmpty
              ? s.planEmpty
              : s.noteLinkNoResults,
          textAlign: TextAlign.center,
          style: TextStyle(color: context.palette.muted),
        ),
      ...rows,
    ];
  }

  Widget _stepDay(int step, IconData icon, Strings s) {
    final day = DateUtils.addDaysToDate(_day, step);
    final valid = !day.isBefore(_first) && !day.isAfter(_last);
    return IconButton(
      key: ValueKey('note-link-step-$step'),
      tooltip: valid ? DateFormat.yMMMMd(s.localeName).format(day) : null,
      onPressed: valid ? () => _changeDate(day) : null,
      icon: Icon(icon),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    super.key,
    required this.title,
    this.subtitle,
    this.selected,
    this.leading,
    required this.onTap,
  });

  final String title;
  final String? subtitle;
  final bool? selected;
  final Widget? leading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final active = selected == true;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(17),
          side: BorderSide(color: active ? palette.accent : palette.border),
        ),
        color: active ? palette.softAccent : palette.field,
        child: ListTile(
          selected: active,
          title: Text(title, style: _bold.copyWith(fontSize: 16)),
          subtitle: subtitle == null ? null : Text(subtitle!),
          leading: leading,
          trailing: selected == null
              ? Icon(Icons.chevron_right_rounded, color: palette.muted)
              : Icon(
                  active ? Icons.check_circle_rounded : Icons.circle_outlined,
                  color: active ? palette.accent : palette.muted,
                ),
          onTap: onTap,
        ),
      ),
    );
  }
}
