import 'dart:async';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/main.dart';
import 'package:denoti/sync/sync_exchange.dart';
import 'package:denoti/ui/native_services.dart';
import 'package:denoti/ui/protection_page.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'password_focus.dart';

const channel = MethodChannel('app.denoti.journal/backup');
const passphrase = 'Фіолетовий ліс у горах';
const date = 1797671600000;
Finder keyed(String id) => find.byKey(ValueKey(id));

extension on WidgetTester {
  Future<void> choose(Finder item) async {
    await Scrollable.ensureVisible(element(item), alignment: .5);
    await pumpAndSettle();
    await tap(item);
    await pumpAndSettle();
  }

  Future<Strings> openStorage({
    bool welcome = false,
    Size size = const Size(360, 680),
  }) async {
    view.devicePixelRatio = 1;
    view.physicalSize = size;
    addTearDown(view.reset);
    final store = JournalStore.memory()..setLanguage('uk');
    addTearDown(store.close);
    if (!welcome) store.markStarted();
    await pumpWidget(Denoti(store: store));
    await pumpAndSettle();
    final s = Strings.of(element(find.byType(Scaffold).first));
    if (welcome) {
      await choose(find.text(s.sync));
    } else {
      await choose(keyed('tab-4'));
      await choose(keyed('settings-storage'));
    }
    expect(find.text(s.settingsSyncInfo), findsOneWidget);
    expect(find.text(s.syncOnlineOnly), findsNothing);
    return s;
  }

  Future<void> fill(String value, {String? repeat}) async {
    await enterText(keyed('protection-backup-password'), value);
    if (repeat != null) {
      await enterText(keyed('protection-backup-repeat'), repeat);
    }
    await pumpAndSettle();
  }
}

