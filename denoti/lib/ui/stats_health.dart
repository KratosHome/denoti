part of 'insights.dart';

// A report can combine measurements without producing an editable journal entry.
class _AreaRecord {
  const _AreaRecord(this.id, this.entry, {this.imported, this.importedWalk});

  final String id;
  final AreaEntry entry;
  final Duration? imported, importedWalk;
  int? get rating => entry.rating;
  AreaScale get scale => entry.scale;
  String get note => entry.note;
  List<AreaAnswer> get allAnswers => entry.allAnswers;
  bool get walk => entry.walk || importedWalk != null;
  bool get isEmpty => imported == null && entry.isEmpty;

  Duration? get manual {
    final value = entry.duration;
    if (value == null) return null;
    return id == 'sleep' ? Duration(hours: value) : Duration(minutes: value);
  }

  // An accepted sleep session replaces the estimate for this day's statistics.
  // Workouts and manual exercise remain separate contributions.
  Duration? get duration => imported == null
      ? manual
      : id == 'sleep'
      ? imported
      : (manual ?? Duration.zero) + imported!;

  Duration? get walkTime {
    final marked = entry.walk ? manual : null;
    return importedWalk == null
        ? marked
        : (marked ?? Duration.zero) + importedWalk!;
  }
}

String _statsTime(Strings s, NumberFormat number, String id, Duration time) {
  if (time > Duration.zero && time.inMinutes == 0) {
    return '<${number.format(1)} ${s.minutes}';
  }
  if (id != 'sleep') return '${number.format(time.inMinutes)} ${s.minutes}';
  final minutes = time.inMinutes.remainder(60);
  return [
    if (time.inHours > 0 || minutes == 0)
      '${number.format(time.inHours)} ${s.hours}',
    if (minutes > 0) '${number.format(minutes)} ${s.minutes}',
  ].join(' ');
}

class _RangeData {
  _RangeData(
    this.store,
    this.first,
    this.last,
    this.health, {
    bool lightweight = false,
    this.allTime = false,
  }) : attachments = lightweight
           ? const {}
           : store.readAttachments(first, last),
       entries = lightweight ? const {} : store.readBetween(first, last),
       areas = store.historyAreas(),
       _manual = lightweight ? const {} : store.readAreasBetween(first, last);

  final JournalStore store;
  final DateTime first, last;
  final _StatsHealth? health;
  final bool allTime;
  DateTime get localFirst {
    final source = health;
    if (!allTime || source == null) return first;
    var earliest = first;
    for (final day in source.sleep.keys.followedBy(source.sport.keys)) {
      if (day.isBefore(earliest)) earliest = day;
    }
    return earliest;
  }

  final Map<DateTime, List<DayAttachment>> attachments;
  final Map<DateTime, Entry> entries;
  final List<Area> areas;
  final Map<DateTime, Map<String, AreaEntry>> _manual;
  int? _revision;
  Map<DateTime, Map<String, _AreaRecord>>? _view;

  Map<DateTime, Map<String, _AreaRecord>> get byDay {
    final source = health;
    if (_view != null && _revision == source?.revision) return _view!;
    final result = {
      for (final row in _manual.entries)
        row.key: {
          for (final item in row.value.entries)
            item.key: _AreaRecord(item.key, item.value),
        },
    };
    if (source != null) {
      for (final area in areas) {
        if (!area.visible || (area.id != 'sleep' && area.id != 'sport')) {
          continue;
        }
        final sleep = area.id == 'sleep';
        final durations = sleep ? source.sleep : source.sport;
        for (final item in durations.entries) {
          final day = item.key;
          if ((!allTime && day.isBefore(first)) || day.isAfter(last)) continue;
          final records = result[day] ??= {};
          records[area.id] = _AreaRecord(
            area.id,
            _manual[day]?[area.id] ?? AreaEntry(scale: area.scale),
            imported: item.value,
            importedWalk: sleep ? null : source.walks[day],
          );
        }
      }
    }
    _revision = source?.revision;
    return _view = result;
  }

