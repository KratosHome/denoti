import 'package:denoti/data/journal_store.dart';
import 'package:denoti/main.dart';
import 'package:denoti/ui/alarm_session.dart';
import 'package:denoti/ui/alerts.dart';
import 'package:denoti/ui/settings_page.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'Incoming alarms refresh once per batch and retry the last cancellation',
    (tester) async {
      final store = JournalStore.memory()
        ..markStarted()
        ..setLanguage('uk');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      final syncs = <Map>[];
      var failures = 0;
      messenger.setMockMethodCallHandler(alarmsChannel, (call) async {
        if (call.method == 'sync') {
          syncs.add(call.arguments as Map);
          if (failures > 0) {
            failures--;
            throw PlatformException(code: 'queue-unavailable');
          }
        }
        return {'mode': 'alarm', 'status': 'ok'};
      });
      messenger.setMockMethodCallHandler(alertsChannel, (call) async {
        return call.method == 'sync' ? 'ok' : true;
      });
      addTearDown(() {
        messenger.setMockMethodCallHandler(alarmsChannel, null);
        messenger.setMockMethodCallHandler(alertsChannel, null);
        store.close();
      });
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.reset);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpWidget(Denoti(store: store));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('tab-4')));
      await tester.pumpAndSettle();
      final incoming = tester
          .widget<SettingsPage>(find.byType(SettingsPage))
          .account
          .onIncoming!;
      syncs.clear();
      Future<void> batch() async {
        incoming();
        await tester.pump(const Duration(milliseconds: 150));
        await tester.pumpAndSettle();
      }

      await batch();
      expect(syncs, isEmpty);
      AlarmDraft draft(int minutes) => AlarmDraft(
        title: 'Підйом',
        start: DateTime.now(),
        minutes: minutes,
        rule: Recurrence(unit: RepeatUnit.day),
      );
      final id = store.addAlarm(draft(450));
      incoming();
      store.updateAlarm(id, draft(510));
      await batch();
      expect(syncs.single['activeIds'], [id]);
      expect(syncs.single['cancelIds'], [id]);
      final slot = (syncs.single['alarms'] as List).single;
      expect((slot['date'] as List).skip(3), [8, 30]);
      await batch();
      expect(syncs, hasLength(1));

      failures = 2;
      store.removeAlarm(id);
      await batch();
      expect(syncs, hasLength(2));
      expect(store.pendingAlarmCancellations.keys, [id]);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(syncs, hasLength(3));
      await alarmsFor(store).snapshot();
      await tester.pump(const Duration(seconds: 6));
      expect(syncs, hasLength(3));
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      expect(syncs, hasLength(4));
      for (final request in syncs.skip(1)) {
        expect(request['cancelIds'], [id]);
        expect(request['activeIds'], isEmpty);
        expect(request['alarms'], isEmpty);
      }
      expect(syncs.every((s) => s['requestPermission'] == false), isTrue);
      expect(store.pendingAlarmCancellations, isEmpty);
      await tester.pump(const Duration(seconds: 20));
      expect(syncs, hasLength(4));
      await tester.pumpWidget(const SizedBox.shrink());
    },
    variant: TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.macOS}),
  );
}
