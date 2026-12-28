import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/alarm_schedule.dart';
import '../data/journal_store.dart';
import '../l10n/generated/strings.dart';
import 'alerts.dart';

const alarmsChannel = MethodChannel('app.denoti.journal/alarms');
final _sessions = Expando<AlarmSession>();
AlarmSession alarmsFor(JournalStore store) =>
    _sessions[store] ??= AlarmSession(store);

class AlarmState {
  const AlarmState({
    this.fallback = false,
    this.status = 'unset',
    this.ringing = const {},
    this.snoozed = const {},
    this.snoozedRinging = const {},
    this.needed = false,
    this.soundFallback = false,
  });

  final bool fallback, needed, soundFallback;
  final String status;
  final Set<int> ringing, snoozedRinging;
  final Map<int, DateTime> snoozed;
  bool get blocked => status != 'ok' && (needed || status != 'unset');

  String message(Strings s) => switch (status) {
    'denied' => fallback ? s.alertDenied : s.alarmDenied,
    'limit' => s.alarmLimit,
    'unset' => fallback ? s.enableAlerts : s.alarmPermission,
    _ => s.alarmUnavailable,
  };
}

/// The alarm queue is independent of normal notification authorization on iOS.
/// Only the fallback shares the local notification budget with tasks.
class AlarmSession {
  AlarmSession(this.store);
  final JournalStore store;
  final state = ValueNotifier<AlarmState>(const AlarmState());
  Future<void> _pending = Future.value();
  Future<void> get idle => _pending;
  bool? _fallback;
  int _revision = -1;

  bool get hasChanges => _revision != store.alarmRevision;

  Future<T> _serialize<T>(Future<T> Function() action) {
    final next = _pending.then((_) => action());
    _pending = next.then<void>((_) {}, onError: (Object _) {});
    return next;
  }

  Future<Map<Object?, Object?>> _read(
    String method, [
    Map<String, Object>? args,
  ]) async {
    final result = await alarmsChannel.invokeMapMethod<Object?, Object?>(
      method,
      args,
    );
    if (result == null || !{'alarm', 'reminder'}.contains(result['mode'])) {
      throw const FormatException('No native alarm status');
    }
    _fallback = result['mode'] == 'reminder';
    return result;
  }

  void _apply(
    Map<Object?, Object?> raw,
    Set<int> ids, {
    bool? needed,
    bool overLimit = false,
  }) {
    final old = state.value;
    Set<int> readIds(String key) => (raw[key] as List? ?? const [])
        .whereType<int>()
        .where(ids.contains)
        .toSet();
    final snoozed = <int, DateTime>{};
    for (final pair in (raw['snoozed'] as Map? ?? const {}).entries) {
      final id = int.tryParse(pair.key.toString());
      if (id != null && ids.contains(id) && pair.value is int) {
        snoozed[id] = DateTime.fromMillisecondsSinceEpoch(pair.value as int);
      }
    }
    var status = raw['status'] as String? ?? 'error';
    if (status == 'ok') {
      if (overLimit) {
        status = 'limit';
      } else if (needed == null &&
          (old.status == 'limit' || old.status == 'error')) {
        status = old.status;
      }
    }
    state.value = AlarmState(
      fallback: _fallback ?? false,
      status: status,
      soundFallback: raw['soundFallback'] == true,
      ringing: readIds('ringing'),
      snoozed: snoozed,
      snoozedRinging: readIds('snoozedRinging'),
      needed: (needed ?? old.needed) || snoozed.isNotEmpty,
    );
  }

  Set<int> _active() => {
    for (final item in store.alarms())
      if (store.shouldRingAlarm(item)) item.id,
  };

  // A moved series still needs future slots, but the old native snooze and
  // ringing state must stay hidden until the replacement has succeeded.
  Set<int> _visible() =>
      _active()..removeAll(store.pendingAlarmCancellations.keys);

