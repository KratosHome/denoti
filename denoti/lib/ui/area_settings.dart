import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../data/journal_store.dart';
import '../l10n/generated/strings.dart';
import 'app_theme.dart';
import 'area_card.dart' show JournalCard, RatingRow;
import 'area_fields_editor.dart';
import 'area_style.dart';
import 'editor_frame.dart';
import 'sync_editor.dart';
import 'tracker_settings.dart';

part 'area_preview.dart';

TextStyle _caption(BuildContext context) =>
    TextStyle(color: context.palette.muted, fontSize: 14, height: 1.45);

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

Future<Area?> addArea(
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
    return editArea(context, store, onChanged);
  }
  return null;
}

Future<Area?> editArea(
  BuildContext context,
  JournalStore store,
  VoidCallback onChanged, {
  Area? area,
}) async {
  if (area?.id == 'cycle') {
    await showTrackerSettings(context, store, onChanged);
    return null;
  }
  final s = Strings.of(context);
  return withSyncEditor(
    store,
    () => _sheet<Area>(
      context,
      area == null ? s.customArea : s.editArea,
      _AreaEditor(
        store,
        onChanged,
        area,
        area == null ? '' : areaTitle(s, area),
      ),
    ),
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
    backgroundColor: context.palette.background,
    builder: (context) {
      // The reorderable manager has no inputs. Only its nested editor needs
      // room for the keyboard.
      final keyboard = scrolls ? 0.0 : MediaQuery.viewInsetsOf(context).bottom;
      final header = Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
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
                backgroundColor: context.palette.surface,
                foregroundColor: context.palette.muted,
              ),
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close_rounded, size: 20),
            ),
          ],
        ),
      );
      return Padding(
        padding: EdgeInsets.only(bottom: keyboard),
        child: SafeArea(
          top: false,
          bottom: keyboard == 0,
          child: Padding(
            padding: EdgeInsets.fromLTRB(18, 0, 18, keyboard == 0 ? 16 : 0),
            child: scrolls
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      header,
                      Flexible(child: body),
                    ],
                  )
                : EditorFrame(shrinkWrap: true, header: header, child: body),
          ),
        ),
      );
    },
  );
}

