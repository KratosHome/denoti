part of 'settings_page.dart';

class _HealthJournals {
  const _HealthJournals(this.store, this.profile);
  final JournalStore store;
  final String profile;
  WorkoutJournal get workouts => WorkoutJournal(store, profile);
  SleepJournal get sleep => SleepJournal(store, profile);
}

_HealthJournals? _journalFor(JournalStore store, AccountSession account) {
  final trust = account.trust;
  if (account.restoring || trust?.needsUnlock == true) return null;
  if (trust != null && trust.hasProfile) {
    return _HealthJournals(
      store,
      '${account.client?.origin}/${trust.profileId}',
    );
  }
  if (account.connected || account.restoreIssue != null) return null;
  return _HealthJournals(store, 'local');
}

// Reset the review on profile changes without exposing identity in diagnostics.
class _ProfileKey extends ValueKey<String?> {
  const _ProfileKey(super.value);
  @override
  String toString() => 'Health profile';
}

Future<void> _openHealth(
  BuildContext context,
  JournalStore store,
  AccountSession account,
  VoidCallback onAreasChanged, {
  DateTime? day,
  HealthType? fixedType,
  AreaEntry? Function()? readEntry,
}) async {
  FocusScope.of(context).unfocus();
  await Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) => ListenableBuilder(
        listenable: account.syncChanges,
        builder: (_, _) {
          final journal = _journalFor(store, account);
          return _HealthSettings(
            key: _ProfileKey(journal?.profile),
            journals: journal,
            fixedType: fixedType,
            onAreasChanged: onAreasChanged,
            day: day,
            readEntry: readEntry,
          );
        },
      ),
    ),
  );
}

class HealthDay extends StatefulWidget {
  const HealthDay({
    super.key,
    required this.day,
    required this.type,
    required this.store,
    required this.account,
    required this.readEntry,
    required this.onAreasChanged,
  });

  final DateTime day;
  final HealthType type;
  final JournalStore store;
  final AccountSession account;
  final AreaEntry? Function() readEntry;
  final VoidCallback onAreasChanged;

  @override
  State<HealthDay> createState() => _HealthDayState();
}

class _HealthDayState extends State<HealthDay> with _Measurements {
  @override
  DateTime get _day => widget.day;
  late final AppLifecycleListener _lifecycle;
  Future<({SleepSelection? sleep, WorkoutSelection? sport})>? _selected;
  int _revision = 0;
  String? _profile;
  bool _hidden = false;

  @override
  void initState() {
    super.initState();
    widget.account.syncChanges.addListener(_accountChanged);
    _lifecycle = AppLifecycleListener(
      onHide: () => setState(() {
        _hidden = true;
        _revision++;
        _selected = null;
      }),
      onResume: () => setState(() {
        _hidden = false;
        _load();
      }),
    );
    _load();
  }

  void _load() {
    final journal = _journalFor(widget.store, widget.account);
    _profile = journal?.profile;
    final revision = ++_revision;
    bool current() => mounted && revision == _revision && !_hidden;
    if (journal == null || _hidden) {
      _selected = null;
      return;
    }
    _selected = switch (widget.type) {
      HealthType.sleep =>
        journal.sleep
            .selected(_day, isCurrent: current)
            .then((value) => (sleep: value, sport: null)),
      HealthType.workouts =>
        journal.workouts
            .selected(_day, isCurrent: current)
            .then((value) => (sleep: null, sport: value)),
    };
  }

  void _accountChanged() {
    if (_journalFor(widget.store, widget.account)?.profile != _profile) {
      setState(_load);
    }
  }

