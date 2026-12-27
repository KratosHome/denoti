part of 'plans_page.dart';

String _alarmRule(Strings s, AlarmDraft draft) => [
  _ruleName(s, draft.rule, draft.start),
  if (draft.rule.count != null || draft.rule.until != null)
    _endLabel(s, draft.rule),
].join(' · ');

DateTime _nextAlarmDay(DateTime now, int minutes) {
  // Use the same DST rules as the planner when rearming a finished alarm.
  final daily = AlarmDraft(
    title: '',
    start: now,
    minutes: minutes,
    rule: Recurrence(unit: RepeatUnit.day),
  );
  return DateUtils.dateOnly(nextAlarm(daily, now)!);
}

class _AlarmsList extends StatefulWidget {
  const _AlarmsList({
    required this.store,
    required this.sync,
    required this.peers,
    required this.onAdd,
    required this.onChanged,
  });
  final JournalStore store;
  final JournalSync? sync;
  final Map<String, String> peers;
  final VoidCallback onAdd, onChanged;

  @override
  State<_AlarmsList> createState() => _AlarmsListState();
}

class _AlarmsListState extends State<_AlarmsList>
    with _ReminderClock<_AlarmsList> {
  JournalStore get store => widget.store;

  void _edit(AlarmItem item) => _openAlarmEditor(
    context,
    store,
    widget.onChanged,
    item: item,
    sync: widget.sync,
    peers: widget.peers,
  );

  void _toggle(AlarmItem row, bool enable) {
    final item = store.alarmById(row.id);
    if (item == null) {
      widget.onChanged();
      return;
    }
    final now = DateTime.now();
    final draft = item.draft;
    final expired = enable && nextAlarm(draft, now) == null;
    if (expired && draft.rule.repeating) {
      _edit(item);
      return;
    }
    final saved = _writeReminder(context, () {
      if (expired) {
        store.updateAlarm(
          item.id,
          AlarmDraft(
            title: draft.title,
            start: _nextAlarmDay(now, draft.minutes),
            minutes: draft.minutes,
            rule: draft.rule,
            sound: draft.sound,
            snooze: draft.snooze,
          ),
          paused: false,
        );
      } else {
        store.pauseAlarm(item.id, !enable);
      }
    });
    if (!saved) return;
    widget.onChanged();
    unawaited(syncAlarms(context, store, ask: enable && item.ringOn == null));
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<AlarmState>(
    valueListenable: alarmsFor(store).state,
    builder: (context, state, _) {
      final s = Strings.of(context);
      final now = DateTime.now();
      final List<AlarmItem> alarms;
      try {
        alarms = store.alarms();
      } on Object {
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _RepeatNote(s.readError, error: true),
            TextButton(onPressed: widget.onChanged, child: Text(s.retry)),
          ],
        );
      }

      final next = <int, DateTime?>{};
      final deferred = <int>{};
      AlarmItem? first;
      for (final item in alarms) {
        final normal = nextAlarm(item.draft, now);
        final snooze = item.ringOn == null ? state.snoozed[item.id] : null;
        final waiting = !item.paused && snooze != null && snooze.isAfter(now);
        if (waiting) deferred.add(item.id);
        final date = waiting && (normal == null || snooze.isBefore(normal))
            ? snooze
            : normal;
        next[item.id] = date;
        if (date == null || !store.shouldRingAlarm(item)) continue;
        if (first == null || date.isBefore(next[first.id]!)) first = item;
      }
      final nearest = first;
      final fallback = state.fallback;
      final ready = state.status == 'ok';
      final active = ready && nearest != null;
      final when = active ? next[nearest.id]! : null;
      final snoozed = active && when == state.snoozed[nearest.id];
      return ListView(
        primary: false,
        padding: EdgeInsets.fromLTRB(
          20,
          4,
          20,
          JournalTabs.contentInset(context),
        ),
        children: [
          _AlarmHeader(
            label: snoozed
                ? s.alarmSnoozed
                : fallback
                ? s.nextAlert
                : s.alarmNext,
            date: when,
            caption: alarms.isEmpty
                ? fallback
                      ? s.noReminders
                      : s.alarmEmpty
                : nearest == null
                ? s.alarmNoNext
                : !ready
                ? s.alertOff
                : _alarmRule(s, nearest.draft),
            snoozed: snoozed,
            onTap: active && !snoozed
                ? () => showAlarmPreview(context, store, nearest)
                : null,
          ),
          if (state.soundFallback && ready) ...[
            const SizedBox(height: 12),
            _RepeatNote(s.alarmSoundFallback, error: true),
          ],
          if (alarms.isNotEmpty) ...[
            const SizedBox(height: 21),
            Text(
              fallback ? s.reminders : s.alarms,
              style: context._title.copyWith(fontSize: 19),
            ),
            const SizedBox(height: 12),
            _RepeatGroup(
              children: [
                for (final item in alarms)
                  _row(s, item, next[item.id], state, now),
              ],
            ),
          ],
          if (deferred.isNotEmpty)
            for (final item in alarms.where(
              (item) => deferred.contains(item.id),
            ))
              TextButton.icon(
                key: ValueKey('alarm-cancel-snooze-${item.id}'),
                onPressed: () => controlAlarm(context, store, 'stop', item.id),
                icon: const Icon(Icons.timer_off_outlined),
                label: Text(
                  deferred.length > 1
                      ? '${s.alarmCancelSnooze} · ${item.draft.title}'
                      : s.alarmCancelSnooze,
                  textAlign: TextAlign.center,
                ),
              )
          else if (nearest != null) ...[
            const SizedBox(height: 6),
            TextButton.icon(
              key: const ValueKey('alarm-check'),
              style: TextButton.styleFrom(
                foregroundColor: context.palette.accent,
                minimumSize: const Size.fromHeight(48),
              ),
              onPressed: () => showAlarmPreview(context, store, nearest),
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(s.alarmCheck, textAlign: TextAlign.center),
            ),
          ],
          const SizedBox(height: 14),
          FilledButton.icon(
            key: const ValueKey('alarm-add-inline'),
            onPressed: widget.onAdd,
            style: context._planActionStyle,
            icon: const Icon(Icons.add_rounded),
            label: Text(
              fallback ? s.addReminder : s.alarmAdd,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 6),
          TextButton.icon(
            key: const ValueKey('alarm-trial'),
            style: TextButton.styleFrom(
              foregroundColor: context.palette.accent,
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: () =>
                _openAlarmEditor(context, store, widget.onChanged, trial: true),
            icon: const Icon(Icons.alarm_on_rounded, size: 21),
            label: Text(s.alarmTrialAction, textAlign: TextAlign.center),
          ),
        ],
      );
    },
  );

  Widget _row(
    Strings s,
    AlarmItem item,
    DateTime? next,
    AlarmState state,
    DateTime now,
  ) {
    final draft = item.draft;
    final ringing =
        store.shouldRingAlarm(item) && state.ringing.contains(item.id);
    final snoozed =
        item.ringOn == null && next != null && next == state.snoozed[item.id];
    final ended = next == null && !ringing;
    final enabled = !item.paused && !ended;
    final color = enabled ? context.palette.text : context.palette.muted;
    final status = [
      if (item.ringOn != null || widget.peers.isNotEmpty)
        _alarmDevice(s, widget.peers, item.ringOn),
      if (ringing)
        s.alarmRinging
      else if (ended)
        s.ended
      else if (item.paused)
        s.alarmDisabled
      else if (snoozed)
        s.alarmSnoozed,
      _alarmRule(s, draft),
      if (!ringing && next != null && !item.paused)
        if (snoozed)
          _alertDate(context, next)
        else if (DateUtils.isSameDay(next, now))
          s.today
        else
          DateFormat.MMMEd(s.localeName).format(next),
    ];
    return Row(
      children: [
        Expanded(
          child: InkWell(
            key: ValueKey('alarm-open-${item.id}'),
            onTap: () => _edit(item),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(17, 10, 8, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _time(context, draft.minutes),
                    style: context._title.copyWith(
                      fontSize: 33,
                      fontWeight: FontWeight.w800,
                      color: color,
                    ),
                  ),
                  Text(
                    draft.title,
                    style: context._title.copyWith(fontSize: 15, color: color),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    status.join(' · '),
                    style: context._meta.copyWith(
                      color: enabled
                          ? context.palette.accent
                          : context.palette.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (ended && draft.rule.repeating)
          IconButton(
            tooltip: state.fallback ? s.editReminder : s.alarmEdit,
            onPressed: () => _edit(item),
            icon: Icon(Icons.edit_outlined, color: context.palette.muted),
          )
        else
          Semantics(
            label: '${draft.title} · ${_time(context, draft.minutes)}',
            child: Switch.adaptive(
              key: ValueKey('alarm-toggle-${item.id}'),
              value: enabled,
              activeTrackColor: context.palette.mint,
              onChanged: (value) => _toggle(item, value),
            ),
          ),
        const SizedBox(width: 10),
      ],
    );
  }
}

class _AlarmHeader extends StatelessWidget {
  const _AlarmHeader({
    required this.label,
    required this.caption,
    required this.date,
    required this.snoozed,
    required this.onTap,
  });

  final String label, caption;
  final DateTime? date;
  final bool snoozed;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final when = date;
    return Material(
      shape: context._shape.copyWith(
        side: BorderSide(color: context.palette.accent.withValues(alpha: .40)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(context.palette.image),
            fit: BoxFit.cover,
            matchTextDirection: true,
          ),
        ),
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: AlignmentDirectional.centerStart,
              end: AlignmentDirectional.centerEnd,
              colors: [
                context.palette.background.withValues(alpha: .96),
                context.palette.background.withValues(alpha: .87),
                context.palette.background.withValues(alpha: .35),
              ],
              stops: [0, .65, 1],
            ),
          ),
          child: InkWell(
            key: const ValueKey('alarm-header'),
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: 135),
              alignment: AlignmentDirectional.centerStart,
              padding: const EdgeInsets.all(17),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        snoozed ? Icons.timer_outlined : Icons.nightlight_round,
                        color: context.palette.accent,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          label,
                          style: context._title.copyWith(
                            fontSize: 15,
                            color: context.palette.accent,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (when != null)
                    Text(
                      TimeOfDay.fromDateTime(when).format(context),
                      style: context._title.copyWith(
                        fontSize: 39,
                        fontWeight: FontWeight.w800,
                      ),
                    )
                  else
                    const SizedBox(height: 12),
                  const SizedBox(height: 4),
                  Text(
                    [
                      if (when != null)
                        DateUtils.isSameDay(when, DateTime.now())
                            ? s.today
                            : DateFormat.MMMEd(s.localeName).format(when),
                      caption,
                    ].join(' · '),
                    style: context._title.copyWith(
                      fontSize: when == null ? 18 : 14,
                      fontWeight: FontWeight.w600,
                    ),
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
