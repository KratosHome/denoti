import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart' as ios;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:intl/intl.dart' show DateFormat, NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../data/journal_store.dart';
import '../data/alarm_schedule.dart';
import 'alarm_session.dart';
import 'alarm_screen.dart';
import '../data/notification_schedule.dart';
import 'alerts.dart';
import 'sound_settings.dart';
import 'segments.dart';
import '../l10n/generated/strings.dart';
import 'app_theme.dart';
import 'tabs.dart';
import 'area_card.dart' show JournalCard;
import 'area_style.dart';
import 'editor_frame.dart';
import 'native_services.dart';
import 'notes_page.dart' show showTaskNotes;
import 'sync_editor.dart';
import 'task_color.dart';
import 'work_timer.dart';

part 'plan_actions.dart';
part 'task_work.dart';
part 'task_feedback.dart';
part 'plan_editor.dart';
part 'task_notification.dart';
part 'plan_week.dart';
part 'repeat_editor.dart';
part 'repeat_custom.dart';
part 'repeat_end.dart';
part 'schedule_date.dart';
part 'repeat_widgets.dart';
part 'reminders.dart';
part 'reminder_editor.dart';
part 'reminder_times.dart';
part 'journal_prompt.dart';
part 'goal_editor.dart';
part 'alarms.dart';
part 'alarm_editor.dart';

enum _PlansTab { tasks, reminders, alarms }

extension _PlanStyles on BuildContext {
  TextStyle get _title =>
      TextStyle(color: palette.text, fontWeight: FontWeight.w700, fontSize: 17);

  TextStyle get _meta => TextStyle(
    color: palette.muted,
    fontSize: 13,
    fontWeight: FontWeight.w500,
  );

  RoundedRectangleBorder get _shape => RoundedRectangleBorder(
    side: palette.outlined
        ? BorderSide(color: palette.border)
        : BorderSide.none,
    borderRadius: BorderRadius.circular(palette.radius),
  );

  ButtonStyle get _planActionStyle => FilledButton.styleFrom(
    minimumSize: const Size.fromHeight(52),
    foregroundColor: palette.onAccent,
    backgroundColor: palette.accent,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(palette.radius),
    ),
    textStyle: const TextStyle(
      fontFamily: 'Manrope',
      fontSize: 16,
      fontWeight: FontWeight.w700,
    ),
  );
}

String _time(BuildContext context, int minutes) =>
    TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60).format(context);

String _repeat(BuildContext context, PlanDraft plan) {
  final s = Strings.of(context);
  final rule = plan.rule;
  final text = _ruleName(s, rule, plan.start);
  if (rule.count == null && rule.until == null) return text;
  return '$text · ${_endLabel(s, rule)}';
}

class PlansPage extends StatefulWidget {
  const PlansPage({
    super.key,
    required this.store,
    required this.today,
    required this.active,
    required this.areaRevision,
    this.initialTaskDay,
    this.initialReminders = false,
    this.alarmSync,
    this.alarmPeers = const {},
  });
  final JournalSync? alarmSync;
  final Map<String, String> alarmPeers;
  final JournalStore store;
  final DateTime today;
  final DateTime? initialTaskDay;
  final bool initialReminders;
  final bool active;
  final int areaRevision;

  @override
  State<PlansPage> createState() => PlansPageState();
}

class PlansPageState extends State<PlansPage> {
  late DateTime _selected = widget.initialTaskDay ?? widget.today;
  int? _firstWeekday;
  DateTime get _first =>
      _offset(_selected, -((_selected.weekday - _firstWeekday!) % 7));
  Map<DateTime, List<PlanOccurrence>> _week = {};
  Map<int, int> _noteCounts = const {};
  (DateTime, int)? _noteCountsFor;
  Map<String, Area> _areas = {};
  List<Area> _visible = [];
  PlanOccurrence? _next;
  _SavedTask? _saved;
  final _taskList = ScrollController(keepScrollOffset: false);

