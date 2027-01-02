import 'package:denoti/data/journal_store.dart';
import 'package:denoti/main.dart';
import 'package:denoti/sync/change.dart';
import 'package:denoti/ui/settings_page.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'journal_test_client.dart';

void main() {
  testWidgets(
    'The open plans list shows the latest time after a delayed rename is replayed',
    (t) async {
      final a = SyncChange.uuid(), b = SyncChange.uuid();
      final local = JournalTestClient(a, b), peer = JournalTestClient(b, a);
      local.store
        ..markStarted()
        ..setLanguage('uk');
      final day = DateUtils.dateOnly(DateTime.now());
      PlanDraft task(String title, int minutes) =>
          PlanDraft(start: day, title: title, minutes: minutes);
      peer.store.addPlan(task('Прогулянка', 600));
      await local.sync.enable();
      await peer.sync.enable();
      await peer.send(local);
      final id = local.store.plansBetween(day, day).single.id;

      t.view.devicePixelRatio = 1;
      t.view.physicalSize = defaultTargetPlatform == TargetPlatform.iOS
          ? const Size(390, 844)
          : const Size(1080, 740);
      addTearDown(t.view.reset);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await t.pumpWidget(Denoti(store: local.store));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('tab-4')));
      await t.pumpAndSettle();
      final account = t.widget<SettingsPage>(find.byType(SettingsPage)).account;
      final incoming = account.onIncoming!;
      local.sync.incomingRevision.addListener(incoming);
      addTearDown(() => local.sync.incomingRevision.removeListener(incoming));
      await t.tap(find.byKey(const ValueKey('tab-1')));
      await t.pumpAndSettle();

      final row = find.byKey(ValueKey('plan-open-$id'));
      Finder inRow(String text) =>
          find.descendant(of: row, matching: find.text(text));
      String time(int minute) =>
          TimeOfDay(hour: 10, minute: minute).format(t.element(row));
      void update(int minutes) => peer.store.updatePlan(
        peer.store.plansBetween(day, day).single,
        task('Пробіжка', minutes),
        onlyThis: false,
      );

      update(600);
      await peer.sync.prepare();
      final (op, rename) = peer.packets.singleWhere((p) => p.$2.kind == 'plan');
      update(630);
      expect(inRow('Прогулянка'), findsOneWidget);
      expect(inRow(time(0)), findsOneWidget);
      await peer.send(local);
      expect(await local.sync.receive(b, op, rename.bytes()), isTrue);
      await t.pump(const Duration(milliseconds: 150));
      await t.pumpAndSettle();
      expect(local.store.plansBetween(day, day).single.id, id);
      expect(local.sync.conflicts, isEmpty);
      expect(inRow('Пробіжка'), findsOneWidget);
      expect(inRow(time(30)), findsOneWidget);
      expect(inRow('Прогулянка'), findsNothing);
      expect(inRow(time(0)), findsNothing);
    },
    variant: TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.macOS}),
  );
}
