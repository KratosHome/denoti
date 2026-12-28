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
import 'app_theme.dart';
import 'tabs.dart';
import 'area_style.dart';
import 'journal_clock.dart';
import 'native_services.dart';
import 'note_format.dart';
import 'note_folder_color.dart';
import 'note_links.dart';
import 'note_sort_label.dart';
import 'note_source_editor.dart';
import 'notes_dates.dart';
import 'notes_archive.dart';
import 'sync_editor.dart';
import 'task_color.dart' show ColorChoicePicker;

part 'notes_library.dart';
part 'note_folder_actions.dart';
part 'notes_browser.dart';
part 'note_editor.dart';
part 'note_editing.dart';
part 'note_files.dart';
part 'note_reader.dart';
part 'note_toolbar.dart';
part 'day_notes.dart';
part 'note_scope.dart';
part 'area_notes.dart';
part 'task_notes.dart';

extension on AppPalette {
  TextStyle get heading => pageTitle(27, height: 1.3);
  TextStyle get label =>
      TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: text);
  TextStyle get meta =>
      TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: faint);
  TextStyle get mono => TextStyle(
    fontFamily: 'Menlo',
    fontFamilyFallback: const ['Courier', 'monospace', 'Manrope'],
    fontSize: 15,
    height: 1.65,
    color: text,
  );
  TextStyle get bodyStyle => TextStyle(
    fontSize: 17,
    height: 1.55,
    color: text,
    fontWeight: FontWeight.w500,
  );
}

