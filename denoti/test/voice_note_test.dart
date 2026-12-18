import 'dart:async';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/ui/protection.dart';
import 'package:denoti/ui/voice_note.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _key(String id) => find.byKey(ValueKey('voice-$id'));

class _Microphone {
  final calls = <MethodCall>[];
  final clip = Uint8List.fromList([8, 12, 19]);
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  String state = 'idle';
  String? failure;
  int duration = 0;
  Completer<void>? pendingPlay;
  Completer<void>? pendingStatus, pendingFinish;

  _Microphone() {
    messenger.setMockMethodCallHandler(voiceChannel, (call) async {
      calls.add(call);
      if (call.method == 'status') {
        if (pendingStatus case final pending?) await pending.future;
        return {
          'state': state,
          'positionMs': state.startsWith('play') ? 700 : duration,
          'durationMs': duration,
          'level': 0.6,
        };
      }
      if (failure != null) throw PlatformException(code: failure!);
      switch (call.method) {
        case 'start':
        case 'resume':
          state = 'recording';
          duration += 18000;
        case 'pause':
        case 'stopPlayback':
          state = 'paused';
        case 'play':
          if (pendingPlay case final pending?) await pending.future;
          state = 'playing';
        case 'pausePlayback':
          state = 'playbackPaused';
        case 'finish':
          state = 'paused';
          if (pendingFinish case final pending?) await pending.future;
          return {'bytes': clip, 'durationMs': duration};
        case 'cancel':
          state = 'idle';
          duration = 0;
        default:
          throw UnsupportedError(call.method);
      }
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(voiceChannel, null));
  }

  Future<void> send(String name, [String? code]) async {
    final data = voiceChannel.codec.encodeMethodCall(
      MethodCall(name, code == null ? null : {'code': code}),
    );
    await messenger.handlePlatformMessage(voiceChannel.name, data, (_) {});
  }
}

extension on WidgetTester {
  Future<void> voiceTap(String id) async {
    final button = _key(id);
    expect(button, findsOneWidget);
    await ensureVisible(button);
    await pumpAndSettle();
    await tap(button);
    await pumpAndSettle();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _Microphone mic;
  VoiceClip? result;

  ProtectionController access() {
    final store = JournalStore.memory();
    addTearDown(store.close);
    final controller =
        ProtectionController(
            store,
            const OptionalMethodChannel('test/voice-access'),
          )
          ..loading = false
          ..locked = false;
    addTearDown(controller.dispose);
    return controller;
  }

  Future<void> open(
    WidgetTester t, {
    bool readOnly = false,
    bool existing = false,
    ProtectionController? protection,
    String language = 'uk',
    Size size = const Size(402, 874),
  }) async {
    result = null;
    mic = _Microphone();
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = size;
    addTearDown(t.view.reset);
    final app = MaterialApp(
      localizationsDelegates: Strings.localizationsDelegates,
      supportedLocales: Strings.supportedLocales,
      locale: Locale(language),
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              result = await showVoiceNote(
                context,
                DateTime(2026, 12, 15),
                initial: existing ? mic.clip : null,
                durationMs: existing ? 38000 : 0,
                readOnly: readOnly,
              );
            },
            child: const Text('open'),
          ),
        ),
      ),
    );
    await t.pumpWidget(
      protection == null
          ? app
          : ProtectionScope(notifier: protection, child: app),
    );
    await t.pumpAndSettle();
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    expect(mic.calls, isEmpty);
    expect(_key('timer'), findsOneWidget);
  }

  testWidgets('Recording, replay and resume keep the same take until attach', (
    t,
  ) async {
    await open(t);
    await t.voiceTap('start');
    expect(find.text('00:18'), findsOneWidget);
    await t.voiceTap('pause');
    await t.voiceTap('play');
    expect(mic.calls.firstWhere((c) => c.method == 'play').arguments, {
      'positionMs': 0,
    });
    await t.voiceTap('pause-play');
    await t.voiceTap('play');
    expect(mic.calls.lastWhere((c) => c.method == 'play').arguments, {
      'positionMs': 700,
    });
    await t.voiceTap('resume');
    expect(mic.state, 'recording');
    await t.voiceTap('attach');
    expect(result?.bytes, mic.clip);
    expect(result?.durationMs, 36000);
    expect(mic.calls.last.method, 'cancel');
    expect(_key('timer'), findsNothing);
  });

  testWidgets(
    'Landscape keeps progress, failure and retry visible above the keyboard',
    (t) async {
      await open(t, size: const Size(780, 360));
      final s = Strings.of(t.element(_key('timer')));
      await t.voiceTap('start');
      t.view.viewInsets = const FakeViewPadding(bottom: 100);
      await t.pumpAndSettle();
      final attach = _key('attach');
      expect(attach.hitTestable(), findsOneWidget);
      expect(t.getRect(attach).bottom, lessThanOrEqualTo(260));
      final pending = mic.pendingFinish = Completer<void>();
      await t.tap(attach);
      await t.pump();
      expect(_key('attaching'), findsOneWidget);
      expect(find.text(s.notesSaving), findsOneWidget);
      expect(t.widget<FilledButton>(attach).onPressed, isNull);
      await t.tap(attach);
      await t.pump();
      expect(mic.calls.where((c) => c.method == 'finish'), hasLength(1));

      pending.completeError(PlatformException(code: 'noSpace'));
      await t.pumpAndSettle();
      expect(_key('attaching'), findsNothing);
      expect(find.text(s.mediaNoSpace).hitTestable(), findsOneWidget);
      expect(attach.hitTestable(), findsOneWidget);
      expect(t.getRect(attach).bottom, lessThanOrEqualTo(260));
      expect(mic.calls.any((c) => c.method == 'cancel'), isFalse);
      expect(result, isNull);
      mic.pendingFinish = null;
      await t.voiceTap('attach');
      expect(result?.bytes, mic.clip);
      expect(result?.durationMs, 18000);
      expect(mic.calls.last.method, 'cancel');
    },
  );

  testWidgets('A stalled status cannot block attaching the recording', (
    t,
  ) async {
    await open(t);
    final pending = mic.pendingStatus = Completer<void>();
    await t.tap(_key('start'));
    await t.pump();
    await t.pump(const Duration(seconds: 4));
    await t.pumpAndSettle();
    expect(_key('error'), findsOneWidget);
    expect(t.widget<FilledButton>(_key('attach')).onPressed, isNotNull);
    await t.voiceTap('attach');
    pending.complete();
    await t.pumpAndSettle();
    expect(result?.bytes, mic.clip);
    expect(_key('timer'), findsNothing);
  });

  testWidgets('A late finish result never replaces a retried recording', (
    t,
  ) async {
    await open(t);
    await t.voiceTap('start');
    final pending = mic.pendingFinish = Completer<void>();
    await t.tap(_key('attach'));
    await t.pump();
    await t.pump(const Duration(seconds: 61));
    await t.pumpAndSettle();
    expect(_key('error'), findsOneWidget);
    expect(_key('resume'), findsOneWidget);
    expect(mic.calls.any((c) => c.method == 'cancel'), isFalse);
    pending.complete();
    await t.pumpAndSettle();
    expect(result, isNull);
    mic.pendingFinish = null;
    await t.voiceTap('resume');
    await t.voiceTap('attach');
    expect(result?.bytes, mic.clip);
    expect(result?.durationMs, 36000);
  });

  testWidgets(
    'Read-only archive plays existing bytes without microphone access',
    (t) async {
      await open(t, readOnly: true, existing: true);
      expect(_key('redo'), findsNothing);
      expect(_key('attach'), findsNothing);
      expect(find.text('00:38'), findsOneWidget);
      await t.voiceTap('play');
      expect(mic.calls.first.arguments['bytes'], mic.clip);
      mic.state = 'idle';
      await mic.send('playbackEnded');
      await t.pumpAndSettle();
      expect(_key('play'), findsOneWidget);
      await t.voiceTap('close');
      expect(result, isNull);
      expect(mic.calls.any((c) => c.method == 'start'), isFalse);
      expect(mic.calls.last.method, 'cancel');
    },
  );

  testWidgets(
    'Concealing an archive pauses audio immediately and never auto-resumes',
    (t) async {
      final controller = access();
      await open(t, protection: controller, readOnly: true, existing: true);
      await t.voiceTap('play');
      expect(mic.state, 'playing');
      controller.didChangeAppLifecycleState(AppLifecycleState.hidden);
      expect(mic.state, 'playbackPaused');
      await t.pumpAndSettle();
      final count = mic.calls.length;
      await t.pump(const Duration(seconds: 1));
      expect(mic.calls, hasLength(count));
      await t.voiceTap('play');
      expect(mic.calls, hasLength(count));
      controller.didChangeAppLifecycleState(AppLifecycleState.resumed);
      await t.pumpAndSettle();
      expect(mic.state, 'playbackPaused');
      expect(mic.calls.where((c) => c.method == 'play'), hasLength(1));
      await t.voiceTap('play');
      expect(mic.state, 'playing');
      expect(
        mic.calls.lastWhere((c) => c.method == 'play').arguments['positionMs'],
        700,
      );
      await t.voiceTap('close');
    },
  );

  testWidgets('An in-flight play cannot resume after the app was hidden', (
    t,
  ) async {
    final controller = access();
    await open(t, protection: controller, existing: true, readOnly: true);
    mic.pendingPlay = Completer<void>();
    await t.voiceTap('play');
    expect(mic.calls.single.method, 'play');
    controller.didChangeAppLifecycleState(AppLifecycleState.inactive);
    controller.didChangeAppLifecycleState(AppLifecycleState.resumed);
    mic.pendingPlay!.complete();
    await t.pumpAndSettle();
    expect(mic.state, 'playbackPaused');
    expect(mic.calls.last.method, 'pausePlayback');
    expect(_key('play'), findsOneWidget);
    await t.voiceTap('close');
  });

  testWidgets('Locking a recording preview keeps its unfinished take', (
    t,
  ) async {
    final controller = access()..enabled = true;
    await open(t, protection: controller);
    await t.voiceTap('start');
    await t.voiceTap('pause');
    await t.voiceTap('play');
    controller.lock();
    await t.pumpAndSettle();
    expect(mic.state, 'playbackPaused');
    expect(mic.calls.any((c) => c.method == 'cancel'), isFalse);
    expect(_key('attach'), findsOneWidget);
    await t.voiceTap('close');
    await t.voiceTap('discard');
  });

  testWidgets(
    'Back pauses recording. Discard releases only the temporary clip',
    (t) async {
      await open(t, existing: true);
      await t.voiceTap('redo');
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(mic.state, 'paused');
      expect(_key('discard'), findsOneWidget);
      await t.voiceTap('discard');
      expect(mic.calls.last.method, 'cancel');
      expect(result, isNull);
      expect(_key('timer'), findsNothing);
    },
  );

  testWidgets(
    'Space and permission failures can be retried without replacing saved audio',
    (t) async {
      await open(t, existing: true);
      final s = Strings.of(t.element(_key('timer')));
      for (final (code, message) in [
        ('denied', s.voicePermission),
        ('noSpace', s.mediaNoSpace),
      ]) {
        mic.failure = code;
        await t.voiceTap('redo');
        expect(find.text(message), findsOneWidget);
        expect(find.text('00:38'), findsOneWidget);
        expect(result, isNull);
      }
      mic.failure = null;
      await t.voiceTap('redo');
      await t.voiceTap('pause');
      mic.failure = 'tooShort';
      await t.voiceTap('attach');
      expect(find.text(s.voiceTooShort), findsOneWidget);
      mic.failure = null;
      await t.voiceTap('resume');
      await t.voiceTap('attach');
      expect(result?.bytes, mic.clip);
    },
  );

  testWidgets('Interruption and automatic time limit never restart capture', (
    t,
  ) async {
    await open(t);
    final s = Strings.of(t.element(_key('timer')));
    await t.voiceTap('start');
    mic.state = 'paused';
    await mic.send('interrupted');
    await t.pumpAndSettle();
    expect(find.text(s.voiceInterrupted), findsOneWidget);
    expect(mic.calls.any((c) => c.method == 'resume'), isFalse);
    await t.voiceTap('resume');
    mic.state = 'paused';
    mic.duration = 600000;
    await mic.send('error', 'limit');
    await t.pumpAndSettle();
    expect(find.text('10:00'), findsOneWidget);
    expect(find.text(s.voiceLimit), findsOneWidget);
    expect(_key('resume'), findsNothing);
    await t.voiceTap('attach');
    expect(result?.durationMs, 600000);
  });

  testWidgets(
    'Narrow display handles reruns, cancellations and long translated labels',
    (t) async {
      t.platformDispatcher.textScaleFactorTestValue = 1.35;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await open(t, language: 'de', size: const Size(320, 568));
      await t.voiceTap('start');
      await t.voiceTap('pause');
      await t.voiceTap('redo');
      await t.voiceTap('discard');
      expect(mic.calls.where((c) => c.method == 'start'), hasLength(2));
      await t.voiceTap('close');
      await t.voiceTap('discard');
      expect(result, isNull);
      expect(t.takeException(), isNull);
    },
  );
}
