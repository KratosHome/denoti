import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';

import '../data/journal_store.dart';
import '../data/notification_schedule.dart';
import '../l10n/generated/strings.dart';

Map<String, String> timerLabels(Strings s) => {
  'timer': s.workTimer,
  'pause': s.timerPause,
  'resume': s.timerResume,
  'next': s.timerNextTask,
  'expired': s.workTimerExpired,
};

// This snapshot stays in the host. The widget gets only elapsed time, actions
// and localized labels, never the target key or the user's text.
Map<String, Object>? timerSnapshot(
  JournalStore store,
  DateTime now,
  Map<String, String> labels, {
  String? pausedKey,
}) {
  WorkTimer? timer = store.activeWorkTimer(now);
  if (timer == null && pausedKey != null) {
    final paused = store.workTimerByKey(pausedKey);
    if (paused != null && paused.startedAt == null) timer = paused;
  }
  if (timer == null) return null;
  final target = timer.target;
  if (target.areaId case final area?) {
    if (store.isAreaClosed(area, target.day!)) return null;
  }
  final controls = !store.requiresProtection;
  final next = controls ? store.nextWorkTarget(target, now) : null;
  return {
    'key': target.key,
    'startedUs': ?timer.startedAt?.microsecondsSinceEpoch,
    'elapsedUs': timer.accumulated.inMicroseconds,
    'endsUs': ?timer.endsAt?.microsecondsSinceEpoch,
    'nextKey': ?next?.key,
    'canControl': controls,
    'labels': labels,
  };
}

String runTimerCommand(JournalStore store, String request, {DateTime? at}) {
  final data = jsonDecode(request) as Map;
  final current = data['timer'] as Map;
  final action = data['action'] as String;
  final key = current['key'] as String;
  final labels = Map<String, String>.from(current['labels'] as Map);
  final now = at ?? DateTime.now();
  final original = store.workTimerByKey(key);
  final notificationId = original?.notify == true
      ? timerNotificationId(store, original!.target)
      : null;
  final applied =
      current['canControl'] == true &&
      !store.requiresProtection &&
      store.applyTimerCommand(
        action: action,
        key: key,
        startedUs: current['startedUs'] as int?,
        elapsedUs: current['elapsedUs'] as int,
        now: now,
        nextKey: current['nextKey'] as String?,
      );
  return jsonEncode({
    'applied': applied,
    if (applied) 'cancel': ?notificationId,
    'snapshot': timerSnapshot(
      store,
      now,
      labels,
      pausedKey:
          (applied && action == 'pause') ||
              (!applied && original?.startedAt == null)
          ? key
          : null,
    ),
  });
}

// A LiveActivityIntent can wake the iOS host without a Flutter view.
Future<void> runBackgroundTimer() async {
  WidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('app.denoti.journal/timer-command');
  JournalStore? store;
  String? response;
  try {
    final request = await channel.invokeMethod<String>('request');
    final directory = await getApplicationSupportDirectory();
    if (request != null &&
        File('${directory.path}/denoti.sqlite').existsSync()) {
      store = JournalStore.open(directory);
      response = runTimerCommand(store, request);
    }
  } finally {
    store?.close();
    await channel.invokeMethod<void>('result', response);
  }
}
