import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/sync/change.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

import 'journal_test_client.dart';

void main() {
  final day = DateTime(2027, 1, 2);
  PlanDraft task(int minutes) =>
      PlanDraft(start: day, title: 'Review', minutes: minutes);
  late JournalTestClient phone, mac;
  late Directory root;
  JournalTestClient open(String id, String peer) =>
      JournalTestClient(id, peer, directory: Directory('${root.path}/$id'));

  setUp(() async {
    root = Directory.systemTemp.createTempSync('denoti-plan-restart-');
    addTearDown(() => root.deleteSync(recursive: true));
    final a = SyncChange.uuid(), b = SyncChange.uuid();
    phone = open(a, b);
    mac = open(b, a);
    await phone.sync.enable();
    await mac.sync.enable();
  });

  void restart() {
    phone.close();
    mac.close();
    phone = open(phone.id, mac.id);
    mac = open(mac.id, phone.id);
  }

  Future<void> exchange() async {
    await phone.send(mac, confirm: true);
    await mac.send(phone, confirm: true);
    await phone.send(mac, confirm: true);
    for (final client in [phone, mac]) {
      expect(client.sync.conflicts, isEmpty);
      expect(client.sync.pendingCount, 0);
      expect(client.sync.settlementCount, 0);
    }
  }

  test(
    'Completion and remote undo retain one paused timer after restart',
    () async {
      final start = day.add(const Duration(hours: 10));
      const elapsed = Duration(seconds: 76);
      final later = start.add(const Duration(hours: 1));
      final id = phone.store.addPlan(task(600));
      phone.store
        ..addSubtask(id, day, title: 'Read')
        ..startWorkTimer(WorkTarget.plan(id, day), now: start);
      await exchange();

      void check(bool done) {
        for (final store in [phone.store, mac.store]) {
          final item = store.plansBetween(day, day).single;
          expect(
            (item.plan.title, item.plan.minutes, item.done),
            ('Review', 600, done),
          );
          expect(store.subtasks(item.id, day).single.title, 'Read');
          final timer = store.workTimer(WorkTarget.plan(item.id, day))!;
          expect(timer.startedAt, isNull);
          expect(timer.elapsed(later), elapsed);
          final stats = store.statsSnapshot(day, day, now: later);
          for (final totals in [stats.totals, stats.days[day]!]) {
            expect((totals.tasks, totals.done), (1, done ? 1 : 0));
            expect((totals.timerSessions, totals.timer), (1, elapsed));
          }
        }
      }

      phone.store.setPlanDone(
        phone.store.plansBetween(day, day).single,
        true,
        now: start.add(elapsed),
      );
      await phone.sync.prepare();
      final completed = phone.records.singleWhere((r) => r.kind == 'plan');
      await exchange();
      check(true);
      restart();
      check(true);
      mac.store.setPlanDone(mac.store.plansBetween(day, day).single, false);
      await exchange();
      restart();
      check(false);
      expect(
        await mac.sync.receive(phone.id, SyncChange.uuid(), completed.bytes()),
        isTrue,
      );
      await exchange();
      check(false);
    },
  );

  test(
    'Independent same-title tasks retain distinct shared IDs across replay',
    () async {
      phone.store.addPlan(task(600));
      mac.store.addPlan(task(630));
      await phone.sync.prepare();
      await mac.sync.prepare();
      final early = phone.records.singleWhere((r) => r.kind == 'plan');
      final late = mac.records.singleWhere((r) => r.kind == 'plan');
      expect(early.id, isNot(late.id));

      void check() {
        for (final client in [phone, mac]) {
          final plans = client.store.plansBetween(day, day);
          expect(plans.map((p) => (p.plan.title, p.plan.minutes)), [
            ('Review', 600),
            ('Review', 630),
          ]);
          final db = sqlite3.open(
            '${client.directory!.path}/denoti.sqlite',
            mode: OpenMode.readOnly,
          );
          try {
            final rows = db.select(
              "SELECT local_id,record_id FROM sync_items WHERE kind='plan' AND removed=0",
            );
            expect(
              {for (final r in rows) r['local_id']: r['record_id']},
              {
                plans.first.id.toString(): early.id,
                plans.last.id.toString(): late.id,
              },
            );
          } finally {
            db.close();
          }
        }
      }

      await exchange();
      check();
      restart();
      check();
      expect(
        await mac.sync.receive(phone.id, SyncChange.uuid(), early.bytes()),
        isTrue,
      );
      expect(
        await phone.sync.receive(mac.id, SyncChange.uuid(), late.bytes()),
        isTrue,
      );
      await exchange();
      check();
    },
  );
}