void main() {
  late List<MethodCall> calls;
  late Future<int?> Function(MethodCall) handle;
  setUp(() {
    calls = [];
    handle = (call) async => call.method == 'lastModified' ? null : date;
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return handle(call);
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
  });

  for (final replace in [false, true]) {
    testWidgets(
      'Password focus when ${replace ? 'replacing' : 'creating'} a backup',
      (t) async {
        if (replace) handle = (_) async => date;
        final s = await t.openStorage(size: passwordWindow);
        await t.choose(keyed('storage-backup'));
        if (replace) await t.choose(find.text(s.backupReplace));
        await t.fill(passphrase, repeat: passphrase);
        await checkPasswordFocus(t, [
          'backup-password',
          'backup-repeat',
        ], submit: keyed('protection-backup-submit'));
        expect(calls.map((call) => call.method), ['lastModified']);
      },
      variant: passwordPlatforms,
    );
  }

  for (final existing in [false, true]) {
    final operation = existing ? 'verify' : 'create';
    testWidgets(
      'iPhone pairing reopens the keyboard on tap to $operation a backup',
      (t) async {
        if (existing) handle = (_) async => date;
        final s = await t.openStorage(size: passwordWindow);
        final pending = showJournalBackup(
          t.element(keyed('storage-backup')),
          beforePairing: true,
        );
        await t.pumpAndSettle();

        final password = keyed('protection-backup-password');
        final keyboard = t.testTextInput;
        await t.tap(password);
        await t.pump();
        expect(keyboard.isVisible, isTrue);
        expect(keyboard.setClientArgs!['obscureText'], isTrue);

        // Hide the keyboard without moving the cursor out of the field.
        keyboard.hide();
        await t.pump(const Duration(milliseconds: 100));
        expect(keyboard.hasAnyClients, isTrue);
        await t.tap(password);
        await t.pump();
        expect(keyboard.isVisible, isTrue);
        keyboard.enterText(passphrase);
        await t.pump();
        if (!existing) {
          await keyboard.receiveAction(TextInputAction.next);
          await t.pumpAndSettle();
          expect(keyboard.isVisible, isTrue);
          expect(keyboard.setClientArgs!['obscureText'], isTrue);
          keyboard.enterText(passphrase);
          await t.pump();
        }
        expect(calls, hasLength(1));
        expect(keyboard.setClientArgs!['inputAction'], 'TextInputAction.done');
        await keyboard.receiveAction(TextInputAction.done);
        await t.pumpAndSettle();
        expect(calls.map((c) => c.method), ['lastModified', operation]);
        expect(find.text(s.backupSuccess), findsOneWidget);
        await t.choose(keyed('protection-backup-done'));
        expect(await pending, BackupDecision.verified);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );
  }

  testWidgets('Welcome only explains exchange and never reads backups', (
    t,
  ) async {
    final s = await t.openStorage(welcome: true);
    expect(find.text(s.backupTitle), findsNothing);
    expect(calls, isEmpty);
  });

  testWidgets('No Apple backup controls without Apple services', (t) async {
    debugAppleServicesOverride = false;
    final s = await t.openStorage();
    expect(find.text(s.backupTitle), findsNothing);
    expect(calls, isEmpty);
  });

  testWidgets(
    'A separate passphrase and verified create are required for success',
    (t) async {
      final s = await t.openStorage();
      expect(calls, isEmpty);
      await t.choose(keyed('storage-backup'));
      expect(calls.single.method, 'lastModified');
      final submit = keyed('protection-backup-submit');
      for (final value in ['abc', '            ', 'different password']) {
        await t.fill(
          value,
          repeat: value == 'different password' ? passphrase : value,
        );
        expect(t.widget<FilledButton>(submit).onPressed, isNull);
      }
      expect(find.text(s.protectMismatch), findsOneWidget);
      await t.fill(passphrase, repeat: passphrase);
      final pending = Completer<int?>();
      handle = (_) => pending.future;
      await t.ensureVisible(submit);
      await t.pumpAndSettle();
      await t.tap(submit);
      await t.pump();
      expect(find.text(s.backupSuccess), findsNothing);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(calls.last.method, 'create');
      expect(calls.last.arguments, {'password': passphrase, 'expected': null});
      pending.complete(date);
      await t.pumpAndSettle();
      expect(find.text(s.backupSuccess), findsOneWidget);
      expect(find.text(passphrase), findsNothing);
      expect(find.text(s.backupVerify), findsOneWidget);
      expect(calls, hasLength(2));
    },
  );

  testWidgets('A failed status read never implies a missing copy', (t) async {
    handle = (_) async => throw PlatformException(code: 'unavailable');
    final s = await t.openStorage();
    await t.choose(keyed('storage-backup'));
    expect(find.text(s.backupReadError), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    handle = (_) async => date;
    await t.choose(find.text(s.retry));
    expect(find.text(s.backupVerify), findsOneWidget);
    expect(calls.map((call) => call.method), ['lastModified', 'lastModified']);
  });

  testWidgets(
    'Verifying never replaces a backup, and errors do not expose data',
    (t) async {
      handle = (call) async {
        if (call.method == 'verify') {
          throw PlatformException(code: 'invalidBackup', message: 'sensitive');
        }
        return date;
      };
      final s = await t.openStorage();
      await t.choose(keyed('storage-backup'));
      await t.fill(passphrase);
      await t.choose(find.text(s.backupVerify));
      expect(calls.last.method, 'verify');
      expect(find.text(s.backupVerifyError), findsOneWidget);
      expect(find.textContaining('sensitive'), findsNothing);
      expect(find.text(s.backupSuccess), findsNothing);
      handle = (_) async => date;
      await t.fill(passphrase);
      await t.choose(find.text(s.backupVerify));
      expect(find.text(s.backupSuccess), findsOneWidget);
      expect(calls.map((c) => c.method), ['lastModified', 'verify', 'verify']);
    },
  );

  testWidgets(
    'Replacement requires a new matching password and the known version',
    (t) async {
      handle = (call) async {
        if (call.method == 'create') throw PlatformException(code: 'tooLarge');
        return date;
      };
      final s = await t.openStorage();
      await t.choose(keyed('storage-backup'));
      await t.choose(find.text(s.backupReplace));
      expect(find.text(s.backupReplacePrompt), findsOneWidget);
      await t.choose(find.text(s.cancel));
      expect(calls, hasLength(1));
      await t.choose(find.text(s.backupReplace));
      await t.fill(passphrase, repeat: passphrase);
      await t.choose(keyed('protection-backup-submit'));
      expect(calls.last.arguments, {'password': passphrase, 'expected': date});
      expect(find.text(s.backupTooLarge), findsOneWidget);
      expect(find.text(s.backupSuccess), findsNothing);
      await t.choose(find.text(s.cancel));
      expect(find.text(s.backupVerify), findsOneWidget);
    },
  );

  testWidgets('Pairing requires verification or an explicit choice to skip', (
    t,
  ) async {
    final s = await t.openStorage();
    final context = t.element(keyed('storage-backup'));
    Future<BackupDecision> offer() =>
        showJournalBackup(context, beforePairing: true);

    final closed = offer();
    await t.pumpAndSettle();
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect((await closed).allowsConnection, isFalse);

    final skipped = offer();
    await t.pumpAndSettle();
    await t.choose(find.text(s.backupSkip));
    expect(await skipped, BackupDecision.declined);
    expect(calls.every((call) => call.method == 'lastModified'), isTrue);

    final approved = offer();
    await t.pumpAndSettle();
    expect(keyed('protection-backup-done'), findsNothing);
    await t.fill(passphrase, repeat: passphrase);
    await t.choose(keyed('protection-backup-submit'));
    expect(find.text(s.backupSuccess), findsOneWidget);
    expect(find.text(s.backupSkip), findsNothing);
    await t.choose(keyed('protection-backup-done'));
    expect(await approved, BackupDecision.verified);
  });

  testWidgets(
    'An existing file is never treated as evidence of a successful restore',
    (t) async {
      final s = await t.openStorage();
      handle = (call) async => call.method == 'verify' ? null : date;
      final result = showJournalBackup(
        t.element(keyed('storage-backup')),
        beforePairing: true,
      );
      await t.pumpAndSettle();
      await t.fill(passphrase);
      await t.choose(find.text(s.backupVerify));
      expect(find.text(s.backupVerifyError), findsOneWidget);
      expect(keyed('protection-backup-done'), findsNothing);
      expect(find.text(s.backupSkip), findsNothing);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect((await result).allowsConnection, isFalse);
    },
  );

  testWidgets('Backup form fits large text and landscape with keyboard', (
    t,
  ) async {
    final s = await t.openStorage();
    t.platformDispatcher.textScaleFactorTestValue = 1.65;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    t.view.physicalSize = const Size(320, 568);
    await t.pumpAndSettle();
    await t.choose(keyed('storage-backup'));
    expect(find.text(s.backupSkip), findsNothing);
    t.view.physicalSize = const Size(700, 320);
    t.view.viewInsets = const FakeViewPadding(bottom: 165);
    await t.pumpAndSettle();
    await t.fill(passphrase, repeat: passphrase);
    await t.choose(keyed('protection-backup-submit'));
    expect(find.text(s.backupSuccess), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
