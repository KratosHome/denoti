import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/day_page.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/main.dart';
import 'package:denoti/ui/voice_note.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _key(String key) => find.byKey(ValueKey(key));

extension on WidgetTester {
  Future<Finder> reveal(String key) async {
    final control = _key(key);
    expect(control, findsOneWidget, reason: key);
    if (control.hitTestable().evaluate().isEmpty) {
      await Scrollable.ensureVisible(element(control), alignment: .5);
      await pumpAndSettle();
    }
    expect(control.hitTestable(), findsOneWidget, reason: key);
    return control;
  }

  Future<void> choose(String key) async {
    await tap(await reveal(key));
    if (key == 'voice-start' || key == 'voice-redo' || key == 'voice-play') {
      await pump();
      await pump(const Duration(milliseconds: 300));
    } else {
      await pumpAndSettle();
    }
  }

  String get note => widget<EditableText>(
    find.descendant(of: _key('day-note'), matching: find.byType(EditableText)),
  ).controller.text;

  Future<void> record() async {
    await choose('day-voice');
    await choose('voice-start');
    await choose('voice-pause');
    await choose('voice-attach');
  }

  Future<void> draw() async {
    await choose('day-ink');
    final canvas = await reveal('ink-canvas');
    await drag(canvas, const Offset(74, -35));
    await pumpAndSettle();
    await choose('ink-attach');
  }
}

class _Voice {
  final bytes = Uint8List.fromList([
    0,
    0,
    0,
    24,
    102,
    116,
    121,
    112,
    77,
    52,
    65,
    32,
  ]);
  String state = 'idle';
  Uint8List? played;

  Future<Object?> handle(MethodCall call) async {
    switch (call.method) {
      case 'start':
        state = 'recording';
      case 'pause':
        state = 'paused';
      case 'play':
        played = (call.arguments as Map)['bytes'] as Uint8List?;
        state = 'playing';
      case 'status':
        return {
          'state': state,
          'positionMs': 1200,
          'durationMs': 3800,
          'level': .5,
        };
      case 'finish':
        state = 'idle';
        return {'bytes': bytes, 'durationMs': 3800};
      case 'cancel':
        state = 'idle';
      default:
        throw UnsupportedError(call.method);
    }
    return null;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory directory;
  late JournalStore store;
  late DateTime day;
  late _Voice voice;
  const text = 'Вечірня прогулянка';

  setUp(() {
    directory = Directory.systemTemp.createTempSync('denoti_day_media_');
    addTearDown(() => directory.deleteSync(recursive: true));
    store = JournalStore.open(directory)
      ..markStarted()
      ..setLanguage('uk');
    addTearDown(() => store.close());
    day = DateUtils.dateOnly(DateTime.now());
    voice = _Voice();
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(voiceChannel, voice.handle);
    addTearDown(() => messenger.setMockMethodCallHandler(voiceChannel, null));
  });

  Future<void> open(WidgetTester t, {Size size = const Size(402, 874)}) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = size;
    addTearDown(t.view.reset);
    await t.pumpWidget(Denoti(store: store));
    await t.pumpAndSettle();
  }

  Future<void> restart(WidgetTester t) async {
    await t.pumpWidget(const SizedBox.shrink());
    store.close();
    store = JournalStore.open(directory);
    await t.pumpWidget(Denoti(store: store));
    await t.pumpAndSettle();
  }

