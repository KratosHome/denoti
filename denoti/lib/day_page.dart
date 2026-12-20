import 'dart:io';
import 'dart:math' as math;

import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import 'build_info.dart';
import 'data/journal_store.dart';
import 'l10n/generated/strings.dart';
import 'ui/app_theme.dart';
import 'ui/theme_picker.dart';
import 'ui/area_card.dart';
import 'ui/area_settings.dart';
import 'ui/area_style.dart';
import 'ui/counter_history.dart';
import 'ui/cycle_card.dart';
import 'ui/day_actions.dart';
import 'ui/day_media.dart';
import 'ui/day_goal.dart';
import 'ui/emoji_counter.dart';
import 'ui/insights.dart' show showOlderDrafts;
import 'ui/keyboard_dismiss.dart';
import 'ui/notes_page.dart' show AreaNotesButton, DayNotesButton;
import 'ui/period_history.dart';
import 'ui/plans_page.dart' show AreaTasks;
import 'ui/tracker_settings.dart';

class DayPage extends StatefulWidget {
  const DayPage({
    super.key,
    this.scrollController,
    this.keyboardVisible = false,
    this.goalRevision = 0,
    this.onGoals,
    this.onGoalsChanged,
    this.onOpenTask,
    required this.store,
    required this.today,
    required this.selected,
    required this.onSelect,
    required this.onSave,
    required this.areaRevision,
    required this.onAreasChanged,
  });

  final JournalStore store;
  final bool keyboardVisible;
  final ScrollController? scrollController;
  final DateTime today, selected;
  final ValueChanged<DateTime> onSelect;
  final ValueChanged<PlanOccurrence>? onOpenTask;
  final VoidCallback onSave, onAreasChanged;
  final int areaRevision, goalRevision;
  final VoidCallback? onGoals, onGoalsChanged;

  @override
  State<DayPage> createState() => _DayPageState();
}

class _DayPageState extends State<DayPage> {
  TextStyle get _title => TextStyle(
    color: context.palette.text,
    fontSize: 17,
    fontWeight: FontWeight.w700,
  );

  final _noteFocus = FocusNode();
  final _creationNotice = GlobalKey();
  Area? _created;
  final _drafts = <DateTime, DaySnapshot>{};
  Map<DateTime, DaySnapshot> _saved = {};
  final _failedWrites = <DateTime, bool>{};
  List<DateTime> _olderDrafts = const [];
  int _formRevision = 0;
  bool _editing = false;
  List<Area> _areas = const [];
  TrackerSettings _settings = const TrackerSettings();
  List<Period> _periods = const [];
  bool _counterVisible = false;
  late List<DateTime> _dates;
  Map<DateTime, int> _noteCounts = const {};
  final _areaNoteCounts = ValueNotifier<Map<String, int>>(const {});
  bool _error = false;
  Strings get s => Strings.of(context);
  DateTime get _day => widget.selected;
  DaySnapshot get _current =>
      _drafts[_day] ?? _saved[_day] ?? const DaySnapshot();
  Entry get _entry => _current.entry;
  bool get _dirty => _drafts.containsKey(_day);
  bool _visible(DaySnapshot? day) =>
      day != null &&
      (day.hasJournalEntry ||
          (_counterVisible && day.tracking.count > 0) ||
          (_settings.cycle && day.tracking.hasCycleData));

  @override
  void initState() {
    super.initState();
    widget.store.noteDaysRevision.addListener(_refreshNotes);
    widget.store.noteAreasRevision.addListener(_readAreaNoteCounts);
    _readAreaNoteCounts();
    _load();
  }

  @override
  void dispose() {
    widget.store.noteDaysRevision.removeListener(_refreshNotes);
    widget.store.noteAreasRevision.removeListener(_readAreaNoteCounts);
    _areaNoteCounts.dispose();
    _noteFocus.dispose();
    super.dispose();
  }

