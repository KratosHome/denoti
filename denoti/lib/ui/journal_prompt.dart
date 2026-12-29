part of 'plans_page.dart';

String journalPromptSummary(BuildContext context, JournalReminder rule) =>
    rule.enabled
    ? _reminderTimeText(context, rule.times)
    : Strings.of(context).settingsOff;

Future<void> showJournalPrompt(BuildContext context, JournalStore store) =>
    withSyncEditor(
      store,
      () => Navigator.of(context)
          .push<void>(MaterialPageRoute(builder: (_) => _JournalPrompt(store))),
    );

class _JournalPrompt extends StatefulWidget {
  const _JournalPrompt(this.store);
  final JournalStore store;

  @override
  State<_JournalPrompt> createState() => _JournalPromptState();
}

class _JournalPromptState extends State<_JournalPrompt>
    with _ReminderClock<_JournalPrompt> {
  late JournalReminder _rule = widget.store.journalReminder;
  late String _sound = effectiveSound(widget.store, 'journal');
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    unawaited(alertsFor(widget.store).refresh());
  }

  Future<void> _chooseTime() async {
    final result = await Navigator.push<int>(
      context,
      MaterialPageRoute(builder: (_) => _JournalTime(_rule.customMinutes)),
    );
    if (mounted && result != null) {
      setState(
        () => _rule = _rule.copyWith(custom: true, customMinutes: result),
      );
    }
  }

  Future<void> _chooseSound() async {
    final choice = await chooseSound(
      context,
      widget.store,
      group: 'journal',
      groupDefault: true,
      selected: _sound,
    );
    if (mounted && choice != null) setState(() => _sound = choice);
  }

  Future<void> _save() async {
    if (_saving || _rule.weekdays == 0) return;
    if (!_writeReminder(
      context,
      () => widget.store.setJournalReminder(_rule, sound: _sound),
    )) {
      return;
    }
    setState(() => _saving = true);
    final status = alertsFor(widget.store).state.value.status;
    await syncAlerts(
      context,
      widget.store,
      ask: _rule.enabled && status != 'ok',
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final now = JournalClock.now();
    final saved = _rule.skipSaved && widget.store.hasJournalEntry(now);
    final next = upcomingJournalTimes(
      _rule,
      now,
      limit: 1,
      todaySaved: saved,
    ).firstOrNull;
    final duplicate =
        _rule.custom &&
        _rule.copyWith(custom: false).times.contains(_rule.customMinutes);
    return PopScope(
      canPop: !_saving,
      child: AbsorbPointer(
        absorbing: _saving,
        child: _RepeatPage(
          title: s.journalPromptTitle,
          action: s.save,
          actionKey: 'journal-save',
          onApply: _saving || _rule.weekdays == 0 ? null : _save,
          children: [
            Text(s.journalPromptQuestion, style: context._title),
            const SizedBox(height: 5),
            Text(s.journalTimeHint, style: context._meta),
            const SizedBox(height: 12),
            _RepeatGroup(
              children: [
                _slot(
                  'morning',
                  s.journalMorning,
                  Icons.wb_twilight_rounded,
                  context.palette.gold,
                  480,
                  _rule.morning,
                  (v) => _rule.copyWith(morning: v),
                ),
                _slot(
                  'noon',
                  s.journalNoon,
                  Icons.wb_sunny_outlined,
                  context.palette.gold,
                  780,
                  _rule.noon,
                  (v) => _rule.copyWith(noon: v),
                ),
                _slot(
                  'evening',
                  s.journalEvening,
                  Icons.nightlight_outlined,
                  context.palette.accent,
                  1260,
                  _rule.evening,
                  (v) => _rule.copyWith(evening: v),
                ),
                _slot(
                  'custom',
                  s.journalCustomTime,
                  Icons.schedule_rounded,
                  context.palette.mint,
                  _rule.customMinutes,
                  _rule.custom,
                  (v) => _rule.copyWith(custom: v),
                  edit: _chooseTime,
                ),
              ],
            ),
            if (duplicate) ...[
              const SizedBox(height: 10),
              _RepeatNote(s.journalSameTime),
            ],
            const SizedBox(height: 15),
            Text(s.journalWeekdays, style: context._title),
            const SizedBox(height: 8),
            _Weekdays(
              prefix: 'journal-weekday',
              selected: {
                for (int i = 0; i < 7; i++)
                  if (_rule.weekdays & (1 << i) != 0) i + 1,
              },
              onTap: (day) => setState(
                () => _rule = _rule.copyWith(
                  weekdays: _rule.weekdays ^ (1 << (day - 1)),
                ),
              ),
            ),
            if (_rule.weekdays == 0) ...[
              const SizedBox(height: 8),
              _RepeatNote(s.journalChooseDay, error: true),
            ],
            const SizedBox(height: 12),
            _RepeatGroup(
              children: [
                ListTile(
                  key: const ValueKey('journal-sound'),
                  leading: Icon(
                    _sound == 'silent'
                        ? Icons.volume_off_outlined
                        : Icons.music_note_rounded,
                    color: context.palette.accent,
                  ),
                  minLeadingWidth: 22,
                  horizontalTitleGap: 10,
                  title: Text(
                    s.alertSound,
                    style: context._title.copyWith(fontSize: 16),
                  ),
                  subtitle: Text(
                    soundLabel(s, widget.store, _sound),
                    style: context._meta,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Icon(
                    Icons.chevron_right_rounded,
                    color: context.palette.muted,
                  ),
                  onTap: _chooseSound,
                ),
                SwitchListTile.adaptive(
                  key: const ValueKey('journal-skip-saved'),
                  value: _rule.skipSaved,
                  activeTrackColor: context.palette.accent,
                  activeThumbColor: context.palette.onAccent,
                  contentPadding: const EdgeInsetsDirectional.only(
                    start: 16,
                    end: 10,
                  ),
                  title: Text(
                    s.journalSkipSaved,
                    style: context._title.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onChanged: (v) =>
                      setState(() => _rule = _rule.copyWith(skipSaved: v)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (next != null) ...[
              _PromptPreview(when: _alertDate(context, next)),
              _JournalHorizon(store: widget.store, next: next),
              if (saved) ...[
                const SizedBox(height: 8),
                Text(s.journalSavedToday, style: context._meta),
              ],
            ] else if (!_rule.enabled)
              Text(s.journalChooseSlot, style: context._meta),
            const SizedBox(height: 4),
            _permission(s),
          ],
        ),
      ),
    );
  }

  Widget _slot(
    String id,
    String label,
    IconData icon,
    Color color,
    int minutes,
    bool enabled,
    JournalReminder Function(bool) update, {
    VoidCallback? edit,
  }) {
    void change(bool value) => setState(() => _rule = update(value));
    final clock = Text(
      _time(context, minutes),
      style: context._title.copyWith(
        fontSize: 16,
        color: edit != null
            ? context.palette.accent
            : enabled
            ? context.palette.text
            : context.palette.muted,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
    final compact =
        MediaQuery.sizeOf(context).width < 365 ||
        MediaQuery.textScalerOf(context).scale(16) > 19;
    return Row(
      children: [
        Expanded(
          child: InkWell(
            key: ValueKey('journal-$id'),
            onTap: edit ?? () => change(!enabled),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(15, 6, 4, 6),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 36),
                child: Row(
                  children: [
                    Icon(icon, color: color, size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            label,
                            style: context._title.copyWith(fontSize: 16),
                          ),
                          if (compact) clock,
                        ],
                      ),
                    ),
                    if (!compact) ...[const SizedBox(width: 4), clock],
                    if (edit != null)
                      Icon(
                        Icons.chevron_right_rounded,
                        color: context.palette.accent,
                        size: 18,
                      )
                    else if (!compact)
                      const SizedBox(width: 18),
                  ],
                ),
              ),
            ),
          ),
        ),
        Semantics(
          label: label,
          child: Switch.adaptive(
            key: ValueKey('journal-$id-toggle'),
            activeTrackColor: context.palette.accent,
            activeThumbColor: context.palette.onAccent,
            value: enabled,
            onChanged: change,
          ),
        ),
        const SizedBox(width: 10),
      ],
    );
  }

  Widget _permission(Strings s) => ValueListenableBuilder<AlertState>(
    valueListenable: alertsFor(widget.store).state,
    builder: (context, state, _) {
      final ok = state.status == 'ok';
      final message = switch (state.status) {
        'ok' => s.alertEnabled,
        'denied' => s.alertDenied,
        'error' => s.alertFailed,
        _ => s.journalPermissionHint,
      };
      final color = ok ? context.palette.mint : context.palette.gold;
      return InkWell(
        key: const ValueKey('journal-permission'),
        borderRadius: BorderRadius.circular(12),
        onTap: ok ? null : () => enableAlerts(context, widget.store),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 4, vertical: ok ? 6 : 12),
          child: Row(
            children: [
              Icon(
                ok
                    ? Icons.check_circle_outline_rounded
                    : Icons.notifications_outlined,
                color: color,
                size: 19,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  message,
                  style: context._meta.copyWith(color: color),
                ),
              ),
              if (!ok)
                Icon(Icons.chevron_right_rounded, size: 20, color: color),
            ],
          ),
        ),
      );
    },
  );
}

