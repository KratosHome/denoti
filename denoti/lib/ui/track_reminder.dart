import 'package:flutter/services.dart';

import '../data/journal_store.dart';
import '../l10n/generated/strings.dart';
import 'alerts.dart';
import 'native_services.dart';

const _channel = MethodChannel('app.denoti.journal/reminder');
final _lastSync = Expando<Future<bool>>();

/// Serialize updates so that an older permission response cannot undo a
/// newer cancellation. Only a neutral message and a local date leave Dart.
Future<bool> syncTrackReminder(
  JournalStore store,
  Strings strings, {
  bool requestPermission = false,
}) {
  if (!hasAppleServices) return Future.value(!requestPermission);
  final pending = (_lastSync[store] ?? Future.value(true)).then((_) async {
    var needsNotifications = false;
    try {
      final settings = store.trackerSettings;
      final enabled = settings.cycle && settings.reminders;
      final ask = enabled && requestPermission;
      final day = enabled ? nextPeriod(store.periods(), settings) : null;
      final minutes = settings.reminderMinutes;
      final date = day == null
          ? null
          : DateTime(day.year, day.month, day.day, minutes ~/ 60, minutes % 60);
      final schedule = date != null && date.isAfter(DateTime.now());
      needsNotifications = schedule || ask;
      final sound = store.soundFor('cycle') ?? 'system';
      if (schedule && builtInSounds.contains(sound)) await installSounds();
      final ok = await _channel.invokeMethod<bool>('sync', {
        'requestPermission': ask,
        'date': schedule
            ? [date.year, date.month, date.day, date.hour, date.minute]
            : null,
        'body': strings.reminderBody,
        if (sound != 'system') 'sound': sound,
      });
      return ok == true;
    } on MissingPluginException {
      return !needsNotifications;
    } on Object {
      // A failed read or native request must not block later cancellation.
      return false;
    }
  });
  _lastSync[store] = pending;
  return pending.whenComplete(() {
    if (identical(_lastSync[store], pending)) _lastSync[store] = null;
  });
}