  Future<void> refresh(
    Strings s, {
    bool ask = false,
    List<int> cancelIds = const [],
  }) => _serialize(() async {
    var needed = state.value.needed;
    final reset = cancelIds.toSet();
    try {
      _revision = store.alarmRevision;
      if (_fallback == null) await _read('snapshot');
      final pending = store.pendingAlarmCancellations;
      reset.addAll(pending.keys);
      final ids = _active();
      final fallback = _fallback!;
      final now = DateTime.now();
      final slots = plannedAlarms(
        store,
        now,
        limit: fallback ? 24 : 48,
        nativeWeekly: !fallback,
      );
      needed = slots.isNotEmpty;
      // Keep the requested IDs. Native scheduling and preview resolve the same
      // alarm file, independent of the short notification sound installation.
      final other = alertsFor(store);
      final allowance = fallback && ids.isNotEmpty ? 59 - slots.length : 60;
      final oldLimit = other.limit;
      if (allowance < oldLimit) {
        other.limit = allowance;
        await other.refresh();
      }
      final result = await _read('sync', {
        'alarms': slots,
        'activeIds': ids.toList(),
        'cancelIds': reset.toList(),
        'requestPermission': ask,
        'stopLabel': s.alarmStop,
        'snoozeLabel': s.alarmSnooze,
        'reminderLabel': s.reminderLabel,
      });
      // The notification fallback removes requests before returning a denied
      // status. AlarmKit must explicitly verify removal without permission.
      final confirmed = switch (result['status']) {
        'ok' || 'limit' => true,
        'denied' || 'unset' =>
          result['mode'] == 'reminder' ||
              result['cancellationsConfirmed'] == true,
        _ => false,
      };
      if (confirmed) {
        store.acknowledgeAlarmCancellations(pending);
      }
      if (allowance > oldLimit ||
          (fallback && ask && other.state.value.status != result['status'])) {
        other.limit = allowance;
        await other.refresh();
      }
      final scheduled = slots.map((item) => item['id']).toSet();
      final missed =
          ids.length > scheduled.length &&
          store.alarms().any(
            (e) =>
                ids.contains(e.id) &&
                !scheduled.contains(e.id) &&
                nextAlarm(e.draft, now) != null,
          );
      // Another edit can commit while the system permission sheet is open.
      final remaining = store.pendingAlarmCancellations;
      ids
        ..removeAll(reset)
        ..removeAll(remaining.keys);
      _apply(
        result,
        ids,
        needed: needed || (result['status'] == 'error' && reset.isNotEmpty),
        overLimit: missed,
      );
    } on Object {
      final previous = state.value;
      Set<int>? enabled;
      try {
        reset.addAll(store.pendingAlarmCancellations.keys);
        enabled = _active();
        needed = enabled.isNotEmpty;
      } on Object {
        // The journal may already be closed.
      }
      bool keep(int id) =>
          !reset.contains(id) && (enabled?.contains(id) ?? true);
      needed = needed || reset.isNotEmpty;
      state.value = AlarmState(
        ringing: previous.ringing.where(keep).toSet(),
        snoozedRinging: previous.snoozedRinging.where(keep).toSet(),
        snoozed: {
          for (final entry in previous.snoozed.entries)
            if (keep(entry.key)) entry.key: entry.value,
        },
        fallback: _fallback ?? true,
        status: needed || ask ? 'error' : 'unset',
        needed: needed,
      );
    }
  });

  Future<void> snapshot() => _serialize(() async {
    try {
      _apply(await _read('snapshot'), _visible());
    } on Object {
      // A transient read error must not dismiss a ringing alarm.
    }
  });

  Future<bool> control(String action, int id) => _serialize(() async {
    if (!{'stop', 'snooze'}.contains(action)) return false;
    try {
      if (action == 'snooze' && !_visible().contains(id)) return false;
      final ok = await alarmsChannel.invokeMethod<bool>('control', {
        'action': action,
        'id': id,
      });
      _apply(await _read('snapshot'), _visible());
      return ok == true;
    } on Object {
      return false;
    }
  });
}

Future<void> syncAlarms(
  BuildContext context,
  JournalStore store, {
  bool ask = false,
  List<int> cancelIds = const [],
}) async {
  final s = Strings.of(context);
  final session = alarmsFor(store);
  await session.refresh(s, ask: ask, cancelIds: cancelIds);
  if (!context.mounted) return;
  final value = session.state.value;
  if (value.blocked &&
      (ask || value.status == 'error' || value.status == 'limit')) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(value.message(s))));
  }
}

Future<void> enableAlarms(BuildContext context, JournalStore store) async {
  final current = alarmsFor(store).state.value;
  if (current.status != 'denied') return syncAlarms(context, store, ask: true);
  try {
    if (await alarmsChannel.invokeMethod<bool>('settings') == true) return;
  } on Object {
    // The hint below still explains the permission when deep linking fails.
  }
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(current.message(Strings.of(context)))),
    );
  }
}

Future<bool> controlAlarm(
  BuildContext context,
  JournalStore store,
  String action,
  int id,
) async {
  final ok = await alarmsFor(store).control(action, id);
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(Strings.of(context).alarmUnavailable)),
    );
  }
  return ok;
}

Future<int?> previewAlarmSound(BuildContext context, String sound) async {
  try {
    return await alertsChannel.invokeMethod<int>('preview', {
      'sound': sound,
      'alarm': true,
    });
  } on Object {
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(Strings.of(context).soundInvalid)));
    }
    return null;
  }
}

Future<void> stopAlarmPreview() async {
  try {
    await alertsChannel.invokeMethod<void>('stopPreview');
  } on Object {
    // The player may have already been disposed.
  }
}
