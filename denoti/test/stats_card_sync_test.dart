import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/main.dart';
import 'package:denoti/sync/change.dart';
import 'package:denoti/ui/journal_clock.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'audit_fixture.dart';
import 'journal_test_client.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(AuditFixture.loadFont);

  testWidgets('Card edits reach an open peer and survive both restarts', (
    t,
  ) async {
    final root = Directory.systemTemp.createTempSync('denoti-card-sync-');
    addTearDown(() => root.deleteSync(recursive: true));
    final today = DateTime(2026, 12, 30);
    JournalClock.debugNow = today;
    addTearDown(() => JournalClock.debugNow = null);
    addTearDown(t.view.reset);
    t.view.devicePixelRatio = 1;

    JournalTestClient client(String id, String peer) {
      final directory = Directory('${root.path}/$id')..createSync();
      return JournalTestClient(id, peer, directory: directory)
        ..preferences = true
        ..statsPreferences = true;
    }

    Future<void> choose(String id) async {
      final target = find.byKey(ValueKey(id));
      await Scrollable.ensureVisible(t.element(target), alignment: .5);
      await t.pumpAndSettle();
      await t.tap(target);
      await t.pumpAndSettle();
    }

    Future<void> open(JournalTestClient device, TargetPlatform platform) async {
      await t.pumpWidget(const SizedBox.shrink());
      debugDefaultTargetPlatformOverride = platform;
      t.view.physicalSize = platform == TargetPlatform.iOS
          ? const Size(390, 844)
          : const Size(1064, 804);
      await t.pumpWidget(Denoti(store: device.store));
      await t.pumpAndSettle();
      await choose('tab-3');
      await choose('stats-overview');
    }

    Key cardKey(StatsMetric metric) => ValueKey('stats-card-${metric.name}');
    final keys = StatsMetric.values.map(cardKey).toSet();
    void checkCards(List<StatsMetric> visible) {
      final cards = find.byWidgetPredicate(
        (widget) => keys.contains(widget.key),
      );
      expect(t.widgetList(cards).map((w) => w.key), visible.map(cardKey));
    }

    final a = SyncChange.uuid(), b = SyncChange.uuid();
    final mac = client(a, b), phone = client(b, a);
    mac.store
      ..markStarted()
      ..save(today, (mood: 4, note: ''));
    phone.store.markStarted();
    await mac.sync.enable();
    await phone.sync.enable();
    await mac.send(phone);
    await phone.send(mac);

    const macLayout = [StatsMetric.timer, StatsMetric.tasks, StatsMetric.mood];
    const phoneLayout = [
      StatsMetric.tasks,
      StatsMetric.timer,
      StatsMetric.mood,
      StatsMetric.notes,
    ];
    try {
      await open(mac, TargetPlatform.macOS);
      checkCards(StatsMetric.defaults);
      await choose('stats-customize');
      await choose('stats-up-timer');
      await choose('stats-hide-goals');
      await choose('stats-apply-cards');
      checkCards(macLayout);

      await open(phone, TargetPlatform.iOS);
      checkCards(StatsMetric.defaults);
      await mac.send(phone);
      await t.pumpAndSettle();
      checkCards(macLayout);
      await choose('stats-customize');
      await choose('stats-up-tasks');
      await choose('stats-add-notes');
      await choose('stats-apply-cards');
      checkCards(phoneLayout);

      await open(mac, TargetPlatform.macOS);
      checkCards(macLayout);
      await phone.send(mac);
      await t.pumpAndSettle();
      checkCards(phoneLayout);

      await t.pumpWidget(const SizedBox.shrink());
      mac.close();
      phone.close();
      await open(client(a, b), TargetPlatform.macOS);
      checkCards(phoneLayout);
      await open(client(b, a), TargetPlatform.iOS);
      checkCards(phoneLayout);
    } finally {
      await t.pumpWidget(const SizedBox.shrink());
      debugDefaultTargetPlatformOverride = null;
    }
  });
}
