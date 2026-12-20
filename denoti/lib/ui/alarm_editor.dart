part of 'plans_page.dart';

Future<void> _openAlarmEditor(
  BuildContext context,
  JournalStore store,
  VoidCallback onChanged, {
  AlarmItem? item,
  bool trial = false,
}) async {
  FocusScope.of(context).unfocus();
  final action = await Navigator.push<_Action>(
    context,
    MaterialPageRoute(
      builder: (_) => _AlarmEditor(store: store, initial: item, trial: trial),
    ),
  );
  if (!context.mounted || action == null) return;
  onChanged();
  unawaited(
    syncAlarms(
      context,
      store,
      ask: action == _Action.edit && item?.paused != true,
      cancelIds: [if (item != null) item.id],
    ),
  );
}

class _AlarmEditor extends StatefulWidget {
  const _AlarmEditor({
    required this.store,
    required this.initial,
    required this.trial,
  });
  final bool trial;
  final JournalStore store;
  final AlarmItem? initial;

  @override
  State<_AlarmEditor> createState() => _AlarmEditorState();
}

class _AlarmEditorState extends State<_AlarmEditor>
    with _ReminderClock<_AlarmEditor> {
  late final AlarmDraft? _initial = widget.trial
      ? _trialDraft(Strings.of(context), DateTime.now())
      : widget.initial?.draft;

  AlarmDraft _trialDraft(Strings s, DateTime now) {
    final soon = now.add(const Duration(minutes: 2));
    return AlarmDraft(
      title: s.alarmTrial,
      start: soon,
      minutes: soon.hour * 60 + soon.minute,
      rule: Recurrence(unit: RepeatUnit.once),
      snooze: false,
    );
  }

  late final _titleController = TextEditingController(
    text: _initial?.title ?? Strings.of(context).alarmWake,
  );
  final _focus = FocusNode();
  late String? _sound = _initial?.sound;
  late bool _snooze = _initial?.snooze ?? true;
  late DateTime _start = _initial?.start ?? DateUtils.dateOnly(DateTime.now());
  late int _minutes = _initial?.minutes ?? 7 * 60;
  late Recurrence _rule =
      _initial?.rule ?? Recurrence(unit: RepeatUnit.week, weekdays: _workdays);
  late bool _explicitStart = widget.initial != null;
  bool _blank = false;
  Future<int?>? _preview;
  Timer? _previewEnd;

  void _stopPreview() {
    if (_preview == null) return;
    _preview = null;
    _previewEnd?.cancel();
    unawaited(stopAlarmPreview());
  }

  Future<void> _togglePreview(String sound) async {
    if (_preview != null) {
      setState(_stopPreview);
      return;
    }
    final request = previewAlarmSound(context, sound);
    setState(() {
      _preview = request;
    });
    final duration = await request;
    if (!mounted || _preview != request) return;
    if (duration == null || duration <= 0) {
      setState(() => _preview = null);
      return;
    }
    _previewEnd = Timer(Duration(milliseconds: duration), () {
      setState(() => _preview = null);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ModalRoute.isCurrentOf(context) == false) _stopPreview();
  }

  @override
  void dispose() {
    _stopPreview();
    _focus.dispose();
    _titleController.dispose();
    super.dispose();
  }

  AlarmDraft? get _draft {
    if (_rule.onOrAfter(_start, _start) == null) return null;
    return AlarmDraft(
      title: _titleController.text,
      minutes: _minutes,
      start: _start,
      rule: _rule,
      sound: _sound,
      snooze: _snooze,
    );
  }

  void _save() {
    final draft = _draft;
    if (draft == null || nextAlarm(draft, DateTime.now()) == null) {
      setState(() {});
      return;
    }
    if (draft.title.isEmpty) {
      setState(() => _blank = true);
      _focus.requestFocus();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _focus.context != null) {
          Scrollable.ensureVisible(_focus.context!, alignment: .25);
        }
      });
      return;
    }
    final saved = _writeReminder(context, () {
      if (widget.initial case final item?) {
        widget.store.updateAlarm(item.id, draft);
      } else {
        widget.store.addAlarm(draft);
      }
    });
    if (saved) Navigator.pop(context, _Action.edit);
  }

  Future<void> _remove(bool fallback) async {
    _focus.unfocus();
    final item = widget.initial!;
    final s = Strings.of(context);
    final label = fallback ? s.deleteReminder : s.alarmDelete;
    final hint = fallback ? s.deleteReminderHint : s.alarmRemoveHint;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        backgroundColor: context.palette.surface,
        title: Text(label, style: context._title.copyWith(fontSize: 20)),
        content: Text(
          '${item.draft.title}\n$hint',
          style: context._meta.copyWith(fontSize: 16, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(s.cancel),
          ),
          TextButton(
            key: const ValueKey('alarm-confirm-delete'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(label, style: TextStyle(color: context.palette.danger)),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    if (_writeReminder(context, () => widget.store.removeAlarm(item.id))) {
      Navigator.pop(context, _Action.remove);
    }
  }

  void _autoStart() {
    if (_explicitStart) return;
    final now = DateTime.now();
    _start = _rule.repeating
        ? DateUtils.dateOnly(now)
        : _nextAlarmDay(now, _minutes);
  }

  Future<void> _chooseDate() async {
    _focus.unfocus();
    final today = DateUtils.dateOnly(DateTime.now());
    final date = await _pickScheduleDate(
      context,
      start: _start,
      until: _rule.until,
      choosingEnd: false,
      earliest: _start.isBefore(today) ? _start : today,
      rule: _rule,
      times: [_minutes],
    );
    if (!mounted || date == null) return;
    setState(() {
      _start = date;
      _explicitStart = true;
    });
  }

  Future<void> _chooseRepeat() async {
    _focus.unfocus();
    final value = await Navigator.push<Recurrence>(
      context,
      MaterialPageRoute(
        builder: (_) => _RepeatEditor(
          kind: _RepeatKind.alarm,
          start: _start,
          initial: _rule,
          times: [_minutes],
        ),
      ),
    );
    if (!mounted || value == null) return;
    setState(() {
      _rule = value;
      _autoStart();
    });
  }

  Future<void> _chooseSound() async {
    _focus.unfocus();
    final value = await chooseSound(
      context,
      widget.store,
      group: 'alarm',
      selected: _sound,
    );
    if (mounted && value != null) {
      setState(() => _sound = value == 'inherit' ? null : value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final fallback = alarmsFor(widget.store).state.value.fallback;
    final draft = _draft;
    final first = draft == null ? null : nextAlarm(draft, DateTime.now());
    final sound = effectiveSound(widget.store, 'alarm', override: _sound);
    final label = soundLabel(s, widget.store, sound);
    final isNew = widget.initial == null;
    final trial = widget.trial;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(17),
      borderSide: BorderSide(color: context.palette.border),
    );
    return _RepeatPage(
      title: trial
          ? s.alarmTrial
          : fallback
          ? isNew
                ? s.newReminder
                : s.editReminder
          : isNew
          ? s.alarmNew
          : s.alarmEdit,
      action: s.save,
      actionKey: 'alarm-save',
      onApply: first == null ? null : _save,
      children: [
        if (trial) ...[
          _RepeatNote(fallback ? s.alarmTrialFallback : s.alarmTrialHint),
          const SizedBox(height: 16),
        ],
        _TimeWheels(
          initial: _minutes,
          label: fallback ? s.planTime : s.alarmSignal,
          onChanged: (value) {
            _focus.unfocus();
            setState(() {
              _minutes = value;
              _autoStart();
            });
          },
        ),
        const SizedBox(height: 16),
        if (!trial) ...[
          TextField(
            key: const ValueKey('alarm-title'),
            controller: _titleController,
            focusNode: _focus,
            maxLength: AlarmDraft.maxTitleLength,
            minLines: 1,
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            style: context._title.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
            onChanged: (value) {
              if (_blank && value.trim().isNotEmpty) {
                setState(() => _blank = false);
              }
            },
            decoration: InputDecoration(
              labelText: fallback ? s.reminderText : s.alarmName,
              labelStyle: context._meta.copyWith(fontSize: 15),
              errorText: _blank ? s.emptyName : null,
              counterText: '',
              filled: true,
              fillColor: context.palette.surface,
              border: border,
              enabledBorder: border,
              prefixIcon: Icon(
                Icons.edit_outlined,
                color: context.palette.accent,
                size: 20,
              ),
              contentPadding: const EdgeInsets.all(16),
            ),
          ),
          const SizedBox(height: 16),
          _RepeatGroup(
            children: [
              _ReminderLine(
                id: 'alarm-repeat',
                label: s.planRepeat,
                value: _ruleName(s, _rule, _start),
                note: _rule.repeating ? _endLabel(s, _rule) : null,
                icon: Icons.repeat_rounded,
                onTap: _chooseRepeat,
              ),
              _ReminderLine(
                id: 'alarm-date',
                label: s.startDate,
                value: DateFormat.yMMMd(s.localeName).format(_start),
                icon: Icons.calendar_today_outlined,
                color: context.palette.blue,
                onTap: _chooseDate,
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
        _RepeatGroup(
          children: [
            _ReminderLine(
              id: 'alarm-sound',
              label: s.alertSound,
              value: _sound == null ? '${s.soundFromGroup} · $label' : label,
              icon: Icons.music_note_outlined,
              onTap: _chooseSound,
              trailing: IconButton(
                key: const ValueKey('alarm-test'),
                tooltip: _preview == null ? s.alarmTest : s.alarmStop,
                icon: Icon(
                  _preview == null
                      ? Icons.play_circle_outline_rounded
                      : Icons.stop_circle_outlined,
                  color: _preview == null
                      ? context.palette.accent
                      : context.palette.mint,
                  size: 26,
                ),
                onPressed: () => _togglePreview(sound),
              ),
            ),
            if (!fallback)
              _ReminderLine(
                label: s.alarmHaptics,
                value: s.alarmHapticsSystem,
                icon: Icons.vibration_rounded,
                color: context.palette.blue,
              ),
            SwitchListTile.adaptive(
              key: const ValueKey('alarm-snooze'),
              secondary: Icon(
                Icons.timer_outlined,
                color: context.palette.mint,
              ),
              contentPadding: const EdgeInsetsDirectional.fromSTEB(
                20,
                4,
                12,
                4,
              ),
              title: Text(
                s.alarmSnooze,
                style: context._title.copyWith(fontSize: 15),
              ),
              activeTrackColor: context.palette.mint,
              value: _snooze,
              onChanged: (value) => setState(() => _snooze = value),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (first == null)
          _RepeatNote(
            draft == null ? s.repeatNoDates : s.alarmPast,
            error: true,
          )
        else
          _RepeatNote(
            widget.initial?.paused == true
                ? s.alarmDisabled
                : '${fallback ? s.nextAlert : s.alarmNext} · ${_alertDate(context, first)}',
          ),
        if (!isNew) ...[
          const SizedBox(height: 12),
          TextButton.icon(
            key: const ValueKey('alarm-delete'),
            icon: const Icon(Icons.delete_outline_rounded),
            style: TextButton.styleFrom(
              foregroundColor: context.palette.danger,
            ),
            onPressed: () => _remove(fallback),
            label: Text(
              fallback ? s.deleteReminder : s.alarmDelete,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ],
    );
  }
}
