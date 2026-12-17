import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/ui/insights.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _key(String id) => find.byKey(ValueKey(id));

void _value(String id, String value) {
  expect(
    find.descendant(of: _key(id), matching: find.text(value), matchRoot: true),
    findsOneWidget,
    reason: id,
  );
}

extension on WidgetTester {
  Future<void> choose(String id) async {
    final target = _key(id);
    expect(target, findsOneWidget, reason: id);
    await Scrollable.ensureVisible(element(target), alignment: .5);
    await pumpAndSettle();
    await tap(target);
    await pumpAndSettle();
  }

  Future<void> openStats(JournalStore store, DateTime today) async {
    view.devicePixelRatio = 1;
    view.physicalSize = const Size(402, 874);
    addTearDown(view.reset);
    await pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        supportedLocales: Strings.supportedLocales,
        localizationsDelegates: Strings.localizationsDelegates,
        theme: ThemeData(fontFamily: 'Manrope'),
        home: Scaffold(
          body: StatsPage(
            store: store,
            today: today,
            active: true,
            revision: 0,
            showCalendar: false,
            onViewChanged: (_) => fail('Unexpected calendar switch'),
            onEdit: (_) => fail('Unexpected edit'),
          ),
        ),
      ),
    );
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
  const blank = (mood: null, note: '');
  DateTime dec(int day) => DateTime(2026, 12, day);

  setUp(() {
    store = JournalStore.memory()..markStarted();
    addTearDown(store.close);
  });

  testWidgets('Work shares only rated weekdays across New Year', (t) async {
    final today = DateTime(2026, 1, 1);
    // Previous Monday, Tuesday and Wednesday. Only Monday and Tuesday match.
    for (final (day, score) in [(22, 1), (23, 5), (24, 1), (29, 3), (30, 5)]) {
      store.saveDay(DateTime(2025, 12, day), blank, {
        'work': AreaEntry(scale: AreaScale.points, rating: score),
      });
    }
    store
      ..saveDay(DateTime(2025, 12, 31), blank, const {
        'work': AreaEntry(scale: AreaScale.points, note: 'Year-end review'),
      })
      ..saveDay(today, blank, const {
        'work': AreaEntry(scale: AreaScale.points, rating: 4),
      })
      ..saveDay(DateTime(2026, 1, 2), blank, const {
        'work': AreaEntry(scale: AreaScale.points, rating: 1),
      });

    await t.openStats(store, today);
    await t.choose('weekly-area-work');
    expect(_key('report-work'), findsOneWidget);
    _value('report-average-points', '4.0 / 5');
    _value('report-change', '+1.0');
    expect(t.widget<InkWell>(_key('report-day-2026-01-02')).onTap, isNull);
    await t.choose('report-day-2025-12-31');
    expect(_key('archive-day'), findsOneWidget);
    expect(find.text('Year-end review'), findsOneWidget);
    await t.choose('archive-close');
    await t.choose('report-entry-2026-01-01');
    expect(_key('archive-area-work'), findsOneWidget);
    await t.choose('archive-close');
    _value('report-change', '+1.0');
  });

  testWidgets('Work keeps archived ratings separate after scale changes', (
    t,
  ) async {
    store
      ..saveDay(dec(7), blank, const {
        'work': AreaEntry(scale: AreaScale.points, rating: 3),
      })
      ..saveDay(dec(14), blank, const {
        'work': AreaEntry(scale: AreaScale.points, rating: 5),
      })
      ..putArea(const Area(id: 'work', scale: AreaScale.faces))
      ..saveDay(dec(15), blank, const {
        'work': AreaEntry(scale: AreaScale.faces, rating: 1),
      })
      ..removeArea('work');
    await t.openStats(store, dec(17));
    await t.choose('weekly-area-work');
    _value('report-average-points', '5.0 / 5');
    _value('report-average-faces', '1.0 / 5');
    expect(_key('report-change'), findsNothing);
  });

  testWidgets('Only timed walks contribute to total and average minutes', (
    t,
  ) async {
    for (final (day, minutes) in [
      (7, 30),
      (8, null),
      (14, 30),
      (15, 45),
      (16, 30),
      (17, 60),
    ]) {
      store.saveDay(dec(day), blank, {
        'sport': AreaEntry(
          scale: AreaScale.faces,
          walk: day != 17,
          duration: minutes,
        ),
      });
    }
    await t.openStats(store, dec(17));
    await t.choose('weekly-area-sport');
    _value('report-walk-count', '3');
    _value('report-walk-total', '105 min');
    _value('report-walk-average', '35 min');
    await t.choose('report-back');
    await t.choose('stats-previous');
    await t.choose('weekly-area-sport');
    _value('report-walk-count', '2');
    _value('report-walk-total', '30 min');
    _value('report-walk-average', '30 min');
  });

  testWidgets('Notes and private marks never add hearts', (t) async {
    store.setTrackerSettings(const TrackerSettings(counter: true, cycle: true));
    for (var day = 14; day <= 19; day++) {
      store.saveDay(dec(day), blank, {
        'love': AreaEntry(scale: AreaScale.hearts, rating: day == 16 ? 1 : 2),
      });
    }
    store
      ..saveDay(dec(20), blank, const {
        'love': AreaEntry(scale: AreaScale.hearts, note: 'A quiet day'),
      }, tracking: const TrackDay(count: 2, flow: 1))
      ..saveDay(dec(13), blank, const {}, tracking: const TrackDay(count: 3));
    await t.openStats(store, dec(20));
    await t.choose('weekly-area-love');
    _value('report-heart-high', '5');
    _value('report-heart-low', '1');
    expect(_key('report-change'), findsNothing);
    await t.choose('report-entry-2026-12-20');
    expect(find.text('A quiet day'), findsOneWidget);
    expect(_key('archive-area-cycle'), findsNothing);
    expect(find.textContaining(const TrackerSettings().emoji), findsNothing);
    await t.choose('archive-close');
    await t.choose('report-back');
    await t.choose('stats-period');
    await t.choose('stats-period-month');
    await t.choose('overview-area-love');
    _value('report-heart-high', '5');
    _value('report-heart-low', '1');
    expect(_key('report-entry-2026-12-13'), findsNothing);
  });

  testWidgets('Month and year use their own entries without a weekly delta', (
    t,
  ) async {
    for (final (date, score) in [
      (DateTime(2025, 12, 31), 1),
      (DateTime(2026, 11), 2),
      (dec(7), 3),
      (dec(14), 5),
      (dec(18), 1),
    ]) {
      store.saveDay(date, blank, {
        'work': AreaEntry(scale: AreaScale.points, rating: score),
      });
    }
    await t.openStats(store, dec(17));
    for (final (period, average) in [
      ('month', '4.0 / 5'),
      ('year', '3.3 / 5'),
    ]) {
      await t.choose('stats-period');
      await t.choose('stats-period-$period');
      await t.choose('overview-area-work');
      _value('report-average-points', average);
      expect(_key('report-change'), findsNothing);
      await t.choose('report-back');
    }
  });
}
