part of 'plans_page.dart';

String _reminderTimeText(BuildContext context, List<int> times) =>
    times.map((minutes) => _time(context, minutes)).join('  ·  ');

String _alertDate(BuildContext context, DateTime date) {
  final s = Strings.of(context);
  final day = DateUtils.isSameDay(date, JournalClock.now())
      ? s.today
      : DateFormat.yMMMd(s.localeName).format(date);
  return '$day · ${TimeOfDay.fromDateTime(date).format(context)}';
}

DateTime? _nextReminder(ReminderItem item, DateTime now) =>
    upcomingReminders(item, now, limit: 1).firstOrNull?.date;

String _reminderSound(
  Strings s,
  JournalStore store,
  String? area,
  String? sound,
) {
  final choice = resolveSound(store, 'reminder', areaId: area, override: sound);
  final source = switch (choice.source) {
    SoundSource.individual => s.soundForReminder,
    SoundSource.area => s.soundFromArea,
    SoundSource.group => s.soundFromGroup,
    SoundSource.system => s.soundInherit,
  };
  return '$source · ${soundLabel(s, store, choice.id)}';
}

void _showReminderDetails(
  BuildContext context,
  JournalStore store,
  ReminderItem item,
  VoidCallback onChanged,
) {
  Navigator.push<void>(
    context,
    MaterialPageRoute(
      builder: (_) => ListenableBuilder(
        listenable: syncUpdates(store),
        builder: (_, _) =>
            _ReminderDetails(id: item.id, store: store, onChanged: onChanged),
      ),
    ),
  );
}

// The next alert and the ended state can change without a database write.
mixin _ReminderClock<T extends StatefulWidget> on State<T> {
  Timer? _timer;
  late final AppLifecycleListener _listener;

  @override
  void initState() {
    super.initState();
    _listener = AppLifecycleListener(onResume: _refresh);
    _tick();
  }

  void _tick() {
    final now = JournalClock.now();
    _timer?.cancel();
    _timer = Timer(
      const Duration(minutes: 1) -
          Duration(seconds: now.second, milliseconds: now.millisecond),
      _refresh,
    );
  }

  void _refresh() {
    if (!mounted) return;
    _tick();
    setState(() {});
  }

  @override
  void dispose() {
    _timer?.cancel();
    _listener.dispose();
    super.dispose();
  }
}

bool _writeReminder(BuildContext context, VoidCallback operation) {
  try {
    operation();
    return true;
  } on Object {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(Strings.of(context).planError)));
    return false;
  }
}

Future<void> _switchReminder(
  BuildContext context,
  JournalStore store,
  ReminderItem item,
  VoidCallback onChanged,
) async {
  if (!_writeReminder(
    context,
    () => store.pauseReminder(item.id, !item.paused),
  )) {
    return;
  }
  onChanged();
  await syncAlerts(context, store, ask: item.paused);
}

class ActiveReminderCount extends StatefulWidget {
  const ActiveReminderCount({super.key, required this.store});
  final JournalStore store;

  @override
  State<ActiveReminderCount> createState() => _ActiveReminderCountState();
}

class _ActiveReminderCountState extends State<ActiveReminderCount>
    with _ReminderClock<ActiveReminderCount> {
  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final now = JournalClock.now();
    final int count;
    try {
      count = widget.store
          .reminders()
          .where((item) => !item.paused && _nextReminder(item, now) != null)
          .length;
    } on Object {
      return Text(s.readError);
    }
    return Text(
      '${s.activeReminders} · ${NumberFormat.decimalPattern(s.localeName).format(count)}',
    );
  }
}

class _ReminderList extends StatefulWidget {
  const _ReminderList({
    required this.store,
    required this.revision,
    required this.onChanged,
    required this.onTask,
  });
  final JournalStore store;
  final int revision;
  final VoidCallback onChanged;
  final ValueChanged<PlanOccurrence> onTask;

  @override
  State<_ReminderList> createState() => _ReminderListState();
}

