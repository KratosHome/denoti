import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/services.dart';

import '../data/journal_store.dart';

enum AppTimeAccess {
  unavailable,
  notDetermined,
  approved,
  denied,
  failed;

  static const channel = OptionalMethodChannel('app.denoti.journal/app-time');
  static const links = OptionalMethodChannel(
    'app.denoti.journal/app-time-links',
  );

  static Future<AppTimeAccess> status() =>
      _read('screenTimeStatus')
          .timeout(const Duration(seconds: 3), onTimeout: () => failed);
  static Future<AppTimeAccess> request() =>
      _read('requestScreenTime')
          .timeout(const Duration(minutes: 1), onTimeout: () => failed);

  static Future<AppTimeAccess> _read(String method) async {
    try {
      final result = await channel.invokeMethod<Object?>(method);
      return values.firstWhere(
        (value) => value.name == result,
        orElse: () => unavailable,
      );
    } on PlatformException {
      return failed;
    }
  }
}

// Keep the native sampler up to date even when the Apps tab is closed.
final class MacUsageTimers {
  MacUsageTimers(this.store) {
    store.workRevision.addListener(refresh);
    refresh();
  }

  final JournalStore store;
  List<PlanTimerInterval>? _last = const [];

  void refresh() => _publish(store.runningPlanTimers(DateTime.now()));

  void dispose() {
    store.workRevision.removeListener(refresh);
    _publish(const []);
  }

  Future<void> _publish(List<PlanTimerInterval> timers) async {
    if (listEquals(_last, timers)) return;
    _last = timers;
    try {
      await AppTimeAccess.channel.invokeMethod<bool>('macUsageTimers', [
        for (final timer in timers)
          {'planID': timer.planId, 'from': timer.from, 'to': ?timer.to},
      ]);
    } on PlatformException {
      // A sampler error must not interrupt the task timer. Retry on resume.
      if (identical(_last, timers)) _last = null;
    }
  }
}
