import 'package:denoti/data/journal_store.dart';
import 'package:denoti/main.dart';
import 'package:denoti/sync/change.dart';
import 'package:denoti/ui/settings_page.dart';
import 'package:denoti/ui/sync_editor.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'journal_test_client.dart';

Finder _key(String id) => find.byKey(ValueKey(id));

extension on WidgetTester {
  Future<void> choose(String id) async {
    final button = _key(id);
    await Scrollable.ensureVisible(element(button), alignment: .5);
    await pumpAndSettle();
    await tap(button);
    await pumpAndSettle();
  }
}

void main() {
  final day = DateUtils.dateOnly(DateTime.now());
  late JournalTestClient local, remote;
  const settings = TrackerSettings(counter: true, emoji: '🍒');
  JournalTestClient client(String id, String peer) =>
      JournalTestClient(id, peer)
        ..reminders = true
        ..counter = true
        ..relationships = true;

  Future<void> open(WidgetTester t, Size size) async {
    final a = SyncChange.uuid(), b = SyncChange.uuid();
    local = client(a, b);
    remote = client(b, a);
    local.store
      ..markStarted()
      ..setLanguage('uk')
      ..setTrackerSettings(const TrackerSettings(cycle: true, cycleLength: 28));
    remote.store.setTrackerSettings(settings);
    await remote.sync.enable();
    await local.sync.enable();
    await remote.send(local);
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = size;
    addTearDown(t.view.reset);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pumpWidget(Denoti(store: local.store));
    await t.pumpAndSettle();
    await t.choose('tab-4');
    final account = t.widget<SettingsPage>(find.byType(SettingsPage)).account;
    local.sync.incomingRevision.addListener(account.onIncoming!);
    await t.choose('settings-trackers');
    expect(syncEditors(local.store).value, 1);
    expect(account.deliveryPaused, isTrue);
  }

  Future<void> receive(WidgetTester t) async {
    expect(syncEditors(local.store).value, 0);
    final account = t.widget<SettingsPage>(find.byType(SettingsPage)).account;
    expect(account.deliveryPaused, isFalse);
    await remote.send(local);
    await t.pump(const Duration(milliseconds: 150));
    await t.pumpAndSettle();
  }

  testWidgets(
    'History from settings receives updates and retains an unfinished form',
    (t) async {
      await open(t, const Size(320, 568));
      final field = _key('cycle-length');
      await Scrollable.ensureVisible(t.element(field), alignment: .5);
      await t.pumpAndSettle();
      await t.enterText(field, '29');
      await t.choose('tracker-counter-history');
      remote.store
        ..setTrackerSettings(settings.copyWith(emoji: '✨'))
        ..saveCounter(day, 3);
      await receive(t);
      expect(find.text('✨ ×3'), findsOneWidget);
      await t.choose('counter-edit');
      expect(syncEditors(local.store).value, 1);
      await t.choose('private-counter-minus');
      await t.choose('private-counter-save');
      expect(syncEditors(local.store).value, 0);
      await local.send(remote);
      expect(remote.store.readTracking(day, day)[day]?.count, 2);
      await t.choose('counter-close');
      expect(syncEditors(local.store).value, 1);
      expect(find.text('29'), findsOneWidget);
      await t.choose('tracker-save');
      expect(syncEditors(local.store).value, 0);
      expect(
        local.store.trackerSettings,
        settings.copyWith(emoji: '✨', cycle: true, cycleLength: 29),
      );
      await local.send(remote);
      expect(remote.store.trackerSettings, settings.copyWith(emoji: '✨'));
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'Remote disable closes history and preserves a pending emoji choice',
    (t) async {
      await open(t, const Size(1040, 780));
      await t.choose('emoji-🔥');
      await t.choose('tracker-counter-history');
      remote.store.setTrackerSettings(settings.copyWith(counter: false));
      await receive(t);
      expect(_key('counter-close'), findsNothing);
      expect(_key('tracker-counter-history'), findsNothing);
      expect(syncEditors(local.store).value, 1);
      await t.choose('tracker-save');
      expect(syncEditors(local.store).value, 0);
      expect(local.store.trackerSettings.counter, isFalse);
      expect(local.store.trackerSettings.emoji, '🔥');
      await local.send(remote);
      expect(
        remote.store.trackerSettings,
        settings.copyWith(counter: false, emoji: '🔥'),
      );
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );
}
