part of 'area_card.dart';

InputDecoration _input(BuildContext context, Color color) {
  OutlineInputBorder outline(Color c) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: c),
  );
  return InputDecoration(
    filled: true,
    fillColor: context.palette.field,
    isDense: true,
    hintStyle: TextStyle(color: context.palette.faint),
    enabledBorder: outline(context.palette.border),
    focusedBorder: outline(color),
    border: outline(context.palette.border),
  );
}

const _noteLimit = 2000;

// Older entries may be longer. Selecting, copying or deleting a single
// character in those notes must never truncate the rest of the text.
class AreaNoteLimit extends TextInputFormatter {
  const AreaNoteLimit();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final length = newValue.text.characters.length;
    if (length <= _noteLimit) return newValue;
    final previous = oldValue.text.characters.length;
    if (previous >= _noteLimit) return length <= previous ? newValue : oldValue;
    return LengthLimitingTextInputFormatter(
      _noteLimit,
      maxLengthEnforcement: MaxLengthEnforcement.enforced,
    ).formatEditUpdate(oldValue, newValue);
  }
}

class _NoteInput extends StatefulWidget {
  const _NoteInput({
    required this.inputKey,
    required this.label,
    required this.color,
    required this.expanded,
    required this.note,
    required this.onChanged,
  });

  final String inputKey, label, note;
  final Color color;
  final bool expanded;
  final ValueChanged<String> onChanged;

  @override
  State<_NoteInput> createState() => _NoteInputState();
}

class _NoteInputState extends State<_NoteInput> {
  late final _controller = TextEditingController(text: widget.note);

  @override
  void didUpdateWidget(_NoteInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    // An edit made in Notes or received via sync can update an already
    // mounted card. Preserve selection and composition while typing here.
    if (oldWidget.note != widget.note && _controller.text != widget.note) {
      _controller.text = widget.note;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final number = NumberFormat.decimalPattern(s.localeName);
    final count = widget.note.characters.length;
    final color = widget.color;
    final label = widget.label;
    final expanded = widget.expanded;
    final showCounter = expanded || count >= _noteLimit - 100;
    return Semantics(
      label: label,
      child: TextFormField(
        key: ValueKey(widget.inputKey),
        controller: _controller,
        minLines: expanded ? 6 : 3,
        maxLines: expanded ? 15 : 9,
        textAlignVertical: TextAlignVertical.top,
        textCapitalization: TextCapitalization.sentences,
        cursorColor: color,
        inputFormatters: const [AreaNoteLimit()],
        style: TextStyle(
          fontSize: 15,
          color: context.palette.text,
          height: 1.45,
        ),
        onChanged: widget.onChanged,
        decoration: _input(context, color).copyWith(
          hint: ExcludeSemantics(
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: context.palette.faint,
                fontSize: 15,
                height: 1.45,
              ),
            ),
          ),
          floatingLabelBehavior: FloatingLabelBehavior.always,
          prefix: Padding(
            padding: const EdgeInsetsDirectional.only(end: 8),
            child: Icon(Icons.edit_outlined, size: 18, color: color),
          ),
          counterText: showCounter
              ? '${number.format(count)} / ${number.format(_noteLimit)}'
              : null,
          counterStyle: TextStyle(
            color: count >= _noteLimit
                ? context.palette.pink
                : context.palette.muted,
          ),
          contentPadding: const EdgeInsets.all(12),
        ),
      ),
    );
  }
}

