import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/ui/area_style.dart';
import 'package:denoti/ui/insights.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

Finder _key(String id) => find.byKey(ValueKey(id));

Finder _inside(String id, Finder child) =>
    find.descendant(of: _key(id), matching: child, matchRoot: true);

extension on WidgetTester {
  Future<void> reveal(String id) async {
    final control = _key(id);
    expect(control, findsOneWidget, reason: id);
    await Scrollable.ensureVisible(element(control), alignment: .5);
    await pumpAndSettle();
  }

  Future<void> choose(String id) async {
    await reveal(id);
    expect(_key(id).hitTestable(), findsOneWidget, reason: id);
    await tap(_key(id));
    await pumpAndSettle();
  }

  Future<void> openCalendar(
    JournalStore store, {
    Size size = const Size(402, 874),
  }) async {
    view.devicePixelRatio = 1;
    view.physicalSize = size;
    addTearDown(view.reset);
    await pumpWidget(
      MaterialApp(
        locale: const Locale('uk'),
        supportedLocales: Strings.supportedLocales,
        localizationsDelegates: Strings.localizationsDelegates,
        theme: ThemeData(fontFamily: 'Manrope'),
        home: Scaffold(
          body: StatsPage(
            active: true,
            store: store,
            today: DateTime(2026, 12, 17),
            revision: 0,
            showCalendar: true,
            onEdit: (_) => fail('Unexpected edit'),
            onViewChanged: (_) => fail('Unexpected switch to overview'),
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
  final monday = DateTime(2026, 11, 30);
  DateTime dec(int day) => DateTime(2026, 12, day);

  setUp(() {
    store = JournalStore.memory()
      ..setLanguage('uk')
      ..markStarted();
    addTearDown(store.close);
  });

  testWidgets(
    'No entries, an empty month and an empty filter have different actions',
    (t) async {
      store.saveDay(dec(18), (mood: 3, note: 'Future'), const {});
      expect(store.hasEntriesThrough(dec(17)), isFalse);
      await t.openCalendar(store);
      expect(_key('calendar-first-action'), findsOneWidget);
      expect(_key('calendar-previous'), findsNothing);
      expect(_key('calendar-filter'), findsNothing);
      await t.pumpWidget(const SizedBox.shrink());
      store.saveDay(
        dec(17),
        (mood: 4, note: 'Today'),
        const {'sport': AreaEntry(scale: AreaScale.faces, note: 'Walk')},
      );
      await t.openCalendar(store);
      await t.choose('calendar-mode-scores');
      expect(_inside('calendar-details', find.text('4 / 5')), findsOneWidget);
      await t.choose('calendar-filter');
      await t.choose('calendar-filter-work');
      expect(_key('calendar-no-matches'), findsOneWidget);
      expect(_key('calendar-month-empty'), findsNothing);
      expect(_key('calendar-details'), findsNothing);
      await t.choose('calendar-previous');
      expect(_key('calendar-month-empty'), findsOneWidget);
      expect(_key('calendar-no-matches'), findsNothing);
      expect(_key('calendar-first-action'), findsNothing);
      await t.choose('calendar-empty-action');
      expect(_inside('calendar-filter', find.text('Робота')), findsOneWidget);
      expect(_key('calendar-no-matches'), findsOneWidget);
      await t.choose('calendar-empty-action');
      expect(
        _inside('calendar-filter', find.text('Усі сфери')),
        findsOneWidget,
      );
      expect(
        _inside('calendar-mark-2026-12-17', find.text('4')),
        findsOneWidget,
      );
      expect(find.text('Today'), findsOneWidget);
      expect(find.text('Future'), findsNothing);
    },
  );

  testWidgets(
    'An older five-point scale keeps its display modes in a hearts area',
    (t) async {
      store.saveDay(monday, blank, const {
        'work': AreaEntry(scale: AreaScale.points, rating: 4),
      });
      store.putArea(const Area(id: 'work', scale: AreaScale.hearts));
      store.saveDay(dec(1), blank, const {
        'work': AreaEntry(scale: AreaScale.hearts, rating: 1),
      });
      await t.openCalendar(store);
      await t.choose('calendar-filter');
      await t.choose('calendar-filter-work');
      await t.choose('calendar-mode-hearts');
      expect(
        _inside(
          'calendar-mark-2026-12-01',
          find.byIcon(Icons.heart_broken_outlined),
        ),
        findsOneWidget,
      );
      await t.choose('calendar-previous');
      expect(_key('calendar-mode-hearts'), findsNothing);
      expect(
        _inside('calendar-mark-2026-11-30', find.text('4')),
        findsOneWidget,
      );
      await t.choose('calendar-mode-faces');
      expect(_inside('calendar-area-work', find.text('Добре')), findsOneWidget);
      await t.choose('calendar-details');
      expect(_inside('archive-area-work', find.text('4 / 5')), findsOneWidget);
      await t.choose('archive-close');
      await t.choose('calendar-next');
      expect(_key('calendar-mode-hearts'), findsOneWidget);
    },
  );

  testWidgets(
    'Unrated November entry opens its calendar week and restores selection and scroll',
    (t) async {
      store
        ..saveDay(
          DateTime(2026, 11, 29),
          (mood: 1, note: 'До тижня'),
          const {'sport': AreaEntry(scale: AreaScale.faces, rating: 4)},
        )
        ..saveDay(monday, blank, const {
          'sport': AreaEntry(
            scale: AreaScale.faces,
            note: 'Біля річки',
            duration: 45,
            walk: true,
          ),
          'work': AreaEntry(
            scale: AreaScale.points,
            rating: 5,
            note: 'Готовий звіт',
          ),
        })
        ..save(dec(1), (mood: 4, note: 'Початок грудня'))
        ..save(dec(6), (mood: 2, note: 'Неділя'))
        ..save(dec(7), (mood: 5, note: 'Наступний понеділок'))
        ..setTrackerSettings(const TrackerSettings(counter: true, cycle: true))
        ..saveDay(
          dec(2),
          blank,
          const {},
          tracking: const TrackDay(count: 2, flow: 1),
        )
        ..writeDraft(
          dec(3),
          const DaySnapshot(entry: (mood: 1, note: 'Лише чернетка')),
        )
        ..writeDraft(
          monday,
          const DaySnapshot(entry: (mood: 5, note: 'Незбережені зміни')),
        );
      await t.openCalendar(store, size: const Size(320, 568));
      await t.choose('calendar-previous');
      await t.choose('calendar-day-2026-11-30');
      await t.choose('calendar-filter');
      expect(_key('calendar-filter-cycle'), findsNothing);
      await t.choose('calendar-filter-sport');
      await t.choose('calendar-mode-faces');

      void expectSelection() {
        expect(_inside('calendar-filter', find.text('Спорт')), findsOneWidget);
        expect(
          _inside('calendar-area-sport', find.text('Біля річки')),
          findsOneWidget,
        );
        expect(
          _inside('calendar-area-sport', find.text('Без оцінки')),
          findsOneWidget,
        );
        expect(_key('calendar-area-work'), findsNothing);
        expect(_key('calendar-mark-2026-11-30'), findsOneWidget);
        expect(
          _inside('calendar-mark-2026-11-30', find.byType(FaceIcon)),
          findsNothing,
        );
        expect(
          t
              .widget<FaceIcon>(
                _inside('calendar-mark-2026-11-29', find.byType(FaceIcon)),
              )
              .value,
          4,
        );
      }

      expectSelection();
      await t.reveal('calendar-details');
      final origin = t.getTopLeft(_key('calendar-details'));
      await t.tap(_key('calendar-details'));
      await t.pumpAndSettle();
      expect(_key('archive-edit'), findsNothing);
      expect(
        _inside('archive-area-work', find.text('Готовий звіт')),
        findsOneWidget,
      );
      expect(_key('archive-area-cycle'), findsNothing);
      expect(find.text('Незбережені зміни'), findsNothing);
      await t.choose('archive-week');
      expect(_key('archive-week-page'), findsOneWidget);
      final range = t.widget<Text>(_key('archive-week-range')).data!;
      expect(range, contains(DateFormat.MMMd('uk').format(monday)));
      expect(range, contains(DateFormat.yMMMd('uk').format(dec(6))));
      expect(_inside('archive-week-selected', find.text('30')), findsOneWidget);
      for (final date in ['2026-11-30', '2026-12-01', '2026-12-06']) {
        expect(_key('recent-$date'), findsOneWidget);
      }
      for (final date in [
        '2026-11-29',
        '2026-12-02',
        '2026-12-03',
        '2026-12-07',
      ]) {
        expect(_key('recent-$date'), findsNothing);
      }
      expect(_key('weekly-area-cycle'), findsNothing);
      expect(_key('weekly-area-love'), findsNothing);
      expect(find.text('Лише чернетка'), findsNothing);
      expect(find.text('Незбережені зміни'), findsNothing);
      expect(find.text('До тижня'), findsNothing);
      expect(find.text('Наступний понеділок'), findsNothing);
      await t.choose('archive-week-back');
      expect(_key('archive-week-page'), findsNothing);
      expect(_key('archive-area-sport'), findsOneWidget);
      await t.choose('archive-close');
      expectSelection();
      expect(t.getTopLeft(_key('calendar-details')), origin);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'Changing a scale keeps its original binary rating in the day and week',
    (t) async {
      store
        ..putArea(const Area(id: 'work', scale: AreaScale.hearts))
        ..saveDay(monday, blank, const {
          'work': AreaEntry(
            scale: AreaScale.hearts,
            rating: 1,
            note: 'Потрібна перерва',
          ),
        })
        ..putArea(const Area(id: 'work', scale: AreaScale.points))
        ..saveDay(dec(1), blank, const {
          'work': AreaEntry(
            scale: AreaScale.points,
            rating: 4,
            note: 'Звіт готовий',
          ),
        });
      await t.openCalendar(store);
      await t.choose('calendar-previous');
      await t.choose('calendar-day-2026-11-30');
      await t.choose('calendar-filter');
      await t.choose('calendar-filter-work');
      await t.choose('calendar-mode-scores');
      expect(
        _inside(
          'calendar-mark-2026-11-30',
          find.byIcon(Icons.heart_broken_outlined),
        ),
        findsOneWidget,
      );
      await t.choose('calendar-details');
      expect(
        _inside('archive-area-work', find.text('Складно')),
        findsOneWidget,
      );
      await t.choose('archive-week');
      expect(
        _inside('recent-2026-11-30', find.text('Складно')),
        findsOneWidget,
      );
      expect(_inside('recent-2026-12-01', find.text('4 / 5')), findsOneWidget);
      expect(_inside('recent-2026-11-30', find.text('1 / 5')), findsNothing);
      await t.choose('archive-week-back');
      await t.choose('archive-close');
      expect(
        _inside(
          'calendar-mark-2026-11-30',
          find.byIcon(Icons.heart_broken_outlined),
        ),
        findsOneWidget,
      );
      expect(
        store.readAreasBetween(monday, monday)[monday]?['work']?.scale,
        AreaScale.hearts,
      );
    },
  );

  testWidgets(
    'Archive shows saved labels and units after fields and area are removed',
    (t) async {
      const distance = AreaField(
        id: 'route',
        name: 'Відстань',
        unit: 'км',
        kind: AreaFieldKind.number,
      );
      const summary = AreaField(
        id: 'place',
        name: 'Місце',
        kind: AreaFieldKind.text,
      );
      const completed = AreaField(
        id: 'finish',
        name: 'Завершено',
        kind: AreaFieldKind.yesNo,
      );
      store
        ..putArea(
          const Area(
            id: 'hike',
            name: 'Похід',
            scale: AreaScale.points,
            fields: [distance, summary, completed],
          ),
        )
        ..saveDay(monday, blank, const {
          'hike': AreaEntry(
            scale: AreaScale.points,
            answers: [
              AreaAnswer(field: distance, value: '0'),
              AreaAnswer(field: summary, value: 'Карпати'),
              AreaAnswer(field: completed, value: 'no'),
            ],
          ),
        })
        ..putArea(
          const Area(id: 'hike', name: 'Похід', scale: AreaScale.points),
        )
        ..removeArea('hike');
      await t.openCalendar(store);
      await t.choose('calendar-previous');
      await t.choose('calendar-day-2026-11-30');
      await t.choose('calendar-details');
      void checkFields() {
        final text = t
            .widgetList<Text>(_inside('archive-area-hike', find.byType(Text)))
            .map((label) => label.data)
            .join(' ');
        for (final part in [
          'Відстань',
          '0',
          'км',
          'Місце',
          'Карпати',
          'Завершено',
          'Ні',
        ]) {
          expect(text, contains(part));
        }
      }

      checkFields();
      await t.choose('archive-week');
      await t.choose('recent-2026-11-30');
      checkFields();
      expect(_key('archive-week'), findsNothing);
      await t.choose('archive-close');
      expect(_key('archive-week-page'), findsOneWidget);
    },
  );

  testWidgets(
    'Current week excludes future entries even if they exist on disk',
    (t) async {
      store
        ..save(dec(17), (mood: 3, note: 'Сьогодні'))
        ..save(dec(18), (mood: 5, note: 'Майбутній запис'));
      await t.openCalendar(store);
      expect(t.widget<InkWell>(_key('calendar-day-2026-12-18')).onTap, isNull);
      expect(_key('calendar-mark-2026-12-18'), findsNothing);
      await t.choose('calendar-details');
      await t.choose('archive-week');
      expect(_key('recent-2026-12-17'), findsOneWidget);
      expect(_key('recent-2026-12-18'), findsNothing);
      expect(find.text('Майбутній запис'), findsNothing);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(_key('archive-close'), findsOneWidget);
    },
  );
}
