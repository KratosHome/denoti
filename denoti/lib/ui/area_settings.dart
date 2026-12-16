import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../data/journal_store.dart';
import '../l10n/generated/strings.dart';
import 'area_style.dart';
import 'tracker_settings.dart';

const _accent = Color(0xffc2b0ff);
const _card = Color(0xff1a2036);
const _line = Color(0xff303854);
const _muted = Color(0xffb7bfd9);
const _caption = TextStyle(color: _muted, fontSize: 14, height: 1.45);

Future<void> manageAreas(
  BuildContext context,
  JournalStore store,
  VoidCallback onChanged,
) => _sheet(context, Strings.of(context).areas, _AreaManager(store, onChanged));

Future<void> editArea(
  BuildContext context,
  JournalStore store,
  VoidCallback onChanged, {
  Area? area,
}) {
  final s = Strings.of(context);
  return _sheet(
    context,
    area == null ? s.addArea : s.editArea,
    _AreaEditor(store, onChanged, area, area == null ? '' : areaTitle(s, area)),
  );
}

Future<void> _sheet(BuildContext context, String title, Widget body) {
  FocusManager.instance.primaryFocus?.unfocus();
  return showModalBottomSheet<void>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 520),
    backgroundColor: const Color(0xff101528),
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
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
                      title,
                      style: const TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton.filledTonal(
                    tooltip: Strings.of(context).close,
                    style: IconButton.styleFrom(
                      backgroundColor: _card,
                      foregroundColor: _muted,
                    ),
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              body,
            ],
          ),
        ),
      ),
    ),
  );
}

ButtonStyle _buttonStyle({bool secondary = false}) => FilledButton.styleFrom(
  backgroundColor: secondary ? const Color(0xff222942) : _accent,
  foregroundColor: secondary ? _accent : const Color(0xff211a3f),
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  minimumSize: const Size.fromHeight(52),
  textStyle: const TextStyle(
    fontFamily: 'Manrope',
    fontWeight: FontWeight.w700,
    fontSize: 16,
  ),
);

class _AreaManager extends StatefulWidget {
  const _AreaManager(this.store, this.onChanged);
  final JournalStore store;
  final VoidCallback onChanged;

  @override
  State<_AreaManager> createState() => _AreaManagerState();
}