class _ReminderListState extends State<_ReminderList>
    with _ReminderClock<_ReminderList> {
  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final now = JournalClock.now();
    final store = widget.store;
    final List<({ReminderItem item, DateTime? next, int rank})> rows;
    final List<PlannedAlert> tasks;
    final JournalReminder journal;
    final DateTime? nextJournal;
    final Map<String, Area> areas;
    try {
      areas = {
        for (final a in store.listAreas(includeRemoved: true))
          if (a.id != 'cycle') a.id: a,
      };
      rows =
          store.reminders().map((item) {
            final next = _nextReminder(item, now);
            return (
              item: item,
              next: next,
              rank: next == null
                  ? 2
                  : item.paused
                  ? 1
                  : 0,
            );
          }).toList()..sort((a, b) {
            final group = a.rank.compareTo(b.rank);
            if (group != 0) return group;
            final date = a.next?.compareTo(b.next!) ?? 0;
            return date != 0 ? date : a.item.id.compareTo(b.item.id);
          });
      tasks = upcomingTasks(store, now);
      journal = store.journalReminder;
      nextJournal = upcomingJournalTimes(
        journal,
        now,
        limit: 1,
        todaySaved: journal.skipSaved && store.hasJournalEntry(now),
      ).firstOrNull;
    } on Object {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(s.readError, style: context._meta),
              TextButton(onPressed: widget.onChanged, child: Text(s.retry)),
            ],
          ),
        ),
      );
    }
    final active = rows.where((row) => row.rank == 0).length;
    return ListView(
      primary: false,
      padding: EdgeInsets.fromLTRB(
        20,
        10,
        20,
        JournalTabs.contentInset(context),
      ),
      children: [
        _RepeatGroup(
          children: [
            _ReminderLine(
              id: 'plans-journal',
              icon: Icons.menu_book_rounded,
              label: s.journalPromptTitle,
              value: nextJournal == null
                  ? s.settingsOff
                  : _alertDate(context, nextJournal),
              titleFirst: true,
              note: journal.enabled
                  ? journalPromptSummary(context, journal)
                  : null,
              onTap: () async {
                await showJournalPrompt(context, store);
                if (mounted) widget.onChanged();
              },
            ),
          ],
        ),
        if (nextJournal != null)
          _JournalHorizon(store: store, next: nextJournal),
        const SizedBox(height: 16),
        if (rows.isEmpty && !journal.enabled)
          _RepeatGroup(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 24,
                  horizontal: 20,
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.notifications_none_rounded,
                      color: context.palette.accent,
                      size: 34,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      s.noReminders,
                      textAlign: TextAlign.center,
                      style: context._title,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      s.noRemindersHint,
                      textAlign: TextAlign.center,
                      style: context._meta.copyWith(fontSize: 14),
                    ),
                  ],
                ),
              ),
            ],
          )
        else if (rows.isNotEmpty) ...[
          Row(
            children: [
              Expanded(child: Text(s.activeReminders, style: context._title)),
              Text(
                NumberFormat.decimalPattern(s.localeName).format(active),
                style: context._title.copyWith(color: context.palette.mint),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _RepeatGroup(
            children: [
              for (final row in rows)
                _row(
                  s,
                  row.item,
                  row.next,
                  areas[row.item.draft.areaId]?.icon ?? '',
                ),
            ],
          ),
        ],
        const SizedBox(height: 14),
        FilledButton.icon(
          key: const ValueKey('reminder-add-inline'),
          onPressed: () => _newReminder(context, store, widget.onChanged),
          style: context._planActionStyle,
          icon: const Icon(Icons.add_rounded),
          label: Text(s.addReminder, textAlign: TextAlign.center),
        ),
        if (tasks.isNotEmpty) ...[
          const SizedBox(height: 24),
          Text(s.taskReminders, style: context._title),
          const SizedBox(height: 12),
          _RepeatGroup(
            children: [
              for (final alert in tasks)
                _taskRow(alert, areas[alert.plan!.plan.areaId]),
            ],
          ),
        ],
      ],
    );
  }

  Widget _taskRow(PlannedAlert alert, Area? area) {
    final s = Strings.of(context);
    final occurrence = alert.plan!;
    final task = occurrence.plan;
    final now = JournalClock.now();
    final date = alert.date;
    final dayFormat = date.year == now.year && occurrence.date.year == now.year
        ? DateFormat.MMMd(s.localeName)
        : DateFormat.yMMMd(s.localeName);
    final day = DateUtils.isSameDay(now, date)
        ? s.today
        : dayFormat.format(date);
    final at = TimeOfDay.fromDateTime(date).format(context);
    final lead = task.notifyBefore;
    return _ReminderLine(
      id: 'reminder-task-${occurrence.id}',
      icon: area == null
          ? Icons.checklist_rounded
          : areaIcon(area.id, icon: area.icon),
      color: area == null
          ? context.palette.accent
          : areaColor(area.id, context.palette),
      label: task.title,
      value: '$day · $at · ${_leadLabel(s, lead)}',
      note: [
        if (area != null) areaTitle(s, area),
        if (!DateUtils.isSameDay(date, occurrence.date))
          dayFormat.format(occurrence.date),
        if (lead != 0) s.scheduleTaskAt(_time(context, task.minutes)),
      ].join(' · '),
      titleFirst: true,
      onTap: () => widget.onTask(occurrence),
    );
  }

  Widget _row(Strings s, ReminderItem item, DateTime? next, String icon) {
    final draft = item.draft;
    final area = draft.areaId;
    final status = next == null
        ? s.ended
        : item.paused
        ? s.paused
        : null;
    return _ReminderLine(
      id: 'reminder-open-${item.id}',
      icon: area == null
          ? Icons.notifications_none_rounded
          : areaIcon(area, icon: icon),
      color: status != null
          ? context.palette.muted
          : area == null
          ? context.palette.mint
          : areaColor(area, context.palette),
      label: draft.title,
      titleFirst: true,
      value: _reminderTimeText(context, draft.times),
      note: [
        ?status,
        _ruleName(s, draft.rule, draft.start),
        if (draft.rule.count != null || draft.rule.until != null)
          _endLabel(s, draft.rule),
        if (!draft.rule.repeating)
          DateFormat.yMMMd(s.localeName).format(draft.start),
      ].join(' · '),
      onTap: () =>
          _showReminderDetails(context, widget.store, item, widget.onChanged),
      trailing: next == null
          ? null
          : _ReminderSwitch(
              id: 'reminder-toggle-${item.id}',
              item: item,
              onToggle: () => _switchReminder(
                context,
                widget.store,
                item,
                widget.onChanged,
              ),
            ),
    );
  }
}

