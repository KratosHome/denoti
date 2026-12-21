import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings_uk.dart';
import 'package:denoti/main.dart';
import 'package:denoti/ui/native_services.dart';
import 'package:denoti/ui/protection.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _key(String value) => find.byKey(ValueKey(value));

extension on WidgetTester {
  Future<void> open(JournalStore store) async {
    view.devicePixelRatio = 1;
    view.physicalSize = const Size(412, 915);
    addTearDown(view.reset);
    await pumpWidget(Denoti(store: store));
    await pumpAndSettle();
  }

  Future<void> choose(String key) async {
    final target = _key(key);
    if (target.hitTestable().evaluate().isEmpty) {
      await ensureVisible(target);
      await pumpAndSettle();
    }
    await tap(target);
    await pumpAndSettle();
  }

  Future<void> resume({VoidCallback? whileHidden}) async {
    final lifecycle = binding.handleAppLifecycleStateChanged;
    lifecycle(AppLifecycleState.inactive);
    lifecycle(AppLifecycleState.hidden);
    lifecycle(AppLifecycleState.paused);
    await pump();
    whileHidden?.call();
    lifecycle(AppLifecycleState.hidden);
    lifecycle(AppLifecycleState.inactive);
    lifecycle(AppLifecycleState.resumed);
    await pumpAndSettle();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final strings = StringsUk();
  late JournalStore store;
  setUp(() {
    debugAppleServicesOverride = false;
    messenger.setMockMethodCallHandler(
      protectionChannel,
      (call) async => throw MissingPluginException(),
    );
    store = JournalStore.memory()..setLanguage('uk');
    addTearDown(store.close);
  });

  testWidgets(
    'Without Swift services onboarding and local edits survive resume',
    (t) async {
      final calls = <String>[];
      for (final service in [
        'privacy',
        'navigation',
        'reminder',
        'alerts',
        'alarms',
        'voice',
        'markdown',
      ]) {
        messenger.setMockMethodCallHandler(
          MethodChannel('app.denoti.journal/$service'),
          (call) async {
            calls.add('$service/${call.method}');
            return null;
          },
        );
      }
      await t.open(store);
      await t.tap(find.text(strings.start));
      await t.pumpAndSettle();
      expect(store.started, isTrue);
      expect(_key('day-voice'), findsNothing);
      expect(_key('day-ink'), findsOneWidget);
      await t.enterText(_key('day-note'), 'Запис дня');
      await t.resume();
      expect(find.text('Запис дня'), findsOneWidget);
      await t.choose('tab-1');
      expect(_key('plans-alarms'), findsNothing);
      expect(_key('plans-reminders'), findsNothing);
      await t.choose('plan-add');
      expect(_key('plan-notification'), findsNothing);
      await t.enterText(_key('plan-title'), 'Прогулянка');
      await t.choose('plan-save');
      expect(find.text('Прогулянка'), findsOneWidget);
      await t.choose('tab-2');
      expect(_key('notes-import'), findsNothing);
      expect(find.text(strings.notesImportFile), findsNothing);
      await t.choose('note-create');
      await t.enterText(_key('note-body'), 'Нотатка');
      await t.choose('note-back');
      final note = store.notes().single;
      expect(note.body, 'Нотатка');
      await t.choose('note-menu-${note.id}');
      expect(_key('note-export'), findsNothing);
      await t.choose('note-pin');
      expect(store.notes().single.pinned, isTrue);
      await t.choose('tab-4');
      for (final key in ['journal', 'reminders', 'sounds', 'protection']) {
        expect(_key('settings-$key'), findsNothing);
      }
      expect(_key('settings-language'), findsOneWidget);
      expect(_key('settings-trackers'), findsOneWidget);
      expect(calls, [
        if (defaultTargetPlatform == TargetPlatform.android)
          'navigation/takePending',
      ]);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.linux,
      TargetPlatform.windows,
    }),
  );

  testWidgets('A restored protection marker blocks startup, retry and resume', (
    t,
  ) async {
    store
      ..markStarted()
      ..setProtectionRequired(true);
    await t.open(store);
    expect(find.text(strings.protectError), findsOneWidget);
    await t.tap(find.text(strings.retry));
    await t.pumpAndSettle();
    await t.resume();
    expect(find.text(strings.protectError), findsOneWidget);
    expect(_key('day-note'), findsNothing);
    expect(store.requiresProtection, isTrue);
  });

  testWidgets(
    'A protection marker appearing in background blocks before resume',
    (t) async {
      store.markStarted();
      await t.open(store);
      expect(_key('day-note'), findsOneWidget);
      await t.resume(whileHidden: () => store.setProtectionRequired(true));
      expect(find.text(strings.protectError), findsOneWidget);
      expect(_key('day-note'), findsNothing);
    },
  );

  testWidgets('Missing Apple vault fails closed even on a new journal', (
    t,
  ) async {
    debugAppleServicesOverride = true;
    await t.open(store);
    expect(find.text(strings.protectError), findsOneWidget);
    expect(find.text(strings.start), findsNothing);
  });

  testWidgets('A native vault error does not count as an absent plugin', (
    t,
  ) async {
    messenger.setMockMethodCallHandler(protectionChannel, (call) async {
      throw PlatformException(code: 'protection_unavailable');
    });
    await t.open(store);
    expect(find.text(strings.protectError), findsOneWidget);
    expect(find.text(strings.start), findsNothing);
  });

  testWidgets(
    'An available vault can require a password before the local marker exists',
    (t) async {
      messenger.setMockMethodCallHandler(
        protectionChannel,
        (call) async => const {
          'accepted': true,
          'enabled': true,
          'biometric': false,
          'kind': 'none',
          'delay': 0,
          'retryAfter': 0,
        },
      );
      store.markStarted();
      await t.open(store);
      expect(store.requiresProtection, isTrue);
      expect(_key('day-note'), findsNothing);
      expect(find.text(strings.protectError), findsNothing);
    },
  );
}
