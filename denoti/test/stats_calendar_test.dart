import 'package:denoti/data/journal_store.dart';
import 'package:denoti/main.dart';
import 'package:denoti/ui/area_style.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _key(String name) => find.byKey(ValueKey(name));
String _date(DateTime day) => day.toIso8601String().substring(0, 10);
Finder _mark(DateTime day) => _key('calendar-mark-${_date(day)}');
Finder _inside(Finder parent, Finder child) =>
    find.descendant(of: parent, matching: child, matchRoot: true);

extension on WidgetTester {
  Future<void> tapItem(String name) async {
    final button = _key(name);
    expect(button, findsOneWidget, reason: name);
    await Scrollable.ensureVisible(element(button), alignment: .5);
    await pumpAndSettle();
    expect(button.hitTestable(), findsOneWidget, reason: name);
    await tap(button);
    await pumpAndSettle();
  }

  Future<void> selectArea(String id) async {
    await tapItem('calendar-filter');
    await tapItem('calendar-filter-$id');
  }

  Future<void> calendar() async {
    await tapItem('tab-3');
    await tapItem('stats-calendar');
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
  const empty = (mood: null, note: '');

  setUp(() {
    today = DateUtils.dateOnly(DateTime.now());
    store = JournalStore.memory()
      ..markStarted()
      ..setLanguage('uk');
    addTearDown(store.close);
  });

  Future<void> open(
    WidgetTester tester, {
    Size size = const Size(402, 874),
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(Denoti(store: store));
    await tester.pumpAndSettle();
  }

  testWidgets('Filter changes the score, face and day preview together', (
    tester,
  ) async {
    store.saveDay(
      today,
      (mood: 5, note: 'День у місті'),
      const {
        'sport': AreaEntry(
          scale: AreaScale.faces,
          rating: 3,
          note: 'Біг у парку',
        ),
        'work': AreaEntry(scale: AreaScale.points, rating: 4, note: 'Звіт'),
      },
    );
    await open(tester);
    await tester.calendar();
    expect(_mark(today), findsOneWidget);
    await tester.tapItem('calendar-mode-scores');
    expect(_inside(_mark(today), find.text('5')), findsOneWidget);
    await tester.selectArea('work');
    expect(_inside(_mark(today), find.text('4')), findsOneWidget);
    expect(_key('calendar-area-sport'), findsNothing);
    expect(
      _inside(_key('calendar-area-work'), find.text('Звіт')),
      findsOneWidget,
    );
    await tester.tapItem('calendar-mode-faces');
    final face = _inside(_mark(today), find.byType(FaceIcon));
    expect(tester.widget<FaceIcon>(face).value, 4);
    await tester.selectArea('sport');
    expect(tester.widget<FaceIcon>(face).value, 3);
    expect(_key('calendar-area-work'), findsNothing);
    expect(find.text('Біг у парку'), findsOneWidget);
    await tester.selectArea('all');
    expect(tester.widget<FaceIcon>(face).value, 5);
    await tester.tapItem('calendar-mode-dots');
    expect(_mark(today), findsOneWidget);
    expect(face, findsNothing);
  });

  testWidgets('An unrated note keeps a dot but other areas stay blank', (
    tester,
  ) async {
    store.saveDay(today, empty, const {
      'sport': AreaEntry(scale: AreaScale.faces, note: 'День відпочинку'),
    });
    await open(tester);
    await tester.calendar();
    await tester.selectArea('sport');
    for (final mode in ['scores', 'faces', 'dots']) {
      await tester.tapItem('calendar-mode-$mode');
      final marker = _mark(today);
      expect(marker, findsOneWidget);
      expect(_inside(marker, find.byType(FaceIcon)), findsNothing);
      expect(_inside(marker, find.byType(Text)), findsNothing);
    }
    await tester.selectArea('work');
    expect(_mark(today), findsNothing);
    expect(find.text('День відпочинку'), findsNothing);
    expect(_key('calendar-area-sport'), findsNothing);
  });

  testWidgets('Hearts use their original binary scale after a scale change', (
    tester,
  ) async {
    store
      ..putArea(const Area(id: 'work', scale: AreaScale.hearts))
      ..saveDay(today, empty, const {
        'work': AreaEntry(scale: AreaScale.hearts, rating: 1),
        'love': AreaEntry(scale: AreaScale.hearts, rating: 2),
      })
      ..putArea(const Area(id: 'work', scale: AreaScale.points));
    await open(tester);
    await tester.calendar();
    await tester.selectArea('love');
    expect(_key('calendar-mode-scores'), findsNothing);
    expect(_key('calendar-mode-faces'), findsNothing);
    await tester.tapItem('calendar-mode-hearts');
    expect(
      _inside(_mark(today), find.byIcon(Icons.favorite_rounded)),
      findsOneWidget,
    );
    await tester.selectArea('work');
    await tester.tapItem('calendar-mode-scores');
    expect(
      _inside(_mark(today), find.byIcon(Icons.heart_broken_outlined)),
      findsOneWidget,
    );
    expect(
      _inside(_key('calendar-area-work'), find.text('Складно')),
      findsOneWidget,
    );
  });

  testWidgets('Private events never add a mark or a cycle filter', (
    tester,
  ) async {
    store
      ..setTrackerSettings(const TrackerSettings(counter: true, cycle: true))
      ..putPeriod(Period(start: today))
      ..saveDay(
        today,
        empty,
        const {},
        tracking: const TrackDay(count: 2, flow: 1),
      );
    await open(tester);
    await tester.tapItem('tab-3');
    expect(_key('weekly-area-cycle'), findsNothing);
    expect(_key('weekly-area-love'), findsNothing);
    await tester.tapItem('stats-calendar');
    expect(_key('calendar-first'), findsOneWidget);
    expect(_key('calendar-filter'), findsNothing);
    expect(_mark(today), findsNothing);
    final older = DateTime(today.year, today.month - 1, 1);
    store.saveDay(older, (mood: 3, note: 'Test'), const {});
    await tester.tapItem('stats-overview');
    await tester.tapItem('stats-calendar');
    expect(_key('calendar-day-${_date(today)}'), findsOneWidget);
    expect(_mark(today), findsNothing);
    await tester.tapItem('calendar-filter');
    expect(_key('calendar-filter-cycle'), findsNothing);
    await tester.tapItem('calendar-filter-love');
    expect(_mark(today), findsNothing);
    expect(_key('calendar-area-love'), findsNothing);
  });

  testWidgets('Older hidden and removed entries survive switching views', (
    tester,
  ) async {
    final older = DateTime(today.year, today.month - 1, 2);
    store
      ..putArea(
        const Area(id: 'books', name: 'Читання', scale: AreaScale.points),
      )
      ..saveDay(older, empty, const {
        'books': AreaEntry(
          scale: AreaScale.points,
          rating: 4,
          note: 'Третій розділ',
        ),
        'sleep': AreaEntry(
          scale: AreaScale.faces,
          duration: 8,
          note: 'Без будильника',
        ),
      })
      ..removeArea('books');
    await open(tester, size: const Size(320, 568));
    await tester.calendar();
    await tester.tapItem('calendar-previous');
    await tester.tapItem('calendar-day-${_date(older)}');
    await tester.selectArea('sleep');
    expect(_mark(older), findsOneWidget);
    expect(find.text('Без будильника'), findsOneWidget);
    await tester.selectArea('books');
    await tester.tapItem('calendar-mode-scores');
    await tester.tapItem('stats-overview');
    await tester.tapItem('stats-calendar');
    expect(_inside(_mark(older), find.text('4')), findsOneWidget);
    expect(find.text('Третій розділ'), findsOneWidget);
    expect(find.text('Без будильника'), findsNothing);
    expect(_key('calendar-edit'), findsNothing);
    await tester.tapItem('calendar-details');
    expect(_key('archive-area-sleep'), findsOneWidget);
    expect(_key('archive-area-books'), findsOneWidget);
    expect(_key('archive-edit'), findsNothing);
    await tester.tapItem('archive-close');
    expect(find.text('Без будильника'), findsNothing);
    await tester.tapItem('calendar-next');
    expect(_key('calendar-day-${_date(today)}'), findsOneWidget);
    expect(_mark(today), findsNothing);
  });

  testWidgets('Edit resumes the selected date draft and refreshes statistics', (
    tester,
  ) async {
    final day = DateTime(today.year, today.month, today.day - 5);
    store.saveDay(day, empty, const {
      'work': AreaEntry(scale: AreaScale.points, rating: 3),
    });
    await open(tester);
    await tester.tapItem('day-5');
    await tester.ensureVisible(_key('area-work-note'));
    await tester.enterText(_key('area-work-note'), 'Чернетка про роботу');
    await tester.pumpAndSettle();
    await tester.tapItem('day-0');
    await tester.calendar();
    if (day.month != today.month) await tester.tapItem('calendar-previous');
    await tester.tapItem('calendar-day-${_date(day)}');
    await tester.selectArea('work');
    await tester.tapItem('calendar-mode-scores');
    expect(find.text('Чернетка про роботу'), findsNothing);
    await tester.tapItem('calendar-edit');
    expect(find.text('Чернетка про роботу'), findsOneWidget);
    await tester.tapItem('area-work-rate-5');
    await tester.tapItem('save-day');
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    await tester.tapItem('tab-3');
    expect(_inside(_mark(day), find.text('5')), findsOneWidget);
    expect(find.text('Чернетка про роботу'), findsOneWidget);
    expect(store.readAreasBetween(day, day)[day]?['work']?.rating, 5);
  });

  testWidgets('Recent card shows unabridged notes and opens the right day', (
    tester,
  ) async {
    final note = List.filled(12, 'Ранкова пробіжка в парку').join('\n');
    store.saveDay(
      today,
      (mood: 3, note: 'Довгий запис'),
      {'sport': AreaEntry(scale: AreaScale.faces, note: note)},
    );
    await open(tester);
    await tester.tapItem('tab-3');
    await tester.tapItem('recent-${_date(today)}');
    final fullNote = _inside(_key('archive-area-sport'), find.text(note));
    expect(tester.widget<Text>(fullNote).maxLines, isNull);
    await tester.tapItem('archive-edit');
    expect(_key('area-sport-note'), findsOneWidget);
    expect(_key('archive-close'), findsNothing);
  });
}
