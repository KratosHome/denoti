part of 'journal_store.dart';

// Only remote destinations need a row. Existing alarms remain local after
// upgrade, sign-out or a new enrollment of the same journal.
const _alarmRoutesSchema = '''
  CREATE TABLE IF NOT EXISTS alarm_routes (
    alarm_id INTEGER PRIMARY KEY REFERENCES alarms(id) ON DELETE CASCADE,
    device_id TEXT NOT NULL,
    pending INTEGER NOT NULL CHECK (pending IN (0, 1))
  );
  CREATE TRIGGER IF NOT EXISTS alarm_release AFTER DELETE ON alarm_cancellations
  BEGIN
    UPDATE alarm_routes SET pending=0 WHERE alarm_id=OLD.alarm_id AND pending=1;
  END;
''';

extension AlarmRouting on JournalSync {
  bool canSendAlarmTo(String peer) =>
      enabled &&
      peer != deviceId &&
      _peers().contains(peer) &&
      _PeerFeature.alarms.supported(this, peer) &&
      _exchange.peerAllows(peer, SyncCategory.alarms);

  // A transfer can only originate on the current ringing device. Do not
  // publish the new destination until the local OS has removed the old alarm.
  int sendAlarmTo(String peer, AlarmDraft draft, {int? id}) {
    if (!canSendAlarmTo(peer)) throw StateError('Alarm peer unavailable');
    late int saved;
    _commit(() {
      if (id == null) {
        saved = _store.addAlarm(draft);
      } else {
        final item = _store.alarmById(id);
        if (item == null || item.ringOn != null) {
          throw StateError('Alarm is not local');
        }
        saved = id;
        _store.updateAlarm(id, draft);
        _store._cancelAlarm(id);
      }
      _db.execute(
        'INSERT INTO alarm_routes(alarm_id,device_id,pending) VALUES(?,?,?)',
        [saved, peer, id == null ? 0 : 1],
      );
    });
    return saved;
  }
}

String _alarmSchedule(AlarmDraft draft) => jsonEncode([
  JournalStore._key(draft.start),
  draft.minutes,
  ..._ruleValues(draft.rule),
]);

AlarmDraft _decodeAlarm(
  String? raw, {
  String title = '',
  bool snooze = true,
  String? sound,
}) {
  final parts = _alertTuple(raw, 9);
  final draft = AlarmDraft(
    title: title,
    start: _syncPlanDate(parts[0] as String),
    minutes: parts[1] as int,
    rule: _syncRule(parts),
    snooze: snooze,
    sound: sound,
  );
  if (_alarmSchedule(draft) != raw) throw _badSnapshot;
  return draft;
}

extension _SyncAlarms on _ExchangeData {
  Map<String, JournalFields> readAlarms() => {
    for (final item in store.alarms())
      item.id.toString(): {
        'title': item.draft.title,
        'schedule': _alarmSchedule(item.draft),
        'snooze': item.draft.snooze ? '1' : '0',
        'paused': item.paused ? '1' : '0',
        'ringOn': item.transferPending ? deviceId : item.ringOn ?? deviceId,
      },
  };

  String applyAlarm(String? key, JournalFields values, bool removed) {
    final current = key == null ? null : store.alarmById(int.parse(key));
    if (removed) {
      if (current != null) store.removeAlarm(current.id);
      return key ?? '';
    }
    final draft = _decodeAlarm(
      values['schedule'],
      title: values['title']!,
      snooze: values['snooze'] == '1',
      sound: current?.draft.sound,
    );
    final paused = values['paused'] == '1';
    final id = current?.id ?? store.addAlarm(draft);
    if (current != null) {
      store.updateAlarm(id, draft, paused: paused);
    } else if (paused) {
      store.pauseAlarm(id, true);
    }
    final target = values['ringOn']!;
    if (target == deviceId) {
      // An unrelated inbound edit must not undo an in-flight handover.
      db.execute('DELETE FROM alarm_routes WHERE alarm_id=? AND pending=0', [
        id,
      ]);
    } else {
      if (current != null && current.ringOn == null) store._cancelAlarm(id);
      db.execute(
        '''
        INSERT INTO alarm_routes(alarm_id,device_id,pending) VALUES(?,?,0)
        ON CONFLICT(alarm_id) DO UPDATE SET device_id=excluded.device_id,pending=0
      ''',
        [id, target],
      );
    }
    return '$id';
  }
}
