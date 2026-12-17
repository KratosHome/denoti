import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/ui/area_card.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await (FontLoader(
      'Manrope',
    )..addFont(rootBundle.load('assets/Manrope.ttf'))).load();
  });

  for (final locale in const [Locale('uk'), Locale('ar')]) {
    testWidgets(
      'Area note follows the first line and grows from 3 to 9 lines ($locale)',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(320, 568);
        addTearDown(tester.view.reset);
        const area = Area(id: 'work', scale: AreaScale.points);
        var entry = const AreaEntry(scale: AreaScale.points);
        await tester.pumpWidget(
          MaterialApp(
            locale: locale,
            supportedLocales: Strings.supportedLocales,
            localizationsDelegates: Strings.localizationsDelegates,
            theme: ThemeData(fontFamily: 'Manrope'),
            home: Scaffold(
              body: SingleChildScrollView(
                child: StatefulBuilder(
                  builder: (context, update) => AreaCard(
                    area: area,
                    day: DateTime(2026, 12, 15),
                    entry: entry,
                    onChanged: (value) => update(() => entry = value),
                    onEdit: () {},
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final field = find.byKey(const ValueKey('area-work-note'));
        final pencil = find.byIcon(Icons.edit_outlined);
        final strings = Strings.of(tester.element(field));
        final label = '${strings.areaNote} · ${strings.work}';
        final hint = find.text(label);
        final editor = find.descendant(
          of: field,
          matching: find.byType(EditableText),
        );
        final editable = tester.widget<EditableText>(editor);
        expect(editable.minLines, 3);
        expect(editable.maxLines, 9);
        expect(editable.keyboardType, TextInputType.multiline);

        double height() => tester.getSize(field).height;
        double topOfPencil() =>
            tester.getTopLeft(pencil).dy - tester.getTopLeft(field).dy;
        final original = height();
        final iconTop = topOfPencil();
        expect(iconTop, lessThan(original / 3));
        expect(
          tester.getCenter(pencil).dy,
          closeTo(tester.getCenter(hint).dy, 6),
        );
        expect(
          tester.getCenter(pencil).dx < tester.getCenter(hint).dx,
          locale.languageCode == 'uk',
        );

        Future<void> type(String text) async {
          await tester.enterText(field, text);
          await tester.pumpAndSettle();
          expect(entry.note, text);
          expect(topOfPencil(), closeTo(iconTop, 1));
        }

        String lines(int count) => List.filled(count, strings.work).join('\n');
        await type(lines(3));
        expect(height(), original);
        await type(lines(5));
        expect(height(), greaterThan(original));
        expect(tester.getSemantics(editor).label, contains(label));
        final five = height();
        await type(lines(9));
        final maximum = height();
        expect(maximum, greaterThan(five));
        await type(lines(15));
        expect(height(), maximum);
        final scrollable = find.descendant(
          of: editor,
          matching: find.byType(Scrollable),
        );
        expect(
          tester.state<ScrollableState>(scrollable).position.maxScrollExtent,
          greaterThan(0),
        );
        await type(List.filled(50, strings.work).join(' '));
        expect(height(), greaterThan(original));
        await type(strings.work);
        expect(height(), original);
      },
    );
  }
}
