import 'dart:async';
import 'dart:ui' show AppExitResponse;

import 'package:flutter/services.dart'
    show
        LogicalKeyboardKey,
        MethodChannel,
        MissingPluginException,
        PlatformException,
        Uint8List;
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../data/journal_store.dart';
import '../data/markdown_file.dart';
import '../data/note_markdown.dart';
import '../l10n/generated/strings.dart';
import 'area_style.dart';
import 'native_services.dart';
import 'note_format.dart';
import 'note_links.dart';
import 'sync_editor.dart';

part 'note_editor.dart';
part 'note_editing.dart';
part 'note_files.dart';
part 'note_reader.dart';
part 'note_toolbar.dart';
part 'day_notes.dart';
part 'note_scope.dart';
part 'area_notes.dart';
part 'task_notes.dart';

const _lavender = Color(0xffc2b0ff);
const _ink = Color(0xff211a3f);
const _card = Color(0xff181d32);
const _line = Color(0xff2b314a);
const _muted = Color(0xff9ca6c6);
const _soft = Color(0xffbdc4dd);
const _mint = Color(0xff76ddc1);
const _danger = Color(0xffff96b1);
const _text = Color(0xfff6f6ff);
const _heading = TextStyle(
  fontSize: 27,
  fontWeight: FontWeight.w800,
  color: _text,
  height: 1.3,
);
const _label = TextStyle(
  fontSize: 16,
  fontWeight: FontWeight.w700,
  color: _text,
);
const _meta = TextStyle(
  fontSize: 13,
  fontWeight: FontWeight.w600,
  color: _muted,
);

String _timestamp(BuildContext context, DateTime date, {bool full = false}) {
  final s = Strings.of(context);
  final today = DateTime.now();
  final value = date.toLocal();
  final day = switch (value) {
    _ when !full && DateUtils.isSameDay(value, today) => s.today,
    _
        when !full &&
            DateUtils.isSameDay(value, DateUtils.addDaysToDate(today, -1)) =>
      s.yesterday,
    _ when !full && value.year == today.year => DateFormat.MMMd(
      s.localeName,
    ).format(value),
    _ => DateFormat.yMMMd(s.localeName).format(value),
  };
  return '$day  ·  ${TimeOfDay.fromDateTime(value).format(context)}';
}

Future<bool> _confirmRemoval(BuildContext context) async {
  final s = Strings.of(context);
  return await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          backgroundColor: _card,
          title: Text(s.notesDeleteTitle),
          content: Text(s.notesDeleteBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: Text(s.cancel),
            ),
            TextButton(
              key: const ValueKey('note-delete-confirm'),
              onPressed: () => Navigator.pop(dialog, true),
              child: Text(
                s.notesDelete,
                style: const TextStyle(color: _danger),
              ),
            ),
          ],
        ),
      ) ??
      false;
}

void _reportError(BuildContext context) {
  ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(Strings.of(context).notesActionError)));
}

class NotesPage extends StatefulWidget {
  const NotesPage({
    super.key,
    required this.store,
    required this.active,
    this.revision = 0,
  }) : _initialScope = null,
       returnToNote = null,
       choosing = false;

  const NotesPage._scoped({
    required this.store,
    required _NoteScope scope,
    this.returnToNote,
    this.choosing = false,
  }) : revision = 0,
       _initialScope = scope,
       active = true;

  final int revision;
  final _NoteScope? _initialScope;
  final int? returnToNote;
  final bool choosing;
  final JournalStore store;
  final bool active;

  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  final _search = TextEditingController();
  final _scroll = ScrollController();
  List<JournalNote> _all = const [], _items = const [];
  bool _failed = false;
  bool _canAttach = false;
  bool _pickingFile = false;
  ({int first, int second})? _counts;
  late _NoteScope? _scope = widget._initialScope;

  @override
  void initState() {
    super.initState();
    if (widget.active) _load();
  }