  @override
  void initState() {
    super.initState();
    widget.store.noteTasksRevision.addListener(_notesChanged);
  }

  @override
  void dispose() {
    widget.store.noteTasksRevision.removeListener(_notesChanged);
    _taskList.dispose();
    super.dispose();
  }

  void _showFeedback() {
    if (_taskList.hasClients) _taskList.jumpTo(0);
  }

  bool _failed = false;
  bool? _completedExpanded;
  late _PlansTab _tab = widget.initialReminders
      ? _PlansTab.reminders
      : _PlansTab.tasks;
  int _revision = 0;

  void showReminders() => _showTab(_PlansTab.reminders);

  void _showTab(_PlansTab tab) {
    if (_tab == tab) return;
    setState(() {
      _tab = tab;
      _saved = null;
      _next = null;
      if (tab == _PlansTab.tasks) _loadNoteCounts();
    });
  }

  void _notesChanged() {
    if (widget.active && _tab == _PlansTab.tasks) setState(_loadNoteCounts);
  }

  void _loadNoteCounts() {
    if (!widget.active || _tab != _PlansTab.tasks || _week[_selected] == null) {
      return;
    }
    final key = (_selected, widget.store.noteTasksRevision.value);
    if (_noteCountsFor == key) return;
    try {
      _noteCounts = widget.store.noteCountsForTasks(_selected);
      _noteCountsFor = key;
    } on Object {
      // Keep task actions available if the count cannot be read.
      _noteCounts = const {};
      _noteCountsFor = null;
    }
  }

  void _changed() {
    if (mounted) setState(_load);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final start = MaterialLocalizations.of(context).firstDayOfWeekIndex;
    if (_firstWeekday != start) {
      _firstWeekday = start;
      _load();
    }
  }

