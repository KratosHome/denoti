part of 'plans_page.dart';

Future<void> _openAlarmEditor(
  BuildContext context,
  JournalStore store,
  VoidCallback onChanged, {
  AlarmItem? item,
}) async {
  FocusScope.of(context).unfocus();
  final action = await Navigator.push<_Action>(
    context,
    MaterialPageRoute(
      builder: (_) => _AlarmEditor(store: store, initial: item),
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
  const _AlarmEditor({required this.store, required this.initial});
  final JournalStore store;
  final AlarmItem? initial;

  @override
  State<_AlarmEditor> createState() => _AlarmEditorState();
}

class _AlarmEditorState extends State<_AlarmEditor>
    with _ReminderClock<_AlarmEditor> {
  AlarmDraft? get _initial => widget.initial?.draft;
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
  late bool _explicitStart = _initial != null;
  bool _blank = false;

  @override
  void dispose() {
    unawaited(stopAlarmPreview());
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
      builder: (dialog) => AlertDialog(
        scrollable: true,
        backgroundColor: _card,
        title: Text(label, style: _title.copyWith(fontSize: 20)),
        content: Text(
          '${item.draft.title}\n$hint',
          style: _meta.copyWith(fontSize: 16, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(s.cancel),
          ),
          TextButton(
            key: const ValueKey('alarm-confirm-delete'),
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(label, style: const TextStyle(color: _danger)),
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
    final s = Strings.of(context);
    final today = DateUtils.dateOnly(DateTime.now());
    final date = await showDatePicker(
      context: context,
      initialDate: _start,
      firstDate: _start.isBefore(today) ? _start : today,
      lastDate: _latest,
      helpText: s.startDate,
      cancelText: s.cancel,
      confirmText: s.done,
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
        builder: (_) =>
            _RepeatEditor(start: _start, initial: _rule, times: [_minutes]),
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
    unawaited(stopAlarmPreview());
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
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(17),
      borderSide: const BorderSide(color: _line),
    );
    return _RepeatPage(
      title: fallback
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
        _AlarmTime(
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
        TextField(
          key: const ValueKey('alarm-title'),
          controller: _titleController,
          focusNode: _focus,
          maxLength: AlarmDraft.maxTitleLength,
          minLines: 1,
          maxLines: 3,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          style: _title.copyWith(fontSize: 16, fontWeight: FontWeight.w600),
          onChanged: (value) {
            if (_blank && value.trim().isNotEmpty) {
              setState(() => _blank = false);
            }
          },
          decoration: InputDecoration(
            labelText: fallback ? s.reminderText : s.alarmName,
            labelStyle: _meta.copyWith(fontSize: 15),
            errorText: _blank ? s.emptyName : null,
            counterText: '',
            filled: true,
            fillColor: _card,
            border: border,
            enabledBorder: border,
            prefixIcon: const Icon(
              Icons.edit_outlined,
              color: _lavender,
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
              color: const Color(0xff9dc0ff),
              onTap: _chooseDate,
            ),
          ],
        ),
        const SizedBox(height: 16),
        _RepeatGroup(
          children: [
            _ReminderLine(
              id: 'alarm-sound',
              label: s.alertSound,
              value: _sound == null ? '${s.soundInherit} · $label' : label,
              icon: Icons.music_note_outlined,
              onTap: _chooseSound,
              trailing: IconButton(
                key: const ValueKey('alarm-test'),
                tooltip: s.alarmTest,
                icon: const Icon(
                  Icons.play_circle_outline_rounded,
                  color: _lavender,
                  size: 26,
                ),
                onPressed: () => previewAlarmSound(context, sound),
              ),
            ),
            SwitchListTile.adaptive(
              key: const ValueKey('alarm-snooze'),
              secondary: const Icon(Icons.timer_outlined, color: _mint),
              contentPadding: const EdgeInsetsDirectional.fromSTEB(
                20,
                4,
                12,
                4,
              ),
              title: Text(s.alarmSnooze, style: _title.copyWith(fontSize: 15)),
              activeTrackColor: _mint,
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
            style: TextButton.styleFrom(foregroundColor: _danger),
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

class _AlarmTime extends StatefulWidget {
  const _AlarmTime({
    required this.initial,
    required this.label,
    required this.onChanged,
  });
  final int initial;
  final String label;
  final ValueChanged<int> onChanged;

  @override
  State<_AlarmTime> createState() => _AlarmTimeState();
}

class _AlarmTimeState extends State<_AlarmTime> {
  static const _hourBase = 24 * 1000, _minuteBase = 60 * 1000;
  late final _hour = FixedExtentScrollController(
    initialItem: _hourBase + widget.initial ~/ 60,
  );
  late final _minute = FixedExtentScrollController(
    initialItem: _minuteBase + widget.initial % 60,
  );

  @override
  void dispose() {
    _hour.dispose();
    _minute.dispose();
    super.dispose();
  }

  Future<void> _enterTime() async {
    FocusScope.of(context).unfocus();
    final s = Strings.of(context);
    final value = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: _hour.selectedItem % 24,
        minute: _minute.selectedItem % 60,
      ),
      initialEntryMode: TimePickerEntryMode.input,
      helpText: widget.label,
      cancelText: s.cancel,
      confirmText: s.done,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (!mounted || value == null) return;
    _hour.jumpToItem(_hourBase + value.hour);
    _minute.jumpToItem(_minuteBase + value.minute);
    widget.onChanged(value.hour * 60 + value.minute);
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    return Material(
      key: const ValueKey('alarm-time'),
      shape: _shape,
      color: _card,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
        child: Column(
          children: [
            Text(widget.label, style: _meta),
            Directionality(
              textDirection: TextDirection.ltr,
              child: SizedBox(
                height: 124,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      height: 54,
                      decoration: BoxDecoration(
                        color: const Color(0xff272c48),
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _wheel(s, true),
                        Text(
                          ':',
                          style: _title.copyWith(
                            color: _lavender,
                            fontSize: 34,
                          ),
                        ),
                        _wheel(s, false),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _wheel(Strings s, bool hour) {
    final number = NumberFormat('00', s.localeName);
    final modulus = hour ? 24 : 60;
    final controller = hour ? _hour : _minute;
    final selected = controller.hasClients
        ? controller.selectedItem
        : controller.initialItem;
    void move(int index) => controller.animateToItem(
      index,
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOut,
    );
    return Flexible(
      child: SizedBox(
        width: 100,
        child: Semantics(
          label: hour ? s.hours : s.minutes,
          value: number.format(selected % modulus),
          increasedValue: number.format((selected + 1) % modulus),
          decreasedValue: number.format((selected - 1) % modulus),
          onIncrease: () => move(selected + 1),
          onDecrease: () => move(selected - 1),
          onTap: _enterTime,
          excludeSemantics: true,
          child: ListWheelScrollView.useDelegate(
            key: ValueKey(hour ? 'alarm-hour' : 'alarm-minute'),
            controller: controller,
            itemExtent: 46,
            physics: const FixedExtentScrollPhysics(),
            onSelectedItemChanged: (_) => widget.onChanged(
              _hour.selectedItem % 24 * 60 + _minute.selectedItem % 60,
            ),
            childDelegate: ListWheelChildBuilderDelegate(
              builder: (context, index) {
                final current = index == selected;
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: current ? _enterTime : () => move(index),
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        number.format(index % modulus),
                        style: _title.copyWith(
                          fontSize: current ? 36 : 18,
                          color: current ? const Color(0xffe2d8ff) : _soft,
                          fontWeight: current
                              ? FontWeight.w800
                              : FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