String _timestamp(BuildContext context, DateTime date, {bool full = false}) {
  final s = Strings.of(context);
  final today = JournalClock.now();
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
          backgroundColor: dialog.palette.surface,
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
                style: TextStyle(color: dialog.palette.danger),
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
  List<JournalNote> _all = const [];
  List<_LibraryItem> _items = const [];
  late final _library = _NotesLibrary(
    widget._initialScope == null ? _NotesTab.folders : _NotesTab.all,
  );
  Strings? _strings;

  _NoteScope? get _currentScope =>
      _scope ??
      (_library.byDay ? _NoteScope(_library.day, area: _library.area) : null);

  bool get _canCreate => !_library.byDay || _library.area?.visible != false;

  bool _failed = false;
  bool _canAttach = false;
  bool _pickingFile = false;
  ({int first, int second})? _counts;
  late _NoteScope? _scope = widget._initialScope;

  @override
  void initState() {
    super.initState();
    if (_scope != null) syncUpdates(widget.store).addListener(_incoming);
  }

  void _incoming() {
    if (mounted && widget.active) setState(_load);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final strings = Strings.of(context);
    if (_strings != strings) {
      _strings = strings;
      if (widget.active) _load();
    }
  }

  @override
  void didUpdateWidget(NotesPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_scope != null && oldWidget.store != widget.store) {
      syncUpdates(oldWidget.store).removeListener(_incoming);
      syncUpdates(widget.store).addListener(_incoming);
    }
    if (widget.active &&
        (!oldWidget.active ||
            widget.store != oldWidget.store ||
            widget.revision != oldWidget.revision)) {
      _load();
    }
  }

  @override
  void dispose() {
    if (_scope != null) syncUpdates(widget.store).removeListener(_incoming);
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
      _library.load(
        store,
        _all,
        root: scope == null,
        originals: widget.choosing || scope?.task != null
            ? const []
            : store.noteSources(
                day: scope?.filterDay,
                areaId: scope?.area?.id,
                through: scope?.sourceThrough,
              ),
      );
      _applyQuery();
      _failed = false;
    } on Object {
      _canAttach = false;
      _counts = null;
      _items = const [];
      _failed = true;
    }
  }

  void _applyQuery() {
    _items = _library.items(_all, _search.text.trim(), _strings!);
  }

  void _redraw(VoidCallback change) => setState(change);

  void _update(VoidCallback change) {
    try {
      change();
      setState(_load);
    } on Object {
      _reportError(context);
    }
  }

  void _navigate(
    _NotesTab tab, {
    String? folder,
    bool unfiled = false,
    bool archive = false,
    DateTime? day,
  }) {
    _library.show(tab, id: folder, unfiled: unfiled, archive: archive);
    if (day != null) {
      _library.day = DateUtils.dateOnly(day);
      _library.areaId = null;
    }
    _resetList();
  }

  void _folderBack() {
    if (_library.archive) {
      _navigate(_NotesTab.day);
      return;
    }
    _navigate(
      _NotesTab.folders,
      folder: _library.folders[_library.folder]?.parentId,
    );
  }

  Future<void> _folderAction(_FolderAction action, [NoteFolder? folder]) async {
    FocusScope.of(context).unfocus();
    final store = widget.store;
    try {
      switch (action) {
        case _FolderAction.create:
          final details = await _folderDetails(context);
          if (!mounted || details == null) return;
          final id = store.createNoteFolder(
            details.name,
            parentId: folder?.id,
            color: details.color,
          );
          if (folder != null) _library.expanded.add(folder.id);
          _navigate(_NotesTab.folders, folder: id);
        case _FolderAction.rename:
          await withSyncEditor(store, () async {
            final details = await _folderDetails(context, initial: folder!);
            if (!mounted || details == null) return;
            store.editNoteFolder(folder.id, details.name, color: details.color);
            setState(_load);
          });
        case _FolderAction.move:
          final target = await _pickFolder(
            context,
            store,
            selected: folder!.parentId,
            moving: folder.id,
          );
          if (!mounted || target == null) return;
          store.moveNoteFolder(folder.id, target.id);
          if (target.id != null) _library.expanded.add(target.id!);
          setState(_load);
        case _FolderAction.delete:
          if (!await _deleteFolder(context, folder!) || !mounted) return;
          store.deleteNoteFolder(folder.id);
          _navigate(_NotesTab.folders, unfiled: true);
      }
    } on Object {
      if (mounted) _reportError(context);
    }
  }

  Future<void> _openSource(NoteSource source) async {
    FocusScope.of(context).unfocus();
    await editNoteSource(context, widget.store, source);
    if (mounted) setState(_load);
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
      currentDate: JournalClock.now(),
      initialDate: _scope?.day ?? DateUtils.dateOnly(JournalClock.now()),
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
        backgroundColor: context.palette.surface,
        builder: (_) => _AreaChooser(areas: areas, counts: counts),
      );
      if (!mounted || area == null) return;
      await _showScope(
        _NoteScope(
          _scope?.day ?? JournalClock.now(),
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
    final item = await pickJournalTask(context, widget.store, day: _scope?.day);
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
    final scope = _currentScope!;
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
          builder: (_) => _NoteEditor(
            store: widget.store,
            initial: note,
            origin: _scope,
            initialLinks: note == null ? _currentScope?.initialLinks : null,
            folder:
                _library.folders[note == null
                    ? _library.folder
                    : _library.filings[note.id]],
          ),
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
      final imported = await _pickMarkdown(
        context,
        widget.store,
        _all,
        folderId: _library.folder,
        links: _currentScope?.initialLinks ?? const NoteLinks(),
      );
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
    final unlinkScope = _library.byDay ? _NoteScope(_library.day) : _scope;
    if (action == _NoteAction.unlink &&
        (!await _confirmUnlink(context, unlinkScope!) || !mounted)) {
      return;
    }
    try {
      switch (action) {
        case _NoteAction.move:
          final target = await _pickFolder(
            context,
            widget.store,
            selected: _library.filings[note.id],
          );
          if (!mounted || target == null) return;
          widget.store.moveNoteToFolder(note.id, target.id);
        case _NoteAction.linkDay:
          final date = await pickNotesDate(
            context,
            _library.day,
            markedDays: note.links.days.map(_isoDay).toSet(),
          );
          if (!mounted || date == null) return;
          widget.store.setNoteDay(note.id, date, linked: true);
        case _NoteAction.export:
          await _showExport(context, note, fromList: true);
          return;
        case _NoteAction.unlink:
          unlinkScope!.setLinked(widget.store, note.id, linked: false);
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

  Widget _header(BuildContext context, bool empty, {required bool sidebar}) {
    final palette = context.palette;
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
          _browserHeader(context, create, sidebar: sidebar)
        else
          Row(
            children: [
              IconButton(
                key: ValueKey('${scope.prefix}-back'),
                tooltip: s.back,
                onPressed: () => Navigator.pop(context),
                icon: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 20,
                  color: palette.accent,
                ),
              ),
              Expanded(
                child: Text(
                  widget.choosing ? s.notesLinkExisting : s.notes,
                  style: widget.choosing
                      ? palette.heading.copyWith(fontSize: 21)
                      : palette.heading,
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
                icon: Icon(Icons.calendar_month_outlined, color: palette.blue),
                label: Text(
                  DateFormat.yMMMMd(s.localeName).format(scope.day),
                  style: palette.label.copyWith(color: palette.blue),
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
        if (scope != null && !empty) ...[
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
    final palette = context.palette;
    final s = Strings.of(context);
    final scope = _scope;
    if (_failed || _search.text.isNotEmpty) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _failed ? Icons.error_outline_rounded : Icons.search_off_rounded,
            size: 42,
            color: palette.faint,
          ),
          const SizedBox(height: 14),
          Text(
            _failed ? s.readError : s.notesNoResults,
            style: palette.label,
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
      return Text(
        s.notesLinkEmpty,
        style: palette.label,
        textAlign: TextAlign.center,
      );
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
            color: task == null
                ? areaColor(scope.area!.id, palette)
                : palette.accent,
          ),
          const SizedBox(height: 16),
          Text(message, style: palette.label, textAlign: TextAlign.center),
        ],
      );
    }
    if (scope == null && (_library.inFolder || _library.byDay)) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _library.byDay
                ? Icons.calendar_today_outlined
                : Icons.folder_open_rounded,
            size: 42,
            color:
                _library.folders[_library.folder]?.tint(palette) ??
                palette.accent,
          ),
          const SizedBox(height: 12),
          Text(
            _library.byDay ? s.notesNoneForDay : s.notesEmptyFolder,
            style: palette.label,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          if (_canCreate)
            FilledButton.icon(
              key: const ValueKey('notes-create-here'),
              icon: const Icon(Icons.edit_outlined),
              label: Text(s.notesCreate, textAlign: TextAlign.center),
              onPressed: _open,
            )
          else
            Text(s.notesInactiveArea, textAlign: TextAlign.center),
          if (_library.byDay && _canCreate)
            TextButton.icon(
              key: const ValueKey('notes-attach-here'),
              onPressed: _chooseExisting,
              icon: const Icon(Icons.add_link_rounded),
              label: Text(s.notesLinkExisting, textAlign: TextAlign.center),
            ),
        ],
      );
    }
    return _EmptyNotes(
      primaryKey: scope == null ? 'notes-first-create' : 'note-create',
      onCreate: _open,
      forDay: scope?.filterDay != null,
      onImport: scope == null && hasAppleServices ? _importFile : null,
    );
  }

  @override
  Widget build(BuildContext context) {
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
          constraints: BoxConstraints(maxWidth: scope == null ? 1140 : 600),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final wide =
                  scope == null &&
                  !_library.archive &&
                  constraints.maxWidth >= 850 &&
                  MediaQuery.textScalerOf(context).scale(16) <= 24;
              final body = Column(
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
                            child: _header(context, empty, sidebar: wide),
                          ),
                        ),
                        if (embedded && actions != null)
                          SliverToBoxAdapter(child: actions),
                        if (!_failed &&
                            (_library.archive ||
                                _library.directory ||
                                empty &&
                                    _library.folder != null &&
                                    _library.hasChildren(_library.folder!)))
                          SliverToBoxAdapter(
                            child: SizedBox(
                              height: JournalTabs.contentInset(context),
                            ),
                          )
                        else if (_failed || _items.isEmpty)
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
                                    scope == null
                                        ? JournalTabs.contentInset(context)
                                        : 44,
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
                              scope == null
                                  ? JournalTabs.contentInset(context)
                                  : 24 +
                                        MediaQuery.viewPaddingOf(context)
                                            .bottom,
                            ),
                            sliver: _canReorderNotes
                                ? SliverReorderableList(
                                    itemCount: _items.length,
                                    itemBuilder: _row,
                                    onReorderItem: _reorderNotes,
                                  )
                                : SliverList.builder(
                                    itemCount: _items.length,
                                    itemBuilder: _row,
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
              );
              if (!wide) return body;
              return Row(
                children: [
                  _sidebar(context),
                  VerticalDivider(width: 1, color: context.palette.border),
                  Expanded(child: body),
                ],
              );
            },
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
  fillColor: context.palette.surface,
  hintText: hint,
  hintStyle: TextStyle(color: context.palette.faint),
  prefixIcon: Icon(Icons.search_rounded, color: context.palette.faint),
  suffixIcon: clear == null
      ? null
      : IconButton(
          tooltip: Strings.of(context).notesClearSearch,
          onPressed: clear,
          icon: Icon(Icons.cancel_outlined, color: context.palette.muted),
        ),
  contentPadding: const EdgeInsets.symmetric(vertical: 13),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: BorderSide(color: context.palette.border),
  ),
  focusedBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: BorderSide(color: context.palette.accent),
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
      backgroundColor: context.palette.accent,
      foregroundColor: context.palette.onAccent,
      minimumSize: const Size.square(44),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
    ),
    onPressed: onPressed,
    icon: Icon(icon),
  );
}

