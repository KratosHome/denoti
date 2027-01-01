import 'dart:async';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/l10n/generated/strings_uk.dart';
import 'package:denoti/main.dart';
import 'package:denoti/ui/account_page.dart';
import 'package:denoti/ui/alarm_session.dart';
import 'package:denoti/ui/journal_loading.dart';
import 'package:denoti/ui/settings_page.dart';
import 'package:denoti/ui/sync_editor.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'password_focus.dart';

const _channel = MethodChannel('test.denoti.protection');
const _privacy = MethodChannel('app.denoti.journal/privacy');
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
  String kind = 'face';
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
      'kind': kind,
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

  Future<AccountSession> deliverySession() async {
    await tapKey('tab-4');
    final session = widget<SettingsPage>(find.byType(SettingsPage)).account;
    await tapKey('tab-0');
    return session;
  }

  Future<void> protection() async {
    await tapKey('tab-4');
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

  for (final change in [false, true]) {
    testWidgets(
      'Password focus when ${change ? 'changing' : 'setting'} a journal password',
      (t) async {
        if (!change) device.password = null;
        await t.open(store, size: passwordWindow);
        if (change) await t.unlock();
        await t.protection();
        await t.tapKey(change ? 'protection-change' : 'protection-create');
        if (change) await t.password('current', _original);
        await t.password('new', _new);
        await t.password('repeat', _new);
        final calls = device.calls.length;
        await checkPasswordFocus(t, [
          if (change) 'current',
          'new',
          'repeat',
        ], submit: _key('protection-save'));
        expect(device.calls, hasLength(calls));
        expect(device.password, change ? _original : null);
      },
      variant: passwordPlatforms,
    );
  }

  testWidgets(
    'Keychain failure hides all journal routes until a successful retry',
    (t) async {
      device.unreadable = true;
      await t.open(store);
      expect(_key('day-note'), findsNothing);
      expect(_key('tab-4'), findsNothing);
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
    expect(_key('tab-4'), findsNothing);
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
      expect(_key('tab-4'), findsNothing);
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
    final today = DateTime.now();
    const draft = DaySnapshot(entry: (mood: null, note: _draft));
    store.writeDraft(today, draft);
    await t.open(store);
    await t.unlock();
    expect(find.semantics.byValue(_draft), findsOneWidget);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await t.pump();
    expect(find.semantics.byValue(_draft), findsNothing);
    await t.background();
    expect(find.text(_draft), findsNothing);
    expect(_key('protection-password'), findsOneWidget);
    await t.unlock();
    expect(find.text(_draft), findsOneWidget);
    expect(store.readBetween(today, today), isEmpty);
    expect(store.readDraft(today)!.sameAs(draft), isTrue);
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

  testWidgets('Mobile delivery still pauses when the app loses focus', (
    t,
  ) async {
    device.password = null;
    await t.open(store);
    final session = await t.deliverySession();
    final lifecycle = t.binding.handleAppLifecycleStateChanged;
    expect(session.deliveryPaused, isFalse);
    lifecycle(AppLifecycleState.inactive);
    expect(session.deliveryPaused, isTrue);
    lifecycle(AppLifecycleState.hidden);
    expect(session.deliveryPaused, isTrue);
    lifecycle(AppLifecycleState.inactive);
    lifecycle(AppLifecycleState.resumed);
    await t.pumpAndSettle();
    expect(session.deliveryPaused, isFalse);
  }, variant: TargetPlatformVariant.mobile());

  testWidgets('Mobile delivery waits for both foreground and editor close', (
    t,
  ) async {
    device.password = null;
    await t.open(store);
    final session = await t.deliverySession();
    final lifecycle = t.binding.handleAppLifecycleStateChanged;
    for (final finishInBackground in [true, false]) {
      await withSyncEditor(store, () async {
        expect(session.deliveryPaused, isTrue);
        lifecycle(AppLifecycleState.inactive);
        lifecycle(AppLifecycleState.hidden);
        lifecycle(AppLifecycleState.paused);
        await t.pump(const Duration(minutes: 3));
        expect(session.deliveryPaused, isTrue);
        if (!finishInBackground) {
          lifecycle(AppLifecycleState.hidden);
          lifecycle(AppLifecycleState.inactive);
          lifecycle(AppLifecycleState.resumed);
          await t.pump();
          expect(session.deliveryPaused, isTrue);
        }
      });
      if (finishInBackground) {
        expect(session.deliveryPaused, isTrue);
        lifecycle(AppLifecycleState.hidden);
        lifecycle(AppLifecycleState.inactive);
        expect(session.deliveryPaused, isTrue);
        lifecycle(AppLifecycleState.resumed);
      }
      await t.pumpAndSettle();
      expect(session.deliveryPaused, isFalse);
    }
  }, variant: TargetPlatformVariant.mobile());

  group('iOS app switcher', () {
    late List<bool> permissions;
    setUp(() {
      permissions = [];
      messenger.setMockMethodCallHandler(_privacy, (call) async {
        if (call.method == 'setSwitcherPreview') {
          permissions.add(call.arguments as bool);
        }
        return null;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(_privacy, null));
    });

    void ios(String name, WidgetTesterCallback test) => testWidgets(
      name,
      test,
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );

    ios('A password-free draft stays visible while delivery pauses', (t) async {
      device.password = null;
      store.writeDraft(
        DateTime.now(),
        const DaySnapshot(entry: (mood: null, note: _draft)),
      );
      await t.open(store);
      final session = await t.deliverySession();
      final lifecycle = t.binding.handleAppLifecycleStateChanged;
      lifecycle(AppLifecycleState.inactive);
      await t.pump();
      expect(find.text(_draft), findsOneWidget);
      expect(find.byType(JournalLoading), findsNothing);
      expect(permissions.last, isTrue);
      expect(session.deliveryPaused, isTrue);
      lifecycle(AppLifecycleState.hidden);
      lifecycle(AppLifecycleState.paused);
      await t.pump(const Duration(minutes: 2));
      expect(find.text(_draft), findsOneWidget);
      lifecycle(AppLifecycleState.hidden);
      lifecycle(AppLifecycleState.inactive);
      lifecycle(AppLifecycleState.resumed);
      await t.pumpAndSettle();
      expect(find.text(_draft), findsOneWidget);
      expect(session.deliveryPaused, isFalse);
      expect(device.calls, isNot(contains('lock')));
    });

    ios('The open note remains readable on a quick second switch', (t) async {
      device.password = null;
      await t.open(store);
      await t.tapKey('tab-2');
      await t.tapKey('notes-tab-all');
      await t.tapKey('note-create');
      await t.enterText(_key('note-body'), _draft);
      await t.tapKey('note-mode-read');
      final lifecycle = t.binding.handleAppLifecycleStateChanged;
      for (var i = 0; i < 2; i++) {
        lifecycle(AppLifecycleState.inactive);
        await t.pump();
        expect(find.text(_draft), findsOneWidget);
        expect(find.byType(JournalLoading), findsNothing);
        lifecycle(AppLifecycleState.hidden);
        lifecycle(AppLifecycleState.paused);
        lifecycle(AppLifecycleState.hidden);
        lifecycle(AppLifecycleState.inactive);
        lifecycle(AppLifecycleState.resumed);
        await t.pump();
      }
      await t.pumpAndSettle();
      expect(find.text(_draft), findsOneWidget);
    });

    ios('A revealed backup password never enters the preview', (t) async {
      device.password = null;
      const backup = MethodChannel('app.denoti.journal/backup');
      messenger.setMockMethodCallHandler(backup, (_) async => null);
      addTearDown(() => messenger.setMockMethodCallHandler(backup, null));
      await t.open(store);
      await t.tapKey('tab-4');
      await t.tapKey('settings-storage');
      expect(permissions.last, isTrue);
      await t.tapKey('storage-backup');
      await t.password('backup-password', _original);
      await t.tap(find.byTooltip(_s.protectShow).first);
      await t.pumpAndSettle();
      final field = _input('backup-password');
      expect(t.widget<EditableText>(field).obscureText, isFalse);
      expect(permissions.last, isFalse);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await t.pump();
      expect(field, findsNothing);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await t.pumpAndSettle();
      expect(t.widget<EditableText>(field).obscureText, isTrue);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(permissions.last, isTrue);
    });

    for (final seconds in [0, 60, 300]) {
      ios('A $seconds-second lock delay never exposes the snapshot', (t) async {
        device.delay = seconds;
        store.save(DateTime.now(), (mood: 3, note: _draft));
        await t.open(store);
        await t.unlock();
        expect(find.text(_draft), findsOneWidget);
        t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
        await t.pump();
        expect(find.text(_draft), findsNothing);
        expect(find.byType(JournalLoading), findsOneWidget);
        expect(permissions, isNotEmpty);
        expect(permissions, isNot(contains(true)));
        await t.background(seconds: 30);
        expect(find.text(_draft), seconds == 0 ? findsNothing : findsOneWidget);
      });
    }

    ios('Switching protection on and off changes the next snapshot', (t) async {
      device.password = null;
      await t.open(store);
      await t.protection();
      expect(permissions.last, isTrue);
      await t.tapKey('protection-create');
      expect(permissions.last, isFalse);
      await t.password('new', _original);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await t.pump();
      expect(_input('new'), findsNothing);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await t.pumpAndSettle();
      await t.savePassword(_original);
      expect(permissions.last, isFalse);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      await t.tapKey('protection-disable');
      await t.password('current', _original);
      await t.tapKey('protection-confirm');
      expect(permissions.last, isTrue);
    });

    ios('Unknown or missing vault status keeps the cover', (t) async {
      store.setProtectionRequired(true);
      device
        ..password = null
        ..unreadable = true;
      final release = delayReply('status');
      await t.open(store);
      expect(permissions, isNot(contains(true)));
      release();
      await t.pumpAndSettle();
      expect(find.text(_s.protectError), findsOneWidget);
      device.unreadable = false;
      await t.tap(find.text(_s.retry));
      await t.pumpAndSettle();
      expect(find.text(_s.protectRecover), findsWidgets);
      expect(permissions, isNotEmpty);
      expect(permissions, isNot(contains(true)));
    });
  });

  group('macOS window privacy', () {
    late Map<String, Object?> window;
    setUp(() {
      window = {};
      messenger.setMockMethodCallHandler(_privacy, (call) async {
        window[call.method] = call.arguments;
        return null;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(_privacy, null));
    });

    void macTest(String name, WidgetTesterCallback test) => testWidgets(
      name,
      test,
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );

    Future<void> native(String event, [int? sequence]) =>
        messenger.handlePlatformMessage(
          _privacy.name,
          _privacy.codec.encodeMethodCall(MethodCall(event, sequence)),
          null,
        );

    macTest('An unlocked Mac keeps delivery running while inactive or hidden', (
      t,
    ) async {
      device.password = null;
      await t.open(store);
      final session = await t.deliverySession();
      final lifecycle = t.binding.handleAppLifecycleStateChanged;
      expect(session.deliveryPaused, isFalse);
      lifecycle(AppLifecycleState.inactive);
      await native('inactive', 1);
      expect(session.deliveryPaused, isFalse);
      lifecycle(AppLifecycleState.hidden);
      expect(session.deliveryPaused, isFalse);
      await withSyncEditor(store, () async {
        expect(session.deliveryPaused, isTrue);
        lifecycle(AppLifecycleState.inactive);
        expect(session.deliveryPaused, isTrue);
      });
      expect(session.deliveryPaused, isFalse);
      lifecycle(AppLifecycleState.hidden);
      lifecycle(AppLifecycleState.paused);
      expect(session.deliveryPaused, isTrue);
      lifecycle(AppLifecycleState.hidden);
      lifecycle(AppLifecycleState.inactive);
      await native('resumed', 2);
      lifecycle(AppLifecycleState.resumed);
      await t.pumpAndSettle();
      expect(session.deliveryPaused, isFalse);
    });

    macTest('A Mac privacy lock pauses delivery before the next frame', (
      t,
    ) async {
      device.delay = 60;
      await t.open(store);
      await t.unlock();
      final session = await t.deliverySession();
      await native('inactive', 1);
      expect(session.deliveryPaused, isFalse);
      await native('close');
      expect(session.deliveryPaused, isTrue);
      await native('resumed', 2);
      await t.pumpAndSettle();
      expect(session.deliveryPaused, isTrue);
      await t.unlock();
      expect(session.deliveryPaused, isFalse);
    });

    macTest('An inactive window waits for status before revealing the day', (
      t,
    ) async {
      device.password = null;
      final release = delayReply('status');
      await t.pumpWidget(Denoti(store: store, protectionChannel: _channel));
      await native('inactive', 7);
      await t.pump();
      expect(window['inactiveDelay'], 0);
      expect(_key('day-note'), findsNothing);
      release();
      await t.pumpAndSettle();
      expect(window['inactiveDelay'], -1);
      expect(window['ready'], 7);
      expect(_key('day-note'), findsOneWidget);
      await native('resumed', 8);
      await t.pumpAndSettle();
      expect(window['ready'], 8);
    });

    macTest('An unprotected draft stays visible after losing focus', (t) async {
      device.password = null;
      await t.open(store);
      await t.enterText(_key('day-note'), _draft);
      await t.pumpAndSettle();
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await t.pump();
      expect(find.semantics.byValue(_draft), findsOneWidget);
      await native('inactive', 1);
      await t.pump(const Duration(minutes: 6));
      expect(find.text(_draft), findsOneWidget);
      expect(find.semantics.byValue(_draft), findsOneWidget);
      await native('resumed', 2);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await t.pumpAndSettle();
      expect(find.text(_draft), findsOneWidget);
      expect(device.calls, isNot(contains('lock')));
    });

    macTest('Disabling protection takes effect without relaunching', (t) async {
      await t.open(store);
      await t.unlock();
      await t.protection();
      await t.tapKey('protection-disable');
      await t.password('current', _original);
      await t.tapKey('protection-confirm');
      expect(store.requiresProtection, isFalse);
      expect(window['inactiveDelay'], -1);
      await native('inactive');
      await t.pump();
      expect(_key('protection-create'), findsOneWidget);
      expect(device.calls, isNot(contains('lock')));
      await native('resumed');
      await t.pumpAndSettle();
    });

    macTest('Immediate lock needs no hidden or paused event', (t) async {
      await t.open(store);
      await t.unlock();
      final session = await t.deliverySession();
      expect(session.deliveryPaused, isFalse);
      await native('inactive');
      expect(session.deliveryPaused, isTrue);
      await t.pump();
      expect(_key('day-note'), findsNothing);
      expect(device.calls, contains('lock'));
      await native('resumed');
      await t.pumpAndSettle();
      expect(_key('protection-password'), findsOneWidget);
    });

    for (final seconds in [60, 300]) {
      macTest('Lock after $seconds seconds from the first loss of focus', (
        t,
      ) async {
        device.delay = seconds;
        await t.open(store);
        expect(window['inactiveDelay'], 0);
        await t.unlock();
        expect(window['inactiveDelay'], seconds);
        final session = await t.deliverySession();
        final lifecycle = t.binding.handleAppLifecycleStateChanged;
        lifecycle(AppLifecycleState.inactive);
        await t.pump(Duration(seconds: seconds - 1));
        expect(_key('day-note'), findsOneWidget);
        await native('inactive', 1);
        await t.pump();
        expect(_key('day-note'), findsOneWidget);
        expect(device.calls, isNot(contains('lock')));
        expect(session.deliveryPaused, isFalse);
        if (seconds == 300) {
          lifecycle(AppLifecycleState.hidden);
          lifecycle(AppLifecycleState.paused);
        }
        await t.pump(const Duration(seconds: 1));
        expect(device.calls.where((call) => call == 'lock'), hasLength(1));
        expect(session.deliveryPaused, isTrue);
        expect(window['inactiveDelay'], 0);
        if (seconds == 300) {
          lifecycle(AppLifecycleState.hidden);
          lifecycle(AppLifecycleState.inactive);
        } else {
          expect(_key('day-note'), findsNothing);
        }
        lifecycle(AppLifecycleState.resumed);
        await native('resumed', 2);
        await t.pumpAndSettle();
        expect(window['ready'], 2);
        expect(_key('day-note'), findsNothing);
        expect(_key('protection-password'), findsOneWidget);
      });
    }

    macTest('An early return cancels the timer, closing bypasses it', (
      t,
    ) async {
      device.delay = 60;
      await t.open(store);
      await t.unlock();
      await native('inactive', 1);
      await t.pump(const Duration(seconds: 59));
      expect(_key('day-note'), findsOneWidget);
      await native('resumed', 2);
      await t.pump(const Duration(minutes: 1));
      expect(_key('day-note'), findsOneWidget);
      expect(device.calls, isNot(contains('lock')));
      await native('inactive', 3);
      await native('close');
      await t.pump();
      expect(device.calls, contains('lock'));
      expect(_key('day-note'), findsNothing);
      await native('resumed', 5);
      await t.pumpAndSettle();
      expect(_key('protection-password'), findsOneWidget);
    });

    for (final close in [false, true]) {
      macTest(
        close
            ? 'Closing discards a late Touch ID response'
            : 'A Touch ID prompt can temporarily deactivate the app',
        (t) async {
          device
            ..kind = 'touch'
            ..biometric = true;
          final release = delayReply('biometric');
          await t.open(store);
          await t.tap(_key('protection-bio-login'));
          await t.pump();
          final lifecycle = t.binding.handleAppLifecycleStateChanged;
          await native('inactive');
          lifecycle(AppLifecycleState.inactive);
          await t.pump();
          expect(device.calls, isNot(contains('lock')));
          if (close) await native('close');
          await native('resumed');
          lifecycle(AppLifecycleState.resumed);
          release();
          await t.pumpAndSettle();
          expect(device.calls, contains('biometric'));
          expect(_key('day-note'), close ? findsNothing : findsOneWidget);
          expect(
            _key('protection-password'),
            close ? findsOneWidget : findsNothing,
          );
        },
      );
    }
  });

  for (final (size, side, keyboard) in [
    (const Size(667, 375), 0.0, 260.0),
    (const Size(844, 390), 47.0, 230.0),
  ]) {
    testWidgets('A focused password stays usable when rotating to $size', (
      t,
    ) async {
      await t.open(store, size: Size(size.height, size.width));
      await t.password('password', _original);
      t.view.viewInsets = const FakeViewPadding(bottom: 300);
      await t.pumpAndSettle();
      t.view.physicalSize = size;
      t.view.padding = FakeViewPadding(left: side, right: side);
      t.view.viewPadding = FakeViewPadding(
        left: side,
        right: side,
        bottom: side == 0 ? 0 : 21,
      );
      t.view.viewInsets = FakeViewPadding(bottom: keyboard);
      await t.pumpAndSettle();
      final field = _input('password');
      final editor = t.widget<EditableText>(field);
      expect(editor.focusNode.hasFocus, isTrue);
      expect(editor.obscureText, isTrue);
      final box = t.getRect(field);
      expect(box.left, greaterThanOrEqualTo(side));
      expect(box.right, lessThanOrEqualTo(size.width - side));
      expect(box.top, greaterThanOrEqualTo(0));
      expect(box.bottom, lessThanOrEqualTo(size.height - keyboard));
      await t.testTextInput.receiveAction(TextInputAction.done);
      t.view.resetViewInsets();
      t.view.padding = t.view.viewPadding;
      await t.pumpAndSettle();
      expect(_key('day-note'), findsOneWidget);
      expect(t.takeException(), isNull);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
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