  @override
  void didUpdateWidget(NotesPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active &&
        (!oldWidget.active ||
            widget.store != oldWidget.store ||
            widget.revision != oldWidget.revision)) {
      _load();
    }
  }

  @override
  void dispose() {
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _load() {
    try {
      final scope = _scope;
      final store = widget.store;
      _counts = null;
      _canAttach = false;
      if (scope != null && !widget.choosing) {
        if (scope.area case final area?) {
          final totals = store.noteAreaSummary(area.id, scope.day);
          _canAttach = totals.active;
          _counts = (first: totals.forDay, second: totals.total);
        } else if (scope.task case final task?) {
          _canAttach = task.item != null;
          if (scope.canFilter) {
            final totals = store.noteTaskSummary(task.id, scope.day);
            _counts = (first: totals.occurrence, second: totals.series);
          }
        }
      }
      _all = widget.choosing
          ? store.notes().where((n) => !scope!.matches(n)).toList()
          : store.notes(
              day: scope?.filterDay,
              areaId: scope?.area?.id,
              task: scope?.taskLink,
            );
      _applyQuery();
      _failed = false;
    } on Object {
      _canAttach = false;
      _counts = null;
      _failed = true;
    }
  }

  void _applyQuery() {
    final query = _search.text.trim();
    _items = query.isEmpty
        ? _all
        : _all.where((n) => n.matchesQuery(query)).toList();
  }

  void _filter() {
    if (_scroll.hasClients) _scroll.jumpTo(0);
    setState(_applyQuery);
  }

  void _clear() {
    _search.clear();
    FocusScope.of(context).unfocus();
    _filter();
  }

  void _resetList([_NoteScope? scope]) {
    FocusScope.of(context).unfocus();
    _search.clear();
    if (_scroll.hasClients) _scroll.jumpTo(0);
    setState(() {
      _scope = scope ?? _scope;
      _load();
    });
  }

  Future<void> _showScope(_NoteScope scope) async {
    if (_scope != null) {
      _resetList(scope);
      return;
    }
    await _showNotes(context, widget.store, scope);
    if (mounted) setState(_load);
  }

  Future<void> _pickDay() async {
    FocusScope.of(context).unfocus();
    final s = Strings.of(context);
    final day = await showDatePicker(
      context: context,
      initialDate: _scope?.day ?? DateUtils.dateOnly(DateTime.now()),
      firstDate: DateTime(1900),
      lastDate: DateTime(9999, 12, 31),
      helpText: s.notesForDay,
      cancelText: s.cancel,
      confirmText: s.done,
    );
    if (!mounted || day == null) return;
    await _showScope(_NoteScope(day, area: _scope?.area));
  }

  Future<void> _pickArea() async {
    FocusScope.of(context).unfocus();
    try {
      final areas = widget.store.listAreas().where(_isActiveArea).toList();
      final counts = widget.store.noteCountsByArea();
      final area = await showModalBottomSheet<Area>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        constraints: const BoxConstraints(maxWidth: 560),
        backgroundColor: _card,
        builder: (_) => _AreaChooser(areas: areas, counts: counts),
      );
      if (!mounted || area == null) return;
      await _showScope(
        _NoteScope(
          _scope?.day ?? DateTime.now(),
          area: area,
          allDates: _scope?.allDates ?? true,
        ),
      );
    } on Object {
      if (mounted) _reportError(context);
    }
  }

  Future<void> _pickTask() async {
    FocusScope.of(context).unfocus();
    final item = await pickNotesTask(context, widget.store, day: _scope?.day);
    if (!mounted || item == null) return;
    await _showScope(_NoteScope.task(_TaskTarget(item)));
  }

  Future<void> _pickTaskDate() async {
    FocusScope.of(context).unfocus();
    final item = _scope?.task?.item;
    if (item == null) return;
    try {
      final selected = await _pickOccurrence(context, widget.store, item);
      if (!mounted || selected == null) return;
      _resetList(_NoteScope.task(_TaskTarget(selected)));
    } on Object {
      if (mounted) _reportError(context);
    }
  }

  Future<void> _chooseExisting() async {
    FocusScope.of(context).unfocus();
    final scope = _scope!;
    final id = await Navigator.of(context).push<int>(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          body: NotesPage._scoped(
            store: widget.store,
            scope: scope,
            choosing: true,
          ),
        ),
      ),
    );
    if (!mounted || id == null) return;
    try {
      scope.setLinked(widget.store, id, linked: true);
      _resetList();
    } on Object {
      _reportError(context);
    }
  }

  Future<void> _open([JournalNote? note]) async {
    FocusScope.of(context).unfocus();
    if (widget.choosing) {
      Navigator.pop(context, note!.id);
      return;
    }
    if (note != null && widget.returnToNote == note.id) {
      Navigator.pop(context);
      return;
    }
    final scope = await withSyncEditor(
      widget.store,
      () => Navigator.of(context).push<_NoteScope>(
        MaterialPageRoute(
          builder: (_) =>
              _NoteEditor(store: widget.store, initial: note, origin: _scope),
        ),
      ),
    );
    if (!mounted) return;
    if (scope != null || note == null) {
      _resetList(scope);
    } else {
      setState(_load);
    }
  }

  Future<void> _importFile() async {
    if (_pickingFile || _scope != null) return;
    FocusScope.of(context).unfocus();
    _pickingFile = true;
    try {
      final imported = await _pickMarkdown(context, widget.store, _all);
      if (!mounted || imported == null) return;
      _resetList();
      if (widget.active) await _open(imported);
    } finally {
      _pickingFile = false;
    }
  }

  Future<void> _act(JournalNote note, _NoteAction action) async {
    if (action == _NoteAction.delete &&
        (!await _confirmRemoval(context) || !mounted)) {
      return;
    }
    if (action == _NoteAction.unlink &&
        (!await _confirmUnlink(context, _scope!) || !mounted)) {
      return;
    }
    try {
      switch (action) {
        case _NoteAction.export:
          await _showExport(context, note, fromList: true);
          return;
        case _NoteAction.unlink:
          _scope!.setLinked(widget.store, note.id, linked: false);
        case _NoteAction.pin:
          widget.store.setNotePinned(note.id, !note.pinned);
        case _NoteAction.delete:
          widget.store.deleteNote(note.id);
      }
      setState(_load);
    } on Object {
      if (mounted) _reportError(context);
    }
  }

  Widget _header(BuildContext context, bool empty) {
    final s = Strings.of(context);
    final scope = _scope;
    final area = scope?.area;
    final create = _PrimaryIcon(
      key: const ValueKey('note-create'),
      icon: Icons.add_rounded,
      label: s.notesCreate,
      onPressed: _open,
    );
    return Column(
      children: [
        if (scope == null)
          OverflowBar(
            alignment: MainAxisAlignment.spaceBetween,
            overflowAlignment: OverflowBarAlignment.start,
            spacing: 4,
            children: [
              Text(s.notes, style: _heading),
              IconButtonTheme(
                data: IconButtonThemeData(
                  style: IconButton.styleFrom(
                    minimumSize: const Size.square(44),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (hasAppleServices)
                      IconButton(
                        key: const ValueKey('notes-import'),
                        tooltip: s.notesImportFile,
                        onPressed: _importFile,
                        icon: const Icon(
                          Icons.file_open_outlined,
                          color: _lavender,
                        ),
                      ),
                    IconButton(
                      key: const ValueKey('notes-tasks'),
                      tooltip: s.notesForTask,
                      onPressed: _pickTask,
                      icon: const Icon(
                        Icons.check_circle_outline_rounded,
                        color: _lavender,
                      ),
                    ),
                    IconButton(
                      key: const ValueKey('notes-areas'),
                      tooltip: s.notesForArea,
                      onPressed: _pickArea,
                      icon: const Icon(Icons.layers_outlined, color: _mint),
                    ),
                    IconButton(
                      key: const ValueKey('notes-calendar'),
                      tooltip: s.notesForDay,
                      onPressed: _pickDay,
                      icon: const Icon(
                        Icons.calendar_month_outlined,
                        color: _lavender,
                      ),
                    ),
                    if (!empty) create,
                  ],
                ),
              ),
            ],
          )
        else
          Row(
            children: [
              IconButton(
                key: ValueKey('${scope.prefix}-back'),
                tooltip: s.back,
                onPressed: () => Navigator.pop(context),
                icon: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 20,
                  color: _lavender,
                ),
              ),
              Expanded(
                child: Text(
                  widget.choosing ? s.notesLinkExisting : s.notes,
                  style: widget.choosing
                      ? _heading.copyWith(fontSize: 21)
                      : _heading,
                ),
              ),
              if (scope.isDay && !empty && !widget.choosing) ...[
                const SizedBox(width: 6),
                create,
              ],
            ],
          ),
        if (scope != null) ...[
          if (scope.task case final task?)
            _TaskHeader(
              target: task,
              series: scope.allDates,
              choosing: widget.choosing,
              onPickDate: _pickTaskDate,
              onPickTask: _pickTask,
            )
          else if (area != null)
            _AreaHeader(
              area: area,
              scope: scope,
              choosing: widget.choosing,
              active: _canAttach || widget.choosing || _failed,
              onPickArea: _pickArea,
              onPickDay: _pickDay,
            )
          else
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                key: const ValueKey('day-notes-date'),
                onPressed: widget.choosing ? null : _pickDay,
                icon: const Icon(
                  Icons.calendar_month_outlined,
                  color: _dayTint,
                ),
                label: Text(
                  DateFormat.yMMMMd(s.localeName).format(scope.day),
                  style: _label.copyWith(color: _dayTint),
                ),
              ),
            ),
          if (!widget.choosing && scope.canFilter) ...[
            const SizedBox(height: 4),
            _NotesFilter(
              scope: scope,
              counts: _counts,
              onChanged: (all) {
                if (all != scope.allDates) {
                  _resetList(scope.withFilter(all));
                }
              },
            ),
            if (scope.isDay && !scope.allDates)
              TextButton.icon(
                key: const ValueKey('day-notes-existing'),
                icon: const Icon(Icons.add_link_rounded),
                label: Text(s.notesLinkExisting, textAlign: TextAlign.center),
                onPressed: _chooseExisting,
              ),
          ],
        ],
        if (!empty) ...[
          const SizedBox(height: 16),
          TextField(
            key: const ValueKey('note-search'),
            controller: _search,
            onChanged: (_) => _filter(),
            textInputAction: TextInputAction.search,
            decoration: _searchDecoration(
              context,
              s.notesSearch,
              _search.text.isEmpty ? null : _clear,
            ),
          ),
        ],
      ],
    );
  }

  Widget _emptyState() {
    final s = Strings.of(context);
    final scope = _scope;
    if (_failed || _search.text.isNotEmpty) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _failed ? Icons.error_outline_rounded : Icons.search_off_rounded,
            size: 42,
            color: _muted,
          ),
          const SizedBox(height: 14),
          Text(
            _failed ? s.readError : s.notesNoResults,
            style: _label,
            textAlign: TextAlign.center,
          ),
          TextButton(
            onPressed: _failed ? () => setState(_load) : _clear,
            child: Text(_failed ? s.retry : s.notesClearSearch),
          ),
        ],
      );
    }
    if (widget.choosing) {
      return Text(s.notesLinkEmpty, style: _label, textAlign: TextAlign.center);
    }
    if (scope != null && !scope.isDay) {
      final task = scope.task;
      final message = task == null
          ? (scope.allDates ? s.notesNoneForArea : s.notesNoneForAreaDay)
          : !task.repeating
          ? s.notesNoneForTask
          : scope.allDates
          ? s.notesNoneForSeries
          : s.notesNoneForOccurrence;
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.note_alt_outlined,
            size: 42,
            color: task == null ? areaColor(scope.area!.id) : _lavender,
          ),
          const SizedBox(height: 16),
          Text(message, style: _label, textAlign: TextAlign.center),
        ],
      );
    }
    return _EmptyNotes(
      onCreate: _open,
      forDay: scope?.filterDay != null,
      onImport: scope == null && hasAppleServices ? _importFile : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final searching = _search.text.isNotEmpty;
    final empty = !_failed && _items.isEmpty && !searching;
    final scope = _scope;
    final actions = _canAttach && scope != null
        ? _LinkedNoteActions(
            scope: scope,
            onCreate: _open,
            onLink: _chooseExisting,
          )
        : null;
    final short = MediaQuery.sizeOf(context).height < 500;
    final embedded = short || MediaQuery.textScalerOf(context).scale(16) > 24;
    return SafeArea(
      key: scope == null || widget.choosing
          ? null
          : ValueKey('${scope.prefix}-page'),
      bottom: false,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Column(
            children: [
              Expanded(
                child: CustomScrollView(
                  controller: _scroll,
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                      sliver: SliverToBoxAdapter(
                        child: _header(context, empty),
                      ),
                    ),
                    if (embedded && actions != null)
                      SliverToBoxAdapter(child: actions),
                    if (_failed || _items.isEmpty)
                      SliverLayoutBuilder(
                        builder: (context, bounds) => SliverToBoxAdapter(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight:
                                  (bounds.viewportMainAxisExtent -
                                          bounds.precedingScrollExtent)
                                      .clamp(0, double.infinity),
                            ),
                            child: Padding(
                              padding: EdgeInsets.fromLTRB(
                                24,
                                short ? 12 : 25,
                                24,
                                scope == null ? 112 : 44,
                              ),
                              child: Center(child: _emptyState()),
                            ),
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(
                          20,
                          0,
                          20,
                          (scope == null ? 105 : 24) +
                              MediaQuery.viewPaddingOf(context).bottom,
                        ),
                        sliver: SliverList.builder(
                          itemCount: _items.length,
                          itemBuilder: (context, index) {
                            final note = _items[index];
                            final start =
                                index == 0 ||
                                (!searching &&
                                    _items[index - 1].pinned != note.pinned);
                            return Column(
                              key: ValueKey('note-row-${note.id}'),
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (start)
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      top: 24,
                                      bottom: 14,
                                    ),
                                    child: Row(
                                      children: [
                                        if (note.pinned && !searching) ...[
                                          const Icon(
                                            Icons.push_pin_outlined,
                                            color: _lavender,
                                            size: 19,
                                          ),
                                          const SizedBox(width: 6),
                                        ],
                                        Expanded(
                                          child: Text(
                                            searching
                                                ? s.notesResults
                                                : note.pinned
                                                ? s.notesPinned
                                                : s.notesRecent,
                                            style: _label.copyWith(
                                              fontSize: 17,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                _NoteCard(
                                  note: note,
                                  onOpen: () => _open(note),
                                  onAction: (a) => _act(note, a),
                                  choosing: widget.choosing,
                                  canUnlink:
                                      scope != null &&
                                      (!scope.isDay || !scope.allDates),
                                ),
                                const SizedBox(height: 10),
                              ],
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
              if (!embedded &&
                  actions != null &&
                  MediaQuery.viewInsetsOf(context).bottom == 0)
                actions,
            ],
          ),
        ),
      ),
    );
  }
}

InputDecoration _searchDecoration(
  BuildContext context,
  String hint,
  VoidCallback? clear,
) => InputDecoration(
  filled: true,
  fillColor: _card,
  hintText: hint,
  hintStyle: const TextStyle(color: _muted),
  prefixIcon: const Icon(Icons.search_rounded, color: _muted),
  suffixIcon: clear == null
      ? null
      : IconButton(
          tooltip: Strings.of(context).notesClearSearch,
          onPressed: clear,
          icon: const Icon(Icons.cancel_outlined, color: _soft),
        ),
  contentPadding: const EdgeInsets.symmetric(vertical: 13),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: const BorderSide(color: _line),
  ),
  focusedBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: const BorderSide(color: _lavender),
  ),
);

class _PrimaryIcon extends StatelessWidget {
  const _PrimaryIcon({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => IconButton.filled(
    tooltip: label,
    style: IconButton.styleFrom(
      backgroundColor: _lavender,
      foregroundColor: _ink,
      minimumSize: const Size.square(44),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
    ),
    onPressed: onPressed,
    icon: Icon(icon),
  );
}

class _EmptyNotes extends StatelessWidget {
  const _EmptyNotes({
    required this.onCreate,
    required this.forDay,
    this.onImport,
  });
  final VoidCallback? onImport;
  final bool forDay;
  final VoidCallback onCreate;
  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final short = MediaQuery.sizeOf(context).height < 500;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!short)
          ExcludeSemantics(
            child: SizedBox(
              width: 174,
              height: 136,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 116,
                    height: 116,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0x16c2b0ff),
                    ),
                  ),
                  Transform.translate(
                    offset: const Offset(-12, 6),
                    child: Transform.rotate(
                      angle: -.19,
                      child: Container(
                        width: 71,
                        height: 86,
                        decoration: BoxDecoration(
                          color: const Color(0xff3b355d),
                          border: Border.all(color: const Color(0xff5b527a)),
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                  Transform.translate(
                    offset: const Offset(9, -5),
                    child: Transform.rotate(
                      angle: .12,
                      child: Container(
                        width: 74,
                        height: 91,
                        decoration: BoxDecoration(
                          color: const Color(0xff282445),
                          border: Border.all(color: _lavender, width: 1.4),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.edit_note_rounded,
                          color: _lavender,
                          size: 48,
                        ),
                      ),
                    ),
                  ),
                  const Positioned(
                    right: 10,
                    top: 4,
                    child: Icon(
                      Icons.auto_awesome_rounded,
                      color: Color(0xfff8cd86),
                      size: 25,
                    ),
                  ),
                  const Positioned(
                    left: 7,
                    bottom: 25,
                    child: Icon(
                      Icons.auto_awesome_rounded,
                      color: _mint,
                      size: 17,
                    ),
                  ),
                ],
              ),
            ),
          ),
        if (!short) const SizedBox(height: 18),
        Text(
          forDay ? s.notesNoneForDay : s.notesEmptyTitle,
          style: _heading.copyWith(fontSize: 24),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: short ? 510 : 320),
          child: Text(
            forDay ? s.noteLinkDayHint : s.notesEmptyBody,
            style: const TextStyle(color: _soft, fontSize: 16, height: 1.55),
            textAlign: TextAlign.center,
          ),
        ),
        SizedBox(height: short ? 14 : 28),
        FilledButton.icon(
          key: const ValueKey('note-create'),
          style: FilledButton.styleFrom(
            minimumSize: const Size(258, 52),
            backgroundColor: _lavender,
            foregroundColor: _ink,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          onPressed: onCreate,
          icon: const Icon(Icons.edit_outlined, size: 20),
          label: Text(
            s.notesCreate,
            textAlign: TextAlign.center,
            style: _label.copyWith(color: _ink),
          ),
        ),
        if (onImport != null) ...[
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: onImport,
            icon: const Icon(Icons.file_open_outlined, size: 20),
            label: Text(s.notesImportFile),
          ),
        ],
      ],
    );
  }
}

