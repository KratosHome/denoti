import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/rendering.dart' show RenderProxyBox;
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import 'build_info.dart';
import 'data/journal_store.dart';
import 'health/health_summary.dart';
import 'l10n/generated/strings.dart';
import 'startup_trace.dart';
import 'ui/app_theme.dart';
import 'ui/theme_picker.dart';
import 'ui/tabs.dart';
import 'ui/area_card.dart';
import 'ui/area_settings.dart';
import 'ui/area_style.dart';
import 'ui/counter_history.dart';
import 'ui/cycle_card.dart';
import 'ui/day_actions.dart';
import 'ui/day_clock.dart';
import 'ui/day_media.dart';
import 'ui/day_goal.dart';
import 'ui/emoji_counter.dart';
import 'ui/insights.dart' show showOlderDrafts;
import 'ui/journal_loading.dart';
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
    this.active = true,
    this.goalRevision = 0,
    this.onGoals,
    this.onGoalsChanged,
    this.onOpenTask,
    this.healthRecords,
    this.healthSummary,
    required this.store,
    required this.today,
    required this.selected,
    required this.onSelect,
    required this.onProgressChanged,
    required this.areaRevision,
    required this.onAreasChanged,
  });

  final JournalStore store;
  final bool keyboardVisible, active;
  final ScrollController? scrollController;
  final DateTime today, selected;
  final ValueChanged<DateTime> onSelect;
  final ValueChanged<PlanOccurrence>? onOpenTask;
  final Widget Function(String area, AreaEntry? Function() readEntry)?
  healthRecords;
  final HealthDaySummary? healthSummary;
  final VoidCallback onProgressChanged, onAreasChanged;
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

  final _fullDay = ValueNotifier(false);
  DayWorkSnapshot? _initialWork;
  DayGoalData? _initialGoals;
  final _creationNotice = GlobalKey();
  final _note = TextEditingController();
  final _entryRevisions = <DateTime, int>{};
  Area? _created;
  final _drafts = <DateTime, DaySnapshot>{};
  Map<DateTime, DaySnapshot> _saved = {};
  final _failedWrites = <DateTime, bool>{};
  List<DateTime> _olderDrafts = const [];
  int _formRevision = 0;
  List<Area> _areas = const [];
  TrackerSettings _settings = const TrackerSettings();
  List<Period> _periods = const [];
  bool _counterVisible = false;
  late List<DateTime> _dates;
  Map<DateTime, int> _noteCounts = const {};
  final _areaNoteCounts = ValueNotifier<Map<String, int>>(const {});
  Timer? _retry;
  bool _waitingForRead = false;
  final _deferredDrafts = <DateTime>{};
  bool _error = false;
  Strings get s => Strings.of(context);
  DateTime get _day => widget.selected;
  DaySnapshot get _current =>
      _drafts[_day] ?? _saved[_day] ?? const DaySnapshot();
  Entry get _entry => _current.entry;
  bool get _dirty => _drafts.containsKey(_day);

  @override
  void initState() {
    super.initState();
    widget.store.noteDaysRevision.addListener(_refreshNotes);
    widget.store.noteSourcesRevision.addListener(_sourceChanged);
    widget.store.noteAreasRevision.addListener(_readAreaNoteCounts);
    _load();
  }

  @override
  void dispose() {
    _retry?.cancel();
    widget.store.noteDaysRevision.removeListener(_refreshNotes);
    widget.store.noteSourcesRevision.removeListener(_sourceChanged);
    widget.store.noteAreasRevision.removeListener(_readAreaNoteCounts);
    _fullDay.dispose();
    _areaNoteCounts.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant DayPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.store != oldWidget.store) {
      oldWidget.store.noteSourcesRevision.removeListener(_sourceChanged);
      widget.store.noteSourcesRevision.addListener(_sourceChanged);
      oldWidget.store.noteDaysRevision.removeListener(_refreshNotes);
      widget.store.noteDaysRevision.addListener(_refreshNotes);
      oldWidget.store.noteAreasRevision.removeListener(_readAreaNoteCounts);
      widget.store.noteAreasRevision.addListener(_readAreaNoteCounts);
      _drafts.clear();
      _failedWrites.clear();
      _deferredDrafts.clear();
      _formRevision++;
    }
    if (widget.selected != oldWidget.selected ||
        widget.store != oldWidget.store) {
      _created = null;
    }
    if (widget.today != oldWidget.today ||
        widget.store != oldWidget.store ||
        widget.areaRevision != oldWidget.areaRevision) {
      _load(refreshAreas: widget.store != oldWidget.store);
    } else if (widget.selected != oldWidget.selected) {
      _note.text = _entry.note;
    }
  }

  void _sourceChanged() {
    setState(() => _load());
    widget.onProgressChanged();
  }

  void _refreshNotes() => setState(_readNoteCounts);

  void _refreshSourceCounts(DaySnapshot before, DaySnapshot after) {
    final areasChanged =
        !identical(before.areas, after.areas) &&
        {...before.areas.keys, ...after.areas.keys}.any(
          (id) =>
              (before.areas[id]?.note.trim().isNotEmpty ?? false) !=
              (after.areas[id]?.note.trim().isNotEmpty ?? false),
        );
    if (areasChanged) _readAreaNoteCounts();
    if (areasChanged ||
        before.entry.note.trim().isEmpty != after.entry.note.trim().isEmpty) {
      _readNoteCounts();
    }
  }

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

  Map<DateTime, DaySnapshot> _readDay(bool refreshAreas) {
    final store = widget.store;
    final now = widget.today;
    _areas = store.listAreas();
    if (refreshAreas) _readAreaNoteCounts();
    _readNoteCounts();
    if (!_fullDay.value) {
      // The next layout mounts offscreen cards. Reuse the reads made here
      // even if a writer takes the database lock between the two frames.
      _loadTasks(store.workRevision.value);
      _initialWork = DayWorkSnapshot.read(
        store,
        _day,
        _areaTasks.values.expand((items) => items.map((item) => item.id)),
      );
      List<WeeklyGoal>? goals;
      try {
        goals = store.weeklyGoals(now);
      } on Object {
        // DayGoalCard keeps its own retry action.
      }
      _initialGoals = (goals: goals, areas: _areas);
    }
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
    return store.readDrafts(_dates.first, now, forEditing: true);
  }

  void _load({bool refreshAreas = false, int attempt = 0}) {
    _retry?.cancel();
    _waitingForRead = false;
    final now = widget.today;
    _dates = List.generate(
      6,
      (i) => DateTime(now.year, now.month, now.day - 5 + i),
    );
    void retry() {
      _retry = Timer(Duration(milliseconds: 50 << attempt), () {
        setState(() => _load(refreshAreas: true, attempt: attempt + 1));
      });
    }

    try {
      final store = widget.store;
      final previous = _saved;
      final stored = store.readSnapshot(
        () => _readDay(refreshAreas || !_fullDay.value || _error),
      );
      _entryRevisions.clear();
      _deferredDrafts.clear();
      // A failed write is still editable. Never overwrite the user's current
      // text with an older disk copy when returning from settings.
      for (final day in _dates) {
        _entryRevisions[day] = store.noteDaysRevision.value;
        final wasInvalid = _drafts[day]?.valid == false;
        final pending = _failedWrites.containsKey(day);
        final original = _saved[day] ?? const DaySnapshot();
        var draft = pending ? _drafts[day] : stored[day];
        if (pending && draft != null) {
          draft = _mergeDay(
            draft,
            previous[day] ?? const DaySnapshot(),
            original,
          );
        }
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
        if (retained != null && retained.valid) {
          // Hiding an invalid field can restore its last good value. Only
          // finish an edit we saw become valid, never publish old drafts on launch.
          if (wasInvalid) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted &&
                  _dates.contains(day) &&
                  identical(_drafts[day], retained)) {
                _saveChanges(day, retained, _saved[day] ?? const DaySnapshot());
              }
            });
          }
          if (pending || wasInvalid) continue;
        }
        if (pending ||
            (draft != null && (retained == null || !draft.sameAs(retained)))) {
          // A reserved writer allows reads but may still block cleanup.
          // Recheck the current snapshot on retry, never delete a later edit.
          store.withoutBusyWait(
            () => _persistDraft(day, deferBusy: !pending && attempt < 5),
          );
        }
      }
      if (_deferredDrafts.isNotEmpty) retry();
      _drafts.removeWhere(
        (date, _) => !_dates.contains(date) && !_failedWrites.containsKey(date),
      );
      if (_note.text != _entry.note) _note.text = _entry.note;
      _error = false;
      if (!_fullDay.value) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          _fullDay.value = true;
          _initialWork = null;
          _initialGoals = null;
        });
      }
    } on Object catch (error) {
      if (attempt < 5 && JournalStore.isBusy(error)) {
        _waitingForRead = true;
        retry();
      } else {
        _error = true;
      }
    }
  }

  // Persist the individual date immediately. iOS can terminate a suspended
  // process without sending another lifecycle callback.
  void _persistDraft(DateTime date, {bool deferBusy = false}) {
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
      if (deferBusy && JournalStore.isBusy(error)) {
        _deferredDrafts.add(date);
        return;
      }
      _failedWrites[date] = JournalStore.isStorageFull(error);
    }
  }

  void _update(DaySnapshot next) {
    if (!_dates.contains(_day) || next.sameAs(_current)) return;
    _saveChanges(_day, next, _saved[_day] ?? const DaySnapshot());
  }

  DaySnapshot _mergeDay(
    DaySnapshot next,
    DaySnapshot saved,
    DaySnapshot latest,
  ) {
    final edit = next.entry;
    return next.copyWith(
      entry: (
        mood: edit.mood == saved.entry.mood ? latest.entry.mood : edit.mood,
        note: edit.note == saved.entry.note ? latest.entry.note : edit.note,
      ),
      areas: mergeAreaEdits(next.areas, saved.areas, latest.areas),
    );
  }

  // A sync write can precede the batched refresh. Apply only the local
  // additions, replacements and removals to the latest saved files.
  DaySnapshot _mergeAttachments(
    DateTime date,
    DaySnapshot next,
    DaySnapshot saved,
  ) {
    final latest = widget.store.readAttachments(date, date)[date] ?? const [];
    if (identical(next.attachments, saved.attachments)) {
      return next.copyWith(attachments: latest);
    }
    final files = {for (final file in latest) file.kind: file};
    for (final file in saved.attachments) {
      if (!next.attachments.contains(file)) files.remove(file.kind);
    }
    for (final file in next.attachments) {
      if (!saved.attachments.contains(file)) files[file.kind] = file;
    }
    return next.copyWith(attachments: files.values.toList());
  }

  void _saveChanges(
    DateTime date,
    DaySnapshot next,
    DaySnapshot saved, {
    bool draftOnly = false,
  }) {
    final expired = date.isBefore(_dates.first);
    // A sync write notifies the store before the shell refreshes all dates.
    // Refresh an edited date once per notification, even for invalid drafts.
    final revision = widget.store.noteDaysRevision.value;
    if (!expired && _entryRevisions[date] != revision) {
      try {
        final store = widget.store;
        final latest = store.readSnapshot(
          () => saved.copyWith(
            entry:
                store.readBetween(date, date)[date] ?? (mood: null, note: ''),
            areas: store.readAreasBetween(date, date)[date] ?? const {},
          ),
        );
        next = _mergeDay(next, saved, latest);
        saved = latest;
        _saved[date] = saved;
        _entryRevisions[date] = revision;
        if (date == _day && _note.text != next.entry.note) {
          _note.text = next.entry.note;
        }
      } on Object catch (error) {
        setState(() {
          _drafts[date] = next;
          _failedWrites[date] = JournalStore.isStorageFull(error);
        });
        return;
      }
    }
    if (!draftOnly && !expired && next.valid && !next.sameAs(saved)) {
      try {
        // Typing in the main note should not rewrite every area, attachment
        // and private tracker. Draft promotion and clearing still need saveDay.
        final entryOnly =
            !_drafts.containsKey(date) &&
            !_deferredDrafts.contains(date) &&
            !_failedWrites.containsKey(date) &&
            identical(next.areas, saved.areas) &&
            identical(next.attachments, saved.attachments) &&
            next.tracking == saved.tracking &&
            (next.entry.mood != null || next.entry.note.trim().isNotEmpty);
        if (!entryOnly || next.entry.mood != saved.entry.mood) {
          next = _mergeAttachments(date, next, saved);
        }
        if (entryOnly) {
          widget.store.save(date, next.entry);
        } else {
          // A tap may land after sync has written a count but before the
          // batched refresh. Apply the tap to the latest saved value.
          final editTracking = next.tracking != saved.tracking;
          if (editTracking) {
            final current =
                widget.store.readTracking(date, date)[date]?.count ?? 0;
            final shift = current - saved.tracking.count;
            if (shift != 0) {
              next = next.copyWith(tracking: next.tracking.adjustCount(shift));
            }
          }
          widget.store.saveDay(
            date,
            next.entry,
            next.areas,
            tracking: editTracking ? next.tracking : null,
            attachments: next.attachments,
          );
        }
      } on Object catch (error) {
        // Keep editing possible and try to retain a recovery copy on disk.
        setState(() {
          _drafts[date] = next;
          _persistDraft(date);
          _failedWrites[date] =
              JournalStore.isStorageFull(error) || _failedWrites[date] == true;
        });
        return;
      }
      setState(() {
        _refreshSourceCounts(saved, next);
        if (next.hasJournalEntry || !next.tracking.isEmpty) {
          _saved[date] = next.stored;
        } else {
          _saved.remove(date);
        }
        _drafts.remove(date);
        _failedWrites.remove(date);
      });
      if (!next.sameProgressAs(saved)) widget.onProgressChanged();
      return;
    }

    // Keep incomplete fields and attachments finished after midnight out of statistics.
    setState(() {
      if (next.sameAs(saved)) {
        _drafts.remove(date);
      } else {
        _drafts[date] = next;
      }
      _persistDraft(date);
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
      // Recreate the input controllers so undo cannot bring back discarded text.
      _formRevision++;
      if (deleting) {
        final prior = _saved.remove(date);
        if (prior != null) _refreshSourceCounts(prior, const DaySnapshot());
        final private = prior?.tracking;
        if (private != null && !private.isEmpty) {
          _saved[date] = DaySnapshot(tracking: private);
        }
      }
      _note.text = _entry.note;
    });
    if (deleting) {
      widget.onProgressChanged();
      _notify(s.dayDeleted);
    }
  }

  void _updateArea(
    JournalStore store,
    DateTime date,
    Area area,
    AreaEntry value, {
    bool draftOnly = false,
  }) {
    if (!mounted || widget.store != store) return;
    final saved = _saved[date] ?? const DaySnapshot();
    final current = _drafts[date] ?? saved;
    final areas = {...current.areas};
    if (value.isEmpty) {
      areas.remove(area.id);
    } else {
      areas[area.id] = value;
    }
    _saveChanges(
      date,
      current.copyWith(areas: areas),
      saved,
      draftOnly: draftOnly,
    );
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
            color: active ? context.palette.accent : Colors.transparent,
            borderRadius: BorderRadius.circular(context.palette.dateRadius),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              key: ValueKey('day-$offset'),
              onTap: () {
                FocusScope.of(context).unfocus();
                ScaffoldMessenger.of(context).clearSnackBars();
                widget.onSelect(date);
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
                child: Column(
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        DateFormat.E(s.localeName).format(date),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: active
                              ? context.palette.onAccent
                              : context.palette.muted,
                        ),
                      ),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        DateFormat.d(s.localeName).format(date),
                        maxLines: 1,
                        style: _title.copyWith(
                          fontSize: 18,
                          fontWeight: active
                              ? FontWeight.w800
                              : FontWeight.w700,
                          color: active
                              ? context.palette.onAccent
                              : context.palette.text,
                        ),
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

  Widget _header(bool wide) {
    final date = DateFormat.MMMMd(s.localeName).format(_day);
    final dateStyle = TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: context.palette.text,
    );
    final palette = context.palette;

    final buildLabel = Text(
      '${s.buildLabel} ${displayBuildVersion(context)}',
      key: const ValueKey('day-build'),
      style: TextStyle(
        color: MediaQuery.sizeOf(context).width < 370
            ? palette.text
            : palette.muted,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
    );
    final actions = <Widget>[
      IconButton(
        key: const ValueKey('day-theme'),
        tooltip: s.themeTitle,
        icon: const Icon(Icons.palette_outlined),
        style: IconButton.styleFrom(
          backgroundColor: palette.surface.withValues(alpha: .91),
          foregroundColor: palette.text,
          minimumSize: const Size.square(44),
        ),
        onPressed: () => showThemePicker(context),
      ),
      if (_dirty ||
          _saved[_day]?.hasJournalEntry == true ||
          _olderDrafts.isNotEmpty)
        IconButton(
          key: const ValueKey('day-actions'),
          tooltip: s.dayActions,
          icon: const Icon(Icons.more_horiz_rounded),
          style: IconButton.styleFrom(
            backgroundColor: palette.surface.withValues(alpha: .91),
            foregroundColor: palette.text,
          ),
          onPressed: _actions,
        ),
    ];
    return Padding(
      padding: EdgeInsets.only(top: wide ? 26 : 9, bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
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
                          style: palette.pageTitle(wide ? 35 : 32, height: 1.4),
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
                    const SizedBox(height: 4),
                    if (widget.active && _day == widget.today)
                      DayClock(date: date, style: dateStyle)
                    else
                      Text(
                        _day == _dates[4] ? '${s.yesterday} · $date' : date,
                        style: dateStyle,
                      ),
                    const SizedBox(height: 4),
                    buildLabel,
                  ],
                ),
              ),
              Column(mainAxisSize: MainAxisSize.min, children: actions),
            ],
          ),
          SizedBox(height: wide ? 42 : 32),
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

  Widget _mainFields(bool wide) {
    final mood = _entry.mood;
    final date = _day;
    final store = widget.store;
    final original = _current;
    final saved = _saved[date] ?? const DaySnapshot();
    return Column(
      key: ValueKey(('main', _day, _formRevision)),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
          child: Wrap(
            spacing: 8,
            runSpacing: 4,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                s.moodTitle,
                style: _title.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (mood != null)
                Text(
                  ratingLabel(s, AreaScale.faces, mood),
                  style: TextStyle(
                    color: context.palette.mood(mood),
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: wide ? 4 : 16),
          child: RatingRow(
            scale: AreaScale.faces,
            rating: mood,
            onChanged: (value) => _update(
              _current.copyWith(entry: (mood: value, note: _entry.note)),
            ),
          ),
        ),
        const SizedBox(height: 20),
        JournalCard(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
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
                    _saveChanges(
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
                    controller: _note,
                    minLines: wide ? 4 : 2,
                    maxLines: 9,
                    textCapitalization: TextCapitalization.sentences,
                    cursorColor: context.palette.accent,
                    style: TextStyle(
                      color: context.palette.text,
                      fontSize: 16,
                      height: 27 / 16,
                      fontWeight: FontWeight.w500,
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
              Divider(
                height: 1,
                indent: 16,
                endIndent: 16,
                color: context.palette.border,
              ),
              DayNotesButton(
                store: store,
                day: date,
                count: _noteCounts[date] ?? 0,
                showDate: false,
                inline: true,
              ),
            ],
          ),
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
  void _loadTasks(int revision) {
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
  }

  List<Widget> _areaFields() {
    final date = _day;
    final store = widget.store;
    final initialWork = _initialWork;
    return [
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
                    healthSummary: area.id == 'sport' || area.id == 'sleep'
                        ? widget.healthSummary
                        : null,
                    healthRecords: area.id == 'sport' || area.id == 'sleep'
                        ? widget.healthRecords?.call(
                            area.id,
                            () =>
                                (_drafts[date] ?? _saved[date])?.areas[area.id],
                          )
                        : null,
                    initialWork: initialWork,
                    tasks: ValueListenableBuilder(
                      valueListenable: widget.store.workRevision,
                      builder: (_, revision, _) {
                        _loadTasks(revision);
                        return AreaTasks(
                          store: widget.store,
                          initialWork: initialWork,
                          items: _areaTasks[area.id] ?? const [],
                          onOpen: widget.onOpenTask,
                        );
                      },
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
                    onChanged: (v) => _updateArea(store, date, area, v),
                    onCheckpoint: (v) =>
                        _updateArea(store, date, area, v, draftOnly: true),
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
        initial: _initialGoals,
        onGoals: widget.onGoals,
        onChanged: widget.onGoalsChanged,
        revision: (widget.areaRevision, widget.goalRevision),
      ),
    ];
  }

  bool get _hasIssue => _failedWrites.containsKey(_day) || !_current.valid;

  Widget _inputStatus(bool keyboard) {
    final full = _failedWrites[_day];
    final invalid = !_current.valid;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (full != null)
            Semantics(
              liveRegion: true,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      full
                          ? s.mediaNoSpace
                          : invalid
                          ? s.dayDraftError
                          : s.saveError,
                      style: TextStyle(
                        fontSize: 13,
                        color: context.palette.danger,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: s.retry,
                    onPressed: () => _saveChanges(
                      _day,
                      _current,
                      _saved[_day] ?? const DaySnapshot(),
                    ),
                    icon: const Icon(Icons.refresh_rounded),
                  ),
                ],
              ),
            ),
          if (invalid)
            Semantics(
              liveRegion: true,
              child: Text(
                s.dayInvalidFields,
                style: TextStyle(fontSize: 13, color: context.palette.danger),
              ),
            ),
          if (keyboard) const KeyboardDismissButton(),
        ],
      ),
    );
  }

  Widget _scroll(
    List<Widget> children, {
    required double bottom,
    bool isSide = false,
    bool withAreas = true,
  }) {
    final areas = withAreas ? _areaFields() : null;
    final top = isSide ? 7.0 : 0.0;
    return LayoutBuilder(
      builder: (context, viewport) => SingleChildScrollView(
        controller: isSide ? null : widget.scrollController,
        primary: false,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.only(top: top, bottom: bottom),
        child: ValueListenableBuilder(
          valueListenable: _fullDay,
          builder: (context, full, _) {
            // Measure in column order. A second layout overwrites the same
            // offset. Restored scroll positions always need the full extent.
            final offsets = !full && Scrollable.of(context).position.pixels == 0
                ? <double>[top]
                : null;
            Widget section(Widget field) {
              final i = (offsets?.length ?? 1) - 1;
              offsets?.add(0);
              return _DaySection(
                key: field.key == null ? null : ValueKey(field.key),
                measure: offsets == null
                    ? null
                    : (height) => offsets[i + 1] = offsets[i] + height,
                child: LayoutBuilder(
                  builder: (_, _) =>
                      offsets == null || offsets[i] < viewport.maxHeight
                      ? field
                      : const SizedBox.shrink(),
                ),
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ...children.map(section),
                if (areas != null)
                  Column(
                    key: ValueKey(('areas', _day, _formRevision)),
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: areas.map(section).toList(),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _journal(
    bool wide,
    bool keyboard,
    bool pin,
    bool sideStatus,
    double nav,
  ) {
    final expanded = Expanded(
      key: const ValueKey('journal-scroll'),
      child: _scroll(
        [
          if (!pin && !keyboard)
            Stack(
              children: [
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 144,
                  child: JournalLandscape(
                    title: s.myDay,
                    endInset: context.palette.dayHeaderEndInset,
                  ),
                ),
                _header(wide),
              ],
            ),
          _mainFields(wide),
          if (!wide) const SizedBox(height: 12),
        ],
        withAreas: !wide,
        bottom: _hasIssue || keyboard ? 18 : nav,
      ),
    );
    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (pin) _header(wide),
        expanded,
        if (!sideStatus && (keyboard || _hasIssue))
          Padding(
            padding: EdgeInsets.only(bottom: nav),
            child: _inputStatus(keyboard),
          ),
      ],
    );
    return Row(
      children: [
        Expanded(child: column),
        if (sideStatus) ...[
          const SizedBox(width: 14),
          SizedBox(
            width: _hasIssue ? 150 : 48,
            child: SingleChildScrollView(
              primary: false,
              child: _inputStatus(keyboard),
            ),
          ),
        ] else if (wide) ...[
          const SizedBox(width: 24),
          Expanded(
            child: _scroll(const [], isSide: true, bottom: keyboard ? 18 : nav),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_waitingForRead) return const JournalTransition();
    if (startupTrace != null &&
        !_error &&
        widget.active &&
        (ModalRoute.isCurrentOf(context) ?? true)) {
      startupTrace?.afterFrame(context, StartupEvent.dayFrame);
    }
    final keyboard = widget.keyboardVisible;
    // Keep the viewport behind the floating tabs. Only the scroll content
    // needs bottom space for the last control to clear the bar.
    final nav = keyboard ? 0.0 : JournalTabs.contentInset(context);
    final top = MediaQuery.paddingOf(context).top;
    final pin =
        !keyboard &&
        MediaQuery.sizeOf(context).height - top - nav >= 520 &&
        MediaQuery.textScalerOf(context).scale(16) <= 21;
    return Stack(
      children: [
        if (pin)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: (MediaQuery.sizeOf(context).width >= 810 ? 182 : 144) + top,
            child: JournalLandscape(
              journal: true,
              title: s.myDay,
              endInset: context.palette.dayHeaderEndInset,
            ),
          ),
        SafeArea(
          bottom: false,
          child: LayoutBuilder(
            builder: (context, size) {
              final sideStatus =
                  keyboard && size.maxHeight < 240 && size.maxWidth >= 520;
              final wide =
                  !sideStatus &&
                  size.maxWidth >= 810 &&
                  MediaQuery.sizeOf(context).height >= 500;
              final margin = size.maxWidth < 370 ? 14.0 : 20.0;
              return Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: wide
                        ? 1000
                        : sideStatus
                        ? 740
                        : 560,
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: margin),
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
                        : _journal(wide, keyboard, pin, sideStatus, nav),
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

class _DaySection extends SingleChildRenderObjectWidget {
  const _DaySection({super.key, required this.measure, required super.child});
  final ValueChanged<double>? measure;

  @override
  _RenderDaySection createRenderObject(BuildContext context) =>
      _RenderDaySection()..measure = measure;

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderDaySection renderObject,
  ) {
    renderObject.measure = measure;
  }
}

class _RenderDaySection extends RenderProxyBox {
  ValueChanged<double>? measure;

  @override
  void performLayout() {
    super.performLayout();
    measure?.call(size.height);
  }
}

class JournalLandscape extends StatelessWidget {
  const JournalLandscape({
    super.key,
    this.journal = false,
    this.endInset = 0,
    required this.title,
    this.titleStyle,
  });
  final bool journal;
  final double endInset;
  final String title;
  final TextStyle? titleStyle;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: _build);

  Widget _build(BuildContext context, BoxConstraints constraints) {
    final p = context.palette;
    final screen = MediaQuery.sizeOf(context);
    final wide = screen.width >= 810 && screen.height >= 500;
    final split = journal && wide;
    final scaler = MediaQuery.textScalerOf(context);
    // Long translations can reach the artwork even at default text size.
    var coverage = (scaler.scale(32) / 32 - 1) / .30;
    if (coverage < 1) {
      final panel = math.min(constraints.maxWidth, 1000.0) * (split ? .5 : 1);
      final width = math.max(1.0, panel - endInset);
      final titleWidth = TextPainter.computeWidth(
        text: TextSpan(
          text: title,
          style: titleStyle ?? p.pageTitle(wide ? 35 : 32),
        ),
        textDirection: Directionality.of(context),
        textScaler: scaler,
      );
      // Reach full tint before the last glyph crosses the brightest artwork.
      coverage = math.max(coverage, ((titleWidth + 20) / width - .45) / .20);
    }
    // Localized dates can extend past a short title on small phones.
    final minTint = screen.width < 350 ? .50 : 0.0;
    final tint = (coverage * .75).clamp(minTint, .75);
    final inset = screen.width > 580
        ? 0.0
        : MediaQuery.paddingOf(context).top * .55;
    final sky = p.sky;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints.tightFor(width: 1000),
        child: FractionallySizedBox(
          alignment: AlignmentDirectional.topStart,
          widthFactor: split ? .5 : 1,
          child: DecoratedBox(
            decoration: BoxDecoration(color: sky),
            child: Padding(
              padding: EdgeInsetsDirectional.only(top: inset, end: endInset),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  p.directionalHeader(
                    context,
                    alignment: Alignment(endInset > 0 ? 1 : .65, -.28),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: AlignmentDirectional.centerStart,
                        end: AlignmentDirectional.centerEnd,
                        colors: [
                          if (inset == 0) p.background,
                          sky.withValues(alpha: .94),
                          sky.withValues(alpha: .80),
                          sky.withValues(alpha: tint),
                          if (inset == 0)
                            p.background
                          else if (endInset > 0) ...[
                            sky.withValues(alpha: tint),
                            sky,
                          ],
                        ],
                        stops: inset == 0
                            ? const [0, .10, .42, .72, 1]
                            : endInset > 0
                            ? const [0, .45, .71, .89, 1]
                            : const [0, .45, .71],
                      ),
                    ),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          sky.withValues(alpha: inset > 0 ? 1 : .25),
                          sky.withValues(alpha: 0),
                          p.background.withValues(alpha: 0),
                          p.background,
                        ],
                        stops: const [0, .20, .62, .97],
                      ),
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
