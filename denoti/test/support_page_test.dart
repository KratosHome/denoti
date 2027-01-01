import 'dart:async';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/main.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/support/support_client.dart';
import 'package:denoti/ui/app_theme.dart';
import 'package:denoti/ui/support_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _key(String key) => find.byKey(ValueKey(key));

extension on WidgetTester {
  Future<void> choose(String name) async {
    final target = _key(name);
    await Scrollable.ensureVisible(element(target), alignment: .5);
    await pumpAndSettle();
    await tap(target);
    await pumpAndSettle();
  }
}

class _Client extends SupportClient {
  _Client() : super(null);
  final sent = <SupportDraft>[];
  final checked = <String>[];
  final attempts = <Completer<SupportResult>>[];
  Completer<SupportResult>? status;
  @override
  Future<SupportResult> send(SupportDraft draft) {
    sent.add(draft);
    return attempts.removeAt(0).future;
  }

  @override
  Future<SupportResult> check(String id) async {
    checked.add(id);
    return status == null ? SupportResult.sent : await status!.future;
  }
}

Future<void> _show(
  WidgetTester t,
  JournalStore store,
  _Client client, {
  String language = 'uk',
  double scale = 1,
}) async {
  await t.pumpWidget(
    ThemeScope(
      selected: AppTheme.orbit,
      onChange: (_) {},
      child: MaterialApp(
        theme: AppTheme.orbit.material,
        locale: Locale(language),
        supportedLocales: Strings.supportedLocales,
        localizationsDelegates: Strings.localizationsDelegates,
        home: MediaQuery(
          data: MediaQueryData.fromView(t.view)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: SupportPage(store: store, client: client),
        ),
      ),
    ),
  );
  await t.pumpAndSettle();
}

