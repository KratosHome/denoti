import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../data/area.dart';
import '../l10n/generated/strings.dart';
import 'app_theme.dart';
import 'area_style.dart';
import 'editor_frame.dart';

TextStyle _caption(BuildContext context) =>
    TextStyle(color: context.palette.muted, fontSize: 13, height: 1.4);

IconData _icon(AreaFieldKind kind) => switch (kind) {
  AreaFieldKind.number => Icons.tag_rounded,
  AreaFieldKind.text => Icons.short_text_rounded,
  AreaFieldKind.yesNo => Icons.check_circle_outline_rounded,
};

ButtonStyle _button(BuildContext context, {bool secondary = false}) =>
    FilledButton.styleFrom(
      backgroundColor: secondary
          ? context.palette.raised
          : context.palette.accent,
      foregroundColor: secondary
          ? context.palette.accent
          : context.palette.onAccent,
      minimumSize: const Size.fromHeight(50),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      textStyle: const TextStyle(
        fontFamily: 'Manrope',
        fontSize: 16,
        fontWeight: FontWeight.w700,
      ),
    );

class AreaFieldsEditor extends StatefulWidget {
  const AreaFieldsEditor({
    super.key,
    required this.areaName,
    required this.fields,
    required this.onChanged,
  });

  final String areaName;
  final List<AreaField> fields;
  final ValueChanged<List<AreaField>> onChanged;

  @override
  State<AreaFieldsEditor> createState() => _AreaFieldsEditorState();
}

class _AreaFieldsEditorState extends State<AreaFieldsEditor> {
  String? _added;

