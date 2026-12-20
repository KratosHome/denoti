part of 'counter_history.dart';

class _CounterEditor extends StatefulWidget {
  const _CounterEditor({
    required this.day,
    required this.emoji,
    required this.initial,
    required this.hasDraft,
    required this.onSave,
  });

  final DateTime day;
  final String emoji;
  final int initial;
  final bool hasDraft;
  final ValueChanged<int> onSave;

  @override
  State<_CounterEditor> createState() => _CounterEditorState();
}

class _CounterEditorState extends State<_CounterEditor> {
  late int? _value = widget.initial;
  final _controller = TextEditingController();
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _controller.text = widget.initial.toString();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _step(int delta) {
    final value = (_value ?? 0) + delta;
    _controller.text = NumberFormat(
      '0',
      Strings.of(context).localeName,
    ).format(value);
    setState(() => _value = value);
  }

  void _save() {
    final value = _value;
    if (value == null) return;
    try {
      widget.onSave(value);
    } on Object {
      setState(() => _failed = true);
      return;
    }
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    return SafeArea(
      top: false,
      minimum: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    s.editCounter,
                    style: _title.copyWith(fontSize: 21),
                  ),
                ),
                IconButton(
                  tooltip: s.close,
                  icon: Icon(Icons.close_rounded, color: context.palette.muted),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            Text(
              '${widget.emoji}  ${DateFormat.yMMMMd(s.localeName).format(widget.day)}',
              style: _title,
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 14,
              children: [
                IconButton.filledTonal(
                  key: const ValueKey('private-counter-minus'),
                  tooltip: s.counterDown,
                  onPressed: (_value ?? 0) > 0 ? () => _step(-1) : null,
                  icon: const Icon(Icons.remove_rounded),
                ),
                Flexible(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 110),
                    child: TextField(
                      key: const ValueKey('private-counter-value'),
                      controller: _controller,
                      keyboardType: TextInputType.number,
                      style: _title.copyWith(
                        color: context.palette.pink,
                        fontSize: 22,
                      ),
                      textAlign: TextAlign.center,
                      textInputAction: TextInputAction.done,
                      maxLength: 3,
                      inputFormatters: [JournalIntegerFormatter()],
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: context.palette.surface,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        counterText: '',
                        hintText: '0–999',
                        isDense: true,
                      ),
                      onTap: () => _controller.selection = TextSelection(
                        baseOffset: 0,
                        extentOffset: _controller.text.length,
                      ),
                      onChanged: (v) =>
                          setState(() => _value = int.tryParse(asciiDigits(v))),
                    ),
                  ),
                ),
                IconButton.filledTonal(
                  key: const ValueKey('private-counter-plus'),
                  tooltip: s.counterUp,
                  onPressed: (_value ?? 0) < 999 ? () => _step(1) : null,
                  icon: const Icon(Icons.add_rounded),
                ),
              ],
            ),
            const SizedBox(height: 18),
            if (widget.hasDraft) ...[
              Text(
                s.privateDraft,
                style: _caption(context).copyWith(color: context.palette.gold),
              ),
              const SizedBox(height: 6),
            ],
            Text(s.privateOnly, style: _caption(context)),
            if (_failed)
              Text(
                s.saveError,
                style: _caption(context).copyWith(color: context.palette.pink),
              ),
            const SizedBox(height: 16),
            FilledButton.icon(
              key: const ValueKey('private-counter-save'),
              onPressed:
                  _value == null ||
                      (_value == widget.initial && !widget.hasDraft)
                  ? null
                  : _save,
              icon: const Icon(Icons.lock_outline_rounded, size: 18),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                foregroundColor: context.palette.onAccent,
                backgroundColor: context.palette.pink,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              label: Text(s.privateSave, textAlign: TextAlign.center),
            ),
          ],
        ),
      ),
    );
  }
}
