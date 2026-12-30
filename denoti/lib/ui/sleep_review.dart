part of 'settings_page.dart';

class _SleepReview extends StatefulWidget {
  const _SleepReview({
    super.key,
    required this.day,
    required this.result,
    required this.journal,
    required this.readEntry,
    required this.onAreasChanged,
  });

  final DateTime day;
  final SleepResult result;
  final SleepJournal? journal;
  final AreaEntry? Function()? readEntry;
  final VoidCallback onAreasChanged;

  @override
  State<_SleepReview> createState() => _SleepReviewState();
}

class _SleepReviewState extends State<_SleepReview> with _Measurements {
  @override
  DateTime get _day => widget.day;
  List<SleepSession> get _sessions => widget.result.sessions;
  final _kinds = <String, SleepKind>{};
  Map<String, DateTime> _dateBySample = const {};
  SleepChoices? _choices;
  bool _visible = false, _saving = false, _failed = false, _showSkipped = false;
  String? _pending;
  String? _source;
  AreaEntry? _manual;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(_SleepReview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.result == widget.result) return;
    if (!widget.result.sourceNames.containsKey(_source)) _source = null;
    // A late phase can change the session, its duration and its alternatives.
    _pending = null;
    _manual = null;
    final visible = {for (final item in _sessions) item.key};
    _kinds.removeWhere((key, _) => !visible.contains(key));
  }

  Future<void> _load() async {
    final journal = widget.journal;
    if (journal == null) return;
    try {
      final choices = await journal.read(_day);
      if (!mounted) return;
      final otherDates = await journal.otherDates(_day);
      if (!mounted) return;
      final visible = journal.store.listAreas().any(
        (a) => a.id == 'sleep' && a.visible,
      );
      setState(() {
        _visible = visible;
        _choices = choices;
        // A late phase changes the session key without changing its original day.
        _dateBySample = {
          for (final entry in otherDates.entries)
            for (final id in entry.key.split(',')) id: entry.value,
        };
        _failed = false;
      });
    } on Object {
      if (mounted) setState(() => _failed = true);
    }
  }

  void _showSleep() {
    try {
      widget.journal!.store.restoreArea('sleep');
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

  AreaEntry? _existing() {
    final read = widget.readEntry;
    if (read != null) return read();
    final store = widget.journal!.store;
    final draft = store.readDraft(_day);
    if (draft != null) return draft.areas['sleep'];
    return store.readAreasBetween(_day, _day)[_day]?['sleep'];
  }

  Future<void> _save(SleepChoices next) async {
    final journal = widget.journal;
    if (_saving || journal == null) return;
    setState(() => _saving = true);
    try {
      await journal.save(_day, next);
      if (!mounted) return;
      setState(() {
        _choices = next;
        _pending = null;
        _manual = null;
      });
    } on Object {
      if (mounted) _saveError();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  DateTime? _assignedDate(SleepSession item) =>
      item.phaseIds.map((id) => _dateBySample[id]).nonNulls.firstOrNull;

  void _add(SleepSession item) {
    if (_saving || _choices == null || _assignedDate(item) != null) {
      return;
    }
    try {
      final entry = _existing();
      final manual = entry != null && !entry.isEmpty ? entry : null;
      if (manual != null || _choices!.replaces(item, _sessions)) {
        setState(() {
          _pending = item.key;
          _manual = manual;
        });
        return;
      }
      unawaited(_save(_choices!.accept(item, _sessions)));
    } on Object {
      _saveError();
    }
  }

  Widget _row(int index, SleepSession session) {
    final s = Strings.of(context);
    final choices = _choices;
    final id = session.key;
    final selected = choices?.entries[id];
    final kind = selected ?? _kinds[id] ?? session.kind;
    final item = session.withKind(kind);
    final pending = _pending == id;
    final canChange = !_saving && (pending || _pending == null);
    final time = DateFormat.jm(s.localeName).format(item.start.toLocal());
    final description =
        '${_sleepLabel(kind)} · ${widget.result.sourceNames[item.source]} · $time';
    Widget action(String key, String label, VoidCallback onPressed) =>
        TextButton(
          key: ValueKey('health-sleep-$key-$index'),
          style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
          onPressed: canChange ? onPressed : null,
          child: Text(
            label,
            semanticsLabel: '$label · $description',
            textAlign: TextAlign.center,
          ),
        );
    final manualHours = _manual?.duration;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(_sleepLabel(kind), style: _rowTitle(context)),
        _sleepMeasurement(widget.result, item),
        if (_assignedDate(item) case final date?)
          Text(
            '${s.healthAdded} · ${DateFormat.yMMMd(s.localeName).format(date)}',
          )
        else if (choices != null && _visible) ...[
          if (pending) ...[
            if (choices.replaces(item, _sessions))
              Text(s.healthSleepReplace, style: _rowTitle(context)),
            if (_manual != null) ...[
              if (manualHours != null &&
                  manualHours > 0 &&
                  _manual!.validDuration('sleep'))
                Text(
                  '${s.healthManual} · ${_duration(Duration(hours: manualHours))}',
                ),
              Text(s.healthSleepManual),
            ],
            Wrap(
              children: [
                if (_manual != null)
                  action('keep', s.healthKeep, () => _save(choices.skip(item))),
                action(
                  'confirm',
                  _manual == null ? s.healthAdd : s.healthSleepSeparate,
                  () => _save(choices.accept(item, _sessions)),
                ),
                action(
                  'cancel',
                  s.cancel,
                  () => setState(() {
                    _pending = null;
                    _manual = null;
                  }),
                ),
              ],
            ),
          ] else ...[
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (selected != null)
                  Text(s.healthAdded)
                else
                  action('add', s.healthAdd, () => _add(item)),
                if (choices.entries.containsKey(id))
                  action('undo', s.areaUndo, () => _save(choices.undo(item)))
                else
                  action('skip', s.healthSkip, () => _save(choices.skip(item))),
              ],
            ),
            if (!choices.skipped(item))
              action(
                'kind',
                kind == SleepKind.night ? s.healthAsNap : s.healthAsNight,
                () {
                  final next = kind == SleepKind.night
                      ? SleepKind.nap
                      : SleepKind.night;
                  if (selected == null) {
                    setState(() => _kinds[id] = next);
                  } else {
                    unawaited(
                      _save(SleepChoices({...choices.entries, id: next})),
                    );
                  }
                },
              ),
          ],
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final choices = _choices;
    bool skipped(SleepSession item) => choices?.skipped(item) == true;
    final active = _sessions.where((item) => !skipped(item)).toList();
    bool matches(SleepSession item) =>
        _source == null || item.source == _source;
    final visible = _sessions.indexed.where((row) => matches(row.$2));
    final count = visible.where((row) => skipped(row.$2)).length;
    final conflict = active
        .where(matches)
        .any((a) => active.any((b) => a != b && a.overlaps(b)));
    return PopScope(
      canPop: !_saving,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          if (_failed) ...[
            Text(s.healthError),
            TextButton(onPressed: _load, child: Text(s.retry)),
          ] else if (choices != null && !_visible)
            OutlinedButton(
              key: const ValueKey('health-show-sleep'),
              onPressed: _showSleep,
              child: Text(s.healthShowSleep, textAlign: TextAlign.center),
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
          if (conflict) Text(s.healthSleepOverlap),
          for (final (index, item) in visible)
            if (!skipped(item)) _row(index, item),
          if (count > 0) ...[
            TextButton(
              key: const ValueKey('health-sleep-skipped'),
              onPressed: _saving || _pending != null
                  ? null
                  : () => setState(() => _showSkipped = !_showSkipped),
              child: Text('${s.healthSkipped} ($count)'),
            ),
            if (_showSkipped)
              for (final (index, item) in visible)
                if (skipped(item)) _row(index, item),
          ],
        ],
      ),
    );
  }
}