class _EmptyNotes extends StatelessWidget {
  const _EmptyNotes({
    required this.primaryKey,
    required this.onCreate,
    required this.forDay,
    this.onImport,
  });
  final String primaryKey;
  final VoidCallback? onImport;
  final bool forDay;
  final VoidCallback onCreate;
  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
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
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: palette.accent.withValues(alpha: .09),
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
                          color: palette.softAccent,
                          border: Border.all(color: palette.border),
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
                          color: palette.softAccent,
                          border: Border.all(color: palette.accent, width: 1.4),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(
                          Icons.edit_note_rounded,
                          color: palette.accent,
                          size: 48,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 10,
                    top: 4,
                    child: Icon(
                      Icons.auto_awesome_rounded,
                      color: palette.gold,
                      size: 25,
                    ),
                  ),
                  Positioned(
                    left: 7,
                    bottom: 25,
                    child: Icon(
                      Icons.auto_awesome_rounded,
                      color: palette.mint,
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
          style: palette.heading.copyWith(fontSize: 24),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: short ? 510 : 320),
          child: Text(
            forDay ? s.noteLinkDayHint : s.notesEmptyBody,
            style: TextStyle(color: palette.muted, fontSize: 16, height: 1.55),
            textAlign: TextAlign.center,
          ),
        ),
        SizedBox(height: short ? 14 : 28),
        FilledButton.icon(
          key: ValueKey(primaryKey),
          style: FilledButton.styleFrom(
            minimumSize: const Size(258, 52),
            backgroundColor: palette.accent,
            foregroundColor: palette.onAccent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          onPressed: onCreate,
          icon: const Icon(Icons.edit_outlined, size: 20),
          label: Text(
            s.notesCreate,
            textAlign: TextAlign.center,
            style: palette.label.copyWith(color: palette.onAccent),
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

enum _NoteAction { pin, move, linkDay, export, unlink, delete }

class _NoteMenu extends StatelessWidget {
  const _NoteMenu({
    required this.note,
    required this.onAction,
    this.canUnlink = false,
    this.canLinkDay = false,
  });
  final bool canUnlink, canLinkDay;
  final JournalNote note;
  final ValueChanged<_NoteAction> onAction;
  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final s = Strings.of(context);
    return PopupMenuButton<_NoteAction>(
      key: ValueKey('note-menu-${note.id}'),
      color: palette.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(color: palette.border),
      ),
      onSelected: onAction,
      icon: Icon(Icons.more_horiz_rounded, color: palette.muted),
      itemBuilder: (_) => [
        for (final action in [
          _NoteAction.pin,
          _NoteAction.move,
          if (canLinkDay) _NoteAction.linkDay,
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
                    _NoteAction.move => Icons.drive_file_move_outlined,
                    _NoteAction.linkDay => Icons.calendar_month_outlined,
                    _NoteAction.export => Icons.save_alt_rounded,
                    _NoteAction.unlink => Icons.link_off_rounded,
                    _NoteAction.delete => Icons.delete_outline_rounded,
                    _NoteAction.pin =>
                      note.pinned
                          ? Icons.push_pin_rounded
                          : Icons.push_pin_outlined,
                  },
                  color: action == _NoteAction.delete
                      ? palette.danger
                      : palette.accent,
                  size: 21,
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    switch (action) {
                      _NoteAction.move => s.notesMove,
                      _NoteAction.linkDay => s.notesLinkDay,
                      _NoteAction.export => s.notesExportFile,
                      _NoteAction.unlink => s.noteUnlink,
                      _NoteAction.delete => s.notesDelete,
                      _NoteAction.pin =>
                        note.pinned ? s.notesUnpin : s.notesPin,
                    },
                    style: TextStyle(
                      color: action == _NoteAction.delete
                          ? palette.danger
                          : palette.text,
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
    this.folder,
    this.area,
    required this.onAction,
  });
  final JournalNote note;
  final VoidCallback onOpen;
  final bool choosing, canUnlink;
  final NoteFolder? folder;
  final String? area;
  final ValueChanged<_NoteAction> onAction;

  Widget _badge(
    BuildContext context,
    IconData icon,
    String value,
    Color color,
  ) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, color: color, size: 15),
      const SizedBox(width: 5),
      Flexible(
        child: Text(
          value,
          style: context.palette.meta.copyWith(color: color),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    ],
  );

  // Avoid laying out a whole imported document to display two lines.
  static String _excerpt(String text) =>
      text.length <= 512 ? text : text.characters.take(512).toString();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final pinned = note.pinned;
    final count =
        note.links.tasks.length +
        note.links.areas.length +
        note.links.days.length;
    final (icon, color) = note.links.tasks.isNotEmpty
        ? (Icons.task_alt_rounded, palette.accent)
        : note.links.areas.isNotEmpty
        ? (Icons.layers_outlined, palette.mint)
        : note.links.days.isNotEmpty
        ? (Icons.calendar_today_outlined, palette.blue)
        : (Icons.sticky_note_2_outlined, palette.accent);
    final preview = _excerpt(note.cardPreview);
    return Material(
      color: palette.surface,
      shape: RoundedRectangleBorder(
        side: pinned
            ? BorderSide(color: palette.accent.withValues(alpha: .55))
            : palette.outlined
            ? BorderSide(color: palette.border)
            : BorderSide.none,
        borderRadius: BorderRadius.circular(palette.radius),
      ),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: pinned
            ? BoxDecoration(
                image: palette.headerDecoration(
                  alignment: const Alignment(.65, -.2),
                ),
              )
            : null,
        child: Ink(
          decoration: BoxDecoration(
            gradient: pinned
                ? LinearGradient(
                    colors: [
                      palette.surface.withValues(alpha: .96),
                      palette.surface.withValues(alpha: .89),
                      palette.surface.withValues(alpha: .72),
                    ],
                    stops: const [0, .52, 1],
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
                        Icon(
                          Icons.push_pin_rounded,
                          color: palette.accent,
                          size: 18,
                        ),
                      if (pinned) const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _excerpt(note.cardTitle),
                          style: palette.heading.copyWith(
                            fontSize: pinned ? 21 : 17,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (choosing)
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Icon(
                            Icons.add_link_rounded,
                            color: palette.accent,
                          ),
                        )
                      else
                        _NoteMenu(
                          note: note,
                          onAction: onAction,
                          canUnlink: canUnlink,
                          canLinkDay: true,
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
                              color: pinned ? palette.text : palette.muted,
                              height: 1.45,
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        if (folder != null ||
                            area != null ||
                            note.links.days.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 7),
                            child: Wrap(
                              spacing: 12,
                              runSpacing: 5,
                              children: [
                                if (folder != null)
                                  _badge(
                                    context,
                                    Icons.folder_outlined,
                                    folder!.name,
                                    folder!.tint(palette),
                                  ),
                                if (area != null)
                                  _badge(
                                    context,
                                    Icons.layers_outlined,
                                    area!,
                                    palette.mint,
                                  ),
                                if (note.links.days.isNotEmpty)
                                  _badge(
                                    context,
                                    Icons.calendar_today_outlined,
                                    DateFormat.yMMMd(
                                      Strings.of(context).localeName,
                                    ).format(note.links.days.first),
                                    palette.blue,
                                  ),
                              ],
                            ),
                          ),
                        Row(
                          children: [
                            Icon(icon, size: 16, color: color),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                _timestamp(context, note.updatedAt),
                                style: palette.meta.copyWith(
                                  color: pinned ? palette.muted : palette.faint,
                                ),
                              ),
                            ),
                            if (note.checklistTotal > 0) ...[
                              const SizedBox(width: 8),
                              Icon(
                                Icons.checklist_rounded,
                                size: 17,
                                color: palette.mint,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                '${note.checklistDone}/${note.checklistTotal}',
                                style: palette.meta.copyWith(
                                  color: palette.mint,
                                ),
                              ),
                            ],
                            if (count > 0) ...[
                              const SizedBox(width: 8),
                              Icon(
                                Icons.attach_file_rounded,
                                size: 16,
                                color: palette.accent,
                              ),
                              Text(
                                '$count',
                                style: palette.meta.copyWith(
                                  color: palette.accent,
                                ),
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
