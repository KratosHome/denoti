import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/ui/insights.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _key(String id) => find.byKey(ValueKey(id));

extension on WidgetTester {
  Future<void> tapKey(String id) async {
    final control = _key(id);
    await Scrollable.ensureVisible(element(control), alignment: .5);
    await pumpAndSettle();
    await tap(control);
    await pumpAndSettle();
  }

  String? yearValue(String name) => widget<Text>(_key('stats-year-$name')).data;
}

void main() {
  late JournalStore store;
  setUp(() {
    store = JournalStore.memory()..markStarted();
  });
  tearDown(() => store.close());

  Future<void> year(WidgetTester tester, DateTime today) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        supportedLocales: Strings.supportedLocales,
        localizationsDelegates: Strings.localizationsDelegates,
        home: Scaffold(
          body: StatsPage(
            store: store,
            today: today,
            onEdit: (_) {},
            revision: 0,
            active: true,
            showCalendar: false,
            onViewChanged: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tapKey('stats-period');
    await tester.tapKey('stats-period-year');
  }

  testWidgets('Leap day and notes extend a streak, missing days break it', (
    tester,
  ) async {
    store
      ..save(DateTime(2023, 12, 31), (mood: 5, note: 'prior year'))
      ..save(DateTime(2024, 2, 28), (mood: 5, note: 'February'))
      ..save(DateTime(2024, 2, 29), (mood: null, note: 'leap day'))
      ..save(DateTime(2024, 3), (mood: 3, note: 'March'))
      ..save(DateTime(2024, 3, 3), (mood: null, note: 'new streak'))
      ..save(DateTime(2024, 3, 4), (mood: null, note: 'future day'));

    await year(tester, DateTime(2024, 3, 3));
    expect(tester.yearValue('streak'), '3');
    expect(tester.yearValue('unrated'), '2');
    expect(tester.yearValue('best'), 'February · 5.0');
    for (var i = 1; i <= 12; i++) {
      final bar = tester.widget<InkWell>(_key('stats-year-$i'));
      expect(bar.onTap, i <= 3 ? isNotNull : isNull);
    }
    await tester.tapKey('stats-year-2');
    expect(_key('stats-month-2024-02-29'), findsOneWidget);
    expect(find.text('leap day'), findsOneWidget);
    expect(find.text('new streak'), findsNothing);
  });

  testWidgets('Ties prefer a larger sample then the earliest month', (
    tester,
  ) async {
    store
      ..save(DateTime(2026), (mood: 4, note: ''))
      ..save(DateTime(2026, 2), (mood: 3, note: ''))
      ..save(DateTime(2026, 2, 2), (mood: 5, note: ''))
      ..save(DateTime(2026, 3), (mood: 4, note: ''))
      ..save(DateTime(2026, 3, 2), (mood: 4, note: ''))
      ..save(DateTime(2026, 3, 3), (mood: null, note: 'not a rating'))
      ..save(DateTime(2026, 3, 4), (mood: 5, note: 'future rating'));
    await year(tester, DateTime(2026, 3, 3));
    expect(tester.yearValue('best'), 'February · 4.0');
    final s = Strings.of(tester.element(_key('stats-year-best')));
    expect(find.text('${s.statsRatings} · 2'), findsOneWidget);
  });

  testWidgets('A past year ranks months before rounding their means', (
    tester,
  ) async {
    for (var day = 1; day <= 31; day++) {
      store.save(DateTime(2025, 1, day), (mood: 4, note: ''));
    }
    for (var day = 1; day <= 25; day++) {
      store.save(DateTime(2025, 2, day), (mood: day == 1 ? 5 : 4, note: ''));
    }
    store
      ..save(DateTime(2025, 12, 31), (mood: null, note: 'old note'))
      ..save(DateTime(2026), (mood: 5, note: 'new year'));
    await year(tester, DateTime(2026, 1, 1));
    await tester.tapKey('stats-previous');
    expect(tester.yearValue('streak'), '56');
    expect(tester.yearValue('best'), 'February · 4.0');
    await tester.tapKey('stats-year-12');
    expect(find.text('old note'), findsOneWidget);
    expect(find.text('new year'), findsNothing);
  });

  testWidgets('A year with only notes has no best mood month', (tester) async {
    store.save(DateTime(2026), (mood: null, note: 'only note'));
    await year(tester, DateTime(2026, 3, 3));
    expect(tester.yearValue('best'), '—');
    expect(tester.yearValue('unrated'), '1');
    expect(tester.yearValue('streak'), '1');
    await tester.tapKey('stats-year-1');
    expect(find.text('only note'), findsOneWidget);
  });
}
