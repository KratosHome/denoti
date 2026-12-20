part of 'plans_page.dart';

class _RepeatPage extends StatelessWidget {
  const _RepeatPage({
    required this.title,
    required this.action,
    required this.actionKey,
    this.cancelKey,
    required this.onApply,
    required this.children,
  });

  final String title, action, actionKey;
  final String? cancelKey;
  final VoidCallback? onApply;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return _PlanForm(
      header: Padding(
        padding: const EdgeInsets.fromLTRB(9, 8, 16, 12),
        child: Row(
          children: [
            IconButton(
              key: const ValueKey('repeat-back'),
              tooltip: Strings.of(context).back,
              onPressed: () => Navigator.pop(context),
              icon: Icon(
                Icons.arrow_back_ios_new_rounded,
                color: context.palette.accent,
                size: 20,
              ),
            ),
            Expanded(
              child: Text(
                title,
                style: context._title.copyWith(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
      action: Row(
        children: [
          if (cancelKey case final key?) ...[
            Flexible(
              flex: 2,
              child: TextButton(
                key: ValueKey(key),
                style: TextButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  foregroundColor: context.palette.accent,
                ),
                onPressed: () => Navigator.pop(context),
                child: Text(
                  Strings.of(context).cancel,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Expanded(
            flex: 3,
            child: FilledButton(
              key: ValueKey(actionKey),
              onPressed: onApply,
              style: context._planActionStyle,
              child: Text(action, textAlign: TextAlign.center),
            ),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    );
  }
}

class _PlanForm extends StatelessWidget {
  const _PlanForm({
    this.header,
    this.keyboardVisible,
    required this.action,
    required this.child,
  });

  final Widget? header;
  final bool? keyboardVisible;
  final Widget action, child;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      minimum: const EdgeInsets.only(bottom: 8),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: EditorFrame(
            header: header,
            action: action,
            actionPadding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            keyboardVisible: keyboardVisible,
            child: child,
          ),
        ),
      ),
    ),
  );
}

class _RepeatGroup extends StatelessWidget {
  const _RepeatGroup({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Material(
    color: context.palette.surface,
    shape: context._shape,
    clipBehavior: Clip.antiAlias,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int i = 0; i < children.length; i++) ...[
          if (i != 0)
            Divider(
              height: 1,
              indent: 16,
              endIndent: 16,
              color: context.palette.border,
            ),
          children[i],
        ],
      ],
    ),
  );
}

class _RepeatOption extends StatelessWidget {
  const _RepeatOption({
    required this.id,
    required this.label,
    required this.selected,
    required this.onTap,
    this.detail,
    this.icon,
    this.color,
    this.arrow = false,
    this.leadingRadio = false,
  });
  final String id, label;
  final String? detail;
  final IconData? icon;
  final Color? color;
  final bool selected, arrow, leadingRadio;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = this.color ?? context.palette.accent;
    final radio = Icon(
      selected
          ? Icons.radio_button_checked_rounded
          : Icons.radio_button_off_rounded,
      color: selected ? context.palette.accent : context.palette.faint,
      size: 21,
    );
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: InkWell(
        key: ValueKey(id),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            child: Row(
              children: [
                if (icon != null) Icon(icon, size: 20, color: color),
                if (icon == null && (arrow || leadingRadio)) radio,
                if (icon != null || arrow || leadingRadio)
                  const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: context._title.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (detail != null) ...[
                        const SizedBox(height: 5),
                        Text(
                          detail!,
                          style: context._meta.copyWith(
                            fontSize: 15,
                            color: context.palette.accent,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (arrow)
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: context.palette.muted,
                  )
                else if (!leadingRadio)
                  radio,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.id,
    required this.value,
    required this.onChanged,
    this.max = 99,
  });

  final String id;
  final int value, max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final numbers = NumberFormat.decimalPattern(Strings.of(context).localeName);
    Widget button(int delta) {
      final next = value + delta;
      final enabled = next >= 1 && next <= max;
      return IconButton(
        key: ValueKey('$id-${delta > 0 ? 'plus' : 'minus'}'),
        tooltip: enabled ? numbers.format(next) : null,
        icon: Icon(delta > 0 ? Icons.add_rounded : Icons.remove_rounded),
        color: context.palette.accent,
        disabledColor: context.palette.faint,
        onPressed: enabled ? () => onChanged(next) : null,
      );
    }

    return SizedBox(
      width: 152,
      child: Material(
        color: context.palette.raised,
        borderRadius: BorderRadius.circular(14),
        child: Row(
          children: [
            button(-1),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  numbers.format(value),
                  style: context._title.copyWith(fontSize: 20),
                ),
              ),
            ),
            button(1),
          ],
        ),
      ),
    );
  }
}

class _Weekdays extends StatelessWidget {
  const _Weekdays({
    required this.prefix,
    required this.selected,
    required this.onTap,
  });
  final String prefix;
  final Set<int> selected;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final locale = Strings.of(context).localeName;
    final short = DateFormat.E(locale), full = DateFormat.EEEE(locale);
    return Row(
      children: [
        for (int day = 1; day <= 7; day++)
          Expanded(
            child: Semantics(
              key: ValueKey('$prefix-$day'),
              selected: selected.contains(day),
              child: Tooltip(
                message: full.format(_isoWeekday(day)),
                excludeFromSemantics: true,
                child: TextButton(
                  onPressed: () => onTap(day),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(0, 46),
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    shape: const CircleBorder(),
                    side: BorderSide(
                      color: selected.contains(day)
                          ? context.palette.accent
                          : context.palette.border,
                    ),
                    backgroundColor: selected.contains(day)
                        ? context.palette.accent
                        : context.palette.surface,
                    foregroundColor: selected.contains(day)
                        ? context.palette.onAccent
                        : context.palette.muted,
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      short.format(_isoWeekday(day)),
                      semanticsLabel: full.format(_isoWeekday(day)),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _RepeatNote extends StatelessWidget {
  const _RepeatNote(this.message, {this.error = false});
  final String message;
  final bool error;
  @override
  Widget build(BuildContext context) {
    final color = error ? context.palette.danger : context.palette.muted;
    return Semantics(
      liveRegion: error,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, color: color, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: context._meta.copyWith(fontSize: 14, color: color),
            ),
          ),
        ],
      ),
    );
  }
}

class _Segments<T extends Enum> extends StatelessWidget {
  const _Segments({
    this.fontSize = 14,
    required this.prefix,
    required this.options,
    required this.selected,
    required this.onChanged,
  });
  final String prefix;
  final double fontSize;
  final Map<T, String> options;
  final T? selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Material(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: context.palette.border),
      ),
      color: context.palette.surface,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          children: [
            for (final mode in options.keys)
              Expanded(
                child: Semantics(
                  key: ValueKey('$prefix-${mode.name}'),
                  selected: mode == selected,
                  child: TextButton(
                    onPressed: () => onChanged(mode),
                    style: TextButton.styleFrom(
                      minimumSize: const Size(0, 40),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      padding: const EdgeInsets.symmetric(
                        vertical: 6,
                        horizontal: 4,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                      backgroundColor: mode == selected
                          ? context.palette.softAccent
                          : null,
                      foregroundColor: mode == selected
                          ? context.palette.text
                          : context.palette.muted,
                    ),
                    child: Text(
                      options[mode]!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: fontSize,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TimeWheels extends StatefulWidget {
  const _TimeWheels({
    this.prefix = 'alarm',
    this.height = 124,
    required this.initial,
    required this.label,
    required this.onChanged,
  });
  final String prefix;
  final double height;
  final int initial;
  final String label;
  final ValueChanged<int> onChanged;

  @override
  State<_TimeWheels> createState() => _TimeWheelsState();
}

class _TimeWheelsState extends State<_TimeWheels> {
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
      key: ValueKey('${widget.prefix}-time'),
      shape: context._shape,
      color: context.palette.surface,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
        child: Column(
          children: [
            Text(widget.label, style: context._meta),
            Directionality(
              textDirection: TextDirection.ltr,
              child: SizedBox(
                height: widget.height,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      height: 54,
                      decoration: BoxDecoration(
                        color: context.palette.raised,
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _wheel(s, true),
                        Text(
                          ':',
                          style: context._title.copyWith(
                            color: context.palette.accent,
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
            key: ValueKey('${widget.prefix}-${hour ? 'hour' : 'minute'}'),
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
                        style: context._title.copyWith(
                          fontSize: current ? 36 : 18,
                          color: current
                              ? context.palette.accent
                              : context.palette.muted,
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
