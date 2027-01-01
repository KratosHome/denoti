import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/journal_store.dart';
import 'health_access.dart';
import 'health_summary.dart';

/// One foreground observer per enabled category, independent of the visible
/// day, tab or route. No UI requests are made from an observer.
final class HealthImporter extends ChangeNotifier {
  HealthImporter(this.store, {this.access = const HealthAccess()});

  final JournalStore store;
  final HealthAccess access;
  final _stops = <HealthType, VoidCallback>{};
  final _pending = <HealthType>{};
  final _errors = <HealthType>{};
  final _empty = <HealthType>{};
  String? _profile;
  int _generation = 0;
  Timer? _retry;
  bool get loading => _pending.isNotEmpty;
  bool get failed => _errors.isNotEmpty;
  bool get empty => _empty.isNotEmpty;

  void attach(String? profile, {bool force = false}) {
    if (!force && profile == _profile) return;
    _stop();
    _profile = profile;
    if (profile != null) _start(profile, _generation, 0);
  }

  void _start(String profile, int generation, int attempt) {
    if (_generation != generation) return;
    try {
      final config = store.withoutBusyWait(store.healthImportSettings);
      if (config == null || config.profile != profile) return;
      if (config.sleep) _pending.add(HealthType.sleep);
      if (config.workouts) _pending.add(HealthType.workouts);
      for (final type in _pending) {
        unawaited(_observe(type, profile, generation));
      }
    } on Object catch (error) {
      if (JournalStore.isBusy(error) && attempt < 5) {
        _retry = Timer(Duration(milliseconds: 60 << attempt), () {
          _start(profile, generation, attempt + 1);
        });
      } else {
        _errors.addAll(HealthType.values);
      }
    }
  }

  static final _earliest = DateTime(1900);
  static final _last = DateTime(9999, 12, 31);

  /// Switching the input off removes only summaries owned by the selected
  /// profile and category. Manual journal entries are never rewritten.
  void configure(String profile, Set<HealthType> types) {
    final previous = store.healthImportSettings();
    final sleep = types.contains(HealthType.sleep);
    final workouts = types.contains(HealthType.workouts);
    if (previous != null && previous.profile == profile) {
      final dropSleep = previous.sleep && !sleep;
      final dropWorkouts = previous.workouts && !workouts;
      if (dropSleep || dropWorkouts) {
        store.updateHealthDays(
          profile,
          _earliest,
          _last,
          const {},
          sleep: dropSleep,
          workouts: dropWorkouts,
        );
      }
    }
    store.setHealthImportSettings(profile, sleep: sleep, workouts: workouts);
    if (_profile == profile) attach(profile, force: true);
    notifyListeners();
  }

  Future<void> _observe(HealthType type, String profile, int generation) async {
    bool current() => _generation == generation;
    Timer? timeout;
    Timer? retry;
    StreamSubscription<Map<DateTime, HealthDaySummary>>? subscription;
    var stopped = false;
    void stop() {
      stopped = true;
      timeout?.cancel();
      retry?.cancel();
      unawaited(subscription?.cancel());
    }

    void failure() {
      if (!current() || stopped) return;
      stop();
      _pending.remove(type);
      _errors.add(type);
      notifyListeners();
    }

    _stops[type] = stop;
    timeout = Timer(const Duration(seconds: 90), failure);
    try {
      final start = await access.historyStart(type) ?? _earliest;
      if (!current() || stopped) return;
      final sleep = type == HealthType.sleep;
      Map<DateTime, HealthDaySummary>? previous;
      void save(Map<DateTime, HealthDaySummary> days, [int attempt = 0]) {
        if (!current() || stopped) return;
        retry?.cancel();
        try {
          // A first empty read is ambiguous: no access, or no samples. Only
          // an observed removal may erase the last available measurement.
          if (previous != null || days.isNotEmpty) {
            var first = start, last = _last;
            if (previous case final old?) {
              final changed = {...old.keys, ...days.keys}
                ..removeWhere((day) => old[day] == days[day]);
              if (changed.isEmpty) return;
              first = changed.reduce((a, b) => a.isBefore(b) ? a : b);
              last = changed.reduce((a, b) => a.isAfter(b) ? a : b);
            }
            final range = {
              for (final item in days.entries)
                if (!item.key.isBefore(first) && !item.key.isAfter(last))
                  item.key: item.value,
            };
            store.withoutBusyWait(
              () => store.updateHealthDays(
                profile,
                first,
                last,
                range,
                sleep: sleep,
                workouts: !sleep,
              ),
            );
          }
          previous = days.isEmpty && previous == null ? null : days;
          timeout?.cancel();
          _pending.remove(type);
          if (days.isEmpty) {
            _empty.add(type);
          } else {
            _empty.remove(type);
          }
          notifyListeners();
        } on Object catch (error) {
          if (!JournalStore.isBusy(error) || attempt >= 6) {
            failure();
            return;
          }
          retry = Timer(
            Duration(milliseconds: 80 << attempt),
            () => save(days, attempt + 1),
          );
        }
      }

      subscription = access
          .watchHistory(type)
          .listen(save, onError: (Object _) => failure(), onDone: failure);
    } on Object {
      failure();
    }
  }

  void _stop() {
    _generation++;
    _retry?.cancel();
    for (final stop in _stops.values) {
      stop();
    }
    _stops.clear();
    _pending.clear();
    _empty.clear();
    _errors.clear();
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }
}
