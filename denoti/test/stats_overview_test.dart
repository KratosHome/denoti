import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/main.dart';
import 'package:denoti/ui/insights.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _key(String key) => find.byKey(ValueKey(key));

Finder _areaText(String id, String text) =>
    find.descendant(of: _key('overview-area-$id'), matching: find.text(text));

extension on WidgetTester {
  Future<void> tapKey(String id) async {
    final control = _key(id);
    await Scrollable.ensureVisible(element(control), alignment: .5);
    await pumpAndSettle();
    await tap(control);
    await pumpAndSettle();
  }

  Future<void> choosePeriod(String id) async {
    await tapKey('stats-period');
    await tapKey('stats-period-$id');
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
  final today = DateTime(2026, 12, 16);

  setUp(() {
    store = JournalStore.memory()
      ..setLanguage('en')
      ..markStarted();
  });
  tearDown(() => store.close());

  Future<void> overview(WidgetTester tester) async {
    var calendar = false;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        supportedLocales: Strings.supportedLocales,
        localizationsDelegates: Strings.localizationsDelegates,
        theme: ThemeData(fontFamily: 'Manrope'),
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => StatsPage(
              store: store,
              today: today,
              onEdit: (_) {},
              revision: 0,
              active: true,
              showCalendar: calendar,
              onViewChanged: (value) => setState(() => calendar = value),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Each period averages only rated days inside its own range', (
    tester,
  ) async {
    store
      ..save(DateTime(2025, 12, 31), (mood: 5, note: 'previous year'))
      ..save(DateTime(2026), (mood: 2, note: 'January'))
      ..save(DateTime(2026, 12), (mood: 2, note: 'start of month'))
      ..save(DateTime(2026, 12, 14), (mood: 1, note: 'start of week'))
      ..save(DateTime(2026, 12, 15), (mood: null, note: 'without a score'))
      ..save(today, (mood: 5, note: 'today'))
      ..save(DateTime(2026, 12, 17), (mood: 1, note: 'future'));
    await overview(tester);
    expect(find.text('3.0'), findsOneWidget);
    expect(find.text('start of week'), findsOneWidget);
    expect(find.text('without a score'), findsOneWidget);
    expect(find.text('start of month'), findsNothing);
    await tester.choosePeriod('month');
    expect(find.text('2.7'), findsOneWidget);
    expect(find.text('start of month'), findsOneWidget);
    expect(find.text('January'), findsNothing);
    await tester.choosePeriod('year');
    expect(find.text('2.5'), findsOneWidget);
    expect(find.text('January'), findsOneWidget);
    expect(find.text('previous year'), findsNothing);
    expect(find.text('future'), findsNothing);
    await tester.tapKey('stats-calendar');
    await tester.tapKey('stats-overview');
    expect(find.text('2.5'), findsOneWidget);
    await tester.choosePeriod('week');
    expect(find.text('3.0'), findsOneWidget);
    expect(find.text('January'), findsNothing);
  });

  testWidgets('Archived hearts are counted and unlike scales stay separate', (
    tester,
  ) async {
    store
      ..saveDay(
        DateTime(2026, 1, 1),
        (mood: null, note: ''),
        const {
          'love': AreaEntry(scale: AreaScale.hearts, rating: 1),
          'work': AreaEntry(scale: AreaScale.hearts, rating: 2),
        },
      )
      ..saveDay(
        today,
        (mood: null, note: ''),
        const {
          'love': AreaEntry(scale: AreaScale.hearts, rating: 2),
          'work': AreaEntry(scale: AreaScale.points, rating: 5),
        },
      )
      ..removeArea('love');

    await overview(tester);
    expect(_key('weekly-area-love'), findsOneWidget);
    await tester.choosePeriod('month');
    expect(_areaText('love', 'Together · 1 / 1'), findsOneWidget);
    expect(_areaText('work', '5.0 / 5'), findsOneWidget);
    await tester.choosePeriod('year');
    expect(_areaText('love', 'Together · 1 / 2'), findsOneWidget);
    expect(_areaText('love', '1.5 / 5'), findsNothing);
    expect(_areaText('work', 'Active days · 2'), findsOneWidget);
    expect(_areaText('work', '3.5 / 5'), findsNothing);
    expect(store.listAreas().any((area) => area.id == 'love'), isFalse);
  });

  testWidgets('Closing the period sheet preserves the empty month or year', (
    tester,
  ) async {
    await tester.pumpWidget(Denoti(store: store));
    await tester.pumpAndSettle();
    await tester.tapKey('tab-3');
    await tester.choosePeriod('month');
    expect(find.text('No entries this month'), findsOneWidget);
    await tester.tapKey('stats-period');
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(_key('stats-period-month'), findsNothing);
    expect(find.text('No entries this month'), findsOneWidget);
    await tester.choosePeriod('year');
    final strings = Strings.of(tester.element(_key('stats-period')));
    expect(find.text(strings.weekEmpty), findsOneWidget);
    expect(find.text('Recent entries'), findsNothing);
    expect(find.text('Average mood'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'Narrow overview fits long area labels and caps recent previews',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 568);
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      const label = 'Дуже довга назва додаткової сфери щоденника';
      store.putArea(
        const Area(id: 'extra', name: label, scale: AreaScale.points),
      );
      for (var day = 1; day <= 16; day++) {
        store.saveDay(
          DateTime(2026, 12, day),
          (mood: 3, note: 'note $day'),
          const {'extra': AreaEntry(scale: AreaScale.points, rating: 4)},
        );
      }
      await overview(tester);
      expect(_key('weekly-area-extra'), findsOneWidget);
      for (final period in ['month', 'year']) {
        await tester.choosePeriod(period);
        expect(_areaText('extra', label), findsOneWidget);
        expect(_areaText('extra', 'Active days · 16'), findsOneWidget);
        expect(find.textContaining('note '), findsNWidgets(7));
        expect(find.text('note 16'), findsOneWidget);
        expect(find.text('note 9'), findsNothing);
        expect(tester.takeException(), isNull);
      }
    },
  );
}