  testWidgets(
    'A tap before the next refresh preserves incoming media for each unedited kind',
    (t) async {
      await open(t, size: const Size(320, 568));
      final audio = DayAttachment.create(AttachmentKind.voice, voice.bytes);
      final ink = DayAttachment.create(
        AttachmentKind.ink,
        Uint8List.fromList([1, 2]),
      );
      void receive(List<DayAttachment> files) => store.saveDay(
        day,
        store.readBetween(day, day)[day] ?? (mood: null, note: ''),
        store.readAreasBetween(day, day)[day] ?? {},
        attachments: files,
      );

      // The sync transaction is complete, but the batched UI reload is pending.
      final walk = await t.reveal('area-sport-walk');
      receive([audio]);
      expect(_key('day-attachment-voice'), findsNothing);
      await t.tap(walk);
      await t.pumpAndSettle();
      expect(store.readAreasBetween(day, day)[day]!['sport']!.walk, isTrue);
      expect(store.readAttachments(day, day)[day], [audio]);
      expect(_key('day-attachment-voice'), findsOneWidget);

      final mood = await t.reveal('mood-4');
      receive([audio, ink]);
      await t.tap(mood);
      await t.pumpAndSettle();
      expect(store.readBetween(day, day)[day]?.mood, 4);
      expect(_key('day-attachment-ink'), findsOneWidget);

      final remove = await t.reveal('remove-ink');
      final replacement = DayAttachment.create(
        AttachmentKind.voice,
        Uint8List.fromList([9, 3, 1]),
      );
      receive([replacement, ink]);
      await t.tap(remove);
      await t.pumpAndSettle();
      await t.choose('media-remove-confirm');
      expect(store.readDraft(day), isNull);
      expect(store.readAttachments(day, day)[day], [replacement]);
      expect(_key('day-attachment-ink'), findsNothing);
      expect(_key('day-attachment-voice'), findsOneWidget);

      final walkAgain = await t.reveal('area-sport-walk');
      receive([]);
      await t.tap(walkAgain);
      await t.pumpAndSettle();
      expect(store.readAttachments(day, day), isEmpty);
      expect(store.readDraft(day), isNull);
      expect(_key('day-attachment-voice'), findsNothing);
      await restart(t);
      expect(store.readBetween(day, day)[day]?.mood, 4);
      expect(_key('day-attachment-voice'), findsNothing);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'Attaching a recording autosaves a voice-only day for replay after restart',
    (t) async {
      await open(t);
      final s = Strings.of(t.element(_key('day-voice')));
      await t.choose('day-voice');
      await t.choose('voice-start');
      expect(voice.state, 'recording');
      await t.choose('voice-attach');

      expect(_key('voice-timer'), findsNothing);
      expect(_key('day-attachment-voice'), findsOneWidget);
      expect(_key('save-day'), findsNothing);
      expect(_key('edit-day'), findsNothing);
      expect(find.text(s.voiceDraftSaved), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
      expect(store.readDraft(day), isNull);
      expect(store.readBetween(day, day)[day], (mood: null, note: ''));
      final audio = store.readAttachments(day, day)[day]!.single;
      expect(audio.kind, AttachmentKind.voice);
      expect(audio.durationMs, 3800);
      expect(store.attachmentBytes(audio), voice.bytes);
      await restart(t);
      expect(store.readDraft(day), isNull);
      expect(store.readBetween(day, day)[day], (mood: null, note: ''));
      final saved = store.readAttachments(day, day)[day]!.single;
      expect(saved.id, audio.id);
      expect(store.attachmentBytes(saved), voice.bytes);
      await t.choose('day-attachment-voice');
      await t.choose('voice-play');
      expect(voice.played, voice.bytes);
      await t.choose('voice-close');
    },
  );

  testWidgets(
    'An invalid area preserves the recording as a draft until corrected',
    (t) async {
      await open(t);
      final s = Strings.of(t.element(_key('day-voice')));
      final duration = find.descendant(
        of: _key('area-sport-duration'),
        matching: find.byType(EditableText),
      );
      await t.ensureVisible(duration);
      await t.enterText(duration, '1441');
      await t.pumpAndSettle();
      await t.record();
      final audio = store.readDraft(day)!.attachments.single;
      expect(find.text(s.dayInvalidFields), findsOneWidget);
      expect(_key('save-day'), findsNothing);
      expect(store.readBetween(day, day), isEmpty);
      expect(store.readAttachments(day, day), isEmpty);
      await restart(t);
      expect(store.readDraft(day)!.attachments.single.id, audio.id);
      expect(store.attachmentBytes(audio), voice.bytes);
      expect(store.readAttachments(day, day), isEmpty);
      expect(_key('day-attachment-voice'), findsOneWidget);

      await t.ensureVisible(duration);
      await t.enterText(duration, '35');
      await t.pumpAndSettle();
      expect(find.text(s.dayInvalidFields), findsNothing);
      expect(store.readDraft(day), isNull);
      expect(store.readAreasBetween(day, day)[day]!['sport']!.duration, 35);
      expect(store.readAttachments(day, day)[day]!.single.id, audio.id);
      expect(store.attachmentBytes(audio), voice.bytes);
    },
  );

  testWidgets(
    'Autosaved text, recording and ink survive restart and open in the archive',
    (t) async {
      await open(t);
      await t.enterText(await t.reveal('day-note'), text);
      await t.record();
      await t.draw();
      expect(store.readDraft(day), isNull);
      expect(store.readBetween(day, day)[day]?.note, text);
      final attachments = store.readAttachments(day, day)[day]!;
      expect(attachments, hasLength(2));
      final ink = attachments.singleWhere((a) => a.kind == AttachmentKind.ink);
      final drawing = store.attachmentBytes(ink);
      expect(drawing, isNotEmpty);

      await restart(t);
      expect(t.note, text);
      expect(_key('day-attachment-voice'), findsOneWidget);
      expect(_key('day-attachment-ink'), findsOneWidget);
      expect(store.readDraft(day), isNull);
      final saved = store.readAttachments(day, day)[day]!;
      expect(saved, unorderedEquals(attachments));
      final audio = saved.singleWhere((a) => a.kind == AttachmentKind.voice);
      expect(audio.durationMs, 3800);
      expect(store.attachmentBytes(audio), voice.bytes);
      expect(
        store.attachmentBytes(
          saved.singleWhere((a) => a.kind == AttachmentKind.ink),
        ),
        drawing,
      );

      await t.choose('tab-3');
      await t.choose('stats-calendar');
      await t.choose('calendar-details');
      expect(find.text(text), findsWidgets);
      await t.choose('archive-attachment-voice');
      expect(_key('voice-redo'), findsNothing);
      expect(_key('voice-attach'), findsNothing);
      await t.choose('voice-play');
      expect(voice.played, voice.bytes);
      await t.choose('voice-close');
      await t.choose('archive-attachment-ink');
      expect(_key('ink-canvas'), findsOneWidget);
      expect(_key('ink-attach'), findsNothing);
      expect(_key('ink-pen'), findsNothing);
      await t.choose('ink-close');
      expect(store.readDraft(day), isNull);
    },
  );

  testWidgets('Rotating the journal does not drop an open recording', (
    t,
  ) async {
    await open(t);
    await t.choose('day-voice');
    await t.choose('voice-start');
    await t.choose('voice-pause');
    t.view.physicalSize = const Size(874, 402);
    await t.pumpAndSettle();
    await t.choose('voice-attach');
    expect(store.readDraft(day), isNull);
    final audio = store.readAttachments(day, day)[day]!.single;
    expect(audio.kind, AttachmentKind.voice);
    expect(store.attachmentBytes(audio), voice.bytes);
  });

  testWidgets('An open sketch crossing midnight stays on the original day', (
    t,
  ) async {
    final first = DateTime(day.year, day.month, day.day - 5);
    final tomorrow = DateTime(day.year, day.month, day.day + 1);
    store.writeDraft(first, const DaySnapshot(entry: (mood: 4, note: text)));
    final clock = ValueNotifier(day);
    addTearDown(clock.dispose);
    await t.pumpWidget(
      MaterialApp(
        supportedLocales: Strings.supportedLocales,
        localizationsDelegates: Strings.localizationsDelegates,
        home: Scaffold(
          body: ValueListenableBuilder(
            valueListenable: clock,
            builder: (_, now, _) => DayPage(
              store: store,
              today: now,
              selected: now == day ? first : now,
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
    await t.choose('day-ink');
    await t.drag(await t.reveal('ink-canvas'), const Offset(40, -20));
    clock.value = tomorrow;
    await t.pumpAndSettle();
    await t.choose('ink-attach');
    expect(store.readDraft(first)?.entry.note, text);
    expect(store.readDraft(first)?.attachments.single.kind, AttachmentKind.ink);
    expect(store.readDraft(tomorrow), isNull);
    expect(store.readBetween(first, tomorrow), isEmpty);
    expect(store.readAttachments(first, tomorrow), isEmpty);
    expect(
      store.olderJournalDraftDates(
        DateTime(first.year, first.month, first.day + 1),
      ),
      [first],
    );
  });

  testWidgets('Cancelling a first recording keeps the autosaved text', (
    t,
  ) async {
    await open(t);
    await t.enterText(await t.reveal('day-note'), text);
    await t.choose('day-voice');
    await t.choose('voice-start');
    await t.choose('voice-close');
    await t.choose('voice-discard');
    expect(voice.state, 'idle');
    expect(t.note, text);
    expect(store.readDraft(day), isNull);
    expect(store.readBetween(day, day)[day]?.note, text);
    expect(store.readAttachments(day, day), isEmpty);
    await restart(t);
    expect(t.note, text);
    expect(_key('day-attachment-voice'), findsNothing);
    expect(store.readBetween(day, day)[day]?.note, text);
  });

  testWidgets(
    'Cancelling a retake and discarding an invalid draft keep the saved audio',
    (t) async {
      await open(t);
      await t.enterText(await t.reveal('day-note'), text);
      await t.record();
      final original = store.readAttachments(day, day)[day]!.single;
      await t.choose('day-attachment-voice');
      await t.choose('voice-redo');
      await t.choose('voice-close');
      await t.choose('voice-discard');
      expect(voice.state, 'idle');
      expect(t.note, text);
      expect(store.readDraft(day), isNull);
      expect(store.readAttachments(day, day)[day], [original]);

      await t.enterText(await t.reveal('area-sport-duration'), '1441');
      await t.pumpAndSettle();
      await t.choose('remove-voice');
      await t.choose('media-remove-confirm');
      expect(_key('day-attachment-voice'), findsNothing);
      expect(store.readDraft(day)!.attachments, isEmpty);
      expect(store.readAttachments(day, day)[day], [original]);
      expect(store.attachmentBytes(original), voice.bytes);
      await t.choose('day-actions');
      await t.choose('discard-draft');
      await t.choose('confirm-discard-draft');
      expect(_key('day-attachment-voice'), findsOneWidget);
      expect(t.note, text);
      expect(store.readDraft(day), isNull);
      expect(store.readAttachments(day, day)[day], [original]);
    },
  );

  testWidgets('A drawing alone creates a calendar day and stays on its date', (
    t,
  ) async {
    await open(t);
    await t.draw();
    expect(store.readDraft(day), isNull);
    expect(
      store.readAttachments(day, day)[day]!.single.kind,
      AttachmentKind.ink,
    );
    await t.choose('day-1');
    expect(_key('day-attachment-ink'), findsNothing);
    await t.choose('tab-3');
    await t.choose('stats-calendar');
    final iso = day.toIso8601String().substring(0, 10);
    await t.choose('calendar-day-$iso');
    expect(_key('calendar-mark-$iso'), findsOneWidget);
    await t.choose('calendar-details');
    expect(_key('archive-attachment-ink'), findsOneWidget);
    expect(_key('archive-attachment-voice'), findsNothing);
  });

  testWidgets('Removing the last attachment needs no second confirmation', (
    t,
  ) async {
    await open(t);
    await t.record();
    final original = store.readAttachments(day, day)[day]!.single;
    await t.choose('remove-voice');
    expect(store.attachmentBytes(original), voice.bytes);
    await t.choose('media-remove-confirm');
    expect(_key('confirm-delete-day'), findsNothing);
    expect(_key('day-attachment-voice'), findsNothing);
    expect(store.readBetween(day, day), isEmpty);
    expect(store.readAttachments(day, day), isEmpty);
    expect(store.readDraft(day), isNull);
    expect(() => store.attachmentBytes(original), throwsStateError);
    await restart(t);
    expect(store.readBetween(day, day), isEmpty);
    expect(store.readAttachments(day, day), isEmpty);
  });
}