  // Dates with only local measurements are accessible in area reports, but
  // must not add moods, journal streaks or entries to the diary.
  Set<DateTime> get days => {...entries.keys, ...byDay.keys};
  bool hasDay(DateTime date) =>
      entries.containsKey(date) || byDay[date]?.isNotEmpty == true;

  Widget live(WidgetBuilder builder) => health == null
      ? Builder(builder: builder)
      : ListenableBuilder(
          listenable: health!,
          builder: (context, _) => builder(context),
        );
}

typedef _HealthPeriod = ({
  HealthJournals journals,
  DateTime first,
  DateTime last,
  bool sleep,
  bool sport,
  bool allTime,
});

// One subscription per category for the active statistics period, including
// its drill-down routes. Never request authorization from statistics.
class _StatsHealth extends ChangeNotifier {
  _StatsHealth(this._currentJournals) {
    _lifecycle = AppLifecycleListener(
      onHide: () {
        _hidden = true;
        _reset();
      },
      onResume: () {
        if (!_hidden) return;
        _hidden = false;
        _load();
      },
    );
  }

  late final AppLifecycleListener _lifecycle;
  final HealthJournals? Function() _currentJournals;
  String? profile;
  final _stops = <VoidCallback>[];
  _HealthPeriod? _period;
  ({DateTime first, DateTime last})? _archive;
  int _ticket = 0;
  int revision = 0;
  bool _hidden = false, _disposed = false;
  Map<DateTime, Duration> sleep = const {}, sport = const {}, walks = const {};
  bool _sleepMissing = false, _sportMissing = false;
  final _failed = <HealthType>{};
  bool get hasIssue => _failed.isNotEmpty || _sleepMissing || _sportMissing;
  bool get available => _period != null;
  bool get hasHistory => sleep.isNotEmpty || sport.isNotEmpty || hasIssue;

  // A week opened from a monthly calendar can straddle two months.
  void archiveWeek(DateTime? day, DateTime today) {
    final period = _period;
    if (_disposed) return;
    if (day == null) {
      if (_archive == null) return;
      _archive = null;
    } else {
      if (period == null) return;
      final first = DayGoal.monday(day);
      final sunday = _offset(first, 6);
      final last = sunday.isAfter(today) ? today : sunday;
      if (!first.isBefore(period.first) && !last.isAfter(period.last)) return;
      _archive = (first: first, last: last);
    }
    _load();
  }

  void configure(
    _RangeData data, {
    DateTime? compareFrom,
    required Set<String> areaIds,
  }) {
    final journals = _currentJournals();
    profile = journals?.profile;
    if (journals == null || data.last.isBefore(data.first)) {
      _period = null;
      _reset();
      return;
    }
    // Historical areas may include archived definitions with the old visible flag.
    final visible = {
      for (final area in journals.store.listAreas())
        if (area.visible && (areaIds.isEmpty || areaIds.contains(area.id)))
          area.id,
    };
    _period = (
      journals: journals,
      first: compareFrom ?? data.first,
      allTime: data.allTime,
      last: data.last,
      sleep: visible.contains('sleep'),
      sport: visible.contains('sport'),
    );
    _load();
  }

  void stop() {
    _archive = null;
    profile = null;
    _period = null;
    _reset();
  }

  void _reset() {
    _ticket++;
    for (final stop in _stops) {
      stop();
    }
    _stops.clear();
    final changed = sleep.isNotEmpty || sport.isNotEmpty || hasIssue;
    sleep = sport = walks = const {};
    _failed.clear();
    _sleepMissing = _sportMissing = false;
    revision++;
    // A profile change can arrive while the navigator is building another route.
    if (changed && !_disposed) {
      scheduleMicrotask(() {
        if (!_disposed) notifyListeners();
      });
    }
  }

  bool _canRead(_HealthPeriod period) {
    if (_disposed || _hidden) return false;
    final current = _currentJournals();
    return current?.profile == period.journals.profile &&
        current?.store == period.journals.store;
  }

