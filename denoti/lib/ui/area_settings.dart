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

const _danger = Color(0xffff93a7);

Future<void> manageAreas(
  BuildContext context,
  JournalStore store,
  VoidCallback onChanged,
) => _sheet<void>(
  context,
  Strings.of(context).areas,
  _AreaManager(store, onChanged),
  scrolls: true,
);

Future<void> addArea(
  BuildContext context,
  JournalStore store,
  VoidCallback onChanged,
) async {
  final create = await _sheet<bool>(
    context,
    Strings.of(context).addArea,
    _AreaPicker(store, onChanged),
  );
  if (create == true && context.mounted) {
    await editArea(context, store, onChanged);
  }
}

Future<void> editArea(
  BuildContext context,
  JournalStore store,
  VoidCallback onChanged, {
  Area? area,
}) {
  if (area?.id == 'cycle') {
    return showTrackerSettings(context, store, onChanged);
  }
  final s = Strings.of(context);
  return _sheet<void>(
    context,
    area == null ? s.customArea : s.editArea,
    _AreaEditor(store, onChanged, area, area == null ? '' : areaTitle(s, area)),
  );
}

Future<T?> _sheet<T>(
  BuildContext context,
  String title,
  Widget body, {
  bool scrolls = false,
}) {
  FocusManager.instance.primaryFocus?.unfocus();
  return showModalBottomSheet<T>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    showDragHandle: true,
    enableDrag: !scrolls,
    constraints: const BoxConstraints(maxWidth: 520),
    backgroundColor: const Color(0xff101528),
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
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
              Flexible(
                child: scrolls
                    ? body
                    : SingleChildScrollView(
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        child: body,
                      ),
              ),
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

class _AreaPicker extends StatefulWidget {
  const _AreaPicker(this.store, this.onChanged);
  final JournalStore store;
  final VoidCallback onChanged;

  @override
  State<_AreaPicker> createState() => _AreaPickerState();
}

class _AreaPickerState extends State<_AreaPicker> {
  static const _builtIn = ['love', 'cycle', 'sleep', 'work', 'sport'];
  Map<String, Area>? _choices;
  Set<String> _active = {};
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    try {
      _active = widget.store.listAreas().map((a) => a.id).toSet();
      _choices = {
        for (final area in widget.store.listAreas(includeRemoved: true))
          area.id: area,
      };
    } on Object {
      _choices = null;
    }
  }

  void _restore(Area area) {
    try {
      widget.store.restoreArea(area.id);
    } on Object {
      setState(() => _error = true);
      return;
    }
    widget.onChanged();
    Navigator.pop(context);
  }

  Widget _section(String title, List<Area> items) {
    final s = Strings.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(3, 18, 3, 9),
          child: Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
        Material(
          color: _card,
          borderRadius: BorderRadius.circular(18),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (final item in items) ...[
                if (item != items.first)
                  const Divider(height: 1, indent: 58, color: _line),
                _choice(s, item),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _choice(Strings s, Area area) {
    final added = _active.contains(area.id) && area.visible;
    final label = added
        ? s.activeArea
        : _builtIn.contains(area.id)
        ? s.enableArea
        : s.restoreArea;
    final name = areaTitle(s, area);
    final original = _builtIn.contains(area.id)
        ? areaTitle(s, area.copyWith(name: ''))
        : name;
    return ListTile(
      key: ValueKey('template-${area.id}'),
      contentPadding: const EdgeInsetsDirectional.fromSTEB(14, 0, 12, 0),
      leading: AreaBadge(area.id),
      title: Text(
        name == original ? name : '$name · $original',
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: added ? _muted : Colors.white,
        ),
      ),
      subtitle: added
          ? Text(label, style: _caption.copyWith(fontSize: 12))
          : null,
      trailing: Icon(
        added ? Icons.check_rounded : Icons.add_circle_outline_rounded,
        semanticLabel: added ? null : label,
        color: added ? _muted : _accent,
      ),
      enabled: !added,
      onTap: added ? null : () => _restore(area),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final choices = _choices;
    if (choices == null) {
      return Column(
        children: [
          Text(s.readError),
          TextButton(onPressed: () => setState(_load), child: Text(s.retry)),
        ],
      );
    }
    final templates = [for (final id in _builtIn) ?choices[id]];
    final removed = choices.values
        .where((a) => !_builtIn.contains(a.id) && !_active.contains(a.id))
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.icon(
          key: const ValueKey('area-custom'),
          onPressed: () => Navigator.pop(context, true),
          style: _buttonStyle(),
          icon: const Icon(Icons.add_rounded),
          label: Text(s.customArea),
        ),
        if (_error) Text(s.saveError, style: const TextStyle(color: _danger)),
        if (removed.isNotEmpty) _section(s.removedAreas, removed),
        _section(s.areaTemplates, templates),
      ],
    );
  }
}

Future<bool> _confirmRemove(
  BuildContext context,
  JournalStore store,
  Area area,
) async {
  final s = Strings.of(context);
  final settings = store.trackerSettings;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      scrollable: true,
      backgroundColor: _card,
      title: Text('${s.removeArea} · ${areaTitle(s, area)}'),
      content: Text(
        [
          s.removeAreaHint,
          if (area.id == 'cycle' && settings.reminders) s.removeCycleHint,
          if (area.id == 'love' && settings.counter) s.removeLoveHint,
        ].join(' '),
      ),
      actions: [
        TextButton(
          key: const ValueKey('remove-cancel'),
          onPressed: () => Navigator.pop(dialog, false),
          child: Text(s.cancel),
        ),
        FilledButton(
          key: const ValueKey('remove-confirm'),
          onPressed: () => Navigator.pop(dialog, true),
          style: FilledButton.styleFrom(
            backgroundColor: _danger,
            foregroundColor: const Color(0xff3d1020),
          ),
          child: Text(s.removeArea),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return false;
  store.removeArea(area.id);
  if (area.id == 'cycle') refreshTrackReminder(context, store);
  return true;
}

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

  Future<void> _remove(Area area) async {
    try {
      if (await _confirmRemove(context, widget.store, area) && mounted) {
        _changed();
      }
    } on Object {
      if (mounted) setState(() => _saveError = true);
    }
  }

  void _move(int from, int to) {
    if (from == to) return;
    try {
      widget.store.moveArea(_areas![from].id, to);
    } on Object {
      setState(() => _saveError = true);
      return;
    }
    _changed();
  }

  Widget _row(Area area, int index) {
    final s = Strings.of(context);
    final title = areaTitle(s, area);
    final detail = area.id == 'cycle'
        ? s.periodHistory
        : area.visible
        ? scaleTitle(s, area.scale)
        : s.hidden;
    return Padding(
      key: ValueKey(area.id),
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Material(
        color: _card,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: _line),
        ),
        child: Row(
          children: [
            Expanded(
              child: InkWell(
                key: ValueKey('manage-${area.id}'),
                onTap: () =>
                    editArea(context, widget.store, _changed, area: area),
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(12, 13, 2, 13),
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
                              detail,
                              style: _caption.copyWith(fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            IconButton(
              key: ValueKey('area-remove-${area.id}'),
              tooltip: '${s.removeArea} · $title',
              onPressed: () => _remove(area),
              icon: const Icon(
                Icons.delete_outline_rounded,
                size: 21,
                color: _danger,
              ),
            ),
            ReorderableDragStartListener(
              key: ValueKey('area-drag-${area.id}'),
              index: index,
              child: MouseRegion(
                cursor: SystemMouseCursors.grab,
                child: SizedBox.square(
                  dimension: 48,
                  child: Icon(
                    Icons.drag_handle_rounded,
                    color: _muted,
                    semanticLabel: '${s.dragArea} · $title',
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final areas = _areas;
    if (areas == null) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(s.readError),
          TextButton(onPressed: () => setState(_load), child: Text(s.retry)),
        ],
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(
          child: ReorderableListView.builder(
            key: const ValueKey('manage-area-list'),
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            primary: false,
            buildDefaultDragHandles: false,
            header: areas.isEmpty
                ? null
                : Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(s.manageHint, style: _caption),
                  ),
            itemCount: areas.length,
            itemBuilder: (context, index) => _row(areas[index], index),
            onReorderItem: _move,
            proxyDecorator: (child, index, animation) => Material(
              color: Colors.transparent,
              elevation: 8,
              shadowColor: Colors.black54,
              borderRadius: BorderRadius.circular(16),
              child: child,
            ),
            footer: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 14),
                FilledButton.icon(
                  key: const ValueKey('area-new'),
                  style: _buttonStyle(secondary: true),
                  onPressed: () => addArea(context, widget.store, _changed),
                  icon: const Icon(Icons.add_rounded),
                  label: Text(s.addArea),
                ),
                _privateSettings(widget.store, _changed),
              ],
            ),
          ),
        ),
        if (_saveError)
          Text(s.saveError, style: const TextStyle(color: _danger)),
        const SizedBox(height: 10),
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
      final duplicate = widget.store
          .listAreas(includeRemoved: true)
          .any(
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
        if (widget.area case final area?)
          TextButton.icon(
            key: const ValueKey('area-editor-remove'),
            style: TextButton.styleFrom(foregroundColor: _danger),
            onPressed: () async {
              try {
                if (await _confirmRemove(context, widget.store, area) &&
                    context.mounted) {
                  widget.onChanged();
                  Navigator.pop(context);
                }
              } on Object {
                if (mounted) setState(() => _saveError = true);
              }
            },
            icon: const Icon(Icons.delete_outline_rounded, size: 20),
            label: Text(s.removeArea),
          ),
      ],
    );
  }
}