  @override
  void didUpdateWidget(PlansPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.store != widget.store) {
      oldWidget.store.noteTasksRevision.removeListener(_notesChanged);
      widget.store.noteTasksRevision.addListener(_notesChanged);
      _noteCountsFor = null;
    }
    if (oldWidget.today != widget.today && _selected == oldWidget.today) {
      _selected = widget.today;
      _completedExpanded = null;
    }
    if (oldWidget.active != widget.active ||
        oldWidget.today != widget.today ||
        oldWidget.store != widget.store ||
        oldWidget.areaRevision != widget.areaRevision) {
      _saved = null;
      _next = null;
      _load();
    }
  }

  void _load() {
    if (!widget.active) return;
    _revision++;
    final store = widget.store;
    try {
      final areas = store.listAreas(includeRemoved: true);
      _areas = {
        for (final a in areas)
          if (a.id != 'cycle') a.id: a,
      };
      _visible = store
          .listAreas()
          .where((a) => a.visible && a.id != 'cycle')
          .toList();
      final first = _first;
      final last = _offset(first, 6);
      final items = store.plansBetween(
        first,
        last.isAfter(_latest) ? _latest : last,
      );
      _week = {};
      for (final item in items) {
        (_week[item.date] ??= []).add(item);
      }
      _loadNoteCounts();
      _failed = false;
    } on Object {
      _failed = true;
    }
  }

  void openTask(DateTime day, int id) {
    if (_failed || _tab != _PlansTab.tasks || _selected != day) return;
    final item = _week[day]?.where((task) => task.id == id).firstOrNull;
    if (item != null) unawaited(_open(item));
  }

  void openReminder(int id) {
    if (_tab != _PlansTab.reminders) return;
    final item = widget.store.reminderById(id);
    if (item != null) {
      _showReminderDetails(context, widget.store, item, _changed);
    }
  }

  bool showTasks(DateTime day) {
    if (day.isBefore(_earliest) || day.isAfter(_latest)) return false;
    if (day == _selected && _tab == _PlansTab.tasks) return true;
    setState(() {
      final start = _first;
      _tab = _PlansTab.tasks;
      _selected = day;
      _completedExpanded = null;
      _saved = null;
      _next = null;
      if (start != _first || _failed) {
        _load();
      } else {
        _loadNoteCounts();
      }
    });
    return true;
  }

  bool _write(VoidCallback operation, {bool sync = true}) {
    try {
      operation();
      _saved = null;
      setState(_load);
      if (sync) unawaited(syncAlerts(context, widget.store));
      return true;
    } on Object {
      setState(_load);
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(SnackBar(content: Text(Strings.of(context).planError)));
      return false;
    }
  }

  void _toggle(PlanOccurrence item) {
    final store = widget.store;
    _write(() {
      store.setPlanDone(item, !item.done);
      _next = null;
      if (!item.done && item.plan.repeating) {
        final date = store.nextPlanDate(item, openOnly: true);
        if (date != null && !date.isAfter(_latest)) {
          _next = store
              .plansBetween(date, date)
              .where((p) => p.id == item.id)
              .firstOrNull;
        }
      }
    });
    if (_next != null) _showFeedback();
  }

  Future<void> _editor({PlanOccurrence? item, bool onlyThis = false}) async {
    final areaId = onlyThis ? item?.plan.areaId : item?.series.areaId;
    final current = _areas[areaId];
    final draft = await _showPlanEditor(
      context,
      store: widget.store,
      date: _selected,
      item: item,
      onlyThis: onlyThis,
      areas: [
        ..._visible,
        if (current != null && !_visible.any((a) => a.id == areaId)) current,
      ],
    );
    if (!mounted || draft == null) return;
    final store = widget.store;
    late int id;
    DateTime? expected;
    final saved = _write(() {
      expected = nextTaskAlert(
        store,
        draft,
        DateTime.now(),
        item: item,
        onlyThis: onlyThis,
      );
      if (item == null) {
        id = store.addPlan(draft);
      } else {
        store.updatePlan(item, draft, onlyThis: onlyThis);
        id = item.id;
      }
      _next = null;
      _tab = _PlansTab.tasks;
      _selected = onlyThis && item != null ? item.date : draft.firstDate;
      _completedExpanded = null;
    }, sync: false);
    if (!saved) return;
    _showFeedback();
    final revision = _revision;
    final day = _selected;
    final receipt = await alertsFor(store).syncTask(
      id,
      ask: expected != null,
      onlyDay: onlyThis ? day : null,
      fromDay: day,
    );
    if (!mounted ||
        !widget.active ||
        revision != _revision ||
        _tab != _PlansTab.tasks ||
        _selected != day) {
      return;
    }
    setState(
      () => _saved = (
        receipt: receipt,
        enabled: hasAppleServices && draft.notifyBefore != null,
        expected: expected,
      ),
    );
  }

  Future<void> _open(PlanOccurrence item) async {
    final action = await _chooseAction(
      context,
      widget.store,
      item,
      _areas[item.plan.areaId],
    );
    if (!mounted || action == null) return;
    if (action == _Action.notes) {
      await showTaskNotes(context, widget.store, item);
      return;
    }
    final remove = action == _Action.remove;
    final onlyThis = item.plan.repeating
        ? await _chooseScope(context, remove)
        : false;
    if (!mounted || onlyThis == null) return;
    // Another device can change this occurrence while either menu is open.
    final current = widget.store
        .plansBetween(item.date, item.date)
        .where((plan) => plan.id == item.id)
        .firstOrNull;
    if (current == null || current.plan.repeating != item.plan.repeating) {
      setState(_load);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(Strings.of(context).syncStale)));
      return;
    }
    if (!remove) {
      await _editor(item: current, onlyThis: onlyThis);
      return;
    }
    final confirm = await _confirmRemove(context, current, onlyThis);
    if (!mounted || !confirm) return;
    _write(() {
      widget.store.removePlan(current, onlyThis: onlyThis);
      _next = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.active) return const SizedBox.shrink();
    final s = Strings.of(context);
    final items = _week[_selected] ?? const <PlanOccurrence>[];
    final pending = items.where((e) => !e.done).toList();
    final completed = items.where((e) => e.done).toList();
    final showCompleted = _completedExpanded ?? pending.isEmpty;
    final reminders = _tab == _PlansTab.reminders;
    final alarms = _tab == _PlansTab.alarms;
    void newAlarm() => _openAlarmEditor(
      context,
      widget.store,
      _changed,
      sync: widget.alarmSync,
      peers: widget.alarmPeers,
    );
    final week = _PlanWeek(
      onAdd: alarms
          ? newAlarm
          : reminders
          ? () => _newReminder(context, widget.store, _changed)
          : _editor,
      start: _first,
      selected: _selected,
      today: widget.today,
      week: _week,
      onSelect: showTasks,
    );
    final android = Theme.of(context).platform == TargetPlatform.android;
    final margin = android && MediaQuery.sizeOf(context).width < 376
        ? 12.0
        : 20.0;
    final toolbar = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: margin, vertical: 8),
          child: Column(
            children: [
              week.header(context, tab: _tab),
              if (hasAppleServices) ...[
                const SizedBox(height: 16),
                JournalSegments<_PlansTab>(
                  prefix: 'plans',
                  fontSize: MediaQuery.sizeOf(context).width < 360 ? 12 : 13,
                  options: {
                    _PlansTab.tasks: s.tasks,
                    _PlansTab.reminders: s.reminders,
                    _PlansTab.alarms: s.alarms,
                  },
                  selected: _tab,
                  onChanged: _showTab,
                ),
              ],
            ],
          ),
        ),
        if (alarms)
          AlarmWarning(store: widget.store)
        else
          AlertsWarning(store: widget.store),
      ],
    );
    return SafeArea(
      bottom: false,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: LayoutBuilder(
            builder: (_, constraints) => Column(
              children: [
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: constraints.maxHeight * .6,
                  ),
                  child: SingleChildScrollView(primary: false, child: toolbar),
                ),
                Expanded(
                  child: alarms
                      ? _AlarmsList(
                          sync: widget.alarmSync,
                          peers: widget.alarmPeers,
                          store: widget.store,
                          onAdd: newAlarm,
                          onChanged: _changed,
                        )
                      : reminders
                      ? _ReminderList(
                          store: widget.store,
                          revision: _revision,
                          onChanged: _changed,
                          onTask: _open,
                        )
                      : ListView(
                          controller: _taskList,
                          padding: EdgeInsets.fromLTRB(
                            margin,
                            8,
                            margin,
                            JournalTabs.contentInset(context),
                          ),
                          children: [
                            if (_failed)
                              JournalCard(
                                padding: const EdgeInsets.all(20),
                                child: Column(
                                  children: [
                                    Text(s.readError),
                                    TextButton(
                                      onPressed: () => setState(_load),
                                      child: Text(s.retry),
                                    ),
                                  ],
                                ),
                              )
                            else ...[
                              week,
                              if (_saved case final saved?) ...[
                                const SizedBox(height: 16),
                                _TaskConfirmation(
                                  saved: saved,
                                  onDismiss: () =>
                                      setState(() => _saved = null),
                                ),
                              ],
                              if (_next case final next?) ...[
                                const SizedBox(height: 16),
                                _NextRepeat(
                                  item: next,
                                  onTap: () => showTasks(next.date),
                                ),
                              ],
                              const SizedBox(height: 20),
                              if (items.isEmpty)
                                _EmptyDay(onAdd: _editor)
                              else ...[
                                if (pending.isNotEmpty) ...[
                                  Text(
                                    s.planPending,
                                    style: context._title.copyWith(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  _group(pending),
                                  const SizedBox(height: 13),
                                ],
                                if (completed.isNotEmpty) ...[
                                  _CompletedHeader(
                                    count: completed.length,
                                    allDone: pending.isEmpty,
                                    expanded: showCompleted,
                                    onTap: () => setState(() {
                                      _completedExpanded = !showCompleted;
                                    }),
                                  ),
                                  if (showCompleted) ...[
                                    const SizedBox(height: 10),
                                    _group(completed),
                                  ],
                                  const SizedBox(height: 11),
                                ],
                                _AddTask(onAdd: _editor),
                              ],
                            ],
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

  Widget _group(List<PlanOccurrence> items) => Column(
    spacing: 10,
    children: [
      for (final item in items)
        JournalCard(
          key: ValueKey((item.id, item.date)),
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              _TaskRow(
                item: item,
                area: _areas[item.plan.areaId],
                noteCount: _noteCounts[item.id] ?? 0,
                onNotes: () => showTaskNotes(context, widget.store, item),
                onToggle: () => _confirmCompletion(
                  context,
                  widget.store,
                  item,
                  () => _toggle(item),
                ),
                onOpen: () => _open(item),
              ),
              if (!item.done)
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(12, 4, 10, 10),
                  child: _TaskWork(store: widget.store, item: item),
                ),
            ],
          ),
        ),
    ],
  );
}

class _CompletedHeader extends StatelessWidget {
  const _CompletedHeader({
    required this.count,
    required this.allDone,
    required this.expanded,
    required this.onTap,
  });

  final int count;
  final bool allDone, expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final p = context.palette;
    return Semantics(
      button: true,
      expanded: expanded,
      child: InkWell(
        key: const ValueKey('plan-completed'),
        borderRadius: BorderRadius.circular(p.radius),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Row(
            children: [
              if (allDone) ...[
                Icon(Icons.check_circle_rounded, color: p.mint, size: 20),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Text(
                  allDone ? s.planAllDone : s.planCompleted,
                  style: context._title.copyWith(
                    fontWeight: FontWeight.w800,
                    color: allDone ? p.mint : p.text,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                MaterialLocalizations.of(context).formatDecimal(count),
                style: context._meta.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                expanded
                    ? Icons.expand_less_rounded
                    : Icons.expand_more_rounded,
                color: p.muted,
                size: 23,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TaskRow extends StatelessWidget {
  const _TaskRow({
    required this.item,
    required this.area,
    required this.noteCount,
    required this.onNotes,
    required this.onToggle,
    required this.onOpen,
  });
  final PlanOccurrence item;
  final Area? area;
  final int noteCount;
  final VoidCallback onToggle, onOpen, onNotes;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final done = item.done;
    final plan = item.plan;
    final check = done ? s.planUndo : s.planCheck;
    final chosen = plan.color;
    final accent = _taskAccent(plan, context.palette);
    final color = done ? context.palette.muted : accent;
    final label = area == null ? s.planNoArea : areaTitle(s, area!);
    final decimal = MaterialLocalizations.of(context).formatDecimal;
    final count = decimal(noteCount);
    return Row(
      children: [
        Semantics(
          checked: done,
          label: '$check · ${plan.title} · ${taskColorLabel(s, chosen)}',
          child: IconButton(
            key: ValueKey('plan-toggle-${item.id}'),
            onPressed: onToggle,
            style: _completionStyle(done ? context.palette.mint : accent),
            icon: Container(
              width: 23,
              height: 23,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done ? context.palette.mint : null,
                border: done ? null : Border.all(color: color, width: 1.9),
              ),
              child: done
                  ? Icon(
                      Icons.check_rounded,
                      color: context.palette.onAccent,
                      size: 17,
                    )
                  : null,
            ),
          ),
        ),
        Expanded(
          child: _TaskLink(
            key: ValueKey('plan-open-${item.id}'),
            accent: accent,
            done: done,
            onTap: onOpen,
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(0, 10, 2, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          plan.title,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            decoration: done
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                            decorationColor: context.palette.muted,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 7,
                          runSpacing: 3,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.schedule_rounded,
                                  size: 15,
                                  color: context.palette.muted,
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    _time(context, plan.minutes),
                                    style: context._meta.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (plan.notifyBefore case final lead?
                                when hasAppleServices)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.notifications_active_outlined,
                                    size: 14,
                                    color: done
                                        ? context.palette.muted
                                        : context.palette.mint,
                                  ),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      _leadLabel(Strings.of(context), lead),
                                      style: context._meta.copyWith(
                                        color: done
                                            ? context.palette.muted
                                            : context.palette.mint,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            if (plan.repeating)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.repeat_rounded,
                                    size: 14,
                                    color: color,
                                  ),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      _repeat(context, plan),
                                      style: context._meta.copyWith(
                                        color: color,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Tooltip(
                    message: label,
                    child: SizedBox.square(
                      dimension: 40,
                      child: Icon(
                        areaIcon(area?.id ?? '', icon: area?.icon ?? ''),
                        size: 19,
                        color: areaColor(area?.id ?? '', context.palette),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.only(end: 6),
          child: IconButton(
            key: ValueKey('task-notes-${item.id}'),
            tooltip: '${s.notesForTask} · ${plan.title} · $count',
            onPressed: onNotes,
            style: IconButton.styleFrom(
              minimumSize: const Size.square(48),
              padding: EdgeInsets.zero,
            ),
            icon: ExcludeSemantics(
              child: SizedBox.square(
                dimension: 44,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Icon(
                      Icons.note_alt_outlined,
                      size: 21,
                      color: context.palette.accent,
                    ),
                    if (noteCount > 0)
                      PositionedDirectional(
                        top: 0,
                        end: 0,
                        child: Badge(
                          backgroundColor: context.palette.accent,
                          textColor: context.palette.onAccent,
                          label: ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: 24,
                              maxHeight: 16,
                            ),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                noteCount > 99 ? '${decimal(99)}+' : count,
                                key: ValueKey('task-notes-count-${item.id}'),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _NextRepeat extends StatelessWidget {
  const _NextRepeat({required this.item, required this.onTap});
  final PlanOccurrence item;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final date =
        (item.date.year == DateTime.now().year
                ? DateFormat.MMMEd(s.localeName)
                : DateFormat.yMMMEd(s.localeName))
            .format(item.date);
    return Material(
      color: Color.alphaBlend(
        context.palette.mint.withValues(alpha: .08),
        context.palette.surface,
      ),
      shape: RoundedRectangleBorder(
        side: BorderSide(color: context.palette.mint.withValues(alpha: .3)),
        borderRadius: BorderRadius.circular(context.palette.radius),
      ),
      child: InkWell(
        key: const ValueKey('plan-next-repeat'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(context.palette.radius),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Row(
            children: [
              Icon(Icons.repeat_rounded, color: context.palette.mint),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${s.planNext} · ${_time(context, item.plan.minutes)}',
                      style: context._title.copyWith(
                        fontSize: 15,
                        color: context.palette.mint,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '$date · ${item.plan.title}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context._meta.copyWith(fontSize: 14),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: context.palette.mint),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyDay extends StatelessWidget {
  const _EmptyDay({required this.onAdd});
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    return JournalCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Image.asset(
            context.palette.image,
            fit: BoxFit.cover,
            width: double.infinity,
            height: 148,
            excludeFromSemantics: true,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  s.planEmpty,
                  textAlign: TextAlign.center,
                  style: context._title,
                ),
                const SizedBox(height: 18),
                _AddTask(onAdd: onAdd),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AddTask extends StatelessWidget {
  const _AddTask({required this.onAdd});
  final VoidCallback onAdd;
  @override
  Widget build(BuildContext context) => FilledButton.icon(
    key: const ValueKey('plan-add-bottom'),
    onPressed: onAdd,
    icon: const Icon(Icons.add_rounded),
    style: FilledButton.styleFrom(
      minimumSize: const Size.fromHeight(51),
      foregroundColor: context.palette.accent,
      backgroundColor: context.palette.softAccent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(context.palette.radius),
      ),
    ),
    label: Text(
      Strings.of(context).planAdd,
      style: context._title.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w800,
        color: context.palette.accent,
      ),
    ),
  );
}
