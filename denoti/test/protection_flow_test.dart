import 'dart:async';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/l10n/generated/strings_uk.dart';
import 'package:denoti/main.dart';
import 'package:denoti/ui/alarm_session.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _channel = MethodChannel('test.denoti.protection');
const _original = 'Весняний ранок';
const _new = 'Сонячний день';
const _draft = 'Незбережена думка';
final _s = StringsUk();

Finder _key(String name) => find.byKey(ValueKey(name));

Finder _input(String key) => find.descendant(
  of: _key('protection-$key'),
  matching: find.byType(EditableText),
  matchRoot: true,
);

class _Device {
  String? password = _original;
  bool biometric = false, cancelled = false, unreadable = false;
  int delay = 0, retryAfter = 0;
  final calls = <String>[];

  Future<Object?> handle(MethodCall call) async {
    calls.add(call.method);
    final args = (call.arguments as Map?) ?? const {};
    String? error;
    switch (call.method) {
      case 'status':
        if (unreadable) throw PlatformException(code: 'protection_unavailable');
      case 'lock':
        break;
      case 'create':
        if (password != null) throw StateError('Already enabled');
        password = args['password'] as String;
      case 'unlock':
        if (retryAfter > 0) {
          error = 'throttled';
        } else if (args['password'] != password) {
          error = 'invalid';
        }
      case 'biometric':
        if (!biometric || cancelled) error = 'cancelled';
      case 'recover':
        if (cancelled) {
          error = 'cancelled';
        } else {
          password = args['password'] as String;
          biometric = false;
        }
      case 'disable' || 'change' || 'setBiometric':
        if (args['current'] != password) {
          error = 'invalid';
        } else if (call.method == 'setBiometric') {
          biometric = args['value'] as bool;
        } else {
          password = args['password'] as String?;
        }
      case 'setDelay':
        delay = args['seconds'] as int;
      default:
        throw UnsupportedError(call.method);
    }
    return {
      'accepted': error == null,
      'error': ?error,
      'enabled': password != null,
      'biometric': biometric,
      'kind': 'face',
      'delay': delay,
      'retryAfter': retryAfter,
    };
  }
}

extension on WidgetTester {
  Future<void> open(
    JournalStore store, {
    Size size = const Size(402, 874),
  }) async {
    view.devicePixelRatio = 1;
    view.physicalSize = size;
    addTearDown(view.reset);
    await pumpWidget(Denoti(store: store, protectionChannel: _channel));
    await pumpAndSettle();
  }

  Future<void> tapKey(String key) async {
    final target = _key(key);
    if (target.evaluate().isEmpty) {
      await scrollUntilVisible(
        target,
        180,
        scrollable: find.byType(Scrollable).last,
        maxScrolls: 10,
      );
    }
    if (target.hitTestable().evaluate().isEmpty) {
      await Scrollable.ensureVisible(element(target), alignment: .5);
      await pumpAndSettle();
    }
    expect(target.hitTestable(), findsOneWidget, reason: key);
    await tap(target);
    await pumpAndSettle();
  }

  Future<void> password(String key, String value) async {
    final field = _input(key);
    expect(widget<EditableText>(field).obscureText, isTrue);
    await enterText(field, value);
    await pumpAndSettle();
  }

  Future<void> unlock([String value = _original]) async {
    await password('password', value);
    await tapKey('protection-open');
  }

  Future<void> savePassword(String value, {String? repeat}) async {
    await password('new', value);
    await password('repeat', repeat ?? value);
    await tapKey('protection-save');
  }

  Future<void> protection() async {
    await tapKey('tab-3');
    await tapKey('settings-protection');
  }