  void _load() {
    final hadData = hasHistory;
    _reset();
    final period = _period;
    if (period == null || _hidden) return;
    // On resume the lock and account may have changed before the next frame.
    if (!_canRead(period)) {
      stop();
      return;
    }
    final journal = period.journals;
    try {
      final first =
          _archive?.first ?? (period.allTime ? DateTime(1900) : period.first);
      final last = _archive?.last ?? period.last;
      final days = journal.store.healthDays(
        journal.profile,
        first,
        last,
        includeWorkoutSessions: false,
      );
      if (days.isNotEmpty) {
        sleep = {
          if (period.sleep)
            for (final e in days.entries)
              if (e.value.sleep > Duration.zero) e.key: e.value.sleep,
        };
        sport = {
          if (period.sport)
            for (final e in days.entries)
              if (e.value.sport > Duration.zero) e.key: e.value.sport,
        };
        walks = {
          if (period.sport)
            for (final e in days.entries)
              if (e.value.walk > Duration.zero) e.key: e.value.walk,
        };
        revision++;
        if (!hadData && hasHistory) {
          scheduleMicrotask(() {
            if (!_disposed) notifyListeners();
          });
        }
        return;
      }
      // Manual selections made prior to automatic import are local to iOS.
      if (!hasAppleServices ||
          defaultTargetPlatform != TargetPlatform.iOS ||
          journal.store.withoutBusyWait(journal.store.localJournalGeneration) ==
              null) {
        return;
      }
      final config = journal.store.healthImportSettings();
      if (config?.profile == journal.profile &&
          (config!.sleep || config.workouts)) {
        return;
      }
    } on Object {
      _failed.addAll(HealthType.values);
      return;
    }
    if (period.sleep) unawaited(_watch(period, HealthType.sleep));
    if (period.sport) unawaited(_watch(period, HealthType.workouts));
  }

  Future<void> _watch(_HealthPeriod period, HealthType type) async {
    final ticket = _ticket;
    bool current() => _ticket == ticket && _canRead(period);
    void changed() {
      revision++;
      notifyListeners();
    }

    final night = type == HealthType.sleep;
    void fail() {
      if (!current()) return;
      _failed.add(type);
      if (night) {
        sleep = const {};
        _sleepMissing = false;
      } else {
        sport = walks = const {};
        _sportMissing = false;
      }
      changed();
    }

    try {
      final journal = night ? period.journals.sleep : period.journals.workouts;
      // The native journal accepts at most 366 civil days per request.
      final choices = <DateTime, Map<String, String>>{};
      final last = _archive?.last ?? period.last;
      var start = _archive?.first ?? period.first;
      if (period.allTime && _archive == null) {
        final earliest = await journal.firstChoiceDay();
        if (!current() || earliest == null) return;
        start = earliest;
      }
      while (!start.isAfter(last)) {
        final limit = _offset(start, 365);
        final end = limit.isAfter(last) ? last : limit;
        choices.addAll(await journal.readAcceptedBetween(start, end));
        if (!current()) return;
        start = _offset(end, 1);
      }
      if (!current() || choices.isEmpty) return;
      const access = HealthAccess();
      if (night) {
        _stops.add(
          listenHealth(
            access.watchSleepStats(choices),
            onData: (value) {
              if (!current()) return;
              sleep = value.durations;
              _sleepMissing = value.missing;
              changed();
            },
            onFailure: fail,
          ),
        );
      } else {
        _stops.add(
          listenHealth(
            access.watchWorkoutStats(choices),
            onData: (value) {
              if (!current()) return;
              sport = value.durations;
              walks = value.walks;
              _sportMissing = value.missing;
              changed();
            },
            onFailure: fail,
          ),
        );
      }
    } on Object {
      fail();
    }
  }

  Widget status(BuildContext context) {
    final s = Strings.of(context);
    return Semantics(
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_sleepMissing) Text(s.healthSleepMissing),
          if (_sportMissing) Text(s.healthMissing),
          if (_failed.isNotEmpty) ...[
            Text(s.healthError),
            TextButton(onPressed: _load, child: Text(s.retry)),
          ],
        ],
      ),
    );
  }

  @override
  void dispose() {
    _disposed = true;
    _lifecycle.dispose();
    stop();
    super.dispose();
  }
}