void main() {
  testWidgets('Settings opens support without login and preserves the draft', (
    t,
  ) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 844);
    addTearDown(t.view.reset);
    final store = JournalStore.memory()
      ..markStarted()
      ..setLanguage('uk');
    addTearDown(store.close);
    await t.pumpWidget(Denoti(store: store));
    await t.pumpAndSettle();
    await t.choose('tab-4');
    expect(_key('settings-support'), findsOneWidget);
    await t.choose('settings-support');
    await t.enterText(_key('support-message'), 'Чи є нагадування?');
    await t.choose('support-back');
    await t.choose('settings-support');
    expect(find.text('Чи є нагадування?'), findsOneWidget);
  });

  testWidgets(
    'Consent starts off, invalid contact blocks sending and message is required',
    (t) async {
      final store = JournalStore.memory();
      addTearDown(store.close);
      final client = _Client();
      await _show(t, store, client);
      bool sendEnabled() =>
          t.widget<FilledButton>(_key('support-submit')).onPressed != null;
      expect(sendEnabled(), isFalse);
      expect(t.widget<SwitchListTile>(_key('support-device')).value, isFalse);
      await t.enterText(_key('support-message'), '   ');
      await t.pump();
      expect(sendEnabled(), isFalse);
      await t.enterText(_key('support-message'), 'Додайте віджети 🙌');
      await t.pump();
      expect(sendEnabled(), isTrue);
      await t.enterText(_key('support-contact'), '???');
      await t.pump();
      expect(sendEnabled(), isFalse);
      await t.enterText(_key('support-contact'), '@someone');
      await t.pump();
      expect(sendEnabled(), isTrue);
      expect(client.sent, isEmpty);
      await t.pump(const Duration(milliseconds: 400));
    },
  );

  testWidgets(
    'Double tap sends once, offline retry reuses ID and success clears the draft',
    (t) async {
      final store = JournalStore.memory();
      addTearDown(store.close);
      final first = Completer<SupportResult>();
      final retry = Completer<SupportResult>()..complete(SupportResult.sent);
      final client = _Client()..attempts.addAll([first, retry]);
      await _show(t, store, client);
      await t.choose('support-topic-idea');
      await t.enterText(_key('support-message'), 'Віджети 📝');
      await t.choose('support-device');
      final send = _key('support-submit');
      await Scrollable.ensureVisible(t.element(send));
      await t.pumpAndSettle();
      await t.tap(send);
      await t.tap(send);
      await t.pump();
      expect(client.sent, hasLength(1));
      final submitted = client.sent.single;
      expect(submitted.topic, SupportTopic.idea);
      expect(submitted.includeDevice, isTrue);
      expect(submitted.contact, isEmpty);
      expect(find.text('Надсилаємо…'), findsOneWidget);
      expect(find.text('Звернення доставлено'), findsNothing);
      first.complete(SupportResult.offline);
      await t.pumpAndSettle();
      expect(find.text('Немає мережі'), findsOneWidget);
      expect(SupportDraft.load(store)?.pending, isFalse);
      expect(SupportDraft.load(store)?.message, 'Віджети 📝');
      await t.choose('support-submit');
      expect(client.sent.last.id, submitted.id);
      expect(SupportDraft.load(store), isNull);
      expect(find.text('Звернення доставлено'), findsOneWidget);
      expect(find.text('Віджети 📝'), findsOneWidget);
      expect(find.text('Не вказано'), findsOneWidget);
      expect(find.text(submitted.id), findsOneWidget);
      await t.choose('support-submit');
      expect(find.text('Віджети 📝'), findsNothing);
      expect(client.sent, hasLength(2));
    },
  );

  testWidgets(
    'Lost reply is checked by ID after reopening, no automatic resend',
    (t) async {
      final store = JournalStore.memory();
      addTearDown(store.close);
      final client = _Client()
        ..attempts.add(
          Completer<SupportResult>()..complete(SupportResult.unknown),
        );
      await _show(t, store, client);
      await t.enterText(_key('support-message'), 'Не бачу нових задач');
      await t.pump();
      await t.choose('support-submit');
      expect(find.text('Перевірити статус'), findsOneWidget);
      expect(SupportDraft.load(store)?.pending, isTrue);
      await t.pumpWidget(const SizedBox());
      await _show(t, store, client);
      expect(find.text('Перевірити статус'), findsOneWidget);
      expect(client.checked, isEmpty);
      await t.choose('support-submit');
      expect(client.checked, [client.sent.single.id]);
      expect(SupportDraft.load(store), isNull);
      expect(find.text('Звернення доставлено'), findsWidgets);
    },
  );

  testWidgets(
    'Status checks show the receipt, edits start a fresh submission',
    (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(320, 680);
      addTearDown(t.view.reset);
      final store = JournalStore.memory();
      addTearDown(store.close);
      final id = SupportDraft.newId();
      SupportDraft(
        id: id,
        topic: SupportTopic.question,
        message: 'Коли буде оновлення?',
        contact: '@someone',
        includeDevice: false,
        pending: true,
      ).save(store);
      final client = _Client()..status = Completer<SupportResult>();
      await _show(t, store, client, scale: 1.6);
      final submit = _key('support-submit');
      await Scrollable.ensureVisible(t.element(submit), alignment: .5);
      await t.pumpAndSettle();
      await t.tap(submit);
      await t.pump();
      expect(find.text('Моє звернення'), findsOneWidget);
      expect(find.text('Статус невідомий'), findsOneWidget);
      expect(find.text('Коли буде оновлення?'), findsOneWidget);
      expect(find.text('@someone'), findsOneWidget);
      expect(find.text('Перевіряємо…'), findsOneWidget);
      expect(find.text('Надсилаємо…'), findsNothing);
      expect(_key('support-message'), findsNothing);
      expect(client.checked, [id]);
      client.status!.complete(SupportResult.unknown);
      await t.pumpAndSettle();
      await t.choose('support-edit');
      expect(find.text('Перевірити статус'), findsOneWidget);
      await t.enterText(_key('support-message'), 'Є ще запитання.');
      await t.pumpAndSettle(const Duration(milliseconds: 400));
      expect(find.text('Надіслати'), findsOneWidget);
      expect(SupportDraft.load(store)!.id, isNot(id));
      expect(client.sent, isEmpty);
      expect(t.takeException(), isNull);
    },
  );

  for (final (width, language, scale) in [
    (320.0, 'uk', 2.0),
    (390.0, 'ar', 1.6),
    (1024.0, 'de', 1.0),
  ]) {
    testWidgets(
      'Support keeps controls reachable on $width ($language, $scale)',
      (t) async {
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = Size(width, 720);
        addTearDown(t.view.reset);
        final store = JournalStore.memory();
        addTearDown(store.close);
        final client = _Client();
        await _show(t, store, client, language: language, scale: scale);
        await t.choose('support-topic-question');
        await t.enterText(_key('support-message'), 'Запитання 📝 ' * 110);
        t.view.viewInsets = const FakeViewPadding(bottom: 300);
        await t.pumpAndSettle();
        await t.choose('support-contact');
        expect(
          t.widget<TextField>(_key('support-contact')).focusNode!.hasFocus,
          isTrue,
        );
        await t.enterText(_key('support-contact'), 'me@example.com');
        await t.pumpAndSettle();
        await Scrollable.ensureVisible(
          t.element(_key('support-submit')),
          alignment: .5,
        );
        await t.pump(const Duration(milliseconds: 450));
        expect(_key('support-submit').hitTestable(), findsOneWidget);
        expect(t.takeException(), isNull);
        expect(SupportDraft.load(store)?.topic, SupportTopic.question);
        expect(client.sent, isEmpty);
      },
    );
  }
}
