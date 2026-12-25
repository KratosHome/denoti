import 'package:denoti/data/journal_store.dart';
import 'package:denoti/day_page.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/l10n/generated/strings_uk.dart';
import 'package:denoti/ui/app_theme.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'audit_fixture.dart';

void main() {
  final day = AuditFixture.day;
  final empty = AuditFixture.emptyDay;
  setUpAll(AuditFixture.loadFont);

  test('A0 profile survives reopening with the same days, tasks and note', () {
    final fixture = AuditFixture()..reopen();
    final store = fixture.store;
    expect(store.language, 'uk');
    expect(store.themeKey, AppTheme.orbit.name);
    expect(store.readBetween(empty, day), {day: AuditFixture.entry});
    expect(store.readDrafts(empty, day), isEmpty);
    expect(store.readAreasBetween(empty, empty), isEmpty);
    expect(store.readAreasBetween(day, day)[day]?['work']?.rating, 4);
    expect(
      store.listAreas().singleWhere((a) => a.id == 'work').name,
      AuditFixture.areaName,
    );
    final tasks = store.plansBetween(empty, DateTime(2026, 12, 28));
    expect(tasks.map((t) => t.date), [
      day,
      DateTime(2026, 12, 26),
      DateTime(2026, 12, 27),
    ]);
    expect(tasks.map((t) => t.plan.minutes), everyElement(600));
    expect(tasks.map((t) => t.plan.areaId), everyElement('work'));
    final note = store.notes(day: day).single;
    expect(note.body, AuditFixture.checklist);
    expect(note.links.days, [day]);
    expect(note.updatedAt, DateTime(2026, 12, 25, 12));
  });

  testWidgets(
    'A0 keeps the original entry and recovers an edit after retry',
    (t) async {
      final fixture = AuditFixture();
      final store = fixture.store;
      final theme = AppTheme.fromKey(store.themeKey);
      final strings = StringsUk();
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = defaultTargetPlatform == TargetPlatform.iOS
          ? const Size(390, 844)
          : const Size(1040, 780);
      addTearDown(t.view.reset);
      await t.pumpWidget(
        ThemeScope(
          selected: theme,
          onChange: (_) {},
          child: MaterialApp(
            locale: Locale(store.language!),
            supportedLocales: Strings.supportedLocales,
            localizationsDelegates: Strings.localizationsDelegates,
            theme: theme.material,
            home: Scaffold(
              body: DayPage(
                store: store,
                today: day,
                selected: day,
                onSelect: (_) {},
                onProgressChanged: () {},
                areaRevision: 0,
                onAreasChanged: () {},
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      final field = find.byKey(const ValueKey('day-note'));
      expect(MediaQuery.textScalerOf(t.element(field)).scale(16), 16);
      expect(
        Theme.of(t.element(field)).textTheme.bodyMedium?.fontFamily,
        'Manrope',
      );
      await Scrollable.ensureVisible(t.element(field), alignment: .5);
      await t.pumpAndSettle();
      expect(find.text(AuditFixture.entry.note), findsOneWidget);
      fixture.failEntryWrites();
      const edit = 'Прогулянка біля озера';
      await t.enterText(field, edit);
      await t.pumpAndSettle();
      expect(find.text(strings.saveError), findsOneWidget);
      expect(store.readBetween(day, day)[day], AuditFixture.entry);
      expect(store.readDraft(day)?.entry.note, edit);

      fixture.allowEntryWrites();
      final retry = find.byTooltip(strings.retry);
      await Scrollable.ensureVisible(t.element(retry), alignment: .5);
      await t.pumpAndSettle();
      await t.tap(retry);
      await t.pumpAndSettle();
      expect(find.text(strings.saveError), findsNothing);
      await t.pumpWidget(const SizedBox.shrink());
      fixture.reopen();
      expect(fixture.store.readDraft(day), isNull);
      expect(fixture.store.readBetween(day, day)[day]?.note, edit);
      expect(fixture.store.readAreasBetween(day, day)[day]?['work']?.rating, 4);
    },
    variant: TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.macOS}),
  );
}
