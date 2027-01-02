part of 'settings_page.dart';

class _WorkoutReview extends StatefulWidget {
  const _WorkoutReview({
    super.key,
    required this.day,
    required this.result,
    required this.journal,
    required this.readEntry,
    required this.onAreasChanged,
  });

  final DateTime day;
  final WorkoutResult result;
  final WorkoutJournal? journal;
  final AreaEntry? Function()? readEntry;
  final VoidCallback onAreasChanged;

  @override
  State<_WorkoutReview> createState() => _WorkoutReviewState();
}

class _WorkoutReviewState extends State<_WorkoutReview> with _Measurements {
  @override
  DateTime get _day => widget.day;
  WorkoutChoices? _choices;
  bool _visible = false, _saving = false, _failed = false, _showSkipped = false;
  String? _pending;
  String? _source;
  List<String> _manual = const [];
  bool _replaces = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(_WorkoutReview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.result != widget.result) _pending = null;
    if (!widget.result.sourceNames.containsKey(_source)) _source = null;
  }

  Future<void> _load() async {
    final journal = widget.journal;
    if (journal == null) return;
    try {
      final choices = await journal.read(_day);
      if (!mounted) return;
      final visible = journal.store.listAreas().any(
        (a) => a.id == 'sport' && a.visible,
      );
      setState(() {
        _visible = visible;
        _choices = choices;
        _failed = false;
      });
    } on Object {
      if (mounted) setState(() => _failed = true);
    }
  }

  void _showSport() {
    try {
      widget.journal!.store.restoreArea('sport');
      widget.onAreasChanged();
      setState(() => _visible = true);
    } on Object {
      _saveError();
    }
  }

  void _saveError() {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(Strings.of(context).saveError)));
  }

  List<String> _existing() {
    final store = widget.journal!.store;
    final s = Strings.of(context);
    final read = widget.readEntry;
    final draft = read == null ? store.readDraft(_day) : null;
    final entry = read != null
        ? read()
        : draft != null
        ? draft.areas['sport']
        : store.readAreasBetween(_day, _day)[_day]?['sport'];
    final timer = store.workTimer(WorkTarget.area('sport', _day));
    final now = JournalClock.now();
    final elapsed = timer?.elapsed(now) ?? Duration.zero;
    final minutes = entry?.duration ?? 0;
    return [
      if (entry != null && !entry.isEmpty)
        minutes > 0 && entry.validDuration('sport')
            ? '${s.healthManual} · ${_duration(Duration(minutes: minutes))}'
            : s.healthManual,
      if (elapsed > Duration.zero || timer?.runningAt(now) == true)
        '${s.workTimer} · ${_duration(elapsed)}',
    ];
  }

  Future<void> _choose(
    ImportedWorkout item,
    WorkoutChoice? choice,
    List<ImportedWorkout> items, {
    bool confirmed = false,
  }) async {
    final journal = widget.journal;
    final choices = _choices;
    if (journal == null || choices == null || _saving) return;
    try {
      if (choice == WorkoutChoice.accepted && !confirmed) {
        final manual = _existing();
        final replaces = choices
            .conflicts(item, items)
            .any(
              (other) => choices.entries[other.uuid] == WorkoutChoice.accepted,
            );
        if (manual.isNotEmpty || replaces) {
          setState(() {
            _pending = item.uuid;
            _manual = manual;
            _replaces = replaces;
          });
          return;
        }
      }
      setState(() => _saving = true);
      final next = choices.choose(item, choice, items);
      await journal.save(_day, next);
      if (!mounted) return;
      setState(() {
        _choices = next;
        _pending = null;
      });
    } on Object {
      if (mounted) _saveError();
    } finally {
      if (mounted && _saving) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final preview = widget.result.preview;
    final all = [...preview.included, ...preview.needsChoice]
      ..sort((a, b) {
        final order = a.start.compareTo(b.start);
        return order == 0 ? a.uuid.compareTo(b.uuid) : order;
      });
    // Widget diagnostics must never contain a HealthKit identifier.
    final indices = {for (final (i, item) in all.indexed) item.uuid: i};
    final choices = _choices?.entries ?? const <String, WorkoutChoice>{};
    bool matches(ImportedWorkout item) =>
        _source == null || item.source == _source;
    final skipped = all
        .where(
          (item) =>
              matches(item) && choices[item.uuid] == WorkoutChoice.skipped,
        )
        .toList();
    final active = all
        .where((item) => choices[item.uuid] != WorkoutChoice.skipped)
        .toList();
    final remaining = previewWorkouts(active, source: _source);

    Widget row(ImportedWorkout item) {
      final id = item.uuid;
      final choice = choices[id];
      final pending = id == _pending;
      final canChange = !_saving && (_pending == null || pending);
      final time = DateFormat.jm(s.localeName).format(item.start.toLocal());
      final description = '${_workoutTitle(widget.result, item)} · $time';
      Widget action(String key, String label, VoidCallback onPressed) =>
          TextButton(
            key: ValueKey('health-$key-${indices[id]}'),
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            onPressed: canChange ? onPressed : null,
            child: Text(
              label,
              semanticsLabel: '$label · $description',
              textAlign: TextAlign.center,
            ),
          );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          _workout(widget.result, item),
          if (pending) ...[
            if (_replaces) ...[
              Text(s.healthReplace, style: _rowTitle(context)),
              Text(s.healthReplaceHint),
            ],
            if (_manual.isNotEmpty) ...[
              Text(s.healthConflict, style: _rowTitle(context)),
              for (final line in _manual) Text(line),
              Text(s.healthConflictHint),
            ],
            Wrap(
              children: [
                if (_manual.isNotEmpty)
                  action(
                    'keep',
                    s.healthKeep,
                    () => _choose(item, WorkoutChoice.skipped, all),
                  ),
                action(
                  'confirm',
                  _manual.isEmpty ? s.healthAdd : s.healthSeparate,
                  () => _choose(
                    item,
                    WorkoutChoice.accepted,
                    all,
                    confirmed: true,
                  ),
                ),
                action(
                  'cancel',
                  s.cancel,
                  () => setState(() => _pending = null),
                ),
              ],
            ),
          ] else if (_choices != null && _visible)
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (choice == WorkoutChoice.accepted)
                  Text(s.healthAdded)
                else
                  action(
                    'add',
                    s.healthAdd,
                    () => _choose(item, WorkoutChoice.accepted, all),
                  ),
                if (choice == null)
                  action(
                    'skip',
                    s.healthSkip,
                    () => _choose(item, WorkoutChoice.skipped, all),
                  )
                else
                  action('undo', s.areaUndo, () => _choose(item, null, all)),
              ],
            ),
        ],
      );
    }

    return PopScope(
      canPop: !_saving,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          if (_failed) ...[
            Text(s.healthError),
            TextButton(onPressed: _load, child: Text(s.retry)),
          ] else if (_choices != null && !_visible)
            OutlinedButton(
              key: const ValueKey('health-show-sport'),
              onPressed: _showSport,
              child: Text(s.healthShowSport, textAlign: TextAlign.center),
            ),
          if (widget.result.sourceNames.length > 1)
            _sourceFilter(
              context,
              names: widget.result.sourceNames,
              selected: _source,
              onSelect: _saving || _pending != null
                  ? null
                  : (value) => setState(() => _source = value),
            ),
          if (remaining.needsChoice.isNotEmpty) Text(s.healthOverlap),
          if (remaining.hasPossibleDuplicate) Text(s.healthWorkoutDuplicate),
          for (final item in active.where(matches)) row(item),
          if (remaining.included.length > 1)
            Text(
              '${s.healthTotal} · ${_duration(remaining.activeDuration)}',
              style: _rowTitle(context),
            ),
          if (remaining.walkingDuration > Duration.zero)
            Text(
              '${s.healthWalking} · ${_duration(remaining.walkingDuration)}',
            ),
          if (skipped.isNotEmpty) ...[
            TextButton(
              key: const ValueKey('health-skipped'),
              onPressed: _saving || _pending != null
                  ? null
                  : () => setState(() => _showSkipped = !_showSkipped),
              child: Text('${s.healthSkipped} (${skipped.length})'),
            ),
            if (_showSkipped)
              for (final item in skipped) row(item),
          ],
        ],
      ),
    );
  }
}
