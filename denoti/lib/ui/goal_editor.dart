part of 'plans_page.dart';

Future<bool> editWeeklyGoal(
  BuildContext context,
  JournalStore store,
  DateTime Function() readDay, {
  WeeklyGoal? goal,
  String? initialAreaId,
}) async {
  FocusScope.of(context).unfocus();
  // A received schedule may already be saved before the next screen refresh.
  final current = goal == null
      ? null
      : store.weeklyGoals(readDay()).where((g) => g.id == goal.id).firstOrNull;
  if (goal != null && current == null) return false;
  final areas = store
      .listAreas()
      .where((a) => a.visible && a.id != 'cycle')
      .toList();
  if (areas.isEmpty && goal == null) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(Strings.of(context).goalNoAreas)));
    return false;
  }
  final saved = await withSyncEditor(
    store,
    () => Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => _WeeklyGoalEditor(
          store: store,
          readDay: readDay,
          goal: current,
          areas: areas,
          initial:
              current?.area ??
              areas
                  .where((a) => a.id == (initialAreaId ?? 'work'))
                  .firstOrNull ??
              areas.first,
        ),
      ),
    ),
  );
  return saved ?? false;
}

enum _GoalMode { walk, note }

class _WeeklyGoalEditor extends StatefulWidget {
  const _WeeklyGoalEditor({
    required this.store,
    required this.readDay,
    required this.goal,
    required this.areas,
    required this.initial,
  });

  final JournalStore store;
  final DateTime Function() readDay;
  final WeeklyGoal? goal;
  final List<Area> areas;
  final Area initial;

  @override
  State<_WeeklyGoalEditor> createState() => _WeeklyGoalEditorState();
}

class _WeeklyGoalEditorState extends State<_WeeklyGoalEditor> {
  GoalRule? get _original => widget.goal?.rule;
  late Area _area = widget.initial;
  late bool _walk = _original == null
      ? _area.id == 'sport'
      : _original!.minimum > 0;
  late int _minimum = (_original?.minimum ?? 0) > 0 ? _original!.minimum : 20;
  late int _target = _original?.target ?? 3;
  late final _preferences = {...?_original?.preferences};
  late bool _notify = (_original?.weekdays ?? 0) != 0;
  // Monday, Wednesday and Friday are suggested only after opting in.
  late int _weekdays = (_original?.weekdays ?? 0) == 0
      ? 1 | 4 | 16
      : _original!.weekdays;
  late int _minutes = _original?.reminderMinutes ?? 21 * 60;
  late String? _sound = _original?.sound;

  final _focus = FocusNode();
  final _name = TextEditingController();
  bool _manual = false;
  bool _saving = false;

