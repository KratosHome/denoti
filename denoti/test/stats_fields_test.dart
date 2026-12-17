import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/ui/insights.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _key(String id) => find.byKey(ValueKey(id));

Finder _fieldText(String text) =>
    find.descendant(of: _key('stats-fields'), matching: find.text(text));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await (FontLoader(
      'Manrope',
    )..addFont(rootBundle.load('assets/Manrope.ttf'))).load();
  });

  late JournalStore store;
  setUp(() {
    store = JournalStore.memory()..markStarted();
    addTearDown(store.close);
  });

  void save(int day, String area, AreaEntry entry) {
    store.saveDay(
      DateTime(2026, 12, day),
      (mood: null, note: ''),
      {area: entry},
    );
  }

  Future<void> openReport(WidgetTester tester, String area) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(375, 812);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        supportedLocales: Strings.supportedLocales,
        localizationsDelegates: Strings.localizationsDelegates,
        theme: ThemeData(fontFamily: 'Manrope'),
        home: Scaffold(
          body: StatsPage(
            store: store,
            today: DateTime(2026, 12, 17),
            active: true,
            revision: 0,
            showCalendar: false,
            onViewChanged: (_) {},
            onEdit: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final target = _key('weekly-area-$area');
    await Scrollable.ensureVisible(tester.element(target), alignment: .5);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  testWidgets(
    'A report groups saved field definitions, counting zero, no and text',
    (t) async {
      const km = AreaField(
        id: 'length',
        name: 'Distance',
        kind: AreaFieldKind.number,
        unit: 'km',
      );
      const miles = AreaField(
        id: 'length',
        name: 'Distance',
        kind: AreaFieldKind.number,
        unit: 'mi',
      );
      const done = AreaField(
        id: 'finish',
        name: 'Finished',
        kind: AreaFieldKind.yesNo,
      );
      const place = AreaField(
        id: 'place',
        name: 'Destination',
        kind: AreaFieldKind.text,
      );
      const area = Area(
        id: 'hike',
        name: 'Hike',
        scale: AreaScale.points,
        fields: [km, done, place],
      );
      store.putArea(area);
      save(
        14,
        'hike',
        const AreaEntry(
          scale: AreaScale.points,
          answers: [
            AreaAnswer(field: km, value: '3,125'),
            AreaAnswer(field: done, value: 'no'),
            AreaAnswer(field: place, value: 'Peak'),
          ],
        ),
      );
      save(
        15,
        'hike',
        const AreaEntry(
          scale: AreaScale.points,
          answers: [
            AreaAnswer(field: km, value: '0'),
            AreaAnswer(field: done, value: 'yes'),
          ],
        ),
      );
      store.putArea(area.copyWith(fields: [miles]));
      save(
        16,
        'hike',
        const AreaEntry(
          scale: AreaScale.points,
          answers: [AreaAnswer(field: miles, value: '2.1')],
        ),
      );
      store.removeArea('hike');
      await openReport(t, 'hike');
      expect(_fieldText('Distance'), findsNWidgets(2));
      expect(_fieldText('Total · 3.125 km'), findsOneWidget);
      expect(_fieldText('Average · 1.563 km'), findsOneWidget);
      expect(_fieldText('Average · 2.1 mi'), findsOneWidget);
      expect(_fieldText('Yes · 1'), findsOneWidget);
      expect(_fieldText('No · 1'), findsOneWidget);
      expect(_fieldText('Destination'), findsOneWidget);
      expect(_fieldText('Text'), findsOneWidget);
      expect(_fieldText('Entries · 1'), findsNWidgets(2));
      expect(_fieldText('Entries · 2'), findsNWidgets(2));
    },
  );

  testWidgets('Sleep uses only logged hours and preserves legacy units', (
    t,
  ) async {
    save(
      14,
      'sleep',
      const AreaEntry(
        scale: AreaScale.faces,
        duration: 8,
        metric: 2,
        field: 'Naps',
        unit: 'min',
      ),
    );
    save(15, 'sleep', const AreaEntry(scale: AreaScale.faces, duration: 7));
    save(16, 'sleep', const AreaEntry(scale: AreaScale.faces, note: 'Rested'));
    save(18, 'sleep', const AreaEntry(scale: AreaScale.faces, duration: 4));
    await openReport(t, 'sleep');
    expect(_fieldText('Total · 15 h'), findsOneWidget);
    expect(_fieldText('Average · 7.5 h'), findsOneWidget);
    expect(_fieldText('Entries · 2'), findsOneWidget);
    expect(_fieldText('Naps'), findsOneWidget);
    expect(_fieldText('Total · 2 min'), findsOneWidget);
  });

  testWidgets('No fields are inferred from a note or an exercise duration', (
    t,
  ) async {
    save(
      14,
      'sport',
      const AreaEntry(
        scale: AreaScale.faces,
        note: 'Field day',
        walk: true,
        duration: 25,
      ),
    );
    await openReport(t, 'sport');
    expect(_key('weekly-area-sport'), findsNothing);
    expect(_key('stats-fields'), findsNothing);
  });
}