class _AreaManagerState extends State<_AreaManager> {
  List<Area>? _areas;
  bool _saveError = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _saveError = false;
    try {
      _areas = widget.store.listAreas();
    } on Object {
      _areas = null;
    }
  }

  void _changed() {
    setState(_load);
    widget.onChanged();
  }

  void _move(String id, int to) {
    try {
      widget.store.moveArea(id, to);
    } on Object {
      setState(() => _saveError = true);
      return;
    }
    _changed();
  }

  Widget _row(Area area, int index, int count) {
    final s = Strings.of(context);
    final title = areaTitle(s, area);
    return Row(
      key: ValueKey(area.id),
      children: [
        Expanded(
          child: InkWell(
            key: ValueKey('manage-${area.id}'),
            onTap: () => editArea(context, widget.store, _changed, area: area),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(14, 14, 4, 14),
              child: Row(
                children: [
                  AreaBadge(area.id),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: area.visible ? Colors.white : _muted,
                          ),
                        ),
                        Text(
                          area.visible ? scaleTitle(s, area.scale) : s.hidden,
                          style: _caption,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        for (final up in [true, false])
          IconButton(
            key: ValueKey('area-${up ? 'up' : 'down'}-${area.id}'),
            tooltip: '${up ? s.moveUp : s.moveDown} · $title',
            onPressed: (up ? index == 0 : index == count - 1)
                ? null
                : () => _move(area.id, index + (up ? -1 : 1)),
            color: _accent,
            icon: Icon(
              up ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
              size: 21,
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final areas = _areas;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (areas == null) ...[
          Text(s.readError),
          TextButton(onPressed: () => setState(_load), child: Text(s.retry)),
        ] else ...[
          Text(s.manageHint, style: _caption),
          const SizedBox(height: 16),
          Material(
            color: _card,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: const BorderSide(color: _line),
            ),
            child: Column(
              children: [
                for (int i = 0; i < areas.length; i++) ...[
                  if (i > 0) const Divider(height: 1, color: _line),
                  _row(areas[i], i, areas.length),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (_saveError) Text(s.saveError, style: _caption),
          FilledButton.icon(
            key: const ValueKey('area-new'),
            style: _buttonStyle(secondary: true),
            onPressed: () => editArea(context, widget.store, _changed),
            icon: const Icon(Icons.add_rounded),
            label: Text(s.addArea),
          ),
          _privateSettings(widget.store, _changed),
        ],
        const SizedBox(height: 12),
        FilledButton(
          key: const ValueKey('area-done'),
          style: _buttonStyle(),
          onPressed: () => Navigator.pop(context),
          child: Text(s.done),
        ),
      ],
    );
  }
}

Widget _privateSettings(JournalStore store, VoidCallback onChanged) => Builder(
  builder: (context) => ListTile(
    key: const ValueKey('area-trackers'),
    contentPadding: EdgeInsets.zero,
    leading: const Icon(
      Icons.visibility_off_outlined,
      color: _accent,
      size: 22,
    ),
    title: Text(Strings.of(context).privateTrackers),
    trailing: const Icon(Icons.chevron_right_rounded),
    onTap: () => showTrackerSettings(context, store, onChanged),
  ),
);

class _AreaEditor extends StatefulWidget {
  const _AreaEditor(this.store, this.onChanged, this.area, this.title);
  final JournalStore store;
  final VoidCallback onChanged;
  final Area? area;
  final String title;

  @override
  State<_AreaEditor> createState() => _AreaEditorState();
}

class _AreaEditorState extends State<_AreaEditor> {
  late final _name = TextEditingController(text: widget.title);
  late final _field = TextEditingController(text: widget.area?.field);
  late final _unit = TextEditingController(text: widget.area?.unit);
  final _nameFocus = FocusNode();
  late bool _visible = widget.area?.visible ?? true;
  late AreaScale _scale = widget.area?.scale ?? AreaScale.faces;
  String? _nameError;
  bool _saveError = false;

  @override
  void dispose() {
    _nameFocus.dispose();
    _name.dispose();
    _field.dispose();
    _unit.dispose();
    super.dispose();
  }

  void _invalidName(String error) {
    setState(() => _nameError = error);
    _nameFocus.requestFocus();
  }

  void _save() {
    final s = Strings.of(context);
    final name = _name.text.trim();
    if (name.isEmpty) {
      _invalidName(s.emptyName);
      return;
    }
    final existing = widget.area;
    final defaultName = existing == null
        ? ''
        : areaTitle(s, existing.copyWith(name: ''));
    final field = _field.text.trim();
    final area = Area(
      id: existing?.id ?? 'extra${DateTime.now().microsecondsSinceEpoch}',
      name: name == defaultName ? '' : name,
      scale: _scale,
      visible: _visible,
      field: field,
      unit: field.isEmpty ? '' : _unit.text.trim(),
    );
    try {
      final duplicate = widget.store.listAreas().any(
        (other) =>
            other.id != area.id &&
            areaTitle(s, other).toLowerCase() == name.toLowerCase(),
      );
      if (duplicate) {
        _invalidName(s.duplicateName);
        return;
      }
      widget.store.putArea(area);
    } on Object {
      setState(() => _saveError = true);
      return;
    }
    widget.onChanged();
    Navigator.pop(context);
  }

  InputDecoration _decoration(String label, {String? hint, String? error}) {
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderSide: BorderSide(color: color),
      borderRadius: BorderRadius.circular(15),
    );
    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: const TextStyle(color: _muted),
      hintStyle: const TextStyle(color: Color(0xff949db9)),
      floatingLabelBehavior: FloatingLabelBehavior.always,
      counterText: '',
      errorText: error,
      errorMaxLines: 3,
      filled: true,
      fillColor: _card,
      border: border(_line),
      enabledBorder: border(_line),
      focusedBorder: border(_accent),
      disabledBorder: border(Colors.transparent),
    );
  }

  Widget _preview(AreaScale scale, Color tint) {
    switch (scale) {
      case AreaScale.faces:
        return Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 3,
          children: [
            for (final value in [1, 3, 5])
              FaceIcon(value, color: tint, size: 20),
          ],
        );
      case AreaScale.points:
        final numbers = NumberFormat.decimalPattern(
          Strings.of(context).localeName,
        );
        return Text(
          [1, 2, 3, 4, 5].map(numbers.format).join(' '),
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: tint,
          ),
        );
      case AreaScale.hearts:
        return Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            Icon(Icons.heart_broken_rounded, size: 22, color: tint),
            Icon(Icons.favorite_rounded, size: 22, color: tint),
          ],
        );
    }
  }

  Widget _option(AreaScale scale) {
    final s = Strings.of(context);
    final active = _scale == scale;
    final tint = active ? _accent : _muted;
    return Expanded(
      child: Semantics(
        selected: active,
        button: true,
        child: Material(
          color: active ? const Color(0xff30294b) : _card,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: active ? _accent : _line),
          ),
          child: InkWell(
            key: ValueKey('area-scale-${scale.name}'),
            onTap: () => setState(() => _scale = scale),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ExcludeSemantics(
                    child: SizedBox(
                      height: 26,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: _preview(scale, tint),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    scaleTitle(s, scale),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: tint, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final unitEnabled = _field.text.trim().isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        TextField(
          key: const ValueKey('area-name'),
          controller: _name,
          focusNode: _nameFocus,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.next,
          maxLength: 24,
          decoration: _decoration(
            s.areaName,
            hint: s.areaExample,
            error: _nameError,
          ),
          onChanged: (_) {
            if (_nameError != null) setState(() => _nameError = null);
          },
        ),
        const SizedBox(height: 20),
        Text(
          s.areaScale,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: AreaScale.values.map(_option).toList(),
          ),
        ),
        const SizedBox(height: 10),
        Text(s.scaleHint, style: _caption),
        if (widget.area?.id == 'love')
          _privateSettings(widget.store, widget.onChanged),
        const SizedBox(height: 24),
        TextField(
          key: const ValueKey('area-field'),
          controller: _field,
          maxLength: 20,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.next,
          decoration: _decoration(s.metricName, hint: s.metricExample),
          onChanged: (v) {
            if (unitEnabled != v.trim().isNotEmpty) setState(() {});
          },
        ),
        const SizedBox(height: 18),
        TextField(
          key: const ValueKey('area-unit'),
          controller: _unit,
          maxLength: 6,
          enabled: unitEnabled,
          decoration: _decoration(s.unit),
        ),
        const SizedBox(height: 12),
        SwitchListTile.adaptive(
          key: const ValueKey('area-visible'),
          contentPadding: EdgeInsets.zero,
          title: Text(s.showInJournal),
          value: _visible,
          onChanged: (value) => setState(() => _visible = value),
        ),
        if (_saveError)
          Text(
            s.saveError,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        const SizedBox(height: 12),
        FilledButton(
          key: const ValueKey('area-save'),
          style: _buttonStyle(),
          onPressed: _save,
          child: Text(s.saveArea, textAlign: TextAlign.center),
        ),
      ],
    );
  }
}
