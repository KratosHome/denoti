import 'package:denoti/data/journal_store.dart';
import 'package:denoti/main.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder key(String name) => find.byKey(ValueKey(name));

extension on WidgetTester {
  Future<Finder> reveal(String name) async {
    final item = key(name);
    expect(item, findsOneWidget);
    await Scrollable.ensureVisible(element(item), alignment: .5);
    await pumpAndSettle();
    expect(item.hitTestable(), findsOneWidget, reason: name);
    return item;
  }

  Future<void> tapItem(String name) async {
    await tap(await reveal(name));
    await pumpAndSettle();
  }

  Future<void> fill(String name, String value) async {
    await enterText(await reveal(name), value);
    await pumpAndSettle();
  }

  Future<void> dismissSheet() async {
    await binding.handlePopRoute();
    await pumpAndSettle();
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
  final today = DateUtils.dateOnly(DateTime.now());
  final yesterday = DateTime(today.year, today.month, today.day - 1);
  const both = TrackerSettings(
    counter: true,
    cycle: true,
    cycleLength: 28,
    periodLength: 5,
  );

  Future<void> open(
    WidgetTester tester, {
    TrackerSettings settings = const TrackerSettings(),
    String language = 'uk',
    Size size = const Size(402, 874),
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    store = JournalStore.memory()
      ..setLanguage(language)
      ..setTrackerSettings(settings)
      ..markStarted();
    addTearDown(store.close);
    await tester.pumpWidget(Denoti(store: store));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'Emoji counter is opt-in, per date, independent of hearts and private',
    (tester) async {
      await open(tester);
      expect(key('counter-plus'), findsNothing);
      expect(key('cycle-card'), findsNothing);
      await tester.tapItem('area-love-edit');
      await tester.tapItem('area-trackers');
      await tester.tapItem('tracker-counter');
      await tester.tapItem('emoji-🍒');
      await tester.tapItem('tracker-save');
      await tester.dismissSheet();
      expect(store.trackerSettings.emoji, '🍒');
      await tester.tapItem('counter-plus');
      await tester.tapItem('counter-plus');
      await tester.tapItem('counter-plus');
      await tester.tapItem('counter-minus');
      expect(store.readTracking(today, today)[today]?.count, 2);
      expect(store.readDraft(today), isNull);
      await tester.tapItem('day-1');
      expect(tester.widget<Text>(key('counter-value')).data, '0');
      await tester.tapItem('day-0');
      expect(tester.widget<Text>(key('counter-value')).data, '2');
      expect(store.readTracking(today, today)[today]?.count, 2);
      expect(store.readBetween(today, today), isEmpty);
      expect(store.readAreasBetween(today, today), isEmpty);
      await tester.tapItem('counter-history');
      expect(find.text('🍒 2'), findsOneWidget);
      await tester.tapItem('counter-week');
      await tester.tapItem('counter-year');
      await tester.tapItem('counter-close');
      await tester.tapItem('tab-1');
      expect(find.textContaining('🍒'), findsNothing);
      await tester.tapItem('tab-3');
      expect(find.textContaining('🍒'), findsNothing);
      await tester.tapItem('stats-calendar');
      expect(find.textContaining('🍒'), findsNothing);
      await tester.tapItem('tab-0');
      await tester.tapItem('counter-minus');
      await tester.tapItem('counter-minus');
      expect(store.readTracking(today, today), isEmpty);
      expect(store.readDraft(today), isNull);
      expect(key('confirm-delete-day'), findsNothing);
    },
  );

  testWidgets(
    'Dates persist independently and ending includes the selected date',
    (tester) async {
      await open(tester, settings: both);
      await tester.tapItem('day-1');
      await tester.tapItem('cycle-start');
      await tester.tapItem('cycle-confirm');
      expect(store.periods(), [Period(start: yesterday)]);
      await tester.tapItem('day-0');
      await tester.tapItem('cycle-end');
      await tester.tapItem('cycle-confirm');
      expect(store.periods(), [Period(start: yesterday, end: today)]);
      await tester.tapItem('flow-2');
      await tester.tapItem('feeling-3');
      await tester.tapItem('symptom-pain');
      await tester.tapItem('symptom-tired');
      await tester.tapItem('symptom-tired');
      await tester.tapItem('counter-plus');
      expect(
        store.readTracking(today, today)[today],
        const TrackDay(count: 1, flow: 2, feeling: 3, pain: true),
      );
      expect(store.readBetween(yesterday, today), isEmpty);
      await tester.tapItem('cycle-history');
      await tester.tapItem('cycle-checkins');
      expect(
        key('cycle-checkin-${today.toIso8601String().split('T').first}'),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.textContaining('❤️‍🔥'),
        ),
        findsNothing,
      );
      await tester.dismissSheet();
      await tester.tapItem(
        'period-edit-${yesterday.toIso8601String().split('T').first}',
      );
      await tester.tapItem('period-remove');
      await tester.tapItem('period-remove-confirm');
      expect(store.periods(), isEmpty);
      expect(store.readTracking(today, today)[today]!.pain, isTrue);
    },
  );

  testWidgets('Setup validates lengths and permits earlier calendar dates', (
    tester,
  ) async {
    await open(tester);
    await tester.tapItem('tab-4');
    await tester.tapItem('settings-trackers');
    await tester.tapItem('tracker-cycle');
    await tester.fill('cycle-length', '4');
    await tester.fill('period-length', '5');
    await tester.tapItem('tracker-save');
    expect(store.trackerSettings.cycle, isFalse);
    await tester.fill('cycle-length', '٢٨');
    await tester.tapItem('tracker-save');
    expect(store.trackerSettings.cycleLength, 28);
    await tester.tapItem('period-add');
    await tester.tapItem('period-start-date');
    final picker = tester.widget<CalendarDatePicker>(
      find.byType(CalendarDatePicker),
    );
    expect(picker.firstDate.isBefore(DateTime(today.year - 1)), isTrue);
    expect(picker.lastDate, today);
    await tester.dismissSheet();
    await tester.tapItem('period-save');
    expect(store.periods().single.start, today);
    await tester.dismissSheet();
    await tester.tapItem('tab-0');
    expect(key('cycle-end'), findsOneWidget);
  });

  testWidgets(
    'Hiding trackers never changes existing check-ins or exposes them on ordinary edits',
    (tester) async {
      await open(tester, settings: both);
      await tester.tapItem('counter-plus');
      await tester.tapItem('symptom-bloating');
      expect(
        store.readTracking(today, today)[today],
        const TrackDay(count: 1, bloating: true),
      );
      await tester.tapItem('tab-4');
      await tester.tapItem('settings-trackers');
      await tester.tapItem('tracker-cycle');
      await tester.tapItem('tracker-counter');
      await tester.tapItem('tracker-save');
      await tester.tapItem('tab-0');
      expect(key('counter-plus'), findsNothing);
      expect(key('cycle-card'), findsNothing);
      expect(find.text('Збережено'), findsNothing);
      await tester.tapItem('area-love-rate-2');
      await tester.fill('area-love-note', '🌼');
      expect(
        store.readTracking(today, today)[today],
        const TrackDay(count: 1, bloating: true),
      );
      expect(store.readAreasBetween(today, today)[today]!['love']!.rating, 2);
    },
  );

  testWidgets(
    'Notification opt-in is explicit and denial leaves tracking usable',
    (tester) async {
      const channel = MethodChannel('app.denoti.journal/reminder');
      final messages = <Map>[];
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (call) async {
        final args = call.arguments as Map;
        messages.add(args);
        return args['requestPermission'] != true;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      await open(tester, settings: both);
      expect(messages.where((m) => m['requestPermission'] == true), isEmpty);
      await tester.tapItem('tab-4');
      await tester.tapItem('settings-trackers');
      await tester.tapItem('tracker-reminders');
      expect(messages.where((m) => m['requestPermission'] == true), isEmpty);
      await tester.tapItem('tracker-save');
      expect(
        messages.where((m) => m['requestPermission'] == true),
        hasLength(1),
      );
      expect(store.trackerSettings.reminders, isFalse);
      expect(store.trackerSettings.cycle, isTrue);
      expect(find.textContaining('дозвіл на сповіщення'), findsOneWidget);
    },
  );

  testWidgets(
    'Only the next date and neutral message go to the OS and disabling cancels it',
    (tester) async {
      const channel = MethodChannel('app.denoti.journal/reminder');
      final messages = <Map>[];
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (call) async {
        messages.add(call.arguments as Map);
        return true;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      await open(tester, settings: both);
      store.putPeriod(Period(start: yesterday, end: today));
      await tester.tapItem('tab-4');
      await tester.tapItem('settings-trackers');
      await tester.tapItem('tracker-reminders');
      await tester.tapItem('tracker-save');
      final next = DateTime(today.year, today.month, today.day + 27);
      expect(messages.last, {
        'date': [next.year, next.month, next.day, 9, 0],
        'requestPermission': true,
        'body': 'Знайди хвилинку для себе.',
      });
      await tester.tapItem('settings-trackers');
      await tester.tapItem('tracker-cycle');
      await tester.tapItem('tracker-save');
      expect(messages.last['date'], isNull);
      expect(messages.last['requestPermission'], isFalse);
      expect(store.trackerSettings.reminders, isFalse);
      expect(store.periods().single.start, yesterday);
    },
  );

  for (final lang in ['ar', 'uk', 'de']) {
    testWidgets('Private tracking fits narrow layout in $lang', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await open(
        tester,
        settings: both,
        language: lang,
        size: const Size(320, 568),
      );
      await tester.tapItem('counter-plus');
      await tester.tapItem('flow-3');
      expect(
        store.readTracking(today, today)[today],
        const TrackDay(count: 1, flow: 3),
      );
      await tester.tapItem('counter-history');
      await tester.tapItem('counter-close');
      await tester.tapItem('cycle-history');
      await tester.dismissSheet();
      await tester.tapItem('tab-4');
      await tester.tapItem('settings-trackers');
      await tester.tapItem('tracker-save');
      expect(tester.takeException(), isNull);
    });
  }
}
