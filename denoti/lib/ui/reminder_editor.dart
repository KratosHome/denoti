part of 'plans_page.dart';

Future<void> _newReminder(
  BuildContext context,
  JournalStore store,
  VoidCallback onChanged,
) => _editReminder(context, store, onChanged, null);

Future<void> _editReminder(
  BuildContext context,
  JournalStore store,
  VoidCallback onChanged,
  ReminderItem? item,
) async {
  FocusScope.of(context).unfocus();
  final saved = await withSyncEditor(
    store,
    () => Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => _ReminderEditor(store: store, initial: item),
      ),
    ),
  );
  if (!context.mounted || saved != true) return;
  onChanged();
  await syncAlerts(context, store, ask: item?.paused != true);
}

class _ReminderEditor extends StatefulWidget {
  const _ReminderEditor({required this.store, required this.initial});
  final JournalStore store;
  final ReminderItem? initial;
  @override
  State<_ReminderEditor> createState() => _ReminderEditorState();
}

class _ReminderEditorState extends State<_ReminderEditor>
    with _ReminderClock<_ReminderEditor> {
  ReminderDraft? get _initial => widget.initial?.draft;
  late final _textController = TextEditingController(text: _initial?.title);
  final _focus = FocusNode();
  bool _blank = false;
  late final _areas = _choices();
  late String? _area = _initial?.areaId;
  late String? _sound = _initial?.sound;
  late Recurrence _rule = _initial?.rule ?? Recurrence(unit: RepeatUnit.day);
  late DateTime _start;
  late List<int> _times;

  @override
  void initState() {
    super.initState();
    final now = JournalClock.now();
    final nextHour = DateTime(now.year, now.month, now.day, now.hour + 1);
    _start = _initial?.start ?? DateUtils.dateOnly(nextHour);
    _times = _initial?.times ?? [nextHour.hour * 60];
  }

  List<Area> _choices() {
    final store = widget.store;
    final areas = store
        .listAreas()
        .where((area) => area.visible && area.id != 'cycle')
        .toList();
    final current = _initial?.areaId;
    if (current != null && !areas.any((area) => area.id == current)) {
      areas.addAll(
        store
            .listAreas(includeRemoved: true)
            .where((area) => area.id == current),
      );
    }
    return areas;
  }

  @override
  void dispose() {
    _focus.dispose();
    _textController.dispose();
    super.dispose();
  }

  ReminderDraft get _draft => ReminderDraft(
    title: _textController.text,
    start: _start,
    times: _times,
    rule: _rule,
    areaId: _area,
    sound: _sound,
  );

  DateTime? _firstAlert() {
    if (_rule.onOrAfter(_start, _start) == null) return null;
    return _nextReminder(
      ReminderItem(id: 0, draft: _draft),
      JournalClock.now(),
    );
  }

  void _save() {
    if (_textController.text.trim().isEmpty) {
      setState(() => _blank = true);
      _focus.requestFocus();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _focus.context != null) {
          Scrollable.ensureVisible(_focus.context!, alignment: .25);
        }
      });
      return;
    }
    if (_firstAlert() == null) {
      setState(() {});
      return;
    }
    final item = widget.initial;
    final saved = _writeReminder(context, () {
      if (item == null) {
        widget.store.addReminder(_draft);
      } else {
        widget.store.updateReminder(item.id, _draft);
      }
    });
    if (saved) Navigator.pop(context, true);
  }

  Future<void> _chooseDate() async {
    _focus.unfocus();
    final today = DateUtils.dateOnly(JournalClock.now());
    final date = await _pickScheduleDate(
      context,
      start: _start,
      until: _rule.until,
      choosingEnd: false,
      earliest: _start.isBefore(today) ? _start : today,
      rule: _rule,
      times: _times,
    );
    if (mounted && date != null) setState(() => _start = date);
  }

  Future<void> _chooseTimes() async {
    _focus.unfocus();
    final values = await Navigator.push<List<int>>(
      context,
      MaterialPageRoute(builder: (_) => _ReminderTimes(_times)),
    );
    if (mounted && values != null) setState(() => _times = values);
  }

  Future<void> _chooseRepeat() async {
    _focus.unfocus();
    final value = await Navigator.push<Recurrence>(
      context,
      MaterialPageRoute(
        builder: (_) => _RepeatEditor(
          kind: _RepeatKind.reminder,
          start: _start,
          initial: _rule,
          times: _times,
        ),
      ),
    );
    if (mounted && value != null) setState(() => _rule = value);
  }

  Future<void> _chooseArea() async {
    _focus.unfocus();
    final value = await _pickPlanArea(
      context,
      _areas,
      _area,
      prefix: 'reminder',
    );
    if (mounted && value != null) {
      setState(() => _area = value.isEmpty ? null : value);
    }
  }

  Future<void> _chooseSound() async {
    _focus.unfocus();
    final value = await chooseSound(
      context,
      widget.store,
      group: 'reminder',
      areaId: _area,
      selected: _sound,
    );
    if (!mounted) return;
    setState(() {
      if (value != null) _sound = value == 'inherit' ? null : value;
      if (_sound?.startsWith('custom_') == true &&
          !widget.store.customSounds.containsKey(_sound)) {
        _sound = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final area = _areas.where((a) => a.id == _area).firstOrNull;
    final first = _firstAlert();
    final isNew = widget.initial == null;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(17),
      borderSide: BorderSide(color: context.palette.border),
    );
    return _RepeatPage(
      title: isNew ? s.newReminder : s.editReminder,
      action: isNew ? s.createReminder : s.save,
      actionKey: 'reminder-save',
      onApply: first == null ? null : _save,
      children: [
        Text(s.reminderText, style: context._title),
        const SizedBox(height: 12),
        TextField(
          key: const ValueKey('reminder-title'),
          controller: _textController,
          focusNode: _focus,
          maxLength: ReminderDraft.maxTitleLength,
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
            hintText: s.reminderPlaceholder,
            hintStyle: context._meta.copyWith(fontSize: 15),
            errorText: _blank ? s.emptyName : null,
            counterText: '',
            filled: true,
            fillColor: context.palette.surface,
            border: border,
            enabledBorder: border,
            prefixIcon: Icon(
              Icons.notifications_none_rounded,
              color: context.palette.mint,
            ),
            contentPadding: const EdgeInsets.all(16),
          ),
        ),
        const SizedBox(height: 16),
        _RepeatGroup(
          children: [
            _ReminderLine(
              id: 'reminder-date',
              label: s.startDate,
              value: DateFormat.yMMMd(s.localeName).format(_start),
              icon: Icons.calendar_today_outlined,
              onTap: _chooseDate,
            ),
            _ReminderLine(
              id: 'reminder-times',
              label: s.reminderTimes,
              value: _reminderTimeText(context, _times),
              icon: Icons.schedule_rounded,
              color: context.palette.gold,
              onTap: _chooseTimes,
            ),
          ],
        ),
        const SizedBox(height: 16),
        _ScheduleLink(
          id: 'reminder-repeat',
          label: s.planRepeat,
          icon: Icons.repeat_rounded,
          detail: _ruleName(s, _rule, _start),
          end: _rule.repeating ? _endLabel(s, _rule) : null,
          onTap: _chooseRepeat,
        ),
        if (first == null) ...[
          const SizedBox(height: 12),
          _RepeatNote(
            _rule.onOrAfter(_start, _start) == null
                ? s.repeatNoDates
                : s.noReminderTimes,
            error: true,
          ),
        ],
        const SizedBox(height: 16),
        _RepeatGroup(
          children: [
            _ReminderLine(
              id: 'reminder-area',
              label: s.calendarFilter,
              value: area == null ? s.planNoArea : areaTitle(s, area),
              icon: area == null
                  ? Icons.layers_outlined
                  : areaIcon(area.id, icon: area.icon),
              color: area == null
                  ? context.palette.mint
                  : areaColor(area.id, context.palette),
              onTap: _chooseArea,
            ),
            _ReminderLine(
              id: 'reminder-sound',
              label: s.alertSound,
              value: _reminderSound(s, widget.store, _area, _sound),
              icon: Icons.volume_up_outlined,
              onTap: _chooseSound,
            ),
          ],
        ),
        if (first != null) ...[
          const SizedBox(height: 15),
          _RepeatNote(
            widget.initial?.paused == true
                ? s.paused
                : '${s.nextAlert} · ${_alertDate(context, first)}',
          ),
        ],
      ],
    );
  }
}