  String _suggestion(Strings s) {
    if (_walk) return s.dayGoalWalk;
    if (_area.id == 'work' && _area.name.isEmpty) return s.dayGoalWork;
    final title = '${s.areaNote} · ${areaTitle(s, _area)}';
    var length = 0;
    return title.characters.takeWhile((c) {
      length += c.runes.length;
      return length <= GoalRule.maxNameLength;
    }).toString();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_manual) return;
    final suggestion = _suggestion(Strings.of(context));
    final original = _original?.name;
    if (_name.text.isEmpty &&
        original != null &&
        original.isNotEmpty &&
        original != suggestion) {
      _manual = true;
      _name.text = original;
    } else if (_name.text != suggestion) {
      _name.text = suggestion;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _select(Area area, {required bool walk}) {
    _focus.unfocus();
    setState(() {
      _area = area;
      _walk = walk;
      if (!_manual) _name.text = _suggestion(Strings.of(context));
    });
  }

  Future<void> _commit({bool end = false}) async {
    if (_saving) return;
    _focus.unfocus();
    final store = widget.store;
    // An editor may have stayed open overnight, across a Monday boundary.
    final day = widget.readDay();
    final weekdays = !end && _notify ? _weekdays : 0;
    try {
      if (end) {
        store.endWeeklyGoal(day, widget.goal!.id);
      } else {
        store.saveWeeklyGoal(
          day,
          GoalRule(
            name: _name.text.trim(),
            areaId: _area.id,
            target: _target,
            minimum: _walk ? _minimum : 0,
            preferences: _walk ? _preferences : const {},
            weekdays: weekdays,
            reminderMinutes: _minutes,
            sound: _sound,
          ),
          id: widget.goal?.id,
        );
      }
    } on Object {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(Strings.of(context).dayGoalError)));
      return;
    }
    if (!hasAppleServices ||
        weekdays == 0 &&
            (_original?.weekdays ?? 0) == 0 &&
            !alertsFor(store).state.value.needed) {
      Navigator.pop(context, true);
      return;
    }
    setState(() => _saving = true);
    await syncAlerts(
      context,
      store,
      ask: weekdays != 0 && alertsFor(store).state.value.status != 'ok',
    );
    if (mounted) Navigator.pop(context, true);
  }

  Future<void> _confirmEnd() async {
    _focus.unfocus();
    final s = Strings.of(context);
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        backgroundColor: context.palette.surface,
        title: Text(s.goalEnd),
        content: Text(s.goalEndHint),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(s.cancel),
          ),
          TextButton(
            key: const ValueKey('day-goal-confirm-remove'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              s.goalEnd,
              style: TextStyle(color: context.palette.pink),
            ),
          ),
        ],
      ),
    );
    if (mounted && yes == true) await _commit(end: true);
  }

  Future<void> _chooseTime() async {
    _focus.unfocus();
    var minutes = _minutes;
    final s = Strings.of(context);
    final picked = await Navigator.push<int>(
      context,
      MaterialPageRoute(
        builder: (_) => StatefulBuilder(
          builder: (context, change) => _RepeatPage(
            title: s.reminderTime,
            action: s.repeatApply,
            actionKey: 'goal-clock-apply',
            onApply: () => Navigator.pop(context, minutes),
            children: [
              _TimeWheels(
                prefix: 'goal-clock',
                initial: minutes,
                label: _time(context, minutes),
                height: 224,
                onChanged: (v) => change(() => minutes = v),
              ),
            ],
          ),
        ),
      ),
    );
    if (mounted && picked != null) setState(() => _minutes = picked);
  }

  Future<void> _chooseSound() async {
    _focus.unfocus();
    final choice = await chooseSound(
      context,
      widget.store,
      group: 'goal',
      selected: _sound,
    );
    if (!mounted) return;
    setState(() {
      if (choice != null) _sound = choice == 'inherit' ? null : choice;
      if (_sound?.startsWith('custom_') == true &&
          !widget.store.customSounds.containsKey(_sound)) {
        _sound = null;
      }
    });
  }

  Widget _choice(
    String id,
    String label,
    bool selected,
    VoidCallback onTap, {
    Color? accent,
    IconData? icon,
    bool compact = false,
  }) {
    accent ??= context.palette.accent;
    return Semantics(
      key: ValueKey(id),
      selected: selected,
      child: TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 2 : 12,
            vertical: 8,
          ),
          minimumSize: const Size(0, 44),
          foregroundColor: selected
              ? context.palette.onAccent
              : context.palette.muted,
          backgroundColor: selected ? accent : context.palette.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          side: BorderSide(color: selected ? accent : context.palette.border),
          textStyle: context._title.copyWith(
            fontSize: 15,
            fontFamily: 'Manrope',
          ),
        ),
        child: icon == null
            ? Text(label, textAlign: TextAlign.center)
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    icon,
                    size: 18,
                    color: selected ? context.palette.onAccent : accent,
                  ),
                  const SizedBox(width: 7),
                  Flexible(child: Text(label)),
                ],
              ),
      ),
    );
  }

  Widget _nameField(Strings s, String? error) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: context.palette.border),
    );
    return TextField(
      key: const ValueKey('day-goal-name'),
      controller: _name,
      focusNode: _focus,
      maxLength: GoalRule.maxNameLength,
      minLines: 1,
      maxLines: 3,
      textCapitalization: TextCapitalization.sentences,
      textInputAction: TextInputAction.done,
      style: context._title.copyWith(fontSize: 16, fontWeight: FontWeight.w600),
      decoration: InputDecoration(
        labelText: s.goalName,
        labelStyle: context._meta.copyWith(fontSize: 16),
        errorText: error,
        counterText: '',
        filled: true,
        fillColor: context.palette.surface,
        border: border,
        enabledBorder: border,
        prefixIcon: Icon(Icons.flag_outlined, color: context.palette.accent),
      ),
      onChanged: (_) => setState(() => _manual = true),
    );
  }

  List<Widget> _walkFields(Strings s, NumberFormat number) {
    final choices = {
      'park': (s.goalPark, Icons.park_outlined, s.goalParkHint),
      'music': (s.goalMusic, Icons.music_note_rounded, s.goalMusicHint),
      'friends': (
        s.goalFriends,
        Icons.people_outline_rounded,
        s.goalFriendsHint,
      ),
    };
    return [
      const SizedBox(height: 16),
      Text(s.dayGoalMinutes, style: context._title),
      const SizedBox(height: 6),
      Wrap(
        spacing: 7,
        runSpacing: 4,
        children: [
          for (final m in DayGoal.thresholds)
            _choice(
              'day-goal-minutes-$m',
              '${number.format(m)} ${s.minutes}',
              _minimum == m,
              () => setState(() => _minimum = m),
            ),
        ],
      ),
      const SizedBox(height: 16),
      Text(s.goalPrefs, style: context._title),
      const SizedBox(height: 6),
      Wrap(
        spacing: 7,
        runSpacing: 4,
        children: [
          for (final choice in choices.entries)
            _choice(
              'goal-pref-${choice.key}',
              choice.value.$1,
              _preferences.contains(choice.key),
              () => setState(() {
                if (!_preferences.add(choice.key)) {
                  _preferences.remove(choice.key);
                }
              }),
              icon: choice.value.$2,
              accent: context.palette.mint,
            ),
        ],
      ),
      const SizedBox(height: 6),
      Text(
        choices[_preferences.lastOrNull]?.$3 ?? s.goalPrefsHint,
        style: context._meta,
      ),
    ];
  }

  Widget _reminders(Strings s) => _RepeatGroup(
    children: [
      SwitchListTile.adaptive(
        key: const ValueKey('goal-reminders'),
        title: Text(s.goalRemindDays, style: context._title),
        value: _notify,
        activeTrackColor: context.palette.accent,
        activeThumbColor: context.palette.onAccent,
        onChanged: (v) {
          _focus.unfocus();
          setState(() => _notify = v);
        },
      ),
      if (_notify) ...[
        Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Weekdays(
                prefix: 'goal-weekday',
                selected: {
                  for (int i = 0; i < 7; i++)
                    if (_weekdays & (1 << i) != 0) i + 1,
                },
                onTap: (day) => setState(() => _weekdays ^= 1 << (day - 1)),
              ),
              const SizedBox(height: 8),
              if (_weekdays == 0)
                _RepeatNote(s.planChooseDays, error: true)
              else
                Text(s.goalRemindHint, style: context._meta),
            ],
          ),
        ),
        _ReminderLine(
          id: 'goal-time',
          icon: Icons.schedule_rounded,
          label: s.reminderTime,
          value: _time(context, _minutes),
          onTap: _chooseTime,
        ),
        _ReminderLine(
          id: 'goal-sound',
          icon: _sound == 'silent'
              ? Icons.volume_off_outlined
              : Icons.music_note_rounded,
          color: context.palette.mint,
          label: s.alertSound,
          value: soundLabel(s, widget.store, _sound),
          onTap: _chooseSound,
        ),
      ],
    ],
  );

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final number = NumberFormat.decimalPattern(s.localeName);
    final isNew = widget.goal == null;
    final visible = widget.areas.any((a) => a.id == _area.id);
    final nameError = switch (_name.text.trim().runes.length) {
      0 => s.emptyName,
      final n when n > GoalRule.maxNameLength =>
        '${number.format(n)} / ${number.format(GoalRule.maxNameLength)}',
      _ => null,
    };
    final valid = visible && nameError == null && (!_notify || _weekdays != 0);
    return PopScope(
      canPop: !_saving,
      child: AbsorbPointer(
        absorbing: _saving,
        child: _RepeatPage(
          title: isNew ? s.goalNew : s.dayGoalEdit,
          action: isNew ? s.goalCreate : s.dayGoalSave,
          actionKey: 'day-goal-save',
          onApply: _saving || !valid ? null : _commit,
          children: [
            const SizedBox(height: 8),
            _nameField(s, nameError),
            const SizedBox(height: 16),
            Text(s.goalArea, style: context._title),
            const SizedBox(height: 6),
            if (!visible) _RepeatNote(s.goalInactive),
            Wrap(
              spacing: 7,
              runSpacing: 4,
              children: [
                for (final a in widget.areas)
                  _choice(
                    'day-goal-${a.id == 'sport' ? 'walk' : a.id}',
                    areaTitle(s, a),
                    _area.id == a.id,
                    () => _select(a, walk: a.id == 'sport'),
                    icon: areaIcon(a.id, icon: a.icon),
                    accent: areaColor(a.id, context.palette),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(s.dayGoalFrequency, style: context._title),
            const SizedBox(height: 6),
            Row(
              children: [
                for (int n = 1; n <= 7; n++) ...[
                  if (n > 1) const SizedBox(width: 5),
                  Expanded(
                    child: _choice(
                      'day-goal-days-$n',
                      number.format(n),
                      _target == n,
                      () => setState(() => _target = n),
                      compact: true,
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),
            Text(s.goalRuleTitle, style: context._title),
            const SizedBox(height: 8),
            if (_area.id == 'sport') ...[
              JournalSegments<_GoalMode>(
                prefix: 'goal-rule',
                options: {_GoalMode.walk: s.walk, _GoalMode.note: s.areaNote},
                selected: _walk ? _GoalMode.walk : _GoalMode.note,
                onChanged: (mode) =>
                    _select(_area, walk: mode == _GoalMode.walk),
              ),
              const SizedBox(height: 8),
            ],
            _RepeatNote(_walk ? s.goalWalkRule : s.goalNoteRule),
            if (_walk) ..._walkFields(s, number),
            if (hasAppleServices) ...[
              const SizedBox(height: 18),
              _reminders(s),
            ],
            if (!isNew) ...[
              const SizedBox(height: 12),
              TextButton(
                key: const ValueKey('day-goal-remove'),
                onPressed: _confirmEnd,
                child: Text(
                  s.goalEnd,
                  style: TextStyle(color: context.palette.pink),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
