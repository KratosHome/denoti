import 'package:denoti/l10n/generated/strings.dart';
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

  _Microphone() {
    messenger.setMockMethodCallHandler(voiceChannel, (call) async {
      calls.add(call);
      if (call.method == 'status') {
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
          state = 'playing';
        case 'pausePlayback':
          state = 'playbackPaused';
        case 'finish':
          state = 'idle';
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

  Future<void> open(
    WidgetTester t, {
    bool readOnly = false,
    bool existing = false,
    String language = 'uk',
    Size size = const Size(402, 874),
  }) async {
    result = null;
    mic = _Microphone();
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = size;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MaterialApp(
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
      ),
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