  void _editNote() {
    setState(() => _editing = true);
    _noteFocus.requestFocus();
    final field = _noteFocus.context;
    if (field != null) {
      Scrollable.ensureVisible(
        field,
        alignment: .35,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  void didUpdateWidget(covariant DayPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.store != oldWidget.store) {
      oldWidget.store.noteDaysRevision.removeListener(_refreshNotes);
      widget.store.noteDaysRevision.addListener(_refreshNotes);
      oldWidget.store.noteAreasRevision.removeListener(_readAreaNoteCounts);
      widget.store.noteAreasRevision.addListener(_readAreaNoteCounts);
      _readAreaNoteCounts();
      _drafts.clear();
      _failedWrites.clear();
      _formRevision++;
    }
    if (widget.selected != oldWidget.selected ||
        widget.store != oldWidget.store) {
      _editing = false;
      _created = null;
    }
    if (widget.today != oldWidget.today ||
        widget.store != oldWidget.store ||
        widget.areaRevision != oldWidget.areaRevision) {
      _load();
    }
  }

  void _refreshNotes() => setState(_readNoteCounts);

  void _readAreaNoteCounts() {
    try {
      _areaNoteCounts.value = widget.store.noteCountsByArea();
    } on Object {
      _areaNoteCounts.value = const {};
    }
  }

  void _readNoteCounts() {
    try {
      _noteCounts = widget.store.noteCountsBetween(_dates.first, _dates.last);
    } on Object {
      _noteCounts = const {};
    }
  }

  void _load() {
    final now = widget.today;
    _dates = List.generate(
      6,
      (i) => DateTime(now.year, now.month, now.day - 5 + i),
    );
    try {
      final store = widget.store;
      _readNoteCounts();
      _areas = store.listAreas();
      if (!_areas.contains(_created)) _created = null;
      _settings = store.trackerSettings;
      _counterVisible =
          _settings.counter && _areas.any((a) => a.id == 'love' && a.visible);
      _periods = _settings.cycle ? store.periods() : const [];
      final notes = store.readBetween(_dates.first, now);
      final details = store.readAreasBetween(_dates.first, now);
      final tracking = store.readTracking(_dates.first, now);
      final attachments = store.readAttachments(_dates.first, now);
      _saved = {
        for (final date in {...notes.keys, ...tracking.keys})
          date: DaySnapshot(
            entry: notes[date] ?? (mood: null, note: ''),
            areas: details[date] ?? const {},
            tracking: tracking[date] ?? const TrackDay(),
            attachments: attachments[date] ?? const [],
          ),
      };
      _olderDrafts = store.olderJournalDraftDates(_dates.first);
      final stored = store.readDrafts(_dates.first, now);
      // A failed write is still editable. Never overwrite the user's current
      // text with an older disk copy when returning from settings.
      for (final day in _dates) {
        final pending = _failedWrites.containsKey(day);
        final draft = pending ? _drafts[day] : stored[day];
        final original = _saved[day] ?? const DaySnapshot();
        final value = draft?.reconciled(
          saved: original,
          areas: _areas,
          cycle: _settings.cycle,
          counter: _counterVisible,
        );
        if (value == null || value.sameAs(original)) {
          _drafts.remove(day);
        } else {
          _drafts[day] = value;
        }
        final retained = _drafts[day];
        if (pending ||
            (draft != null && (retained == null || !draft.sameAs(retained)))) {
          _persist(day);
        }
      }
      _drafts.removeWhere(
        (date, _) => !_dates.contains(date) && !_failedWrites.containsKey(date),
      );
      _error = false;
    } on Object {
      _error = true;
    }
  }

  // Persist the individual date immediately. iOS can terminate a suspended
  // process without sending another lifecycle callback.
  void _persist(DateTime date) {
    try {
      final draft = _drafts[date];
      if (draft == null) {
        widget.store.discardDraft(date);
      } else {
        widget.store.writeDraft(date, draft);
        _drafts[date] = draft.stored;
      }
      _failedWrites.remove(date);
    } on Object catch (error) {
      _failedWrites[date] = JournalStore.isStorageFull(error);
    }
  }

  void _update(DaySnapshot next) {
    if (!_dates.contains(_day) || next.sameAs(_current)) return;
    _setDraft(_day, next, _saved[_day] ?? const DaySnapshot());
  }

  void _setDraft(DateTime date, DaySnapshot next, DaySnapshot saved) {
    final expired = date.isBefore(_dates.first);
    setState(() {
      if (next.sameAs(saved)) {
        _drafts.remove(date);
      } else {
        _drafts[date] = next;
      }
      _persist(date);
      if (expired && !_failedWrites.containsKey(date)) {
        _drafts.remove(date);
        _olderDrafts = [
          if (!next.sameJournalAs(saved)) date,
          ..._olderDrafts.where((d) => d != date),
        ]..sort((a, b) => b.compareTo(a));
      }
    });
    if (expired) {
      if (_failedWrites[date] case final full?) {
        _notify(full ? s.mediaNoSpace : s.dayDraftError);
      } else if (_olderDrafts.contains(date)) {
        _notify(s.dayOlderDrafts);
      }
    }
  }

  Future<void> _actions() async {
    FocusScope.of(context).unfocus();
    final date = _day;
    final action = await chooseDayAction(
      context,
      date: date,
      hasDraft: _dirty,
      hasEntry: _saved[date]?.hasJournalEntry == true,
      hasOlderDrafts: _olderDrafts.isNotEmpty,
    );
    if (!mounted || action == null || date != _day) return;
    if (action == DayAction.olderDrafts) {
      await showOlderDrafts(context, widget.store, _olderDrafts);
      return;
    }
    await _confirmChange(action);
  }

  Future<void> _confirmChange(DayAction action) async {
    final date = _day;
    final confirmed = await confirmDayAction(context, date, action);
    if (!mounted || !confirmed || date != _day || !_dates.contains(date)) {
      return;
    }
    final deleting = action == DayAction.delete;
    try {
      if (deleting) {
        widget.store.deleteDay(date);
      } else {
        widget.store.discardDraft(date);
      }
    } on Object {
      _notify(deleting ? s.dayDeleteError : s.saveError);
      return;
    }
    setState(() {
      _drafts.remove(date);
      _failedWrites.remove(date);
      _editing = false;
      // Recreate the input controllers so undo cannot bring back discarded text.
      _formRevision++;
      if (deleting) {
        final private = _saved.remove(date)?.tracking;
        if (private != null && !private.isEmpty) {
          _saved[date] = DaySnapshot(tracking: private);
        }
      }
    });
    if (deleting) {
      widget.onSave();
      _notify(s.dayDeleted);
    }
  }

  void _updateArea(Area area, AreaEntry value) {
    final areas = {..._current.areas};
    if (value.isEmpty) {
      areas.remove(area.id);
    } else {
      areas[area.id] = value;
    }
    _update(_current.copyWith(areas: areas));
  }

  Future<void> _addArea() async {
    final area = await addArea(context, widget.store, widget.onAreasChanged);
    if (!mounted || area == null) return;
    setState(() => _created = area);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final notice = _creationNotice.currentContext;
      if (notice == null) return;
      Scrollable.ensureVisible(
        notice,
        duration: MediaQuery.disableAnimationsOf(notice)
            ? Duration.zero
            : const Duration(milliseconds: 240),
        curve: Curves.easeOut,
      );
    });
  }

