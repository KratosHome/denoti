part of 'plans_page.dart';

class _ReminderTimes extends StatefulWidget {
  const _ReminderTimes(this.times);
  final List<int> times;

  @override
  State<_ReminderTimes> createState() => _ReminderTimesState();
}

class _ReminderTimesState extends State<_ReminderTimes> {
  late final _times = [...widget.times];
  int _selected = 0;
  int get _current => _times[_selected];

  void _add() {
    final next = const [9 * 60, 18 * 60, 21 * 60].firstWhere(
      (minutes) => minutes > _current && !_times.contains(minutes),
      orElse: () => const [
        9 * 60,
        18 * 60,
        21 * 60,
      ].firstWhere((minutes) => !_times.contains(minutes)),
    );
    setState(() {
      _times.add(next);
      _selected = _times.length - 1;
    });
  }

  void _remove(int index) {
    setState(() {
      _times.removeAt(index);
      if (_selected > index || _selected == _times.length) _selected--;
    });
  }

  void _step(bool hour, int delta) {
    final h = _current ~/ 60;
    final m = _current % 60;
    setState(
      () => _times[_selected] = hour
          ? ((h + delta) % 24) * 60 + m
          : h * 60 + (m + delta) % 60,
    );
  }

  Future<void> _enterTime() async {
    final s = Strings.of(context);
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _current ~/ 60, minute: _current % 60),
      initialEntryMode: TimePickerEntryMode.input,
      helpText: s.reminderTimes,
      cancelText: s.cancel,
      confirmText: s.done,
    );
    if (mounted && time != null) {
      setState(() => _times[_selected] = time.hour * 60 + time.minute);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final valid = _times.toSet().length == _times.length;
    return _RepeatPage(
      title: s.reminderTimes,
      action: s.repeatApply,
      actionKey: 'reminder-times-done',
      onApply: valid ? () => Navigator.pop(context, [..._times]..sort()) : null,
      children: [
        Material(
          color: context.palette.surface,
          shape: context._shape,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _dial(s, true),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 24, 12, 0),
                    child: Text(
                      ':',
                      style: context._title.copyWith(
                        color: context.palette.accent,
                        fontSize: 36,
                      ),
                    ),
                  ),
                  _dial(s, false),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        _RepeatNote(
          valid ? s.reminderTimeHint : s.duplicateTime,
          error: !valid,
        ),
        for (int i = 0; i < _times.length; i++) ...[
          const SizedBox(height: 12),
          _slot(s, i),
        ],
        if (_times.length < 3) ...[
          const SizedBox(height: 14),
          TextButton.icon(
            key: const ValueKey('reminder-time-add'),
            style: TextButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              foregroundColor: context.palette.accent,
              backgroundColor: context.palette.raised,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            icon: const Icon(Icons.add_rounded),
            onPressed: _add,
            label: Text(s.addTime, textAlign: TextAlign.center),
          ),
        ],
      ],
    );
  }

  Widget _dial(Strings s, bool hour) {
    final name = hour ? 'hour' : 'minute';
    final number = NumberFormat('00', s.localeName);
    final value = hour ? _current ~/ 60 : _current % 60;
    final unit = hour ? s.hours : s.minutes;
    Widget arrow(int delta) {
      final up = delta > 0;
      return IconButton(
        key: ValueKey('reminder-$name-${up ? 'up' : 'down'}'),
        onPressed: () => _step(hour, delta),
        tooltip: '${number.format((value + delta) % (hour ? 24 : 60))} $unit',
        color: context.palette.accent,
        icon: Icon(
          up
              ? Icons.keyboard_arrow_up_rounded
              : Icons.keyboard_arrow_down_rounded,
          size: 30,
        ),
      );
    }

    return Flexible(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 116),
        child: Column(
          children: [
            Text(unit, style: context._meta.copyWith(fontSize: 14)),
            arrow(1),
            TextButton(
              key: ValueKey('reminder-$name-input'),
              style: TextButton.styleFrom(
                minimumSize: const Size.fromHeight(76),
                backgroundColor: context.palette.raised,
                foregroundColor: context.palette.text,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(17),
                ),
              ),
              onPressed: _enterTime,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  number.format(value),
                  style: context._title.copyWith(
                    fontSize: 42,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            arrow(-1),
          ],
        ),
      ),
    );
  }

  Widget _slot(Strings s, int index) {
    final selected = index == _selected;
    final value = _time(context, _times[index]);
    return Material(
      color: selected ? context.palette.softAccent : context.palette.surface,
      shape: selected
          ? context._shape.copyWith(
              side: BorderSide(color: context.palette.accent),
            )
          : context._shape,
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              selected: selected,
              inMutuallyExclusiveGroup: true,
              child: InkWell(
                key: ValueKey('reminder-time-$index'),
                onTap: () => setState(() => _selected = index),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(
                        selected
                            ? Icons.check_circle_rounded
                            : Icons.circle_outlined,
                        size: 22,
                        color: selected
                            ? context.palette.accent
                            : context.palette.muted,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          value,
                          style: context._title.copyWith(fontSize: 21),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (_times.length > 1)
            IconButton(
              key: ValueKey('reminder-time-remove-$index'),
              onPressed: () => _remove(index),
              tooltip: '${s.removeTime} · $value',
              color: context.palette.muted,
              icon: const Icon(Icons.delete_outline_rounded, size: 22),
            ),
          const SizedBox(width: 6),
        ],
      ),
    );
  }
}