  Future<void> _edit([AreaField? original]) async {
    FocusScope.of(context).unfocus();
    final result = await showModalBottomSheet<AreaField>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 520),
      backgroundColor: context.palette.background,
      builder: (_) => _FieldSheet(
        areaName: widget.areaName.trim(),
        fields: widget.fields,
        original: original,
      ),
    );
    if (!mounted || result == null || original == result) return;
    setState(() => _added = original == null ? result.id : null);
    widget.onChanged([
      for (final field in widget.fields)
        if (field.id == original?.id) result else field,
      if (original == null) result,
    ]);
  }

  Future<void> _remove(AreaField field) async {
    FocusScope.of(context).unfocus();
    final s = Strings.of(context);
    final remove = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        scrollable: true,
        backgroundColor: dialog.palette.surface,
        title: Text('${s.areaRemoveField} · ${fieldTitle(s, field)}'),
        content: Text(s.areaRemoveFieldHint),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(s.cancel),
          ),
          FilledButton(
            key: const ValueKey('confirm-remove-field'),
            onPressed: () => Navigator.pop(dialog, true),
            style: FilledButton.styleFrom(
              backgroundColor: dialog.palette.danger,
              foregroundColor: dialog.palette.onAccent,
            ),
            child: Text(s.areaRemoveField),
          ),
        ],
      ),
    );
    if (!mounted || remove != true) return;
    setState(() => _added = null);
    widget.onChanged(widget.fields.where((f) => f.id != field.id).toList());
  }

  Widget _row(Strings s, AreaField field) {
    final title = fieldTitle(s, field);
    final unit = fieldUnit(s, field);
    final subtitle = [
      fieldKindTitle(s, field.kind),
      if (unit.isNotEmpty) unit,
    ].join(' · ');
    return Material(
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
              key: ValueKey('edit-field-${field.id}'),
              onTap: () => _edit(field),
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 0, 12),
                child: Row(
                  spacing: 10,
                  children: [
                    Icon(
                      _icon(field.kind),
                      size: 21,
                      color: context.palette.accent,
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 3,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(subtitle, style: _caption(context)),
                          if (_added == field.id)
                            Semantics(
                              liveRegion: true,
                              child: Text(
                                s.areaFieldAdded,
                                style: TextStyle(
                                  color: context.palette.mint,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.edit_outlined,
                      semanticLabel: s.areaEditField,
                      size: 18,
                      color: context.palette.muted,
                    ),
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            key: ValueKey('remove-field-${field.id}'),
            tooltip: '${s.areaRemoveField} · $title',
            icon: Icon(
              Icons.delete_outline_rounded,
              size: 21,
              color: context.palette.danger,
            ),
            onPressed: () => _remove(field),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        for (final field in widget.fields) _row(s, field),
        FilledButton.icon(
          key: const ValueKey('area-add-field'),
          style: _button(context, secondary: true),
          onPressed: _edit,
          icon: const Icon(Icons.add_rounded),
          label: Text(s.areaAddField, textAlign: TextAlign.center),
        ),
      ],
    );
  }
}

class _FieldSheet extends StatefulWidget {
  const _FieldSheet({
    required this.areaName,
    required this.fields,
    required this.original,
  });
  final String areaName;
  final List<AreaField> fields;
  final AreaField? original;

  @override
  State<_FieldSheet> createState() => _FieldSheetState();
}

class _FieldSheetState extends State<_FieldSheet> {
  final _name = TextEditingController();
  final _unit = TextEditingController();
  final _nameFocus = FocusNode();
  final _unitFocus = FocusNode();
  late AreaFieldKind _kind = widget.original?.kind ?? AreaFieldKind.number;
  String? _error;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    if (widget.original case final field?) {
      final s = Strings.of(context);
      _name.text = fieldTitle(s, field);
      _unit.text = fieldUnit(s, field);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _unit.dispose();
    _nameFocus.dispose();
    _unitFocus.dispose();
    super.dispose();
  }

  void _save() {
    final s = Strings.of(context);
    final original = widget.original;
    final name = _name.text.trim();
    final unit = _kind == AreaFieldKind.number ? _unit.text.trim() : '';
    String normalize(String value) =>
        value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
    final normalized = normalize(name);
    if (name.isEmpty ||
        widget.fields.any(
          (field) =>
              field.id != original?.id &&
              normalize(fieldTitle(s, field)) == normalized,
        )) {
      setState(
        () => _error = name.isEmpty ? s.emptyName : s.areaFieldDuplicate,
      );
      _nameFocus.requestFocus();
      return;
    }
    // Built-in IDs carry specific validation rules and localized defaults.
    final keepUnit = original != null && unit == fieldUnit(s, original);
    const builtIn = {'focus', 'meetings', 'distance', 'together'};
    final freshId =
        original == null ||
        (builtIn.contains(original.id) &&
            (original.kind != _kind || !keepUnit));
    FocusScope.of(context).unfocus();
    Navigator.pop(
      context,
      AreaField(
        id: freshId ? 'f${DateTime.now().microsecondsSinceEpoch}' : original.id,
        name: !freshId && name == fieldTitle(s, original)
            ? original.name
            : name,
        kind: _kind,
        unit: !freshId && keepUnit ? original.unit : unit,
      ),
    );
  }

  InputDecoration _decoration(String label, String hint, {String? error}) {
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
      enabledBorder: border(context.palette.border),
      focusedBorder: border(context.palette.accent),
      errorBorder: border(context.palette.danger),
      focusedErrorBorder: border(context.palette.danger),
    );
  }

  Widget _choice(Strings s, AreaFieldKind kind, bool vertical) {
    final selected = _kind == kind;
    final color = selected ? context.palette.accent : context.palette.muted;
    final icon = Icon(_icon(kind), size: 22, color: color);
    final title = Text(
      fieldKindTitle(s, kind),
      textAlign: TextAlign.center,
      style: TextStyle(color: color, fontWeight: FontWeight.w700),
    );
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? context.palette.softAccent : context.palette.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
          side: BorderSide(
            color: selected ? context.palette.accent : context.palette.border,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: ValueKey('field-kind-${kind.name}'),
          onTap: () {
            FocusScope.of(context).unfocus();
            setState(() => _kind = kind);
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
            child: vertical
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: 8,
                    children: [
                      icon,
                      Flexible(child: title),
                    ],
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: 6,
                    children: [icon, title],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _preview(Strings s) {
    final unit = _unit.text.trim();
    final name = _name.text.trim();
    final number = NumberFormat.decimalPattern(s.localeName)
        .format(unit == s.minutes ? 60 : 5);
    final sample = switch (_kind) {
      AreaFieldKind.number => [number, if (unit.isNotEmpty) unit].join(' '),
      AreaFieldKind.text => s.areaAnswerHint,
      AreaFieldKind.yesNo => s.areaYes,
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.palette.surface,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 6,
          children: [
            Text(s.areaFieldSample, style: _caption(context)),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              spacing: 12,
              children: [
                Flexible(
                  flex: 3,
                  child: Text(
                    name.isEmpty ? s.areaFieldName : name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ),
                Flexible(
                  flex: 2,
                  child: Text(
                    sample,
                    style: TextStyle(
                      color: context.palette.accent,
                      fontWeight: FontWeight.w700,
                    ),
                    textAlign: TextAlign.end,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _form(Strings s) {
    final number = _kind == AreaFieldKind.number;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.original == null ? s.areaAddField : s.areaEditField,
                    style: const TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (widget.areaName.isNotEmpty)
                    Text(widget.areaName, style: _caption(context)),
                ],
              ),
            ),
            IconButton.filledTonal(
              key: const ValueKey('field-cancel'),
              tooltip: s.close,
              style: IconButton.styleFrom(
                backgroundColor: context.palette.surface,
                foregroundColor: context.palette.muted,
              ),
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close_rounded, size: 20),
            ),
          ],
        ),
        const SizedBox(height: 20),
        TextField(
          key: const ValueKey('area-field'),
          controller: _name,
          focusNode: _nameFocus,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: number ? TextInputAction.next : TextInputAction.done,
          onSubmitted: (_) {
            if (number) _unitFocus.requestFocus();
          },
          maxLength: 60,
          decoration: _decoration(
            s.areaFieldName,
            number ? s.metricExample : s.areaQuestionHint,
            error: _error,
          ),
          onChanged: (_) => setState(() => _error = null),
        ),
        const SizedBox(height: 18),
        Text(
          s.areaFieldKind,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, box) {
            final vertical =
                box.maxWidth < 250 ||
                MediaQuery.textScalerOf(context).scale(14) > 20;
            final choices = AreaFieldKind.values.map(
              (kind) => _choice(s, kind, vertical),
            );
            if (vertical) {
              return Column(spacing: 8, children: choices.toList());
            }
            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  for (final choice in choices) Expanded(child: choice),
                ],
              ),
            );
          },
        ),
        if (number) ...[
          const SizedBox(height: 20),
          TextField(
            key: const ValueKey('area-unit'),
            controller: _unit,
            focusNode: _unitFocus,
            maxLength: 16,
            textInputAction: TextInputAction.done,
            decoration: _decoration(s.unit, s.optional),
            onChanged: (_) => setState(() {}),
          ),
        ],
        const SizedBox(height: 16),
        _preview(s),
        const SizedBox(height: 10),
        Text(s.areaFieldOptional, style: _caption(context)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final save = FilledButton(
      key: const ValueKey('field-save'),
      style: _button(context),
      onPressed: _save,
      child: Text(
        widget.original == null ? s.areaAddField : s.save,
        textAlign: TextAlign.center,
      ),
    );
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      child: SafeArea(
        top: false,
        bottom: keyboard == 0,
        minimum: EdgeInsets.fromLTRB(18, 0, 18, keyboard == 0 ? 12 : 0),
        child: EditorFrame(
          shrinkWrap: true,
          action: save,
          actionPadding: const EdgeInsets.only(top: 14),
          child: _form(s),
        ),
      ),
    );
  }
}