  @override
  void didUpdateWidget(HealthDay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.account != widget.account) {
      oldWidget.account.syncChanges.removeListener(_accountChanged);
      widget.account.syncChanges.addListener(_accountChanged);
    }
    if (oldWidget.account != widget.account ||
        oldWidget.store != widget.store ||
        oldWidget.type != widget.type ||
        oldWidget.day != _day) {
      _load();
    }
  }

  @override
  void dispose() {
    widget.account.syncChanges.removeListener(_accountChanged);
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_hidden || _profile == null) return const SizedBox.shrink();
    final s = Strings.of(context);
    final isSleep = widget.type == HealthType.sleep;
    final action = isSleep ? 'sleep-health' : 'sport-health';
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: FutureBuilder(
        future: _selected,
        builder: (context, snapshot) {
          final done = snapshot.connectionState == ConnectionState.done;
          final selection = done ? snapshot.data : null;
          final result = selection?.sport?.result;
          final sleep = selection?.sleep?.result;
          final entry = result == null ? null : widget.readEntry();
          final manual = Duration(
            minutes: entry?.validDuration('sport') == true
                ? entry?.duration ?? 0
                : 0,
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              if (done && snapshot.hasError) ...[
                Semantics(liveRegion: true, child: Text(s.healthError)),
                TextButton(
                  key: ValueKey('$action-retry'),
                  onPressed: () => setState(_load),
                  child: Text(s.retry),
                ),
              ],
              if (selection?.sleep?.missing == true)
                Semantics(liveRegion: true, child: Text(s.healthSleepMissing)),
              if (sleep != null && sleep.sessions.isNotEmpty)
                ..._sleepSummary(sleep),
              if (selection?.sport?.missing == true)
                Semantics(liveRegion: true, child: Text(s.healthMissing)),
              if (result != null && result.preview.needsChoice.isNotEmpty)
                Text(s.healthOverlap),
              if (result != null && result.preview.included.isNotEmpty) ...[
                Text(
                  '${s.healthFrom} · ${_duration(result.preview.activeDuration)}',
                  style: _rowTitle(context),
                ),
                for (final item in result.preview.included)
                  _workout(result, item),
                if (result.preview.walkingDuration > Duration.zero)
                  Text(
                    '${s.walk} · ${_duration(result.preview.walkingDuration)}',
                  ),
                if (manual > Duration.zero) ...[
                  Text('${s.healthManual} · ${_duration(manual)}'),
                  Text(
                    '${s.healthTotal} · ${_duration(manual + result.preview.activeDuration)}',
                    style: _rowTitle(context),
                  ),
                ],
                Text(
                  s.localOnly,
                  style: TextStyle(color: context.palette.muted),
                ),
              ],
              OutlinedButton.icon(
                key: ValueKey(action),
                icon: Icon(
                  isSleep
                      ? Icons.bedtime_outlined
                      : Icons.favorite_border_rounded,
                  size: 20,
                ),
                label: Text(
                  '${s.healthTitle} · ${isSleep ? s.healthReviewSleep : s.healthReview}',
                  textAlign: TextAlign.center,
                ),
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
                onPressed: () => _openHealth(
                  context,
                  widget.store,
                  widget.account,
                  widget.onAreasChanged,
                  day: _day,
                  fixedType: widget.type,
                  readEntry: widget.readEntry,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _sleepSummary(SleepResult sleep) {
    final s = Strings.of(context);
    final groups = <SleepKind, List<SleepSession>>{};
    for (final session in sleep.sessions) {
      (groups[session.kind] ??= []).add(session);
    }
    Duration total(Iterable<SleepSession> sessions) => sessions.fold(
      Duration.zero,
      (time, session) => time + session.duration,
    );
    return [
      Text(s.healthFrom, style: _rowTitle(context)),
      for (final kind in SleepKind.values)
        if (groups[kind] case final items?) ...[
          Text(
            '${_sleepLabel(kind)} · ${_duration(total(items))}',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          for (final item in items)
            _sleepMeasurement(sleep, item, showDuration: items.length > 1),
        ],
      if (groups.length > 1)
        Text(
          '${s.healthTotal} · ${_duration(total(sleep.sessions))}',
          style: _rowTitle(context),
        ),
      Text(s.localOnly, style: TextStyle(color: context.palette.muted)),
    ];
  }
}