ButtonStyle _buttonStyle(BuildContext context, {bool secondary = false}) =>
    FilledButton.styleFrom(
      backgroundColor: secondary
          ? context.palette.raised
          : context.palette.accent,
      foregroundColor: secondary
          ? context.palette.accent
          : context.palette.onAccent,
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
    syncUpdates(widget.store).addListener(_incoming);
    _load();
  }

  @override
  void dispose() {
    syncUpdates(widget.store).removeListener(_incoming);
    super.dispose();
  }

  void _incoming() => setState(_load);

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
          color: context.palette.surface,
          borderRadius: BorderRadius.circular(context.palette.radius),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (final item in items) ...[
                if (item != items.first)
                  Divider(height: 1, indent: 58, color: context.palette.border),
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
      leading: AreaBadge(area.id, icon: area.icon),
      title: Text(
        name == original ? name : '$name · $original',
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: added ? context.palette.muted : context.palette.text,
        ),
      ),
      subtitle: added
          ? Text(label, style: _caption(context).copyWith(fontSize: 12))
          : null,
      trailing: Icon(
        added ? Icons.check_rounded : Icons.add_circle_outline_rounded,
        semanticLabel: added ? null : label,
        color: added ? context.palette.muted : context.palette.accent,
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
          style: _buttonStyle(context),
          icon: const Icon(Icons.add_rounded),
          label: Text(s.customArea),
        ),
        if (_error)
          Text(s.saveError, style: TextStyle(color: context.palette.danger)),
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
  String? checkTarget() {
    try {
      if (!store.listAreas().contains(area) ||
          area.id == 'cycle' &&
              settings.reminders != store.trackerSettings.reminders ||
          area.id == 'love' &&
              settings.counter != store.trackerSettings.counter) {
        return s.syncStale;
      }
      return null;
    } on Object {
      return s.readError;
    }
  }

  final hint = [
    s.removeAreaHint,
    if (area.id == 'cycle' && settings.reminders) s.removeCycleHint,
    if (area.id == 'love' && settings.counter) s.removeLoveHint,
  ].join(' ');
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialog) => ListenableBuilder(
      listenable: syncUpdates(store),
      builder: (_, _) {
        final issue = checkTarget();
        return AlertDialog(
          scrollable: true,
          backgroundColor: dialog.palette.surface,
          title: Text('${s.removeArea} · ${areaTitle(s, area)}'),
          content: Text(issue ?? hint),
          actions: [
            TextButton(
              key: const ValueKey('remove-cancel'),
              onPressed: () => Navigator.pop(dialog, false),
              child: Text(s.cancel),
            ),
            if (issue == null)
              FilledButton(
                key: const ValueKey('remove-confirm'),
                onPressed: () => Navigator.pop(dialog, true),
                style: FilledButton.styleFrom(
                  backgroundColor: dialog.palette.danger,
                  foregroundColor: dialog.palette.onAccent,
                ),
                child: Text(s.removeArea),
              ),
          ],
        );
      },
    ),
  );
  // The write may precede the next batched UI notification.
  if (confirmed != true || !context.mounted || checkTarget() != null) {
    return false;
  }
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
  Area? _added;
  bool _saveError = false;

  @override
  void initState() {
    super.initState();
    syncUpdates(widget.store).addListener(_incoming);
    _load();
  }

  @override
  void dispose() {
    syncUpdates(widget.store).removeListener(_incoming);
    super.dispose();
  }

  void _incoming() => setState(() {
    _load();
    if (_areas?.contains(_added) != true) _added = null;
  });

  void _load() {
    _saveError = false;
    try {
      _areas = widget.store.listAreas();
    } on Object {
      _areas = null;
    }
  }

  void _changed() {
    _added = null;
    setState(_load);
    widget.onChanged();
  }

  Future<void> _add() async {
    final area = await addArea(context, widget.store, _changed);
    if (mounted && area != null) setState(() => _added = area);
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
    final detail = switch (area.id) {
      'cycle' => s.periodHistory,
      _ when !area.visible => s.hidden,
      _ => [
        scaleTitle(s, area.scale),
        if (area.id == 'sport' || area.id == 'sleep')
          s.duration
        else if (area.allFields.firstOrNull case final first?)
          fieldTitle(s, first),
      ].join(' · '),
    };
    return Padding(
      key: ValueKey(area.id),
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Material(
        color: context.palette.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: context.palette.border),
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
                      AreaBadge(area.id, icon: area.icon),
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
                                color: area.visible
                                    ? context.palette.text
                                    : context.palette.muted,
                              ),
                            ),
                            Text(
                              detail,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: _caption(context).copyWith(fontSize: 13),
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
              icon: Icon(
                Icons.delete_outline_rounded,
                size: 21,
                color: context.palette.danger,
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
                    color: context.palette.muted,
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
                    child: Text(s.manageHint, style: _caption(context)),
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
                  style: _buttonStyle(context, secondary: true),
                  onPressed: _add,
                  icon: const Icon(Icons.add_rounded),
                  label: Text(s.addArea),
                ),
                _privateSettings(widget.store, _changed),
              ],
            ),
          ),
        ),
        if (_saveError)
          Text(s.saveError, style: TextStyle(color: context.palette.danger)),
        if (_added case final added?)
          AreaCreatedNotice(
            area: added,
            onDismiss: () => setState(() => _added = null),
          ),
        const SizedBox(height: 10),
        FilledButton(
          key: const ValueKey('area-done'),
          style: _buttonStyle(context),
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
    leading: Icon(Icons.tune_rounded, color: context.palette.accent, size: 22),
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
  late final _question = TextEditingController(text: widget.area?.question);
  late final _id =
      widget.area?.id ?? 'extra${DateTime.now().microsecondsSinceEpoch}';
  late String _icon = widget.area?.icon ?? '';
  late List<AreaField> _fields = widget.area?.allFields ?? const [];
  final _nameFocus = FocusNode();
  late bool _visible = widget.area?.visible ?? true;
  late AreaScale _scale = widget.area?.scale ?? AreaScale.faces;
  String? _nameError;
  bool _saveError = false;

  @override
  void dispose() {
    _nameFocus.dispose();
    _name.dispose();
    _question.dispose();
    super.dispose();
  }

  void _invalidName(String error) {
    setState(() => _nameError = error);
    _nameFocus.requestFocus();
  }

  Area get _area => Area(
    id: _id,
    name: _name.text.trim(),
    scale: _scale,
    visible: _visible,
    icon: _icon,
    question: _question.text.trim(),
    fields: _fields,
  );

  Future<void> _chooseIcon() async {
    final selected = await _pickIcon(context, _area);
    if (!mounted || selected == null) return;
    setState(() => _icon = selected == defaultAreaIcon(_id) ? '' : selected);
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
    final area = _area.copyWith(name: name == defaultName ? '' : name);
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
    Navigator.pop(context, area);
  }

  InputDecoration _decoration(String label, {String? hint, String? error}) {
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderSide: BorderSide(color: color),
      borderRadius: BorderRadius.circular(15),
    );
    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: TextStyle(color: context.palette.muted),
      hintStyle: TextStyle(color: context.palette.faint),
      floatingLabelBehavior: FloatingLabelBehavior.always,
      counterText: '',
      errorText: error,
      errorMaxLines: 3,
      filled: true,
      fillColor: context.palette.surface,
      border: border(context.palette.border),
      enabledBorder: border(context.palette.border),
      focusedBorder: border(context.palette.accent),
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
    final tint = active ? context.palette.accent : context.palette.muted;
    return Expanded(
      child: Semantics(
        selected: active,
        button: true,
        child: Material(
          color: active ? context.palette.softAccent : context.palette.surface,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: active ? context.palette.accent : context.palette.border,
            ),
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
    final area = _area;
    final color = areaColor(_id, context.palette);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconButton.filledTonal(
              key: const ValueKey('area-icon'),
              tooltip: s.areaIconTitle,
              style: IconButton.styleFrom(
                backgroundColor: color.withValues(alpha: .12),
                foregroundColor: color,
                minimumSize: const Size.square(56),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: color.withValues(alpha: .35)),
                ),
              ),
              onPressed: _chooseIcon,
              icon: Icon(areaIcon(_id, icon: _icon)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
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
                onChanged: (_) => setState(() => _nameError = null),
              ),
            ),
          ],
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
        if (widget.area != null) Text(s.scaleHint, style: _caption(context)),
        if (widget.area?.id == 'love')
          _privateSettings(widget.store, widget.onChanged),
        const SizedBox(height: 18),
        Text(
          s.areaFieldsTitle,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 14),
        TextField(
          key: const ValueKey('area-question'),
          controller: _question,
          maxLength: 120,
          minLines: 1,
          maxLines: 3,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          decoration: _decoration(
            s.areaQuestionLabel,
            hint: areaQuestion(s, area.copyWith(question: '')),
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        if (_id == 'sport' || _id == 'sleep') _DurationLabel(s: s, id: _id),
        AreaFieldsEditor(
          areaName: area.name,
          fields: _fields,
          onChanged: (value) => setState(() => _fields = value),
        ),
        const SizedBox(height: 20),
        _AreaPreview(key: ValueKey(_scale), area: area),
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
          style: _buttonStyle(context),
          onPressed: _save,
          child: Text(
            widget.area == null ? s.areaCreate : s.saveArea,
            textAlign: TextAlign.center,
          ),
        ),
        if (widget.area case final area?)
          TextButton.icon(
            key: const ValueKey('area-editor-remove'),
            style: TextButton.styleFrom(
              foregroundColor: context.palette.danger,
            ),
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