  void _updateTracking(TrackDay value) =>
      _update(_current.copyWith(tracking: value));

  void _periodsChanged() {
    widget.onAreasChanged();
    refreshTrackReminder(context, widget.store);
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_dates.contains(_day) || !_dirty) return;
    final snapshot = _current;
    final date = _day;
    final clearing =
        !snapshot.hasJournalEntry && _saved[date]?.hasJournalEntry == true;
    if (clearing) {
      final ok = await confirmDayAction(context, date, DayAction.delete);
      if (!mounted ||
          !ok ||
          _day != date ||
          !_dates.contains(date) ||
          !_current.sameAs(snapshot)) {
        return;
      }
    }
    try {
      widget.store.saveDay(
        _day,
        snapshot.entry,
        snapshot.areas,
        tracking: snapshot.tracking,
        attachments: snapshot.attachments,
      );
    } on Object catch (error) {
      _notify(JournalStore.isStorageFull(error) ? s.mediaNoSpace : s.saveError);
      return;
    }
    setState(() {
      if (snapshot.hasJournalEntry || !snapshot.tracking.isEmpty) {
        _saved[_day] = snapshot.stored;
      } else {
        _saved.remove(_day);
      }
      _drafts.remove(_day);
      _failedWrites.remove(_day);
      _editing = false;
      _created = null;
      if (clearing) _formRevision++;
    });
    widget.onSave();
    // In landscape the save bar already confirms success. A floating
    // message here would cover the button for editing the saved day.
    if (clearing || MediaQuery.sizeOf(context).height >= 500) {
      _notify(clearing ? s.dayDeleted : s.saved);
    }
  }

  void _notify(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(text), duration: const Duration(seconds: 2)),
      );
  }

  Widget _dateTile(DateTime date, int offset) {
    final active = date == _day;
    final saved = _saved[date] ?? const DaySnapshot();
    final draft = _drafts[date]?.sameJournalAs(saved) == false;
    final filled = saved.hasJournalEntry;
    final count = _noteCounts[date] ?? 0;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Semantics(
          selected: active,
          label: [
            DateFormat.MMMMd(s.localeName).format(date),
            if (count > 0) '${s.notesForDay} · $count',
          ].join(', '),
          value: draft
              ? s.draft
              : filled
              ? s.savedState
              : null,
          child: Material(
            color: active ? context.palette.accent : context.palette.field,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(context.palette.radius * .7),
              side: BorderSide(
                color: active ? context.palette.accent : context.palette.border,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              key: ValueKey('day-$offset'),
              onTap: () {
                FocusScope.of(context).unfocus();
                ScaffoldMessenger.of(context).clearSnackBars();
                widget.onSelect(date);
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 2),
                child: Column(
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        DateFormat.E(s.localeName).format(date),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: active
                              ? context.palette.onAccent
                              : context.palette.muted,
                        ),
                      ),
                    ),
                    Text(
                      DateFormat.d(s.localeName).format(date),
                      style: _title.copyWith(
                        color: active
                            ? context.palette.onAccent
                            : context.palette.text,
                      ),
                    ),
                    SizedBox(
                      height: 11,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (draft || filled || count == 0)
                            CircleAvatar(
                              radius: 2.5,
                              backgroundColor: draft
                                  ? (active
                                        ? context.palette.onAccent
                                        : context.palette.gold)
                                  : filled
                                  ? (active
                                        ? context.palette.onAccent
                                        : context.palette.mint)
                                  : Colors.transparent,
                            ),
                          if (count > 0) ...[
                            if (draft || filled) const SizedBox(width: 4),
                            Icon(
                              Icons.sticky_note_2_rounded,
                              key: ValueKey('day-notes-marker-$offset'),
                              size: 11,
                              color: active
                                  ? context.palette.onAccent
                                  : context.palette.blue,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _header() {
    final prefix = _day == _dates.last
        ? '${s.today} · '
        : _day == _dates[4]
        ? '${s.yesterday} · '
        : '';
    return Padding(
      padding: const EdgeInsets.only(top: 9, bottom: 17),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          s.myDay,
                          style: _title.copyWith(
                            fontSize: 29,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: context.palette.background.withValues(
                              alpha: .85,
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${s.buildLabel} $buildVersion',
                            key: const ValueKey('day-build'),
                            style: TextStyle(
                              color: context.palette.text,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (_drafts[_day]?.sameJournalAs(
                              _saved[_day] ?? const DaySnapshot(),
                            ) ==
                            false)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: 6,
                              horizontal: 10,
                            ),
                            constraints: const BoxConstraints(maxWidth: 120),
                            decoration: BoxDecoration(
                              color: context.palette.surface,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: context.palette.gold.withValues(
                                  alpha: .48,
                                ),
                              ),
                            ),
                            child: Text(
                              s.draft,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: context.palette.gold,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                      ],
                    ),
                    Text(
                      '$prefix${DateFormat.MMMMd(s.localeName).format(_day)}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: context.palette.text,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                key: const ValueKey('day-theme'),
                tooltip: s.themeTitle,
                icon: const Icon(Icons.palette_outlined),
                style: IconButton.styleFrom(
                  backgroundColor: context.palette.surface.withValues(
                    alpha: .91,
                  ),
                  foregroundColor: context.palette.accent,
                  minimumSize: const Size.square(44),
                ),
                onPressed: () => showThemePicker(context),
              ),
              if (_dirty ||
                  _saved[_day]?.hasJournalEntry == true ||
                  _olderDrafts.isNotEmpty)
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 6),
                  child: IconButton(
                    key: const ValueKey('day-actions'),
                    tooltip: s.dayActions,
                    icon: const Icon(Icons.more_horiz_rounded),
                    style: IconButton.styleFrom(
                      backgroundColor: context.palette.surface.withValues(
                        alpha: .91,
                      ),
                      foregroundColor: context.palette.text,
                    ),
                    onPressed: _actions,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              for (var i = 0; i < _dates.length; i++)
                _dateTile(_dates[i], 5 - i),
            ],
          ),
        ],
      ),
    );
  }

  Widget _mainFields() {
    final mood = _entry.mood;
    final date = _day;
    final store = widget.store;
    final original = _current;
    final saved = _saved[date] ?? const DaySnapshot();
    return Column(
      key: ValueKey(('main', _day, _formRevision)),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        JournalCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 4,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(s.moodTitle, style: _title),
                  if (mood != null)
                    Text(
                      ratingLabel(s, AreaScale.faces, mood),
                      style: TextStyle(
                        color: context.palette.accent,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              RatingRow(
                scale: AreaScale.faces,
                rating: mood,
                onChanged: (value) => _update(
                  _current.copyWith(entry: (mood: value, note: _entry.note)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        JournalCard(
          child: DayMedia(
            store: store,
            day: date,
            attachments: original.attachments,
            voiceDraftSaved:
                !_failedWrites.containsKey(date) &&
                original.attachments.any(
                  (a) =>
                      a.kind == AttachmentKind.voice &&
                      !saved.attachments.contains(a),
                ),
            onChanged: (kind, value) {
              if (!mounted || store != widget.store) return;
              // The oldest editable day can move to the archive at midnight.
              final draft = _drafts[date] ?? _saved[date] ?? original;
              _setDraft(
                date,
                draft.copyWith(
                  attachments: [
                    for (final file in draft.attachments)
                      if (file.kind != kind) file,
                    ?value,
                  ],
                ),
                _saved[date] ?? saved,
              );
            },
            textField: TextFormField(
              key: const ValueKey('day-note'),
              focusNode: _noteFocus,
              initialValue: _entry.note,
              minLines: 3,
              maxLines: 9,
              textCapitalization: TextCapitalization.sentences,
              cursorColor: context.palette.accent,
              style: TextStyle(
                color: context.palette.text,
                fontSize: 16,
                height: 1.5,
              ),
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: s.noteHint,
                hintStyle: TextStyle(color: context.palette.faint),
                isCollapsed: true,
              ),
              onChanged: (text) => _update(
                _current.copyWith(entry: (mood: _entry.mood, note: text)),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        DayNotesButton(
          store: store,
          day: date,
          count: _noteCounts[date] ?? 0,
          showDate: false,
        ),
      ],
    );
  }

  // The expanded editor is a separate route. Share the page's single query
  // with its button and keep the date it opened on, including at midnight.
  Widget _areaNotes(Area area, DateTime day) => ValueListenableBuilder(
    valueListenable: _areaNoteCounts,
    builder: (_, counts, _) => AreaNotesButton(
      store: widget.store,
      area: area,
      day: day,
      count: counts[area.id] ?? 0,
    ),
  );

  (JournalStore, DateTime, int)? _tasksFor;
  Map<String, List<PlanOccurrence>> _areaTasks = {};

  // One query across all cards. Editing a journal field must not expand
  // every recurrence rule again on each keystroke.
  List<PlanOccurrence> _tasks(String areaId, int revision) {
    final key = (widget.store, _day, revision);
    if (_tasksFor != key) {
      _areaTasks = {};
      try {
        for (final task in widget.store.plansBetween(_day, _day)) {
          if (task.done) continue;
          if (task.plan.areaId case final id?) {
            (_areaTasks[id] ??= []).add(task);
          }
        }
        _tasksFor = key;
      } on Object {
        // Keep the day editable if a schedule cannot be loaded.
        _tasksFor = null;
      }
    }
    return _areaTasks[areaId] ?? const [];
  }

  Widget _areaFields() => Column(
    key: ValueKey(('areas', _day, _formRevision)),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 5,
        children: [
          Text(
            s.areas,
            style: _title.copyWith(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          TextButton.icon(
            key: const ValueKey('manage-areas'),
            icon: const Icon(Icons.tune_rounded, size: 18),
            label: Text(
              s.manage,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
            style: TextButton.styleFrom(
              foregroundColor: context.palette.accent,
              padding: const EdgeInsets.symmetric(horizontal: 4),
            ),
            onPressed: () =>
                manageAreas(context, widget.store, widget.onAreasChanged),
          ),
        ],
      ),
      for (final area in _areas)
        if (area.visible) ...[
          if (area.id == _created?.id)
            AreaCreatedNotice(
              key: _creationNotice,
              area: area,
              onDismiss: () => setState(() => _created = null),
            ),
          Padding(
            key: ValueKey('card-${area.id}'),
            padding: const EdgeInsets.only(bottom: 12),
            child: area.id == 'cycle'
                ? CycleCard(
                    key: const ValueKey('cycle-card'),
                    store: widget.store,
                    day: _day,
                    today: widget.today,
                    periods: _periods,
                    settings: _settings,
                    entry: _current.tracking,
                    onChanged: _updateTracking,
                    onPeriodsChanged: _periodsChanged,
                    onHistory: () => showPeriodHistory(
                      context,
                      widget.store,
                      _periodsChanged,
                      initialDay: _day,
                    ),
                    onEdit: () => showTrackerSettings(
                      context,
                      widget.store,
                      widget.onAreasChanged,
                    ),
                  )
                : AreaCard(
                    day: _day,
                    store: widget.store,
                    tasks: ValueListenableBuilder(
                      valueListenable: widget.store.workRevision,
                      builder: (_, revision, _) => AreaTasks(
                        store: widget.store,
                        items: _tasks(area.id, revision),
                        onOpen: widget.onOpenTask,
                      ),
                    ),
                    area: area,
                    notes: _areaNotes(area, _day),
                    entry:
                        _current.areas[area.id] ?? AreaEntry(scale: area.scale),
                    counter: area.id == 'love' && _counterVisible
                        ? EmojiCounter(
                            emoji: _settings.emoji,
                            value: _current.tracking.count,
                            onChanged: (value) => _updateTracking(
                              _current.tracking.copyWith(count: value),
                            ),
                            onHistory: () => showCounterHistory(
                              context,
                              widget.store,
                              widget.onAreasChanged,
                              initialDay: _day,
                            ),
                          )
                        : null,
                    onChanged: (v) => _updateArea(area, v),
                    onEdit: () => editArea(
                      context,
                      widget.store,
                      widget.onAreasChanged,
                      area: area,
                    ),
                  ),
          ),
        ],
      if (_created case final area? when !area.visible)
        AreaCreatedNotice(
          key: _creationNotice,
          area: area,
          onDismiss: () => setState(() => _created = null),
        ),
      FilledButton.icon(
        key: const ValueKey('add-area'),
        onPressed: _addArea,
        icon: const Icon(Icons.add_rounded),
        label: Text(s.addArea),
        style: FilledButton.styleFrom(
          backgroundColor: context.palette.raised,
          foregroundColor: context.palette.accent,
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            fontFamily: 'Manrope',
          ),
        ),
      ),
      DayGoalCard(
        store: widget.store,
        day: widget.today,
        onGoals: widget.onGoals,
        onChanged: widget.onGoalsChanged,
        revision: (
          widget.areaRevision,
          widget.goalRevision,
          _day,
          _saved[_day],
        ),
      ),
    ],
  );

  Widget _saveBar(bool keyboard, {bool side = false}) {
    final original = _saved[_day];
    final saved = !_dirty && !_editing && _visible(original);
    final changedPrivate =
        _current.tracking != (original?.tracking ?? const TrackDay());
    final clearing =
        _dirty &&
        !_current.hasJournalEntry &&
        original?.hasJournalEntry == true;
    final canSave =
        _dirty &&
        (_current.hasJournalEntry || changedPrivate || clearing) &&
        _current.valid;
    final height = keyboard ? 44.0 : 52.0;
    final style = FilledButton.styleFrom(
      minimumSize: Size(0, height),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(context.palette.radius * .8),
      ),
      backgroundColor: clearing
          ? context.palette.danger
          : context.palette.accent,
      foregroundColor: context.palette.onAccent,
      disabledBackgroundColor: context.palette.softAccent,
      disabledForegroundColor: context.palette.muted,
      textStyle: const TextStyle(
        fontFamily: 'Manrope',
        fontSize: 16,
        fontWeight: FontWeight.w700,
      ),
    );
    return Container(
      decoration: BoxDecoration(
        color: context.palette.background,
        border: Border(top: BorderSide(color: context.palette.border)),
      ),
      padding: EdgeInsets.symmetric(vertical: keyboard ? 5 : 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_failedWrites[_day] case final full?)
            Semantics(
              liveRegion: true,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      full ? s.mediaNoSpace : s.dayDraftError,
                      style: TextStyle(
                        fontSize: 13,
                        color: context.palette.danger,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: s.retry,
                    onPressed: () => setState(() => _persist(_day)),
                    icon: const Icon(Icons.refresh_rounded),
                  ),
                ],
              ),
            ),
          if (_dirty && !_current.valid)
            Semantics(
              liveRegion: true,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  s.dayInvalidFields,
                  style: TextStyle(fontSize: 13, color: context.palette.danger),
                ),
              ),
            ),
          Row(
            children: [
              if (saved) ...[
                Expanded(
                  child: Row(
                    children: [
                      Icon(
                        Icons.check_circle_outline_rounded,
                        color: context.palette.mint,
                        size: 21,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          s.savedState,
                          style: TextStyle(
                            color: context.palette.mint,
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    key: const ValueKey('edit-day'),
                    style: style,
                    onPressed: _editNote,
                    icon: MediaQuery.textScalerOf(context).scale(16) <= 18
                        ? const Icon(Icons.edit_outlined, size: 18)
                        : null,
                    label: Text(s.dayEdit, textAlign: TextAlign.center),
                  ),
                ),
              ] else ...[
                if (_editing && !_dirty)
                  IconButton(
                    tooltip: s.cancel,
                    onPressed: () {
                      FocusScope.of(context).unfocus();
                      setState(() => _editing = false);
                    },
                    icon: const Icon(Icons.close_rounded),
                  ),
                Expanded(
                  child: FilledButton(
                    key: const ValueKey('save-day'),
                    onPressed: canSave ? _save : null,
                    style: style,
                    child: Text(
                      clearing ? s.dayDelete : s.save,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
              if (keyboard && !side) ...[
                const SizedBox(width: 8),
                const KeyboardDismissButton(),
              ],
            ],
          ),
          if (keyboard && side) ...[
            const SizedBox(height: 4),
            const KeyboardDismissButton(),
          ],
        ],
      ),
    );
  }

  Widget _scroll(List<Widget> children, {bool isSide = false}) =>
      SingleChildScrollView(
        controller: isSide ? null : widget.scrollController,
        primary: false,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.only(top: isSide ? 7 : 0, bottom: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      );

  Widget _journal(bool wide, bool keyboard, double available, bool sideSave) {
    final pin =
        !keyboard &&
        available >= 450 &&
        MediaQuery.textScalerOf(context).scale(16) <= 21;
    final expanded = Expanded(
      child: _scroll([
        if (!pin && !keyboard) _header(),
        _mainFields(),
        if (!wide) ...[const SizedBox(height: 12), _areaFields()],
      ]),
    );
    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (pin) _header(),
        expanded,
        if (!sideSave) _saveBar(keyboard),
      ],
    );
    return Row(
      children: [
        Expanded(child: column),
        if (sideSave) ...[
          const SizedBox(width: 14),
          SizedBox(
            width: 150,
            child: SingleChildScrollView(
              primary: false,
              child: _saveBar(keyboard, side: true),
            ),
          ),
        ] else if (wide) ...[
          const SizedBox(width: 24),
          Expanded(child: _scroll([_areaFields()], isSide: true)),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final keyboard = widget.keyboardVisible;
    final safeBottom = MediaQuery.viewPaddingOf(context).bottom;
    final nav = keyboard
        ? 0.0
        : Platform.isIOS
        ? safeBottom + 66
        : math.max(safeBottom, 14.0) + 64;
    final top = MediaQuery.paddingOf(context).top;
    return Stack(
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: 164 + top,
          child: const JournalLandscape(),
        ),
        SafeArea(
          bottom: false,
          child: LayoutBuilder(
            builder: (context, size) {
              final sideSave =
                  keyboard && size.maxHeight < 240 && size.maxWidth >= 520;
              final wide =
                  !sideSave &&
                  size.maxWidth >= 810 &&
                  MediaQuery.sizeOf(context).height >= 500;
              final margin = size.maxWidth < 370 ? 14.0 : 20.0;
              return Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: wide
                        ? 1000
                        : sideSave
                        ? 740
                        : 560,
                  ),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(margin, 0, margin, nav),
                    child: _error
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(s.readError),
                                TextButton(
                                  onPressed: () => setState(_load),
                                  child: Text(s.retry),
                                ),
                              ],
                            ),
                          )
                        : _journal(
                            wide,
                            keyboard,
                            size.maxHeight - nav,
                            sideSave,
                          ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class JournalLandscape extends StatelessWidget {
  const JournalLandscape({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1000),
        child: LayoutBuilder(
          builder: (context, box) {
            final wide = box.maxWidth > 580;
            return Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  p.image,
                  matchTextDirection: true,
                  alignment: const Alignment(.65, -.28),
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: AlignmentDirectional.centerStart,
                      end: AlignmentDirectional.centerEnd,
                      colors: [
                        p.background.withValues(alpha: wide ? 1 : .92),
                        p.background.withValues(alpha: .77),
                        p.background.withValues(alpha: 0),
                        if (wide) p.background.withValues(alpha: 0),
                        if (wide) p.background,
                      ],
                      stops: wide
                          ? const [0, .22, .54, .90, 1]
                          : const [0, .32, .76],
                    ),
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        p.background.withValues(alpha: .50),
                        p.background.withValues(alpha: 0),
                        p.background.withValues(alpha: .10),
                        p.background,
                      ],
                      stops: const [0, .22, .5, 1],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