class _JournalHorizon extends StatelessWidget {
  const _JournalHorizon({required this.store, required this.next});
  final JournalStore store;
  final DateTime next;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<DateTime?>(
    valueListenable: alertsFor(store).journalCutoff,
    builder: (context, cutoff, _) => cutoff != null && next.isAfter(cutoff)
        ? Padding(
            padding: const EdgeInsets.only(top: 10),
            child: _RepeatNote(Strings.of(context).alertHorizon),
          )
        : const SizedBox.shrink(),
  );
}

class _PromptPreview extends StatelessWidget {
  const _PromptPreview({required this.when});
  final String when;
  @override
  Widget build(BuildContext context) => Semantics(
    key: const ValueKey('journal-preview'),
    label: Strings.of(context).nextAlert,
    child: Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [context.palette.softAccent, context.palette.surface],
        ),
        border: Border.all(
          color: context.palette.accent.withValues(alpha: .32),
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: Image.asset(
              'assets/icon.png',
              width: 40,
              height: 40,
              cacheWidth: 120,
              excludeFromSemantics: true,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  children: [
                    Text(
                      'Denoti',
                      style: context._title.copyWith(fontSize: 15),
                    ),
                    Text(
                      when,
                      style: context._meta.copyWith(
                        color: context.palette.accent,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  Strings.of(context).journalPromptBody,
                  style: context._meta.copyWith(
                    color: context.palette.text,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _JournalTime extends StatefulWidget {
  const _JournalTime(this.initial);
  final int initial;
  @override
  State<_JournalTime> createState() => _JournalTimeState();
}

class _JournalTimeState extends State<_JournalTime> {
  late int _minutes = widget.initial;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    return _RepeatPage(
      title: s.journalCustomTime,
      action: s.repeatApply,
      actionKey: 'journal-apply',
      onApply: () => Navigator.pop(context, _minutes),
      children: [
        _TimeWheels(
          prefix: 'journal',
          height: 224,
          initial: _minutes,
          label: s.journalChooseTime,
          onChanged: (value) => setState(() => _minutes = value),
        ),
        const SizedBox(height: 18),
        _PromptPreview(when: _time(context, _minutes)),
        const SizedBox(height: 14),
        _RepeatNote(s.journalCustomHint),
      ],
    );
  }
}
