import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:denoti/build_info.dart';
import 'package:denoti/data/journal_store.dart';
import 'package:denoti/health/health_access.dart';
import 'package:denoti/health/workout_journal.dart';
import 'package:denoti/sync/auth_client.dart';
import 'package:denoti/sync/change.dart';
import 'package:denoti/sync/journal_record.dart';
import 'package:denoti/sync/sync_analytics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final day = DateTime(2026, 12, 29);
  final start = DateTime(2026, 12, 29, 9, 30).millisecondsSinceEpoch;
  const accepted = 'b1f037da-4a86-4a51-b63a-0484699d0378';
  const skipped = 'c1179661-e631-4364-8b96-f5f935be7f97';
  const source = 'invalid.example.private-watch';
  const sourceName = 'Synthetic HealthKit device';
  const manual = AreaEntry(
    scale: AreaScale.faces,
    note: 'Manual exercise',
    rating: 3,
    duration: 17,
  );
  const draft = DaySnapshot(
    entry: (mood: 4, note: 'Draft only'),
    areas: {
      'sport': AreaEntry(scale: AreaScale.faces, duration: 31, walk: true),
    },
  );
  const entry = (mood: 2, note: 'Saved note');
  final profile = SyncChange.uuid();

  setUp(() {
    final saved = <(String, String), Map<String, String>>{};
    messenger.setMockMethodCallHandler(HealthAccess.channel, (call) async {
      final args = call.arguments as Map;
      if (call.method == 'readSamples') {
        expect(args['ids'], [accepted]);
        return [
          {
            'uuid': accepted,
            'source': source,
            'sourceName': sourceName,
            'startMs': start,
            'endMs': start + 45 * 60000,
            'activeMs': 43 * 60000,
            'kind': 'walking',
            'distanceMeters': 3812.75,
          },
        ];
      }
      final key = (args['scope'] as String, args['day'] as String);
      switch (call.method) {
        case 'writeWorkoutChoices':
          saved[key] = Map<String, String>.from(args['choices'] as Map);
          return null;
        case 'readWorkoutChoices':
          return saved[key] ?? <String, String>{};
        default:
          throw UnsupportedError(call.method);
      }
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(HealthAccess.channel, null),
    );
  });

  Future<void> attach(JournalStore store) async {
    final journal = WorkoutJournal(store, profile);
    final choices = WorkoutChoices({
      accepted: WorkoutChoice.accepted,
      skipped: WorkoutChoice.skipped,
    });
    await journal.save(day, choices);
    expect((await journal.read(day)).entries, choices.entries);
    final selection = (await journal.selected(day))!;
    expect(selection.missing, isFalse);
    final selected = selection.result!;
    expect(selected.sourceNames, {source: sourceName});
    expect(selected.preview.included.single.distanceMeters, 3812.75);
    expect(selected.preview.activeDuration.inMinutes, 43);
    expect(selected.preview.walkingDuration.inMinutes, 43);
  }

  test(
    'attaching workouts leaves saved and draft SQLite rows unchanged',
    () async {
      final directory = Directory.systemTemp.createTempSync(
        'denoti-workout-privacy-',
      );
      addTearDown(() => directory.deleteSync(recursive: true));
      final store = JournalStore.open(directory);
      addTearDown(store.close);
      store
        ..saveDay(day, entry, {'sport': manual})
        ..writeDraft(day, draft);
      final db = sqlite3.open(
        '${directory.path}/denoti.sqlite',
        mode: OpenMode.readOnly,
      );
      addTearDown(db.close);
      String snapshot() => jsonEncode({
        for (final table in ['entries', 'area_entries', 'day_drafts'])
          table: [
            for (final row in db.select('SELECT * FROM $table')) {...row},
          ],
      });
      final before = snapshot();
      expect(before, contains('Manual exercise'));
      expect(before, contains('Draft only'));
      await attach(store);
      expect(snapshot(), before);
      expect(store.readBetween(day, day), {day: entry});
      expect(store.readAreasBetween(day, day)[day], {'sport': manual});
      expect(store.readDraft(day)!.sameAs(draft), isTrue);
      expect(
        db.select('SELECT * FROM local_journal_generation').single.keys,
        unorderedEquals(['id', 'generation']),
      );
    },
  );

  test(
    'a local workout alone creates no manual entry, draft or sync record',
    () async {
      final store = JournalStore.memory();
      addTearDown(store.close);
      await attach(store);
      expect(store.readBetween(day, day), isEmpty);
      expect(store.readAreasBetween(day, day), isEmpty);
      expect(store.readDraft(day), isNull);
      final peer = SyncChange.uuid();
      final packets = <String>[];
      final sync = store.openSync(
        profileId: profile,
        deviceId: SyncChange.uuid(),
        peers: () => [peer],
        supportsAreaEntries: (_) => true,
        seal: (_, _, bytes) async {
          packets.add(utf8.decode(bytes));
          return Uint8List(40);
        },
      );
      addTearDown(sync.close);
      await sync.enable();
      expect(packets, isEmpty);
    },
  );

  test(
    'existing and newly paired peers receive only the original journal records',
    () async {
      final store = JournalStore.memory();
      addTearDown(store.close);
      store
        ..saveDay(day, entry, {'sport': manual})
        ..writeDraft(day, draft);
      final first = SyncChange.uuid(), second = SyncChange.uuid();
      final peers = [first];
      final packets = <String, List<String>>{};
      final sync = store.openSync(
        profileId: profile,
        deviceId: SyncChange.uuid(),
        peers: () => peers,
        supportsAreaEntries: (_) => true,
        supportsPreferences: (_) => true,
        seal: (peer, _, bytes) async {
          (packets[peer] ??= []).add(utf8.decode(bytes));
          return Uint8List(40);
        },
      );
      addTearDown(sync.close);
      await sync.enable();
      final before = List.of(packets[first]!);
      final sport = before
          .map(JournalRecord.decode)
          .singleWhere((r) => r.kind == 'areaEntry');
      expect(sport.values()['area'], 'sport');
      expect(sport.values()['duration'], '17');
      expect(sport.values()['walk'], '0');
      expect(sport.values()['note'], manual.note);
      expect(before.join(), isNot(contains(draft.entry.note)));

      await attach(store);
      await sync.prepare();
      expect(packets[first], before);
      peers.add(second);
      await sync.prepare();
      expect(packets[second], unorderedEquals(before));
      expect(packets[first], before);
    },
  );

  test(
    'opted-in analytics sends only the sync result even after hydration',
    () async {
      final store = JournalStore.memory();
      addTearDown(store.close);
      final origin = Uri.parse('https://analytics.invalid');
      store
        ..setAnalyticsEnabled(origin, true)
        ..saveDay(day, entry, {'sport': manual})
        ..writeDraft(day, draft);
      final reports = SyncAnalytics(
        AuthClient(origin: origin, platform: 'ios'),
        store.analyticsRecipient,
      );
      final sent = <_ReportRequest>[];
      await HttpOverrides.runZoned(() async {
        await attach(store);
        expect(sent, isEmpty);
        for (final result in SyncResult.values) {
          await reports.report(result);
        }
      }, createHttpClient: (_) => _ReportClient(sent));
      expect(sent, hasLength(SyncResult.values.length));
      for (final (index, request) in sent.indexed) {
        expect(request.uri, origin.resolve('/v1/analytics/sync'));
        expect(request.contentLength, request.bytes.length);
        expect(jsonDecode(utf8.decode(request.bytes)), {
          'version': buildVersion,
          'platform': 'ios',
          'result': SyncResult.values[index].name,
        });
      }
    },
  );
}

// Capture the production HTTP serialization without opening a socket.
class _ReportClient extends Fake implements HttpClient {
  _ReportClient(this.sent);
  final List<_ReportRequest> sent;
  @override
  String? userAgent;
  @override
  Duration? connectionTimeout;
  @override
  set findProxy(String Function(Uri)? callback) {}
  @override
  Future<HttpClientRequest> postUrl(Uri url) async {
    final request = _ReportRequest(url);
    sent.add(request);
    return request;
  }

  @override
  void close({bool force = false}) {}
}

class _ReportRequest extends Fake implements HttpClientRequest {
  _ReportRequest(this.uri);
  @override
  final Uri uri;
  @override
  final HttpHeaders headers = _ReportHeaders();
  @override
  bool followRedirects = true;
  @override
  int contentLength = -1;
  final bytes = <int>[];
  @override
  void add(List<int> data) => bytes.addAll(data);
  @override
  Future<HttpClientResponse> close() async => _ReportResponse();
}

class _ReportHeaders extends Fake implements HttpHeaders {
  @override
  ContentType? contentType;
}

class _ReportResponse extends Fake implements HttpClientResponse {}