enum _NoteAction { pin, export, unlink, delete }

class _NoteMenu extends StatelessWidget {
  const _NoteMenu({
    required this.note,
    required this.onAction,
    this.canUnlink = false,
  });
  final bool canUnlink;
  final JournalNote note;
  final ValueChanged<_NoteAction> onAction;
  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    return PopupMenuButton<_NoteAction>(
      key: ValueKey('note-menu-${note.id}'),
      color: _card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: const BorderSide(color: _line),
      ),
      onSelected: onAction,
      icon: const Icon(Icons.more_horiz_rounded, color: _soft),
      itemBuilder: (_) => [
        for (final action in [
          _NoteAction.pin,
          if (hasAppleServices) _NoteAction.export,
          if (canUnlink) _NoteAction.unlink,
          _NoteAction.delete,
        ])
          PopupMenuItem(
            key: ValueKey('note-${action.name}'),
            value: action,
            child: Row(
              children: [
                Icon(
                  switch (action) {
                    _NoteAction.export => Icons.save_alt_rounded,
                    _NoteAction.unlink => Icons.link_off_rounded,
                    _NoteAction.delete => Icons.delete_outline_rounded,
                    _NoteAction.pin =>
                      note.pinned
                          ? Icons.push_pin_rounded
                          : Icons.push_pin_outlined,
                  },
                  color: action == _NoteAction.delete ? _danger : _lavender,
                  size: 21,
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    switch (action) {
                      _NoteAction.export => s.notesExportFile,
                      _NoteAction.unlink => s.noteUnlink,
                      _NoteAction.delete => s.notesDelete,
                      _NoteAction.pin =>
                        note.pinned ? s.notesUnpin : s.notesPin,
                    },
                    style: TextStyle(
                      color: action == _NoteAction.delete ? _danger : _text,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({
    required this.note,
    required this.onOpen,
    required this.choosing,
    required this.canUnlink,
    required this.onAction,
  });
  final JournalNote note;
  final VoidCallback onOpen;
  final bool choosing, canUnlink;
  final ValueChanged<_NoteAction> onAction;

  // Avoid laying out a whole imported document to display two lines.
  static String _excerpt(String text) =>
      text.length <= 512 ? text : text.characters.take(512).toString();

  @override
  Widget build(BuildContext context) {
    final pinned = note.pinned;
    final count =
        note.links.tasks.length +
        note.links.areas.length +
        note.links.days.length;
    final (icon, color) = note.links.tasks.isNotEmpty
        ? (Icons.task_alt_rounded, _lavender)
        : note.links.areas.isNotEmpty
        ? (Icons.layers_outlined, _mint)
        : note.links.days.isNotEmpty
        ? (Icons.calendar_today_outlined, const Color(0xff92bcff))
        : (Icons.sticky_note_2_outlined, _lavender);
    final preview = _excerpt(note.cardPreview);
    return Material(
      color: _card,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: pinned ? const Color(0xff534777) : _line),
        borderRadius: BorderRadius.circular(19),
      ),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: pinned
            ? const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/landscape.png'),
                  fit: BoxFit.cover,
                  alignment: Alignment(.65, -.2),
                ),
              )
            : null,
        child: Ink(
          decoration: BoxDecoration(
            gradient: pinned
                ? const LinearGradient(
                    colors: [
                      Color(0xf3151932),
                      Color(0xde151932),
                      Color(0x81151932),
                    ],
                    stops: [0, .52, 1],
                    begin: AlignmentDirectional.centerStart,
                    end: AlignmentDirectional.centerEnd,
                  )
                : null,
          ),
          child: InkWell(
            key: ValueKey('note-open-${note.id}'),
            onTap: onOpen,
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(15, 8, 5, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (pinned)
                        const Icon(
                          Icons.push_pin_rounded,
                          color: _lavender,
                          size: 18,
                        ),
                      if (pinned) const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _excerpt(note.cardTitle),
                          style: _heading.copyWith(fontSize: pinned ? 21 : 17),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (choosing)
                        const Padding(
                          padding: EdgeInsets.all(12),
                          child: Icon(Icons.add_link_rounded, color: _lavender),
                        )
                      else
                        _NoteMenu(
                          note: note,
                          onAction: onAction,
                          canUnlink: canUnlink,
                        ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (preview.isNotEmpty) ...[
                          Text(
                            preview,
                            maxLines: pinned ? 2 : 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 15,
                              color: pinned ? _text : _soft,
                              height: 1.45,
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        Row(
                          children: [
                            Icon(icon, size: 16, color: color),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                _timestamp(context, note.updatedAt),
                                style: _meta.copyWith(
                                  color: pinned ? _soft : _muted,
                                ),
                              ),
                            ),
                            if (note.checklistTotal > 0) ...[
                              const SizedBox(width: 8),
                              const Icon(
                                Icons.checklist_rounded,
                                size: 17,
                                color: _mint,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                '${note.checklistDone}/${note.checklistTotal}',
                                style: _meta.copyWith(color: _mint),
                              ),
                            ],
                            if (count > 0) ...[
                              const SizedBox(width: 8),
                              const Icon(
                                Icons.attach_file_rounded,
                                size: 16,
                                color: _lavender,
                              ),
                              Text(
                                '$count',
                                style: _meta.copyWith(color: _lavender),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