  Future<void> background({int seconds = 0, VoidCallback? onResume}) async {
    final lifecycle = binding.handleAppLifecycleStateChanged;
    lifecycle(AppLifecycleState.inactive);
    await pump();
    lifecycle(AppLifecycleState.hidden);
    lifecycle(AppLifecycleState.paused);
    await pump(Duration(seconds: seconds));
    lifecycle(AppLifecycleState.hidden);
    lifecycle(AppLifecycleState.inactive);
    lifecycle(AppLifecycleState.resumed);
    onResume?.call();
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
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late JournalStore store;
  late _Device device;
  setUp(() {
    store = JournalStore.memory()
      ..setLanguage('uk')
      ..markStarted();
    device = _Device();
    messenger.setMockMethodCallHandler(_channel, device.handle);
    addTearDown(() {
      messenger.setMockMethodCallHandler(_channel, null);
      store.close();
    });
  });

  VoidCallback delayReply(String method) {
    final reply = Completer<void>();
    messenger.setMockMethodCallHandler(_channel, (call) async {
      if (call.method == method) await reply.future;
      return device.handle(call);
    });
    return () => reply.complete();
  }

  testWidgets(
    'Keychain failure hides all journal routes until a successful retry',
    (t) async {
      device.unreadable = true;
      await t.open(store);
      expect(_key('day-note'), findsNothing);
      expect(_key('tab-3'), findsNothing);
      device.unreadable = false;
      await t.tap(find.text(_s.retry));
      await t.pumpAndSettle();
      expect(_key('protection-password'), findsOneWidget);
      expect(_key('day-note'), findsNothing);
    },
  );

  testWidgets('Missing Keychain record does not downgrade a protected diary', (
    t,
  ) async {
    store.setProtectionRequired(true);
    device.password = null;
    await t.open(store);
    expect(_key('day-note'), findsNothing);
    expect(_key('tab-3'), findsNothing);
    expect(store.requiresProtection, isTrue);
  });

  testWidgets('An unlock response from before app suspension is ignored', (
    t,
  ) async {
    final release = delayReply('unlock');
    await t.open(store);
    await t.password('password', _original);
    await t.tap(_key('protection-open'));
    await t.pump();
    await t.background(onResume: release);
    expect(device.calls, containsAll(['lock', 'unlock']));
    expect(_key('day-note'), findsNothing);
    expect(_key('protection-password'), findsOneWidget);
    await t.unlock();
    expect(_key('day-note'), findsOneWidget);
  });

  testWidgets('Backgrounding clears an unsubmitted password', (t) async {
    await t.open(store);
    await t.password('password', _original);
    await t.background();
    expect(t.widget<EditableText>(_input('password')).controller.text, isEmpty);
    expect(_key('day-note'), findsNothing);
  });

  testWidgets('Face ID cannot restore an unfinished password change', (
    t,
  ) async {
    device.biometric = true;
    await t.open(store);
    await t.unlock();
    await t.protection();
    await t.tapKey('protection-change');
    await t.password('current', _original);
    await t.password('new', _new);
    await t.background();
    await t.tapKey('protection-bio-login');
    expect(_key('protection-current'), findsNothing);
    await t.tapKey('protection-change');
    for (final key in ['current', 'new']) {
      expect(t.widget<EditableText>(_input(key)).controller.text, isEmpty);
    }
  });

  testWidgets('Native cooldown keeps even a correct password locked', (
    t,
  ) async {
    await t.open(store);
    device.retryAfter = 30;
    await t.unlock();
    expect(find.text(_s.protectWait), findsOneWidget);
    expect(_key('day-note'), findsNothing);
    device.retryAfter = 0;
    await t.pump(const Duration(seconds: 30));
    await t.unlock();
    expect(_key('day-note'), findsOneWidget);
  });

  testWidgets('Creating a password during suspension still locks the diary', (
    t,
  ) async {
    device.password = null;
    final release = delayReply('create');
    await t.open(store);
    await t.protection();
    await t.tapKey('protection-create');
    await t.password('new', _original);
    await t.password('repeat', _original);
    await t.tap(_key('protection-save'));
    await t.pump();
    await t.background(onResume: release);
    expect(device.password, _original);
    expect(store.requiresProtection, isTrue);
    expect(device.calls, containsAllInOrder(['create', 'lock']));
    expect(_key('protection-password'), findsOneWidget);
    expect(_key('protection-save'), findsNothing);
    await t.unlock();
    expect(_key('protection-password'), findsNothing);
  });

  testWidgets(
    'Cold launch fails closed and allows password retry on a small screen',
    (t) async {
      store.save(DateTime.now(), (mood: 4, note: _draft));
      await t.open(store, size: const Size(320, 568));
      expect(find.text(_draft), findsNothing);
      await t.unlock(_new);
      expect(find.text(_s.protectInvalid), findsOneWidget);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(find.text(_draft), findsNothing);
      await t.unlock();
      expect(find.text(_draft), findsOneWidget);
      await t.pumpWidget(const SizedBox.shrink());
      await t.open(store);
      expect(find.text(_draft), findsNothing);
      expect(_key('protection-password'), findsOneWidget);
    },
  );

  testWidgets(
    'Creating a password checks length and confirmation before manual lock',
    (t) async {
      device.password = null;
      await t.open(store);
      await t.protection();
      await t.tapKey('protection-create');
      await t.savePassword('1234567');
      await t.savePassword(_original, repeat: _new);
      expect(device.calls, isNot(contains('create')));
      await t.savePassword(_original);
      expect(device.password, _original);
      await t.tapKey('protection-now');
      expect(device.calls, contains('lock'));
      expect(_key('tab-3'), findsNothing);
      await t.unlock();
      expect(_key('protection-password'), findsNothing);
    },
  );

  testWidgets('Changing an existing password requires the current credential', (
    t,
  ) async {
    await t.open(store);
    await t.unlock();
    await t.protection();
    await t.tapKey('protection-change');
    await t.password('current', _new);
    await t.savePassword(_new);
    expect(find.text(_s.protectInvalid), findsOneWidget);
    expect(device.password, _original);
    await t.password('current', _original);
    await t.savePassword(_new);
    expect(device.password, _new);
    await t.tapKey('protection-now');
    await t.unlock();
    expect(find.text(_s.protectInvalid), findsOneWidget);
    await t.unlock(_new);
    expect(_key('protection-password'), findsNothing);
  });

  testWidgets(
    'Turning protection off requires verification and survives restart',
    (t) async {
      await t.open(store);
      await t.unlock();
      await t.protection();
      await t.tapKey('protection-disable');
      await t.password('current', _new);
      await t.tapKey('protection-confirm');
      expect(device.password, _original);
      expect(find.text(_s.protectInvalid), findsOneWidget);
      await t.password('current', _original);
      await t.tapKey('protection-confirm');
      expect(device.password, isNull);
      await t.pumpWidget(const SizedBox.shrink());
      await t.open(store);
      expect(_key('day-note'), findsOneWidget);
    },
  );

  testWidgets('Face ID is opt-in and authorises a subsequent unlock', (
    t,
  ) async {
    await t.open(store);
    expect(_key('protection-bio-login'), findsNothing);
    await t.unlock();
    await t.protection();
    await t.tapKey('protection-bio');
    await t.password('current', _original);
    await t.tapKey('protection-confirm');
    expect(device.biometric, isTrue);
    await t.tapKey('protection-now');
    await t.tapKey('protection-bio-login');
    expect(device.calls, contains('biometric'));
    expect(_key('protection-password'), findsNothing);
  });

  testWidgets('Canceled Face ID keeps password fallback available', (t) async {
    device
      ..biometric = true
      ..cancelled = true;
    await t.open(store);
    await t.tapKey('protection-bio-login');
    expect(device.calls, contains('biometric'));
    expect(_key('day-note'), findsNothing);
    await t.unlock();
    expect(_key('day-note'), findsOneWidget);
  });

  testWidgets(
    'Only verified device recovery grants access and resets password',
    (t) async {
      device
        ..biometric = true
        ..cancelled = true;
      store.save(DateTime.now(), (mood: 3, note: _draft));
      await t.open(store);
      await t.tapKey('protection-recover');
      await t.savePassword(_new);
      expect(device.calls, contains('recover'));
      expect(device.password, _original);
      expect(find.text(_draft), findsNothing);
      device.cancelled = false;
      await t.savePassword(_new);
      expect(device.password, _new);
      expect(find.text(_draft), findsOneWidget);
      await t.background();
      expect(_key('protection-bio-login'), findsNothing);
      await t.unlock();
      expect(find.text(_s.protectInvalid), findsOneWidget);
      await t.unlock(_new);
      expect(find.text(_draft), findsOneWidget);
    },
  );

  testWidgets('App switcher hides a private draft and unlock restores it', (
    t,
  ) async {
    await t.open(store);
    await t.unlock();
    await t.enterText(_key('day-note'), _draft);
    await t.pumpAndSettle();
    expect(find.semantics.byValue(_draft), findsOneWidget);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await t.pump();
    expect(find.semantics.byValue(_draft), findsNothing);
    await t.background();
    expect(find.text(_draft), findsNothing);
    expect(_key('protection-password'), findsOneWidget);
    await t.unlock();
    expect(find.text(_draft), findsOneWidget);
    final today = DateTime.now();
    expect(store.readBetween(today, today), isEmpty);
  });

  for (final seconds in [60, 300]) {
    testWidgets(
      'Lock after $seconds seconds covers a pushed route and restores it',
      (t) async {
        await t.open(store);
        await t.unlock();
        await t.protection();
        await t.tapKey('protection-delay-$seconds');
        expect(device.delay, seconds);
        await t.background(seconds: seconds - 1);
        expect(_key('protection-change'), findsOneWidget);
        await t.background(seconds: seconds);
        expect(_key('protection-change'), findsNothing);
        expect(_key('protection-password'), findsOneWidget);
        await t.unlock();
        expect(_key('protection-change'), findsOneWidget);
      },
    );
  }

  for (final locale in Strings.supportedLocales) {
    testWidgets(
      'Protection fits a narrow iPhone with enlarged text in $locale',
      (t) async {
        store.setLanguage(locale.languageCode);
        t.platformDispatcher.textScaleFactorTestValue = 1.5;
        addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
        device.biometric = true;
        await t.open(store, size: const Size(320, 568));
        expect(Localizations.localeOf(t.element(_input('password'))), locale);
        await t.tapKey('protection-bio-login');
        await t.protection();
        await t.tapKey('protection-change');
        expect(_input('current'), findsOneWidget);
        t.view.physicalSize = const Size(568, 320);
        await t.pumpAndSettle();
        await t.password('current', _original);
        await t.savePassword(_new);
        expect(device.password, _new);
        expect(t.takeException(), isNull);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );
  }

  testWidgets('Alarm controls stay available without unlocking the journal', (
    t,
  ) async {
    final id = store.addAlarm(
      AlarmDraft(
        title: 'Ранок',
        start: DateTime.now(),
        minutes: 420,
        rule: Recurrence(unit: RepeatUnit.day),
      ),
    );
    var ringing = true;
    final actions = <String>[];
    messenger.setMockMethodCallHandler(alarmsChannel, (call) async {
      if (call.method == 'control') {
        final args = call.arguments as Map;
        expect(args['id'], id);
        actions.add(args['action'] as String);
        ringing = false;
        return true;
      }
      return {
        'status': 'ok',
        'mode': 'alarm',
        'ringing': [if (ringing) id],
      };
    });
    addTearDown(() => messenger.setMockMethodCallHandler(alarmsChannel, null));
    await t.open(store);
    for (final action in ['snooze', 'stop']) {
      if (action == 'stop') {
        ringing = true;
        await t.background();
      }
      expect(find.text('Ранок'), findsNothing);
      expect(find.text(_s.alarm), findsOneWidget);
      await t.tapKey('alarm-ring-$action');
      expect(_key('protection-password'), findsOneWidget);
      expect(_key('day-note'), findsNothing);
    }
    expect(actions, ['snooze', 'stop']);
  });
}