class _ReminderSwitch extends StatelessWidget {
  const _ReminderSwitch({
    required this.id,
    required this.item,
    required this.onToggle,
  });
  final String id;
  final ReminderItem item;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    return Semantics(
      label:
          '${item.paused ? s.resumeReminder : s.pauseReminder} · ${item.draft.title}',
      child: Switch.adaptive(
        key: ValueKey(id),
        value: !item.paused,
        onChanged: (_) => onToggle(),
        activeTrackColor: context.palette.mint,
      ),
    );
  }
}

class _ReminderDetails extends StatefulWidget {
  const _ReminderDetails({
    required this.id,
    required this.store,
    required this.onChanged,
  });
  final int id;
  final JournalStore store;
  final VoidCallback onChanged;
  @override
  State<_ReminderDetails> createState() => _ReminderDetailsState();
}

class _ReminderDetailsState extends State<_ReminderDetails>
    with _ReminderClock<_ReminderDetails> {
  ReminderItem? get _current => widget.store.reminderById(widget.id);

  void _changed() {
    widget.onChanged();
    if (mounted) setState(() {});
  }

  void _edit() {
    // A change can land before the batched screen refresh.
    final current = _current;
    if (current == null) return _changed();
    _editReminder(context, widget.store, _changed, current);
  }

  Future<void> _remove() async {
    final item = _current;
    if (item == null) return _changed();
    final s = Strings.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        backgroundColor: context.palette.surface,
        title: Text(
          s.deleteReminder,
          style: context._title.copyWith(fontSize: 20),
        ),
        content: Text(
          '${item.draft.title}\n${s.deleteReminderHint}',
          style: context._meta.copyWith(fontSize: 16, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(s.cancel),
          ),
          TextButton(
            key: const ValueKey('reminder-confirm-delete'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              s.deleteReminder,
              style: TextStyle(color: context.palette.danger),
            ),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    if (_current == null) return _changed();
    if (!_writeReminder(
      context,
      () => widget.store.removeReminder(widget.id),
    )) {
      return;
    }
    widget.onChanged();
    Navigator.pop(context);
    await syncAlerts(context, widget.store, ask: false);
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final item = _current;
    if (item == null) {
      // Leave any confirmation dialog above this page alone.
      if (ModalRoute.isCurrentOf(context) == true) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && ModalRoute.of(context)?.isCurrent == true) {
            Navigator.pop(context);
          }
        });
      }
      return Scaffold(body: Center(child: Text(s.syncRemoved)));
    }
    final draft = item.draft;
    final next = _nextReminder(item, JournalClock.now());
    final area = widget.store
        .listAreas(includeRemoved: true)
        .where((a) => a.id == draft.areaId)
        .firstOrNull;
    final status = next == null
        ? s.ended
        : item.paused
        ? s.paused
        : s.active;
    return _RepeatPage(
      title: s.reminderLabel,
      action: s.editReminder,
      actionKey: 'reminder-edit',
      onApply: _edit,
      children: [
        Material(
          color: context.palette.softAccent,
          shape: context._shape.copyWith(
            side: BorderSide(
              color: context.palette.accent.withValues(alpha: .40),
            ),
          ),
          child: Column(
            children: [
              _ReminderLine(
                icon: area == null
                    ? Icons.notifications_none_rounded
                    : areaIcon(area.id, icon: area.icon),
                color: area == null
                    ? context.palette.mint
                    : areaColor(area.id, context.palette),
                label: draft.title,
                titleFirst: true,
                value: area == null ? s.planNoArea : areaTitle(s, area),
              ),
              Divider(
                color: context.palette.border,
                height: 1,
                indent: 16,
                endIndent: 16,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 9,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        status,
                        style: context._title.copyWith(
                          color: context.palette.accent,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    if (next != null)
                      _ReminderSwitch(
                        id: 'reminder-details-toggle',
                        item: item,
                        onToggle: () => _switchReminder(
                          context,
                          widget.store,
                          item,
                          _changed,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Text(s.repeatSchedule, style: context._title.copyWith(fontSize: 19)),
        const SizedBox(height: 14),
        _RepeatGroup(
          children: [
            _ReminderLine(
              label: s.reminderTimes,
              value: _reminderTimeText(context, draft.times),
              icon: Icons.schedule_rounded,
            ),
            _ReminderLine(
              label: s.planRepeat,
              value: _ruleName(s, draft.rule, draft.start),
              icon: Icons.repeat_rounded,
              color: context.palette.blue,
            ),
            _ReminderLine(
              label: s.startDate,
              value: DateFormat.yMMMd(s.localeName).format(draft.start),
              icon: Icons.calendar_today_outlined,
              color: context.palette.mint,
            ),
            if (draft.rule.repeating)
              _ReminderLine(
                label: s.repeatEnd,
                value: _endLabel(s, draft.rule),
                icon: Icons.event_available_outlined,
                color: context.palette.gold,
              ),
            _ReminderLine(
              label: s.alertSound,
              value: _reminderSound(s, widget.store, area?.id, draft.sound),
              icon: Icons.volume_up_outlined,
            ),
          ],
        ),
        if (next != null && !item.paused) ...[
          const SizedBox(height: 16),
          _RepeatSummary(label: s.nextAlert, value: _alertDate(context, next)),
        ],
        const SizedBox(height: 12),
        TextButton.icon(
          key: const ValueKey('reminder-delete'),
          icon: const Icon(Icons.delete_outline_rounded),
          style: TextButton.styleFrom(foregroundColor: context.palette.danger),
          onPressed: _remove,
          label: Text(s.deleteReminder, textAlign: TextAlign.center),
        ),
      ],
    );
  }
}

class _ReminderLine extends StatelessWidget {
  const _ReminderLine({
    required this.icon,
    required this.label,
    required this.value,
    this.color,
    this.titleFirst = false,
    this.note,
    this.id,
    this.onTap,
    this.trailing,
  });
  final String? id, note;
  final String label, value;
  final IconData icon;
  final Color? color;
  final bool titleFirst;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final color = this.color ?? context.palette.accent;
    final content = Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        14,
        13,
        trailing == null ? 14 : 4,
        13,
      ),
      child: Row(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: color.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(11),
            ),
            child: SizedBox.square(
              dimension: 36,
              child: Icon(icon, color: color, size: 20),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: titleFirst
                      ? context._title.copyWith(fontSize: 16)
                      : context._meta,
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: titleFirst
                      ? context._meta.copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: color,
                        )
                      : context._title.copyWith(fontSize: 15),
                ),
                if (note case final detail? when detail.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  Text(detail, style: context._meta),
                ],
              ],
            ),
          ),
          if (onTap != null && trailing == null)
            Icon(
              Icons.chevron_right_rounded,
              color: context.palette.muted,
              size: 20,
            ),
        ],
      ),
    );
    if (onTap == null) return content;
    final link = InkWell(key: ValueKey(id!), onTap: onTap, child: content);
    if (trailing == null) return link;
    return Row(
      children: [
        Expanded(child: link),
        trailing!,
        const SizedBox(width: 8),
      ],
    );
  }
}
