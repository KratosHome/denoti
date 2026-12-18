import 'package:denoti/data/journal_store.dart';
import 'package:denoti/main.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _key(String name) => find.byKey(ValueKey(name));

extension on WidgetTester {
  Future<void> tapItem(String name) async {
    final item = _key(name);
    expect(item, findsOneWidget, reason: name);
    await Scrollable.ensureVisible(element(item), alignment: .5);
    await pumpAndSettle();
    expect(item.hitTestable(), findsOneWidget, reason: name);
    await tap(item);
    await pumpAndSettle();
    if (name == 'save-day') {
      await pump(const Duration(seconds: 3));
      await pumpAndSettle();
    }
  }

  Future<void> removeArea(String id) async {
    await tapItem('manage-areas');
    await tapItem('area-remove-$id');
    await tapItem('remove-confirm');
    expect(_key('manage-$id'), findsNothing);
    await tapItem('area-done');
  }

  Future<void> restoreArea(String id) async {
    await tapItem('add-area');
    await tapItem('template-$id');
    expect(_key('template-$id'), findsNothing);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await (FontLoader(
      'Manrope',
    )..addFont(rootBundle.load('assets/Manrope.ttf'))).load();
  });

  late JournalStore store;
  late DateTime today;

  setUp(() {
    today = DateUtils.dateOnly(DateTime.now());
    store = JournalStore.memory()
      ..markStarted()
      ..setLanguage('uk');
    addTearDown(store.close);
  });

  Future<void> open(WidgetTester tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(402, 874);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(Denoti(store: store));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'Dragging a row down moves it past Cycle and preserves the draft',
    (tester) async {
      store.setTrackerSettings(const TrackerSettings(cycle: true));
      await open(tester);
      final note = _key('area-love-note');
      await tester.ensureVisible(note);
      await tester.enterText(note, 'Без втрати чернетки');
      await tester.pumpAndSettle();
      await tester.tapItem('manage-areas');
      final from = tester.getCenter(_key('area-drag-love'));
      final to = tester.getCenter(_key('area-drag-cycle'));
      await tester.timedDragFrom(
        from,
        to - from + const Offset(0, 12),
        const Duration(milliseconds: 500),
      );
      await tester.pumpAndSettle();
      expect(store.listAreas().last.id, 'love');
      await tester.tapItem('area-done');
      expect(
        tester.getTopLeft(_key('cycle-card')).dy,
        lessThan(tester.getTopLeft(note).dy),
      );
      expect(find.text('Без втрати чернетки'), findsOneWidget);
      await tester.tapItem('save-day');
      expect(
        store.readAreasBetween(today, today)[today]!['love']!.note,
        'Без втрати чернетки',
      );
    },
  );

  testWidgets(
    'Delete inside the editor and restore via the manager on a narrow screen',
    (tester) async {
      await open(tester);
      tester.view.physicalSize = const Size(320, 568);
      await tester.pumpAndSettle();
      await tester.tapItem('area-love-edit');
      await tester.tapItem('area-editor-remove');
      await tester.tapItem('remove-confirm');
      expect(_key('area-love-note'), findsNothing);
      await tester.tapItem('manage-areas');
      await tester.tapItem('area-new');
      await tester.tapItem('template-love');
      expect(_key('manage-love'), findsOneWidget);
      await tester.tapItem('area-done');
      expect(_key('area-love-rate-2'), findsOneWidget);
      expect(_key('area-love-rate-3'), findsNothing);
    },
  );

  testWidgets('Cancelling removal keeps the relationship and its counter', (
    tester,
  ) async {
    store.setTrackerSettings(const TrackerSettings(counter: true));
    await open(tester);
    await tester.tapItem('manage-areas');
    await tester.tapItem('area-remove-love');
    await tester.tapItem('remove-cancel');
    expect(_key('manage-love'), findsOneWidget);
    await tester.tapItem('area-done');
    expect(_key('area-love-note'), findsOneWidget);
    expect(_key('counter-plus'), findsOneWidget);
    expect(store.trackerSettings.counter, isTrue);
  });

  testWidgets(
    'Restoring Relationships keeps hearts and history but not opt-in',
    (tester) async {
      const relationship = AreaEntry(
        scale: AreaScale.hearts,
        rating: 2,
        note: 'Прогулянка разом',
      );
      store
        ..setTrackerSettings(const TrackerSettings(counter: true, cycle: true))
        ..saveDay(
          today,
          (mood: null, note: ''),
          const {'love': relationship},
          tracking: const TrackDay(count: 2),
        );
      await open(tester);
      await tester.removeArea('love');
      expect(_key('area-love-note'), findsNothing);
      expect(_key('counter-plus'), findsNothing);
      expect(_key('cycle-card'), findsOneWidget);
      expect(store.trackerSettings.counter, isFalse);
      await tester.restoreArea('love');
      expect(_key('area-love-rate-2'), findsOneWidget);
      expect(_key('area-love-rate-3'), findsNothing);
      expect(find.text(relationship.note), findsOneWidget);
      expect(_key('counter-plus'), findsNothing);
      expect(store.trackerSettings.counter, isFalse);
      expect(store.readTracking(today, today)[today]?.count, 2);
      expect(
        store.readAreasBetween(today, today)[today]?['love'],
        relationship,
      );
    },
  );

  testWidgets('Cycle restores the timeline without restarting reminders', (
    tester,
  ) async {
    const channel = MethodChannel('app.denoti.journal/reminder');
    final messenger = tester.binding.defaultBinaryMessenger;
    final messages = <Map>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      messages.add(call.arguments as Map);
      return true;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    final period = Period(start: today);
    const checkIn = TrackDay(flow: 2, pain: true);
    store
      ..setTrackerSettings(
        const TrackerSettings(
          counter: true,
          cycle: true,
          reminders: true,
          cycleLength: 28,
        ),
      )
      ..putPeriod(period)
      ..saveDay(today, (mood: null, note: ''), const {}, tracking: checkIn);
    await open(tester);
    expect(_key('cycle-end'), findsOneWidget);
    messages.clear();
    await tester.removeArea('cycle');
    expect(_key('cycle-card'), findsNothing);
    expect(_key('counter-plus'), findsOneWidget);
    expect(store.trackerSettings.cycle, isFalse);
    expect(store.trackerSettings.reminders, isFalse);
    expect(messages, isNotEmpty);
    expect(messages.last['date'], isNull);
    await tester.restoreArea('cycle');
    expect(_key('cycle-card'), findsOneWidget);
    expect(_key('cycle-end'), findsOneWidget);
    expect(_key('area-cycle-note'), findsNothing);
    expect(store.trackerSettings.cycle, isTrue);
    expect(store.trackerSettings.reminders, isFalse);
    expect(store.periods(), [period]);
    expect(store.readTracking(today, today)[today], checkIn);
    expect(store.readBetween(today, today), isEmpty);
    expect(messages.any((m) => m['requestPermission'] == true), isFalse);
  });

  testWidgets('Adding hidden Sleep reveals the original duration control', (
    tester,
  ) async {
    await open(tester);
    expect(_key('area-sleep-duration'), findsNothing);
    await tester.restoreArea('sleep');
    expect(_key('area-sleep-duration'), findsOneWidget);
    expect(
      store.listAreas().singleWhere((a) => a.id == 'sleep').visible,
      isTrue,
    );
  });

  testWidgets('Editing a day while a custom area is removed keeps its data', (
    tester,
  ) async {
    const reading = Area(
      id: 'extra42',
      name: 'Читання',
      scale: AreaScale.points,
      field: 'Сторінки',
      unit: 'стор.',
    );
    const record = AreaEntry(
      scale: AreaScale.points,
      note: 'Ще один розділ',
      metric: 18,
      field: 'Сторінки',
      unit: 'стор.',
    );
    store
      ..putArea(reading)
      ..saveDay(today, (mood: null, note: ''), const {'extra42': record});
    await open(tester);
    await tester.removeArea(reading.id);
    expect(_key('area-extra42-note'), findsNothing);
    await tester.tapItem('mood-4');
    await tester.tapItem('save-day');
    expect(store.readBetween(today, today)[today]?.mood, 4);
    await tester.tapItem('tab-3');
    await tester.tapItem('stats-calendar');
    expect(_key('calendar-area-extra42'), findsOneWidget);
    await tester.tapItem('tab-0');
    await tester.restoreArea(reading.id);
    expect(store.listAreas().singleWhere((a) => a.id == reading.id), reading);
    expect(store.readAreasBetween(today, today)[today]?[reading.id], record);
    expect(_key('area-extra42-metric'), findsOneWidget);
    expect(find.text(record.note), findsOneWidget);
  });
}
