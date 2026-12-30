part of 'settings_page.dart';

HealthJournals? healthJournalsFor(JournalStore store, AccountSession account) {
  final trust = account.trust;
  if (account.restoring || trust?.needsUnlock == true) return null;
  if (trust != null && trust.hasProfile) {
    return HealthJournals(
      store,
      '${account.client?.origin}/${trust.profileId}',
    );
  }
  if (account.connected || account.restoreIssue != null) return null;
  return HealthJournals(store, 'local');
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
          final journal = healthJournalsFor(store, account);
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
  late ProtectionController _protection;
  SleepSelection? _sleep;
  WorkoutSelection? _sport;
  VoidCallback? _stop;
  bool _failed = false;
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
        _reset();
      }),
      onResume: () {
        if (!_hidden) return;
        setState(() {
          _hidden = false;
          _load();
        });
      },
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _protection = ProtectionScope.of(context);
    if (_protection.blocked) {
      _reset();
      _profile = null;
    } else if (_profile == null) {
      _load();
    }
  }

  void _reset() {
    _revision++;
    _stop?.call();
    _stop = null;
    _sleep = null;
    _sport = null;
    _failed = false;
  }

  void _load() {
    _reset();
    if (_hidden || _protection.blocked) {
      _profile = null;
      return;
    }
    final journal = healthJournalsFor(widget.store, widget.account);
    _profile = journal?.profile;
    if (journal != null) unawaited(_watch(journal));
  }

  Future<void> _watch(HealthJournals journal, {int attempt = 0}) async {
    final revision = _revision;
    bool current() =>
        mounted && revision == _revision && !_hidden && !_protection.blocked;
    void failed() {
      if (!current()) return;
      setState(() {
        _sleep = null;
        _sport = null;
        _failed = true;
      });
    }

    // Never broaden a day card into a preview. No choices means no HealthKit query.
    try {
      switch (widget.type) {
        case HealthType.sleep:
          final accepted = (await journal.sleep.read(_day)).accepted;
          if (!current() || accepted.isEmpty) return;
          _stop = listenHealth(
            journal.sleep.watchSelected(accepted),
            onData: (selection) {
              if (current()) setState(() => _sleep = selection);
            },
            onFailure: failed,
          );
        case HealthType.workouts:
          final ids = (await journal.workouts.read(_day)).accepted;
          if (!current() || ids.isEmpty) return;
          _stop = listenHealth(
            journal.workouts.watchSelected(_day, ids),
            onData: (selection) {
              if (current()) setState(() => _sport = selection);
            },
            onFailure: failed,
          );
      }
    } on Object catch (error) {
      if (!current()) return;
      if (!JournalStore.isBusy(error) || attempt >= 5) {
        failed();
        return;
      }
      // Retry the local lookup without holding the frame or polling HealthKit.
      final retry = Timer(Duration(milliseconds: 50 << attempt), () {
        if (!current()) return;
        _stop = null;
        unawaited(_watch(journal, attempt: attempt + 1));
      });
      _stop = retry.cancel;
    }
  }

  void _accountChanged() {
    if (healthJournalsFor(widget.store, widget.account)?.profile != _profile) {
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
    _reset();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_hidden || _profile == null) return const SizedBox.shrink();
    final s = Strings.of(context);
    final isSleep = widget.type == HealthType.sleep;
    final action = isSleep ? 'sleep-health' : 'sport-health';
    final result = _sport?.result;
    final sleep = _sleep?.result;
    final entry = result == null ? null : widget.readEntry();
    final manual = Duration(
      minutes: entry?.validDuration('sport') == true ? entry?.duration ?? 0 : 0,
    );
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          if (_failed) ...[
            Semantics(liveRegion: true, child: Text(s.healthError)),
            TextButton(
              key: ValueKey('$action-retry'),
              onPressed: () => setState(_load),
              child: Text(s.retry),
            ),
          ],
          if (_sleep?.missing == true)
            Semantics(liveRegion: true, child: Text(s.healthSleepMissing)),
          if (sleep != null && sleep.sessions.isNotEmpty)
            ..._sleepSummary(sleep),
          if (_sport?.missing == true)
            Semantics(liveRegion: true, child: Text(s.healthMissing)),
          if (result != null && result.preview.needsChoice.isNotEmpty)
            Text(s.healthOverlap),
          if (result != null && result.preview.included.isNotEmpty) ...[
            Text(
              '${s.healthFrom} · ${_duration(result.preview.activeDuration)}',
              style: _rowTitle(context),
            ),
            for (final item in result.preview.included)
              _workout(result, item, showDistance: false),
            if (result.preview.walkingDuration > Duration.zero)
              Text('${s.walk} · ${_duration(result.preview.walkingDuration)}'),
            if (manual > Duration.zero) ...[
              Text('${s.healthManual} · ${_duration(manual)}'),
              Text(
                '${s.healthTotal} · ${_duration(manual + result.preview.activeDuration)}',
                style: _rowTitle(context),
              ),
            ],
            Text(s.localOnly, style: TextStyle(color: context.palette.muted)),
          ],
          OutlinedButton.icon(
            key: ValueKey(action),
            icon: Icon(
              isSleep ? Icons.bedtime_outlined : Icons.favorite_border_rounded,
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
            _sleepMeasurement(
              sleep,
              item,
              showDuration: items.length > 1,
              showStages: false,
            ),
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
