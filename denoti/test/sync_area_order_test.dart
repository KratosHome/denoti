import 'dart:convert';
import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/main.dart';
import 'package:denoti/sync/change.dart';
import 'package:denoti/sync/journal_record.dart';
import 'package:denoti/ui/settings_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqlite3/sqlite3.dart';

import 'journal_test_client.dart';

Finder _key(String id) => find.byKey(ValueKey(id));

void main() {
  final macId = SyncChange.uuid(), phoneId = SyncChange.uuid();

  testWidgets(
    'Moving sleep after an offline conflict updates the open Mac day',
    (t) async {
      final mac = JournalTestClient(macId, phoneId);
      final phone = JournalTestClient(phoneId, macId);
      mac.store
        ..markStarted()
        ..setLanguage('uk')
        ..restoreArea('sleep')
        ..moveArea('sport', 0);
      phone.store
        ..restoreArea('sleep')
        ..moveArea('work', 3);
      await mac.sync.enable();
      await phone.sync.enable();
      final stale = phone.records.singleWhere((r) => r.kind == 'areaOrder');
      await mac.send(phone);
      await phone.send(mac);
      for (final peer in [mac, phone]) {
        expect(peer.sync.conflicts.single.field, 'order');
      }

      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(980, 780);
      addTearDown(t.view.reset);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await t.pumpWidget(Denoti(store: mac.store));
      await t.pumpAndSettle();
      await t.tap(_key('tab-4'));
      await t.pumpAndSettle();
      final account = t.widget<SettingsPage>(find.byType(SettingsPage)).account;
      final incoming = account.onIncoming!;
      mac.sync.incomingRevision.addListener(incoming);
      addTearDown(() => mac.sync.incomingRevision.removeListener(incoming));
      await t.tap(_key('tab-0'));
      await t.pumpAndSettle();
      double top(String id) => t.getTopLeft(_key('card-$id')).dy;
      expect(top('sleep'), greaterThan(top('sport')));

      phone.store.moveArea('sleep', 0);
      await phone.send(mac);
      expect(
        await mac.sync.receive(phoneId, SyncChange.uuid(), stale.bytes()),
        isTrue,
      );
      await t.pump(const Duration(milliseconds: 150));
      await t.pumpAndSettle();
      expect(top('sleep'), lessThan(top('sport')));
      expect(mac.store.listAreas()[2].id, 'love');
      for (final peer in [mac, phone]) {
        expect(peer.store.listAreas().first.id, 'sleep');
        expect(peer.sync.conflicts, isEmpty);
      }
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  test('Appending an area does not settle concurrent offline moves', () async {
    final dir = Directory.systemTemp.createTempSync('denoti-area-append-');
    addTearDown(() => dir.deleteSync(recursive: true));
    var mac = JournalTestClient(macId, phoneId, directory: dir);
    final phone = JournalTestClient(phoneId, macId);
    mac.store.moveArea('sport', 0);
    phone.store.moveArea('work', 3);
    await mac.sync.enable();
    await phone.sync.enable();
    await mac.send(phone);
    await phone.send(mac);
    phone.store.putArea(
      const Area(id: 'books', name: 'Books', scale: AreaScale.faces),
    );
    await phone.send(mac);
    mac.close();
    mac = JournalTestClient(macId, phoneId, directory: dir);
    await mac.send(phone);
    for (final peer in [mac, phone]) {
      expect(peer.sync.conflicts.single.field, 'order');
      expect(peer.store.listAreas().last.name, 'Books');
    }
    phone.store.moveArea('sleep', 0);
    await phone.send(mac);
    expect(mac.sync.conflicts, isEmpty);
    expect(mac.store.listAreas().first.id, 'sleep');
    expect(mac.store.listAreas().last.name, 'Books');
  });

  for (final persisted in [false, true]) {
    test(
      'A later legacy reorder is recovered on ${persisted ? "restart" : "receipt"}',
      () async {
        final dir = Directory.systemTemp.createTempSync('denoti-area-order-');
        addTearDown(() => dir.deleteSync(recursive: true));
        JournalTestClient open() =>
            JournalTestClient(macId, phoneId, directory: dir);
        var mac = open();
        mac.store
          ..putArea(
            const Area(id: 'books', name: 'Books', scale: AreaScale.faces),
          )
          ..removeArea('books')
          ..moveArea('sport', 0);
        await mac.sync.enable();
        final local = mac.records.singleWhere((r) => r.kind == 'areaOrder');
        final custom = (jsonDecode(local.values()['order']!) as List).last;
        final earlier = JournalRecord(local.id, local.kind, {}).edit(
          SyncChange.uuid(),
          {
            'order': jsonEncode(['work', 'sport', 'sleep', custom]),
          },
        );
        final order = jsonEncode(['sleep', 'sport', 'work', custom]);
        // Older builds updated the live flag for all seen versions but kept
        // the other devices' order variants even after another explicit move.
        final legacy = earlier.merge(local, phoneId).edit(phoneId, {
          'order': order,
        });
        expect(legacy.heads['order'], hasLength(3));
        expect(legacy.heads['deleted'], hasLength(1));
        mac.packets.clear();
        if (persisted) {
          mac.close();
          final db = sqlite3.open('${dir.path}/denoti.sqlite');
          try {
            db.execute(
              "UPDATE sync_items SET payload=?,conflicted=1 WHERE kind='areaOrder'",
              [legacy.encode()],
            );
          } finally {
            db.close();
          }
          mac = open();
        } else {
          expect(
            await mac.sync.receive(phoneId, SyncChange.uuid(), legacy.bytes()),
            isTrue,
          );
        }
        await mac.sync.prepare();
        expect(mac.sync.incomingRevision.value, 1);
        expect(mac.sync.conflicts, isEmpty);
        expect(mac.store.listAreas().map((a) => a.id), [
          'sleep',
          'sport',
          'love',
          'work',
        ]);
        final repaired = mac.records.singleWhere((r) => r.kind == 'areaOrder');
        expect(repaired.values()['order'], order);
        expect(repaired.heads['order']!.single.clock, hasLength(3));
        mac.close();
        mac = open();
        await mac.sync.prepare();
        expect(mac.store.listAreas().first.id, 'sleep');
        expect(mac.records, isEmpty);
        expect(mac.sync.incomingRevision.value, 0);
      },
    );
  }
}