class _AnswerInput extends StatelessWidget {
  const _AnswerInput({
    required super.key,
    required this.inputKey,
    required this.field,
    required this.historical,
    required this.answer,
    required this.color,
    required this.onChanged,
  });
  final String inputKey;
  final AreaField field;
  final bool historical;
  final AreaAnswer? answer;
  final Color color;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final title = fieldTitle(s, field);
    final value = answer?.value ?? '';
    final style = _title.copyWith(fontSize: 14, color: context.palette.muted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (historical)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              s.areaPreviousField,
              style: TextStyle(color: context.palette.accent, fontSize: 12),
            ),
          ),
        if (field.kind == AreaFieldKind.number)
          _Measure(
            key: ValueKey(inputKey),
            title: title,
            icon: Icons.straighten_rounded,
            unit: fieldUnit(s, field),
            maximum: field.maximum,
            integer: field.integer,
            valid: answer?.valid ?? true,
            value: value,
            color: color,
            onChanged: onChanged,
          )
        else ...[
          const SizedBox(height: 12),
          Text(title, style: style),
          const SizedBox(height: 6),
          if (field.kind == AreaFieldKind.text)
            Semantics(
              label: title,
              child: TextFormField(
                key: ValueKey(inputKey),
                initialValue: value,
                textCapitalization: TextCapitalization.sentences,
                minLines: 1,
                maxLines: 4,
                cursorColor: color,
                onChanged: onChanged,
                decoration: _input(
                  context,
                  color,
                ).copyWith(hintText: s.areaAnswerHint),
              ),
            )
          else
            Wrap(
              spacing: 8,
              children: [
                for (final (option, label) in [
                  ('yes', s.areaYes),
                  ('no', s.areaNo),
                ])
                  ChoiceChip(
                    key: ValueKey('$inputKey-$option'),
                    label: Text(label),
                    showCheckmark: false,
                    labelStyle: style.copyWith(
                      color: value == option
                          ? context.palette.onAccent
                          : context.palette.muted,
                    ),
                    backgroundColor: context.palette.field,
                    selectedColor: color,
                    side: BorderSide(color: context.palette.border),
                    selected: value == option,
                    onSelected: (selected) => onChanged(selected ? option : ''),
                  ),
              ],
            ),
        ],
      ],
    );
  }
}

String _numericText(String input) => asciiDigits(input).replaceAll('٫', '.');

class _Measure extends StatelessWidget {
  const _Measure({
    required super.key,
    required this.title,
    required this.icon,
    required this.unit,
    required this.maximum,
    required this.integer,
    required this.valid,
    required this.color,
    required this.value,
    required this.onChanged,
  });
  final String title, unit, value;
  final IconData icon;
  final int maximum;
  final bool integer, valid;
  final Color color;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final number = NumberFormat('0', s.localeName);
    final range = '${number.format(0)}–${number.format(maximum)}';
    final largeText = MediaQuery.textScalerOf(context).scale(15) > 18;
    final longUnit = unit.characters.length > 6 || largeText && unit.isNotEmpty;
    final label = Row(
      children: [
        Icon(icon, size: 18, color: context.palette.muted),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            longUnit ? '$title · $unit' : title,
            style: TextStyle(
              color: context.palette.muted,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
    final input = Semantics(
      label: title,
      child: TextFormField(
        initialValue: value,
        keyboardType: TextInputType.numberWithOptions(decimal: !integer),
        textInputAction: TextInputAction.done,
        textAlign: TextAlign.end,
        inputFormatters: [
          if (integer)
            JournalIntegerFormatter()
          else
            TextInputFormatter.withFunction(
              (old, next) =>
                  RegExp(r'^\d*(?:[.,]\d*)?$').hasMatch(_numericText(next.text))
                  ? next
                  : old,
            ),
        ],
        style: TextStyle(
          color: color,
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
        onChanged: (text) => onChanged(_numericText(text)),
        decoration: _input(context, color).copyWith(
          floatingLabelBehavior: FloatingLabelBehavior.always,
          hintText: '—',
          contentPadding: const EdgeInsets.symmetric(
            vertical: 11,
            horizontal: 10,
          ),
          suffixText: unit.isEmpty || longUnit ? null : ' $unit',
          suffixStyle: TextStyle(color: color, fontWeight: FontWeight.w600),
          constraints: const BoxConstraints(minHeight: 44),
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, box) {
              final width = box.maxWidth;
              final stacked = width < 262 || largeText;
              return Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(width: stacked ? width : width - 154, child: label),
                  SizedBox(width: stacked ? width : 146, child: input),
                ],
              );
            },
          ),
          if (!valid)
            Text(
              integer
                  ? '${s.invalidNumber} ($range)'
                  : maximum == AreaEntry.maxMetric
                  ? s.areaDecimalHint
                  : '$title · $range $unit',
              style: TextStyle(color: context.palette.pink),
            ),
        ],
      ),
    );
  }
}
