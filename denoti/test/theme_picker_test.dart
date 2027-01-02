import 'package:denoti/data/holiday_catalog.dart';
import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/main.dart';
import 'package:denoti/ui/app_theme.dart';
import 'package:denoti/ui/holiday_palettes.dart';
import 'package:denoti/ui/holiday_themes.dart';
import 'package:denoti/ui/journal_clock.dart';
import 'package:denoti/ui/theme_picker.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/holiday_examples.dart';

Finder _key(String name) => find.byKey(ValueKey(name));
Finder _tile(AppTheme theme) => _key('theme-${theme.name}');

extension on WidgetTester {
  Future<void> launch(
    ValueChanged<AppTheme> onChange, {
    AppTheme selected = AppTheme.orbit,
    ValueChanged<bool>? setLocal,
    String language = 'uk',
    Size size = const Size(390, 844),
    double scale = 1,
  }) async {
    view.devicePixelRatio = 1;
    view.physicalSize = size;
    platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(view.reset);
    addTearDown(platformDispatcher.clearTextScaleFactorTestValue);
    await pumpWidget(
      ThemeScope(
        selected: selected,
        onChange: onChange,
        onLocalThemeChanged: setLocal,
        child: MaterialApp(
          theme: selected.material,
          locale: Locale(language),
          supportedLocales: Strings.supportedLocales,
          localizationsDelegates: Strings.localizationsDelegates,
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: TextButton(
                  onPressed: () => showThemePicker(context),
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await pumpAndSettle();
    await openPicker();
  }

  Future<void> openPicker() async {
    await tap(find.text('Open'));
    await pumpAndSettle();
    expect(_key('theme-picker'), findsOneWidget);
  }

  Future<void> chooseTheme(AppTheme theme) async {
    final tile = _tile(theme);
    await Scrollable.ensureVisible(element(tile), alignment: .5);
    await pumpAndSettle();
    expect(tile.hitTestable(), findsOneWidget);
    await tap(tile);
    await pumpAndSettle();
    expect(_key('theme-picker'), findsNothing);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    for (final font in ['Manrope', 'Lora']) {
      await (FontLoader(
        font,
      )..addFont(rootBundle.load('assets/$font.ttf'))).load();
    }
  });

  testWidgets(
    'Previewing other holidays preserves Christmas and the saved base theme',
    (t) async {
      JournalClock.debugNow = DateTime(2026, 12, 25);
      addTearDown(() => JournalClock.debugNow = null);
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(390, 844);
      addTearDown(t.view.reset);
      final store = JournalStore.memory()
        ..markStarted()
        ..setLanguage('uk')
        ..setThemeKey('matcha');
      addTearDown(store.close);
      await t.pumpWidget(Denoti(store: store));
      await t.pumpAndSettle();
      final day = _key('day-theme');
      AppPalette palette() => t.element(day).palette;
      Future<void> tap(String name) async {
        final target = _key(name);
        await Scrollable.ensureVisible(t.element(target), alignment: .5);
        await t.pumpAndSettle();
        expect(target.hitTestable(), findsOneWidget, reason: name);
        await t.tap(target);
        await t.pumpAndSettle();
      }

      expect(palette(), AppTheme.matcha);
      expect(store.holidayThemesEnabled, isNull);
      await tap('day-theme');
      expect(_tile(AppTheme.shchedryk), findsNothing);
      await tap('theme-tab-holidays');
      expect(_key('holiday-feature-christmas'), findsOneWidget);
      await tap('holiday-enabled');
      expect(palette(), same(holidayPalettes[Holiday.christmas]));
      for (final (holiday, title) in const [
        (Holiday.newYear, 'Щедрик · Новий рік'),
        (Holiday.valentinesDay, 'День закоханих'),
        (Holiday.easter, 'Великдень'),
        (Holiday.halloween, 'Гелловін'),
        (Holiday.vyshyvanka, 'День вишиванки'),
        (Holiday.ukraineConstitution, 'День Конституції України'),
        (Holiday.ukraineIndependence, 'День Незалежності України'),
        (Holiday.saintNicholas, 'День святого Миколая'),
        (Holiday.springFestival, 'Свято весни'),
        (Holiday.seollal, 'Соллаль'),
        (Holiday.tet, 'Тет'),
        (Holiday.songkran, 'Сонгкран'),
        (Holiday.eidAlFitr, 'Ід аль-Фітр'),
        (Holiday.eidAlAdha, 'Ід аль-Адха'),
        (Holiday.diwali, 'Дівалі'),
        (Holiday.holi, 'Холі'),
        (Holiday.thanksgiving, 'День подяки'),
        (Holiday.canadaDay, 'День Канади'),
        (Holiday.usIndependence, 'День незалежності США'),
        (Holiday.quebecNationalDay, 'Національне свято Квебеку'),
        (Holiday.bastilleDay, 'Національне свято Франції'),
        (Holiday.kingsDay, 'День короля'),
        (Holiday.belgiumNationalDay, 'Національне свято Бельгії'),
        (Holiday.germanUnity, 'День німецької єдності'),
        (Holiday.polandConstitution, 'День Конституції Польщі'),
        (Holiday.polandIndependence, 'День незалежності Польщі'),
        (Holiday.italyRepublic, 'День Республіки в Італії'),
        (Holiday.ferragosto, 'Феррагосто'),
        (Holiday.threeKings, 'День трьох королів'),
        (Holiday.spainNationalDay, 'Національне свято Іспанії'),
        (Holiday.portugalFreedom, 'День свободи'),
        (Holiday.portugalDay, 'День Португалії'),
        (Holiday.brazilCarnival, 'Карнавал у Бразилії'),
        (Holiday.brazilIndependence, 'День незалежності Бразилії'),
        (Holiday.mexicoIndependence, 'День незалежності Мексики'),
        (Holiday.dayOfTheDead, 'День мертвих'),
        (Holiday.lanternFestival, 'Свято ліхтарів'),
        (Holiday.dragonBoat, 'Свято човнів-драконів'),
        (Holiday.midAutumn, 'Свято середини осені'),
        (Holiday.chuseok, 'Чхусок'),
        (Holiday.greeneryDay, 'День зелені'),
        (Holiday.childrensDay, 'День дітей'),
        (Holiday.marineDay, 'День моря'),
        (Holiday.mountainDay, 'День гір'),
        (Holiday.hangulDay, 'День хангиля'),
        (Holiday.tetTrungThu, 'Tết Trung Thu'),
        (Holiday.vietnamIndependence, 'День незалежності В’єтнаму'),
        (Holiday.loyKrathong, 'Лой Кратонг'),
        (Holiday.indiaRepublic, 'День Республіки Індії'),
        (Holiday.indiaIndependence, 'День незалежності Індії'),
        (Holiday.durgaPuja, 'Дурґа-пуджа'),
        (Holiday.bengaliNewYear, 'Бенгальський Новий рік'),
        (Holiday.nyepi, 'Ньєпі'),
        (Holiday.waisak, 'Весак'),
        (Holiday.indonesiaIndependence, 'День незалежності Індонезії'),
        (Holiday.bangladeshIndependence, 'День незалежності Бангладеш'),
        (Holiday.uaeUnion, 'День Союзу ОАЕ'),
        (Holiday.shamElNessim, 'Шам-ель-Нессім'),
        (Holiday.turkeyChildren, 'День національного суверенітету й дітей'),
        (Holiday.turkeyRepublic, 'День Республіки Туреччини'),
        (Holiday.saintDavid, 'День святого Давида'),
        (Holiday.saintGeorge, 'День святого Георгія'),
        (Holiday.womensDay, 'Міжнародний жіночий день'),
        (Holiday.labourDay, 'День праці'),
        (Holiday.saintPatrick, 'День святого Патрика'),
        (Holiday.aprilFools, 'День сміху'),
        (Holiday.internationalCatDay, 'Міжнародний день котів'),
        (Holiday.internationalDogDay, 'Міжнародний день собак'),
        (Holiday.worldTourismDay, 'Всесвітній день туризму'),
        (Holiday.internationalCoffeeDay, 'Міжнародний день кави'),
        (Holiday.worldSmileDay, 'Всесвітній день усмішки'),
        (Holiday.internationalMusicDay, 'Міжнародний день музики'),
        (Holiday.worldAnimalDay, 'Всесвітній день тварин'),
        (Holiday.worldKindnessDay, 'Всесвітній день доброти'),
        (Holiday.internationalMensDay, 'Міжнародний чоловічий день'),
        (Holiday.birthday, 'День народження'),
        (Holiday.internationalHappinessDay, 'Міжнародний день щастя'),
        (Holiday.worldHealthDay, 'Всесвітній день здоров’я'),
        (Holiday.earthDay, 'День Землі'),
        (Holiday.worldBookDay, 'Всесвітній день книги'),
        (Holiday.mothersDay, 'День матері'),
        (Holiday.internationalFamilyDay, 'Міжнародний день сім’ї'),
        (Holiday.worldOceansDay, 'Всесвітній день океанів'),
        (Holiday.fathersDay, 'День батька'),
        (Holiday.internationalYogaDay, 'Міжнародний день йоги'),
        (Holiday.internationalFriendshipDay, 'Міжнародний день дружби'),
        (Holiday.internationalPeaceDay, 'Міжнародний день миру'),
        (Holiday.worldMentalHealthDay, 'Всесвітній день психічного здоров’я'),
        (Holiday.worldChildrensDay, 'Всесвітній день дитини'),
        (Holiday.worldMeditationDay, 'Всесвітній день медитації'),
        (Holiday.ukraineUnity, 'День Соборності України'),
        (Holiday.ukraineTrinity, 'Трійця'),
        (Holiday.ivanKupala, 'Івана Купала'),
        (Holiday.ukraineStatehood, 'День Української Державності'),
        (Holiday.ukraineFlag, 'День Державного Прапора України'),
        (Holiday.ukraineDefenders, 'День захисників і захисниць України'),
        (Holiday.ukraineArmedForces, 'День Збройних Сил України'),
      ]) {
        await tap('holiday-browse');
        expect(find.text(title), findsOneWidget);
        expect(find.text('Різдво'), findsOneWidget);
        final preview = 'holiday-preview-${holiday.name}';
        final ink = t.widget<Ink>(
          find.descendant(of: _key(preview), matching: find.byType(Ink)),
        );
        final image = (ink.decoration! as BoxDecoration).image!.image;
        expect(image, isA<ResizeImage>());
        final thumbnail = image as ResizeImage;
        expect(thumbnail.width, lessThanOrEqualTo(256));
        expect(
          thumbnail.imageProvider,
          AssetImage(holidayPalettes[holiday]!.headerAsset),
        );
        await tap(preview);
        expect(palette(), same(holidayPalettes[holiday]));
        expect(store.holidayThemesEnabled, isTrue);
        expect(store.themeKey, 'matcha');
        await tap('holiday-end-preview');
        expect(palette(), same(holidayPalettes[Holiday.christmas]));
        await tap('day-theme');
        await tap('theme-tab-holidays');
      }
      await tap('holiday-enabled');
      expect(palette(), AppTheme.matcha);
      expect(store.holidayThemesEnabled, isFalse);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  for (final (holiday, lang, word) in const [
    (Holiday.ukraineIndependence, 'uk', 'Незалежності'),
    (Holiday.usIndependence, 'uk', 'незалежності'),
    (Holiday.usIndependence, 'en', 'Independence'),
    (Holiday.usIndependence, 'fr', 'l’indépendance'),
    (Holiday.usIndependence, 'nl', 'Onafhankelijkheidsdag'),
    (Holiday.usIndependence, 'de', 'Unabhängigkeitstag'),
    (Holiday.thanksgiving, 'it', 'Ringraziamento'),
    (Holiday.bastilleDay, 'fr', 'nationale'),
    (Holiday.kingsDay, 'nl', 'Koningsdag'),
    (Holiday.belgiumNationalDay, 'de', 'Nationalfeiertag'),
    (Holiday.germanUnity, 'uk', 'німецької'),
    (Holiday.polandConstitution, 'pl', 'Konstytucji'),
    (Holiday.polandIndependence, 'pl', 'Niepodległości'),
    (Holiday.italyRepublic, 'it', 'Repubblica'),
    (Holiday.ferragosto, 'it', 'Ferragosto'),
    (Holiday.threeKings, 'es', 'Reyes'),
    (Holiday.spainNationalDay, 'es', 'Nacional'),
    (Holiday.portugalFreedom, 'pt', 'Liberdade'),
    (Holiday.portugalDay, 'pt', 'Portugal'),
    (Holiday.brazilCarnival, 'pt', 'Carnaval'),
    (Holiday.brazilIndependence, 'pt', 'Independência'),
    (Holiday.mexicoIndependence, 'es', 'Independencia'),
    (Holiday.dayOfTheDead, 'es', 'Muertos'),
    (Holiday.lanternFestival, 'zh', '元宵节'),
    (Holiday.dragonBoat, 'zh', '端午节'),
    (Holiday.midAutumn, 'zh', '中秋节'),
    (Holiday.chuseok, 'ko', '추석'),
    (Holiday.greeneryDay, 'ja', 'みどりの日'),
    (Holiday.childrensDay, 'ja', 'こどもの日'),
    (Holiday.marineDay, 'ja', '海の日'),
    (Holiday.mountainDay, 'ja', '山の日'),
    (Holiday.hangulDay, 'ko', '한글날'),
    (Holiday.tetTrungThu, 'vi', 'Trung'),
    (Holiday.tetTrungThu, 'ko', '중추절'),
    (Holiday.vietnamIndependence, 'vi', 'khánh'),
    (Holiday.vietnamIndependence, 'ko', '독립기념일'),
    (Holiday.vietnamIndependence, 'uk', 'незалежності'),
    (Holiday.loyKrathong, 'th', 'ลอยกระทง'),
    (Holiday.indiaRepublic, 'hi', 'गणतंत्र'),
    (Holiday.indiaRepublic, 'uk', 'Республіки'),
    (Holiday.indiaIndependence, 'hi', 'स्वतंत्रता'),
    (Holiday.indiaIndependence, 'uk', 'незалежності'),
    (Holiday.durgaPuja, 'hi', 'दुर्गा'),
    (Holiday.durgaPuja, 'bn', 'দুর্গাপূজা'),
    (Holiday.bengaliNewYear, 'bn', 'নববর্ষ'),
    (Holiday.bengaliNewYear, 'uk', 'Бенгальський'),
    (Holiday.nyepi, 'id', 'Nyepi'),
    (Holiday.nyepi, 'uk', 'Ньєпі'),
    (Holiday.waisak, 'id', 'Waisak'),
    (Holiday.waisak, 'uk', 'Весак'),
    (Holiday.indonesiaIndependence, 'id', 'Kemerdekaan'),
    (Holiday.indonesiaIndependence, 'uk', 'Індонезії'),
    (Holiday.bangladeshIndependence, 'bn', 'বাংলাদেশের'),
    (Holiday.bangladeshIndependence, 'uk', 'Бангладеш'),
    (Holiday.uaeUnion, 'ar', 'الإماراتي'),
    (Holiday.uaeUnion, 'uk', 'Союзу'),
    (Holiday.shamElNessim, 'ar', 'النسيم'),
    (Holiday.shamElNessim, 'uk', 'Нессім'),
    (Holiday.turkeyChildren, 'tr', 'Egemenlik'),
    (Holiday.turkeyChildren, 'uk', 'суверенітету'),
    (Holiday.turkeyRepublic, 'tr', 'Cumhuriyet'),
    (Holiday.turkeyRepublic, 'uk', 'Республіки'),
    (Holiday.saintDavid, 'en', 'David’s'),
    (Holiday.saintDavid, 'uk', 'Давида'),
    (Holiday.saintGeorge, 'en', 'George’s'),
    (Holiday.saintGeorge, 'uk', 'Георгія'),
    (Holiday.womensDay, 'en', 'International'),
    (Holiday.womensDay, 'uk', 'Міжнародний'),
    (Holiday.labourDay, 'en', 'Labour'),
    (Holiday.labourDay, 'uk', 'праці'),
    (Holiday.saintPatrick, 'en', 'Patrick’s'),
    (Holiday.saintPatrick, 'uk', 'Патрика'),
    (Holiday.aprilFools, 'en', 'Fools’'),
    (Holiday.aprilFools, 'uk', 'сміху'),
    (Holiday.internationalCatDay, 'en', 'International'),
    (Holiday.internationalCatDay, 'uk', 'Міжнародний'),
    (Holiday.internationalDogDay, 'en', 'International'),
    (Holiday.internationalDogDay, 'uk', 'Міжнародний'),
    (Holiday.worldTourismDay, 'en', 'Tourism'),
    (Holiday.worldTourismDay, 'uk', 'Всесвітній'),
    (Holiday.internationalCoffeeDay, 'en', 'International'),
    (Holiday.internationalCoffeeDay, 'uk', 'Міжнародний'),
    (Holiday.worldSmileDay, 'en', 'Smile'),
    (Holiday.worldSmileDay, 'uk', 'Всесвітній'),
    (Holiday.internationalMusicDay, 'en', 'International'),
    (Holiday.internationalMusicDay, 'uk', 'Міжнародний'),
    (Holiday.worldAnimalDay, 'en', 'Animal'),
    (Holiday.worldAnimalDay, 'uk', 'Всесвітній'),
    (Holiday.worldKindnessDay, 'en', 'Kindness'),
    (Holiday.worldKindnessDay, 'uk', 'Всесвітній'),
    (Holiday.internationalMensDay, 'en', 'International'),
    (Holiday.internationalMensDay, 'uk', 'Міжнародний'),
    (Holiday.birthday, 'en', 'Birthday'),
    (Holiday.birthday, 'uk', 'народження'),
    (Holiday.internationalHappinessDay, 'en', 'International'),
    (Holiday.internationalHappinessDay, 'uk', 'Міжнародний'),
    (Holiday.worldHealthDay, 'en', 'Health'),
    (Holiday.worldHealthDay, 'uk', 'Всесвітній'),
    (Holiday.earthDay, 'en', 'Earth'),
    (Holiday.earthDay, 'uk', 'Землі'),
    (Holiday.worldBookDay, 'en', 'Book'),
    (Holiday.worldBookDay, 'uk', 'Всесвітній'),
    (Holiday.mothersDay, 'en', 'Mother’s'),
    (Holiday.mothersDay, 'uk', 'матері'),
    (Holiday.internationalFamilyDay, 'en', 'International'),
    (Holiday.internationalFamilyDay, 'uk', 'Міжнародний'),
    (Holiday.worldOceansDay, 'en', 'Oceans'),
    (Holiday.worldOceansDay, 'uk', 'Всесвітній'),
    (Holiday.fathersDay, 'en', 'Father’s'),
    (Holiday.fathersDay, 'uk', 'батька'),
    (Holiday.internationalYogaDay, 'en', 'Yoga'),
    (Holiday.internationalYogaDay, 'uk', 'йоги'),
    (Holiday.internationalFriendshipDay, 'en', 'Friendship'),
    (Holiday.internationalFriendshipDay, 'uk', 'Міжнародний'),
    (Holiday.internationalPeaceDay, 'en', 'Peace'),
    (Holiday.internationalPeaceDay, 'uk', 'миру'),
    (Holiday.worldMentalHealthDay, 'en', 'Mental'),
    (Holiday.worldMentalHealthDay, 'uk', 'психічного'),
    (Holiday.worldChildrensDay, 'en', 'Children'),
    (Holiday.worldChildrensDay, 'uk', 'дитини'),
    (Holiday.worldMeditationDay, 'en', 'Meditation'),
    (Holiday.worldMeditationDay, 'uk', 'медитації'),
    (Holiday.ukraineUnity, 'en', 'Unity'),
    (Holiday.ukraineUnity, 'uk', 'Соборності'),
    (Holiday.ukraineTrinity, 'en', 'Pentecost'),
    (Holiday.ukraineTrinity, 'uk', 'Трійця'),
    (Holiday.ivanKupala, 'en', 'Kupala'),
    (Holiday.ivanKupala, 'uk', 'Купала'),
    (Holiday.ukraineStatehood, 'en', 'Statehood'),
    (Holiday.ukraineStatehood, 'uk', 'Державності'),
    (Holiday.ukraineFlag, 'en', 'Flag'),
    (Holiday.ukraineFlag, 'uk', 'Прапора'),
    (Holiday.ukraineDefenders, 'en', 'Defenders'),
    (Holiday.ukraineDefenders, 'uk', 'захисниць'),
    (Holiday.ukraineArmedForces, 'en', 'Armed'),
    (Holiday.ukraineArmedForces, 'uk', 'Збройних'),
  ]) {
    testWidgets(
      '${holiday.name} wraps between words on small phones in $lang',
      (t) async {
        final (:date, :region) = holidayExamples[holiday]!;
        JournalClock.debugNow = date;
        addTearDown(() => JournalClock.debugNow = null);
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = const Size(320, 568);
        addTearDown(t.view.reset);
        addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
        final store = JournalStore.memory()
          ..markStarted()
          ..setLanguage(lang)
          ..setHolidayCalendarRegion(region)
          ..setHolidayThemesEnabled(true);
        if (holiday == Holiday.birthday) {
          store.setHolidayBirthday((month: date.month, day: date.day));
        }
        addTearDown(store.close);
        await t.pumpWidget(Denoti(store: store));
        await t.pumpAndSettle();
        await t.tap(_key('day-theme'));
        await t.pumpAndSettle();
        await t.tap(_key('theme-tab-holidays'));
        await t.pumpAndSettle();
        final card = _key('holiday-feature-${holiday.name}');
        final strings = Strings.of(t.element(card));
        final label = holiday.label(strings);
        final title = find.descendant(of: card, matching: find.text(label));
        for (final (width, scale) in [
          (320.0, 1.0),
          (390.0, 1.0),
          (390.0, 2.0),
          (320.0, 2.0),
        ]) {
          t.view.physicalSize = Size(width, 568);
          t.platformDispatcher.textScaleFactorTestValue = scale;
          await t.pumpAndSettle();
          for (final (target, words) in [
            (title, [word]),
            (
              find.text(strings.holidayCalendar),
              strings.holidayCalendar.split(' '),
            ),
            (
              find.text(strings.holidayPreviewTitle),
              strings.holidayPreviewTitle.split(' '),
            ),
          ]) {
            final paragraph = t.renderObject<RenderParagraph>(target);
            final size = paragraph.text.style!.fontSize!;
            expect(
              paragraph.textScaler.scale(size),
              greaterThanOrEqualTo(scale == 2 ? 20 : 14),
              reason: '$width at $scale',
            );
            for (final part in words) {
              final start = paragraph.text.toPlainText().indexOf(part);
              expect(start, greaterThanOrEqualTo(0));
              final boxes = paragraph.getBoxesForSelection(
                TextSelection(
                  baseOffset: start,
                  extentOffset: start + part.length,
                ),
              );
              expect(
                boxes.map((box) => box.top).toSet(),
                hasLength(1),
                reason: '$part at width $width, scale $scale',
              );
            }
          }
        }
        await t.pumpWidget(const SizedBox.shrink());
      },
    );
  }

  test(
    'Every supported locale has distinct names for installed holidays',
    () async {
      for (final locale in Strings.supportedLocales) {
        final s = await Strings.delegate.load(locale);
        final labels = {
          for (final h in holidayPalettes.keys) h.label(s).trim().toLowerCase(),
        };
        expect(
          labels,
          hasLength(holidayPalettes.length),
          reason: locale.toString(),
        );
        expect(labels, isNot(contains(s.holidayCatalog.trim().toLowerCase())));
        expect(labels, isNot(contains('')));
      }
    },
  );

  testWidgets('Only the four permanent themes appear in the base grid', (
    tester,
  ) async {
    final selected = <AppTheme>[];
    await tester.launch(selected.add);
    expect(_key('theme-local-only'), findsNothing);
    expect(find.text('Тема оформлення'), findsOneWidget);
    final s = Strings.of(tester.element(_key('theme-picker')));
    expect(AppTheme.standard, hasLength(4));
    expect(_tile(AppTheme.shchedryk), findsNothing);
    for (final theme in AppTheme.standard) {
      expect(find.text(theme.label(s)), findsOneWidget);
      final tile = _tile(theme);
      expect(tile.hitTestable(), findsOneWidget);
      expect(
        find.descendant(of: tile, matching: find.byIcon(Icons.check_rounded)),
        theme == AppTheme.orbit ? findsOneWidget : findsNothing,
      );
    }
    Rect preview(AppTheme theme) => tester.getRect(_tile(theme));
    for (final (left, right) in const [
      (AppTheme.orbit, AppTheme.porcelain),
      (AppTheme.afterglow, AppTheme.matcha),
    ]) {
      final first = preview(left);
      final second = preview(right);
      expect(first.top, second.top);
      expect(first.size, second.size);
    }
    expect(
      preview(AppTheme.orbit).bottom,
      lessThan(preview(AppTheme.matcha).top),
    );
    for (final theme in AppTheme.standard) {
      await tester.chooseTheme(theme);
      if (theme != AppTheme.standard.last) await tester.openPicker();
    }
    expect(
      selected,
      AppTheme.standard.where((theme) => theme != AppTheme.orbit),
    );
    expect(tester.takeException(), isNull);
  });

  for (final locale in ['de', 'ar']) {
    testWidgets('Local choice stays accessible at 200% in $locale', (t) async {
      final changes = <bool>[];
      await t.launch(
        (_) => fail('The switch must not select a new theme'),
        selected: AppTheme.porcelain,
        language: locale,
        size: const Size(320, 568),
        scale: 2,
        setLocal: changes.add,
      );
      final toggle = _key('theme-local-only');
      await Scrollable.ensureVisible(t.element(toggle), alignment: .5);
      await t.pumpAndSettle();
      expect(toggle.hitTestable(), findsOneWidget);
      await t.tap(toggle);
      await t.pumpAndSettle();
      expect(changes, [true]);
      expect(_key('theme-picker'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('Previews stack and stay reachable at 200% on a small phone', (
    tester,
  ) async {
    final selected = <AppTheme>[];
    await tester.launch(
      selected.add,
      size: const Size(320, 568),
      scale: 2,
      selected: AppTheme.porcelain,
    );
    expect(
      find.descendant(
        of: _tile(AppTheme.porcelain),
        matching: find.byIcon(Icons.check_rounded),
      ),
      findsOneWidget,
    );
    expect(
      tester.getBottomLeft(_tile(AppTheme.orbit)).dy,
      lessThan(tester.getTopLeft(_tile(AppTheme.porcelain)).dy),
    );
    await tester.chooseTheme(AppTheme.matcha);
    expect(selected, [AppTheme.matcha]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Selection stays visible beside a long label in a compact grid', (
    tester,
  ) async {
    final selected = <AppTheme>[];
    await tester.launch(
      selected.add,
      language: 'pt',
      size: const Size(320, 568),
      selected: AppTheme.afterglow,
    );
    final tile = _tile(AppTheme.afterglow);
    await Scrollable.ensureVisible(tester.element(tile), alignment: .5);
    await tester.pumpAndSettle();
    final label = find.text(Strings.of(tester.element(tile)).themeAfterglow);
    final check = find.descendant(
      of: tile,
      matching: find.byIcon(Icons.check_rounded),
    );
    expect(
      tester.getBottomLeft(label).dy,
      lessThan(tester.getTopLeft(check).dy),
    );
    await tester.chooseTheme(AppTheme.afterglow);
    expect(selected, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Close, barrier and back preserve the original choice', (
    tester,
  ) async {
    await tester.launch(
      (_) => fail('Unexpected save'),
      selected: AppTheme.porcelain,
    );
    await tester.tap(_key('theme-close'));
    await tester.pumpAndSettle();
    expect(_key('theme-picker'), findsNothing);
    await tester.openPicker();
    await tester.tapAt(const Offset(20, 25));
    await tester.pumpAndSettle();
    expect(_key('theme-picker'), findsNothing);
    await tester.openPicker();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(_key('theme-picker'), findsNothing);
  });

  testWidgets('Wide labels and RTL choices remain reachable in landscape', (
    tester,
  ) async {
    final selected = <AppTheme>[];
    await tester.launch(
      selected.add,
      language: 'ar',
      size: const Size(568, 320),
      scale: 2,
      selected: AppTheme.porcelain,
    );
    expect(
      Directionality.of(tester.element(_key('theme-picker'))),
      TextDirection.rtl,
    );
    await tester.chooseTheme(AppTheme.matcha);
    expect(selected, [AppTheme.matcha]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('An open theme sheet resizes after rotation', (tester) async {
    await tester.launch((_) {}, size: const Size(844, 390));
    final sheet = _key('theme-picker');
    final landscape = tester.getSize(sheet);
    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpAndSettle();
    expect(tester.getSize(sheet).height, greaterThan(landscape.height));
    await tester.chooseTheme(AppTheme.matcha);
  });

  testWidgets('Failed theme save never shows raw exception text', (
    tester,
  ) async {
    await tester.launch(
      (_) => throw StateError('sensitive-path'),
      language: 'fr',
      size: const Size(320, 568),
    );
    final s = Strings.of(tester.element(_key('theme-picker')));
    await tester.chooseTheme(AppTheme.porcelain);
    expect(find.text(s.planError), findsOneWidget);
    expect(find.textContaining('sensitive-path'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
