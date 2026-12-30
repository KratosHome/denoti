import 'dart:async';

import 'package:flutter/foundation.dart' show VoidCallback;

import '../data/journal_store.dart';
import 'sleep_journal.dart';
import 'workout_journal.dart';

class HealthJournals {
  const HealthJournals(this.store, this.profile);
  final JournalStore store;
  final String profile;
  WorkoutJournal get workouts => WorkoutJournal(store, profile);
  SleepJournal get sleep => SleepJournal(store, profile);
}

// Only the initial snapshot has a deadline. A quiet day needs no polling.
VoidCallback listenHealth<T>(
  Stream<T> stream, {
  required void Function(T) onData,
  required VoidCallback onFailure,
}) {
  StreamSubscription<T>? subscription;
  Timer? timeout;
  var stopped = false;
  void stop() {
    stopped = true;
    timeout?.cancel();
    unawaited(subscription?.cancel());
    subscription = null;
  }

  void fail() {
    if (stopped) return;
    stop();
    onFailure();
  }

  timeout = Timer(const Duration(seconds: 15), fail);
  subscription = stream.listen(
    (result) {
      if (stopped) return;
      timeout?.cancel();
      onData(result);
    },
    onError: (Object _) => fail(),
    onDone: fail,
  );
  return stop;
}
