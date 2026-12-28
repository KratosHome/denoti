import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/ui/app_theme.dart';
import 'package:denoti/ui/notes_archive.dart';
import 'package:denoti/ui/notes_dates.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _key(String id) => find.byKey(ValueKey(id));

extension on WidgetTester {
  Future<void> select(String id) async {
    final button = _key(id);
    await ensureVisible(button);
    await pumpAndSettle();
    await tap(button);
    await pumpAndSettle();
  }

  Future<void> open({
    String language = 'uk',
    Size size = const Size(390, 844),
    AppTheme palette = AppTheme.orbit,
    double scale = 1,
    DateTime? initialDay,
    bool? archive,
    bool empty = false,
  }) async {
    view.devicePixelRatio = 1;
    view.physicalSize = size;
    addTearDown(view.reset);
    var selected = initialDay ?? DateTime(2026, 12, 28);
    String? area;
    var oldest = false;
    await pumpWidget(
      ThemeScope(
        selected: palette,
        onChange: (_) {},
        child: MaterialApp(
          locale: Locale(language),
          supportedLocales: Strings.supportedLocales,
          localizationsDelegates: Strings.localizationsDelegates,
          theme: palette.material,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: Scaffold(
            body: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                StatefulBuilder(
                  builder: (context, update) => archive == null
                      ? NotesDateHeader(
                          day: selected,
                          onDay: (value) => update(() => selected = value),
                          markedDays: const {'2026-12-29', '2027-01-01'},
                          areas: const [
                            Area(id: 'work', scale: AreaScale.faces),
                            Area(
                              id: 'custom',
                              name: 'Планування велоподорожі наступної весни',
                              scale: AreaScale.points,
                            ),
                            Area(id: 'cycle', scale: AreaScale.faces),
                          ],
                          areaId: area,
                          onArea: (value) => update(() => area = value),
                          trailing: SizedBox.square(
                            dimension: 44,
                            child: IconButton(
                              key: const ValueKey('sort'),
                              onPressed: () {},
                              icon: const Icon(Icons.sort),
                            ),
                          ),
                        )
                      : NotesArchive(
                          day: selected,
                          onDay: (value) => update(() => selected = value),
                          oldestFirst: oldest,
                          onSort: () => update(() => oldest = !oldest),
                          compact: archive,
                          counts: empty
                              ? const {}
                              : {
                                  DateTime(2025, 1, 1): 2,
                                  DateTime(2026, 11, 25): 5,
                                  DateTime(2026, 12, 22): 2,
                                  DateTime(2026, 12, 24): 1,
                                  DateTime(2026, 12, 25): 1,
                                  DateTime(2026, 12, 26): 2,
                                  DateTime(2026, 12, 27): 0,
                                  DateTime(2026, 12, 28): 3,
                                },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await pumpAndSettle();
  }

  NotesDateHeader get header =>
      widget<NotesDateHeader>(find.byType(NotesDateHeader));
}

void main() {
  testWidgets('Calendar dates retain area through year boundaries and Today', (
    t,
  ) async {
    await t.open();
    expect(_key('notes-dot-2026-12-29'), findsOneWidget);
    expect(_key('notes-dot-2027-01-01'), findsOneWidget);
    expect(_key('notes-dot-2026-12-28'), findsNothing);
    expect(find.text('Усі сфери'), findsOneWidget);
    await t.select('notes-area-filter');
    expect(_key('notes-filter-cycle'), findsNothing);
    await t.select('notes-filter-work');
    expect(t.header.areaId, 'work');
    await t.select('notes-day-2027-01-01');
    expect(t.header.day, DateTime(2027));
    await t.select('notes-prev-week');
    expect(t.header.day, DateTime(2026, 12, 25));
    await t.select('notes-next-week');
    expect(t.header.day, DateTime(2027));
    await t.select('notes-today');
    expect(t.header.day, DateUtils.dateOnly(DateTime.now()));
    expect(t.header.areaId, 'work');
    await t.select('notes-area-filter');
    await t.select('notes-filter-');
    expect(t.header.areaId, isNull);
  });

  testWidgets(
    'Large text, long custom area, sort and calendar fit on iPhone and Mac',
    (t) async {
      await t.open(
        size: const Size(320, 568),
        scale: 2,
        palette: AppTheme.porcelain,
      );
      await t.select('notes-area-filter');
      await t.select('notes-filter-custom');
      expect(t.header.areaId, 'custom');
      await t.select('sort');
      await t.select('notes-pick-date');
      expect(_key('notes-calendar-dot-2026-12-29'), findsOneWidget);
      await t.select('notes-calendar-2026-12-26');
      expect(t.header.day, DateTime(2026, 12, 26));
      expect(t.header.areaId, 'custom');
      t.view.physicalSize = const Size(1100, 700);
      await t.pumpAndSettle();
      expect(find.textContaining('Субота'), findsOneWidget);
      await t.select('sort');
      expect(t.takeException(), isNull);
    },
  );

  testWidgets('Week follows the locale and a backward swipe in RTL', (t) async {
    await t.open(language: 'ar');
    final current = _key('notes-day-2026-12-28');
    expect(
      t.getCenter(current).dx,
      greaterThan(t.getCenter(_key('notes-day-2026-12-29')).dx),
    );
    await t.fling(current, const Offset(-180, 0), 820);
    await t.pumpAndSettle();
    expect(t.header.day, DateTime(2026, 12, 21));
    await t.select('notes-next-week');
    expect(t.header.day, DateTime(2026, 12, 28));
  });

  testWidgets('Year selection is provisional until a day is chosen', (t) async {
    await t.open(size: const Size(950, 680), initialDay: DateTime(2026, 2, 1));
    await t.select('notes-pick-date');
    await t.select('notes-calendar-year');
    final year = find.byType(YearPicker);
    expect(year, findsOneWidget);
    await t.tap(find.descendant(of: year, matching: find.text('2028')));
    await t.pumpAndSettle();
    expect(year, findsNothing);
    await t.select('notes-calendar-2028-02-29');
    expect(t.header.day, DateTime(2028, 2, 29));
    await t.select('notes-pick-date');
    await t.select('notes-calendar-next');
    await t.select('notes-calendar-2028-03-31');
    expect(t.header.day, DateTime(2028, 3, 31));
  });

  for (final compact in [false, true]) {
    testWidgets(
      'Date archive groups counts and reverses populated dates (sidebar = $compact)',
      (t) async {
        await t.open(size: Size(compact ? 260 : 320, 740), archive: compact);
        final later = _key('notes-archive-day-2026-12-28');
        final earlier = _key('notes-archive-day-2026-12-22');
        expect(t.getTopLeft(later).dy, lessThan(t.getTopLeft(earlier).dy));
        expect(_key('notes-archive-day-2026-12-27'), findsNothing);
        expect(_key('notes-archive-day-2026-11-25'), findsNothing);
        expect(
          find.descendant(
            of: _key('notes-archive-year-2026'),
            matching: find.text('14'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: _key('notes-archive-month-2026-12'),
            matching: find.text('9'),
          ),
          findsOneWidget,
        );
        await t.select('notes-archive-sort');
        expect(t.getTopLeft(later).dy, greaterThan(t.getTopLeft(earlier).dy));
        await t.select('notes-archive-month-2026-11');
        expect(later, findsNothing);
        await t.select('notes-archive-day-2026-11-25');
        expect(
          t.widget<NotesArchive>(find.byType(NotesArchive)).day,
          DateTime(2026, 11, 25),
        );
        await t.select('notes-archive-year-2025');
        expect(_key('notes-archive-month-2026-11'), findsNothing);
        await t.select('notes-archive-month-2025-1');
        await t.select('notes-archive-day-2025-01-01');
        expect(
          t.widget<NotesArchive>(find.byType(NotesArchive)).day,
          DateTime(2025),
        );
      },
    );
  }

  testWidgets('Empty archive keeps calendar access without inventing links', (
    t,
  ) async {
    await t.open(
      size: const Size(320, 568),
      scale: 2,
      archive: false,
      empty: true,
    );
    expect(_key('notes-archive-sort'), findsNothing);
    await t.select('notes-archive-calendar');
    await t.select('notes-calendar-2026-12-27');
    expect(
      t.widget<NotesArchive>(find.byType(NotesArchive)).day,
      DateTime(2026, 12, 27),
    );
    expect(_key('notes-archive-day-2026-12-27'), findsNothing);
  });

  testWidgets('Closing the month chooser preserves its day and filter', (
    t,
  ) async {
    await t.open(initialDay: DateTime(2026, 3, 28, 23, 59));
    await t.select('notes-area-filter');
    await t.select('notes-filter-work');
    await t.select('notes-pick-date');
    await t.select('notes-calendar-next');
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(t.header.day, DateTime(2026, 3, 28, 23, 59));
    expect(t.header.areaId, 'work');
    await t.select('notes-next-week');
    expect(t.header.day, DateTime(2026, 4, 4));
    await t.select('notes-pick-date');
    await t.select('notes-calendar-today');
    expect(t.header.day, DateUtils.dateOnly(DateTime.now()));
  });

  testWidgets('The calendar stays inside the supported years', (t) async {
    await t.open(initialDay: DateTime(1));
    expect(t.widget<IconButton>(_key('notes-prev-week')).onPressed, isNull);
    await t.select('notes-pick-date');
    expect(t.widget<IconButton>(_key('notes-calendar-prev')).onPressed, isNull);
    await t.select('notes-calendar-0001-01-02');
    expect(t.header.day, DateTime(1, 1, 2));
    await t.open(initialDay: DateTime(9999, 12, 31));
    expect(t.widget<IconButton>(_key('notes-next-week')).onPressed, isNull);
    await t.select('notes-pick-date');
    expect(t.widget<IconButton>(_key('notes-calendar-next')).onPressed, isNull);
    await t.select('notes-calendar-9999-12-30');
    expect(t.header.day, DateTime(9999, 12, 30));
  });
}
