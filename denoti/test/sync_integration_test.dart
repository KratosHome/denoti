import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/sync/auth_client.dart';
import 'package:denoti/sync/journal_channel.dart';
import 'package:denoti/sync/relay_client.dart';
import 'package:denoti/sync/sync_api.dart';
import 'package:denoti/sync/sync_exchange.dart';
import 'package:denoti/sync/trust_client.dart';
import 'package:denoti/sync/trusted_session.dart';
import 'package:denoti/ui/account_page.dart' show AccountSession;
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

class _Loopback extends HttpOverrides {}

// Give each test device its own OS vault substitute. Keep the real key
// derivation, session rotation, HTTP requests and WebSocket relay.
class _MemoryVault extends DeviceVault {
  String? _record;

  @override
  Future<String?> read() async => _record;

  @override
  Future<void> write(String value) async => _record = value;

  @override
  Future<void> clear() async => _record = null;
}

// Emulate a browser returning from the test provider. Never open flow.url.
Future<String> _callback(Uri base, AuthFlow flow) async {
  final query = flow.url!.queryParameters;
  final fields = {'state': query['state']!, 'code': query['nonce']!};
  final callback = base.resolve('/v1/auth/callback/${flow.provider}');
  final browser = HttpClient()..findProxy = (_) => 'DIRECT';
  try {
    final post = flow.provider == 'apple';
    final request = post
        ? await browser.postUrl(callback)
        : await browser.getUrl(callback.replace(queryParameters: fields));
    request.followRedirects = false;
    request.headers.set('Sec-Fetch-Site', 'cross-site');
    if (post) {
      request.headers.set('Origin', flow.url!.origin);
      request.headers.contentType = ContentType(
        'application',
        'x-www-form-urlencoded',
      );
      request.write(Uri(queryParameters: fields).query);
    }
    final response = await request.close();
    if (flow.returnsToApp) {
      expect(response.statusCode, HttpStatus.seeOther);
      final location = response.headers.value(HttpHeaders.locationHeader)!;
      await response.drain<void>();
      final redirect = Uri.parse(location);
      expect(redirect.scheme, 'app.denoti.journal');
      expect(redirect.hasAuthority, isFalse);
      expect(redirect.path, '/auth/callback');
      expect(redirect.hasFragment, isFalse);
      final params = redirect.queryParametersAll;
      expect(params.keys, unorderedEquals(['state', 'code']));
      expect(params['state'], [query['state']]);
      return params['code']!.single;
    }
    expect(response.statusCode, HttpStatus.ok);
    expect(response.headers.contentType?.mimeType, 'text/html');
    final html = await response.transform(utf8.decoder).join();
    return RegExp(r'<strong>([0-9A-F]{12})</strong>')
        .allMatches(html)
        .single
        .group(1)!;
  } finally {
    browser.close(force: true);
  }
}

AuthClient _client(Uri base, String platform) =>
    AuthClient(origin: base, platform: platform, allowInsecureLoopback: true);

Future<AuthResult> _loginGoogle(AuthClient auth) async {
  final flow = await auth.start('google');
  return auth.finish(flow, code: await _callback(auth.origin, flow));
}

class _JournalPeer {
  _JournalPeer(this.directory, this.trust, this.auth) {
    _open();
  }

  final Directory directory;
  TrustedSession trust;
  final AuthClient auth;
  late JournalStore store;
  late JournalChannel channel;
  RelayClient? relay;
  bool _closed = false;

  JournalSync get sync => channel.sync;
  bool get drained => sync.pendingCount == 0 && sync.settlementCount == 0;

  JournalNote saveNote(String title, String body, {int? id}) => store.saveNote(
    id: id,
    title: title,
    body: body,
    links: const NoteLinks(),
  );

  Area area(String recordId) {
    final localId = sync.areaId(recordId);
    return store.listAreas().singleWhere((a) => a.id == localId);
  }

  void _open() {
    store = JournalStore.open(directory);
    channel = JournalChannel(store: store, trust: trust, auth: auth);
    _closed = false;
  }

  Future<void> disconnect() async {
    await relay?.close();
    relay = null;
  }

  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    await disconnect();
    channel.close();
    store.close();
  }

  Future<void> reopen() async {
    await close();
    _open();
  }

  Future<void> coldStart(Future<void> Function(AccountSession) run) async {
    await close();
    trust = TrustedSession(
      api: trust.api,
      origin: trust.origin,
      vault: trust.vault,
    );
    final session = AccountSession(auth, trust: trust);
    store = JournalStore.open(directory);
    try {
      await run(session);
    } finally {
      session.dispose();
      store.close();
    }
  }
}

Future<void> until(FutureOr<bool> Function() ready) async {
  for (var i = 0; i < 300; ++i) {
    if (await ready()) return;
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
  fail('Timed out waiting for local relay');
}

Future<(_JournalPeer, _JournalPeer)> pairedJournals(
  String credentials, {
  String originKey = 'journalOrigin',
}) async {
  final config = jsonDecode(await File(credentials).readAsString());
  final base = Uri.parse(config[originKey] as String);
  expect(base.host, '127.0.0.1');
  final api = TrustClient(origin: base, allowInsecureLoopback: true);
  Future<TrustedSession> enroll(AuthClient auth) async {
    final grant = await _loginGoogle(auth);
    final trust = TrustedSession(api: api, origin: base, vault: _MemoryVault())
      ..begin(grant);
    await trust.registerForAccount();
    return trust;
  }

  final ios = _client(base, 'ios');
  final mac = _client(base, 'macos');
  final owner = await enroll(ios);
  final guest = await enroll(mac);
  await owner.refreshDevices();
  expect(owner.verifiedPeerIds, [guest.deviceId]);
  expect(guest.verifiedPeerIds, [owner.deviceId]);

  final root = Directory.systemTemp.createTempSync('denoti-journals-');
  addTearDown(() => root.deleteSync(recursive: true));
  final phone = _JournalPeer(Directory('${root.path}/phone'), owner, ios);
  addTearDown(phone.close);
  final desktop = _JournalPeer(Directory('${root.path}/desktop'), guest, mac);
  addTearDown(desktop.close);
  return (phone, desktop);
}

Future<List<String>> _serverQueue(
  _JournalPeer peer, {
  bool expireFirst = false,
  String? expireSession,
  bool? acknowledged,
}) async {
  final uri = peer.auth.origin.replace(
    pathSegments: ['test', 'queue', peer.trust.profileId, ?expireSession],
  );
  final http = HttpClient()..findProxy = (_) => 'DIRECT';
  try {
    final request = await http.openUrl(expireFirst ? 'POST' : 'GET', uri);
    if (expireFirst) request.contentLength = 0;
    final response = await request.close();
    expect(response.statusCode, HttpStatus.ok);
    final rows =
        jsonDecode(await response.transform(utf8.decoder).join()) as List;
    return [
      for (final row in rows)
        if (acknowledged == null || row['acknowledged'] == acknowledged)
          row['operation_id'] as String,
    ];
  } finally {
    http.close(force: true);
  }
}

void main() {
  final credentials = Platform.environment['DENOTI_TEST_PAIR'];
  test(
    'AuthClient → Fastify → PostgreSQL, sign in, confirm link and sign out',
    () {
      return HttpOverrides.runWithHttpOverrides(() async {
        final config = jsonDecode(await File(credentials!).readAsString());
        final base = Uri.parse(config['origin'] as String);
        expect(base.host, '127.0.0.1');
        final auth = AuthClient(
          origin: base,
          platform: 'ios',
          allowInsecureLoopback: true,
        );
        expect(await auth.providers(), {'apple', 'google'});
        final login = await auth.start('google');
        final code = await _callback(base, login);
        final grant = await auth.finish(login, code: code);
        await expectLater(
          auth.finish(login, code: code),
          throwsA(AuthFailure.invalid),
        );
        final token = grant.token!;
        final session = auth.session(token);
        final profile = await session.profile();
        expect(profile.profileId, grant.profileId);
        expect(profile.profileId, isNot(config['profileId']));
        expect(profile.sessionId, grant.sessionId);
        expect(profile.deviceId, grant.deviceId);
        expect(profile.providers, ['google']);

        final link = await auth.start('apple', token: token);
        final proof = await auth.finish(
          link,
          code: await _callback(base, link),
          token: token,
        );
        expect(proof.token, isNull);
        expect((await session.profile()).providers, ['google']);
        final confirmation = proof.confirmation!;
        await auth.confirmLink(confirmation, token: token);
        expect(
          (await session.profile()).providers,
          unorderedEquals(['google', 'apple']),
        );
        await expectLater(
          auth.confirmLink(confirmation, token: token),
          throwsA(AuthFailure.invalid),
        );
        await auth.signOut(token);
        await expectLater(session.profile(), throwsA(SyncFailure.unauthorized));

        final apple = await auth.start('apple');
        final linked = await auth.finish(
          apple,
          code: await _callback(base, apple),
        );
        expect(linked.profileId, grant.profileId);
        expect(linked.sessionId, isNot(grant.sessionId));
        final second = auth.session(linked.token!);
        expect(
          (await second.profile()).providers,
          unorderedEquals(['google', 'apple']),
        );
        await auth.signOut(linked.token!);
        await expectLater(second.profile(), throwsA(SyncFailure.unauthorized));
      }, _Loopback());
    },
    skip: credentials == null ? 'Run npm run test:client from backend/' : false,
  );
  test(
    'Flutter → Fastify → Flutter, local durability, replay and logout',
    () {
      return HttpOverrides.runWithHttpOverrides(() async {
        final config = jsonDecode(await File(credentials!).readAsString());
        final base = Uri.parse(config['origin'] as String);
        expect(base.host, '127.0.0.1');
        final devices = config['devices'] as List;
        final random = Random.secure();
        final key = Uint8List.fromList(
          List.generate(32, (_) => random.nextInt(256)),
        );
        final directory = Directory.systemTemp.createTempSync('denoti-client-');
        addTearDown(() => directory.deleteSync(recursive: true));
        final phoneDir = Directory('${directory.path}/phone')..createSync();
        final desktopDir = Directory('${directory.path}/desktop')..createSync();
        final databases = [
          for (final dir in [phoneDir, desktopDir])
            sqlite3.open('${dir.path}/receiver.sqlite'),
        ];
        for (final db in databases) {
          addTearDown(db.close);
          db.execute(
            'CREATE TABLE received(id TEXT PRIMARY KEY, body BLOB NOT NULL)',
          );
        }
        final delayed = Completer<void>();
        var attempts = 0;
        SyncApi api(int i) => SyncApi(
          origin: base,
          token: devices[i]['token'] as String,
          allowInsecureLoopback: true,
        );
        RelayClient relay(int i) => RelayClient(
          localDeviceId: devices[i]['deviceId'] as String,
          peerDeviceId: devices[1 - i]['deviceId'] as String,
          pairKey: key,
          saveIncoming: (id, data) async {
            databases[i].execute(
              'INSERT INTO received VALUES (?, ?) ON CONFLICT(id) DO NOTHING',
              [id, data],
            );
            if (++attempts == 1) await delayed.future;
            return true;
          },
        );
        final phone = relay(0);
        final desktop = relay(1);
        addTearDown(phone.close);
        addTearDown(desktop.close);
        final profile = await api(0).profile();
        expect(profile.profileId, config['profileId']);
        expect(profile.providers, isEmpty);
        expect(
          (await api(1).devices()).map((d) => d.id),
          unorderedEquals([phone.localDeviceId, desktop.localDeviceId]),
        );
        await expectLater(
          api(0).connect(phone, active: () => false),
          throwsA(SyncFailure.unavailable),
        );
        await expectLater(
          api(0).connect(desktop),
          throwsA(SyncFailure.unauthorized),
        );
        await api(0).connect(phone);
        final message = utf8.encode('Тестова зміна · без реальних записів');
        const id = '11111111-bbbb-4222-8888-000000000001';
        var outbox = SyncOutbox.open(phoneDir);
        addTearDown(() => outbox.close());
        await phone.enqueue(outbox, operationId: id, plaintext: message);
        expect(await phone.flush(outbox), 0);
        outbox.close();
        outbox = SyncOutbox.open(phoneDir);
        expect(outbox.pendingFor(phone.deviceId), 1);
        await api(1).connect(desktop);
        await until(() => phone.isOnline && desktop.isOnline);
        final first = phone.flush(outbox);
        await until(() => attempts == 1);
        expect(outbox.pendingFor(phone.deviceId), 1);
        // Simulate a saved change whose acknowledgment never reached the sender.
        final disconnect = desktop.close();
        delayed.complete();
        await disconnect;
        expect(await first, 0);
        expect(outbox.pendingFor(phone.deviceId), 1);
        await api(1).connect(desktop);
        await until(() => phone.isOnline && desktop.isOnline);
        expect(await phone.flush(outbox), 1);
        expect(attempts, 2);
        expect(outbox.pendingFor(phone.deviceId), 0);
        final check = sqlite3.open(
          '${desktopDir.path}/receiver.sqlite',
          mode: OpenMode.readOnly,
        );
        try {
          expect(
            check.select('SELECT body FROM received').single['body'],
            message,
          );
        } finally {
          check.close();
        }

        final reverse = SyncOutbox.open(desktopDir);
        addTearDown(reverse.close);
        await desktop.enqueue(
          reverse,
          operationId: '11111111-bbbb-4222-8888-000000000002',
          plaintext: Uint8List(65536),
        );
        expect(await desktop.flush(reverse), 1);
        expect(
          databases[0]
              .select('SELECT length(body) AS size FROM received')
              .single['size'],
          65536,
        );
        await api(1).signOut();
        await until(() => !phone.isOnline && !desktop.connected);
        await expectLater(api(1).profile(), throwsA(SyncFailure.unauthorized));
        expect((await api(0).profile()).profileId, profile.profileId);
      }, _Loopback());
    },
    skip: credentials == null ? 'Run npm run test:client from backend/' : false,
  );
  test(
    'Pair by code, restore trust, exchange a change, revoke and delete',
    () {
      return HttpOverrides.runWithHttpOverrides(() async {
        final config = jsonDecode(await File(credentials!).readAsString());
        final base = Uri.parse(config['origin'] as String);
        expect(base.host, '127.0.0.1');
        final api = TrustClient(origin: base, allowInsecureLoopback: true);
        TrustedSession session(DeviceVault vault) =>
            TrustedSession(api: api, origin: base, vault: vault);
        final ios = _client(base, 'ios');
        final mac = _client(base, 'macos');
        final phoneGrant = await _loginGoogle(ios);
        final desktopGrant = await _loginGoogle(mac);
        expect(desktopGrant.profileId, phoneGrant.profileId);
        expect(phoneGrant.profileId, isNot(config['profileId']));
        expect(desktopGrant.deviceId, isNot(phoneGrant.deviceId));
        final phoneVault = _MemoryVault();
        final desktopVault = _MemoryVault();
        final phone = session(phoneVault)..begin(phoneGrant);
        final desktop = session(desktopVault)..begin(desktopGrant);

        expect(await phoneVault.read(), isNull);
        expect(await api.devices(phoneGrant.token!), isEmpty);
        await phone.enroll();
        await desktop.enroll();
        await phone.refreshDevices();
        expect(phone.trusted, isTrue);
        expect(desktop.trusted, isFalse);
        expect(desktop.canLink, isFalse);
        await expectLater(
          api.issueRefresh(desktopGrant.token!),
          throwsA(AuthFailure.conflict),
        );
        await expectLater(
          desktop.connect(
            mac,
            phone.deviceId,
            saveIncoming: (_, _) async => true,
          ),
          throwsA(AuthFailure.conflict),
        );
        // Check the server gate independently of the local trust checks.
        final untrusted = HttpClient()..findProxy = (_) => 'DIRECT';
        addTearDown(() => untrusted.close(force: true));
        await expectLater(
          WebSocket.connect(
            base.replace(scheme: 'ws', path: '/v1/sync').toString(),
            customClient: untrusted,
            headers: {
              HttpHeaders.authorizationHeader: 'Bearer ${desktopGrant.token}',
            },
          ),
          throwsA(
            isA<WebSocketException>().having(
              (error) => error.httpStatusCode,
              'status',
              HttpStatus.forbidden,
            ),
          ),
        );

        final pending = phone.peers.single;
        final owner = desktop.peers.single;
        final firstCode = await phone.comparison(pending);
        final secondCode = await desktop.comparison(owner);
        expect(firstCode, matches(RegExp(r'^\d{12}$')));
        expect(firstCode, secondCode);
        final mismatch = firstCode.replaceRange(
          0,
          1,
          firstCode.startsWith('0') ? '1' : '0',
        );
        await expectLater(
          phone.confirm(pending, mismatch),
          throwsA(AuthFailure.conflict),
        );
        expect(phone.verified(pending), isFalse);
        await desktop.confirm(owner, secondCode);
        expect(desktop.trusted, isFalse);
        await phone.confirm(pending, firstCode);
        await desktop.refreshDevices();
        expect(phone.verified(phone.peers.single), isTrue);
        expect(desktop.trusted, isTrue);

        final restored = session(desktopVault);
        final rotated = (await restored.restore())!;
        expect(rotated.deviceId, desktopGrant.deviceId);
        expect(rotated.sessionId, isNot(desktopGrant.sessionId));
        await expectLater(
          mac.session(desktopGrant.token!).profile(),
          throwsA(SyncFailure.unauthorized),
        );
        await restored.refreshDevices();
        expect(restored.trusted, isTrue);
        expect(restored.verified(restored.peers.single), isTrue);
        expect(await restored.comparison(restored.peers.single), firstCode);

        final sender = await phone.connect(
          ios,
          restored.deviceId,
          saveIncoming: (_, _) async => false,
        );
        addTearDown(sender.close);
        final received = <String, Uint8List>{};
        final receiver = await restored.connect(
          mac,
          phone.deviceId,
          saveIncoming: (id, data) async {
            received[id] = data;
            return true;
          },
        );
        addTearDown(receiver.close);
        await until(() => sender.isOnline && receiver.isOnline);
        final outbox = SyncOutbox.memory();
        addTearDown(outbox.close);
        const operation = '55555555-bbbb-4222-8888-000000000003';
        final message = utf8.encode('Тестове повідомлення між пристроями');
        await sender.enqueue(
          outbox,
          operationId: operation,
          plaintext: message,
        );
        expect(await sender.flush(outbox), 1);
        expect(received[operation], message);

        await phone.revoke(phone.peers.single);
        await until(() => !receiver.connected && !sender.isOnline);
        expect(phone.peers, isEmpty);
        await expectLater(
          mac.session(rotated.token!).profile(),
          throwsA(SyncFailure.unauthorized),
        );
        await expectLater(
          session(desktopVault).restore(),
          throwsA(AuthFailure.unauthorized),
        );
        await phone.deleteProfile();
        await until(() => !sender.connected);
        expect(await phoneVault.read(), isNull);
        await expectLater(
          ios.session(phoneGrant.token!).profile(),
          throwsA(SyncFailure.unauthorized),
        );
      }, _Loopback());
    },
    skip: credentials == null ? 'Run npm run test:client from backend/' : false,
  );
  test(
    'Offline area changes survive a restart and resolve across two journals',
    () {
      return HttpOverrides.runWithHttpOverrides(() async {
        final (phone, desktop) = await pairedJournals(credentials!);
        final owner = phone.trust;
        final guest = desktop.trust;
        Future<void> connect() async {
          phone.relay = await phone.channel.connect(guest.deviceId);
          desktop.relay = await desktop.channel.connect(owner.deviceId);
          await until(() => phone.relay!.isOnline && desktop.relay!.isOnline);
        }

        const books = Area(id: 'books', name: 'Books', scale: AreaScale.points);
        final recordId = await phone.sync.saveArea(books);
        expect(phone.sync.pendingCount, 1);
        expect(desktop.sync.areaId(recordId), isNull);
        await phone.reopen();
        expect(phone.area(recordId).name, books.name);
        expect(phone.sync.pendingCount, 1);
        await connect();
        expect(await phone.channel.flush(phone.relay!), 1);
        expect(phone.sync.pendingCount, 0);
        expect(desktop.area(recordId).name, books.name);
        expect(desktop.sync.pendingCount, 0);
        await phone.disconnect();
        await desktop.disconnect();

        // Both edits descend from the same record. Only the name conflicts.
        const question = 'How many pages?';
        expect(
          await phone.sync.saveArea(
            phone.area(recordId).copyWith(name: 'Reading', question: question),
          ),
          recordId,
        );
        expect(
          await desktop.sync.saveArea(
            desktop.area(recordId).copyWith(name: 'My books'),
          ),
          recordId,
        );
        expect(phone.sync.pendingCount, 1);
        expect(desktop.sync.pendingCount, 1);
        await connect();
        expect(await phone.channel.flush(phone.relay!), 1);
        expect(await desktop.channel.flush(desktop.relay!), 1);
        for (final peer in [phone, desktop]) {
          final conflict = peer.sync.conflicts.single;
          expect(conflict.recordId, recordId);
          expect(conflict.field, 'name');
          expect(
            {for (final v in conflict.variants) v.deviceId: v.value},
            {owner.deviceId: 'Reading', guest.deviceId: 'My books'},
          );
          expect(peer.area(recordId).question, question);
          expect(peer.sync.pendingCount, 0);
        }

        final conflict = phone.sync.conflicts.single;
        final chosen = conflict.variants.singleWhere(
          (v) => v.deviceId == guest.deviceId,
        );
        await phone.sync.resolve(conflict, chosen.operationId);
        expect(phone.sync.conflicts, isEmpty);
        expect(phone.sync.pendingCount, 1);
        expect(desktop.sync.conflicts, hasLength(1));
        expect(await phone.channel.flush(phone.relay!), 1);
        for (final peer in [phone, desktop]) {
          await peer.reopen();
          expect(peer.sync.pendingCount, 0);
          expect(peer.sync.conflicts, isEmpty);
          expect(peer.area(recordId).name, 'My books');
          expect(peer.area(recordId).question, question);
        }
        await owner.deleteProfile();
      }, _Loopback());
    },
    skip: credentials == null ? 'Run npm run test:client from backend/' : false,
  );
  test(
    'Opted-in editors synchronize alarms, reminders, offline app rules, linked notes and a remote pause',
    () {
      return HttpOverrides.runWithHttpOverrides(() async {
        final (phone, desktop) = await pairedJournals(credentials!);
        final day = DateTime(2026, 12, 20);
        final now = DateTime(2026, 12, 20, 9, 50);
        const color = 0xff5776d9;
        phone.store.putArea(
          const Area(id: 'reading', name: 'Reading', scale: AreaScale.faces),
        );
        final task = phone.store.addPlan(
          PlanDraft(
            title: 'Chapter',
            start: day,
            minutes: 590,
            notifyBefore: 10,
            areaId: 'reading',
            color: color,
            rule: Recurrence(unit: RepeatUnit.day),
          ),
        );
        final sub = phone.store.addSubtask(task, day, title: 'First part');
        phone.store.saveNote(
          title: 'Progress',
          body: '**Saved**',
          links: NoteLinks(
            areas: ['reading'],
            tasks: [(planId: task, day: day)],
          ),
        );
        phone.store.save(day, (mood: 4, note: 'Today'));
        final prior = DateTime(2026, 12, 19);
        const blank = (mood: null, note: '');
        const read = AreaEntry(
          scale: AreaScale.faces,
          rating: 4,
          note: 'Chapter',
        );
        phone.store.saveDay(prior, blank, {
          'reading': read,
          'love': const AreaEntry(scale: AreaScale.hearts, rating: 2),
        });
        phone.store.saveWeeklyGoal(
          prior,
          const GoalRule(
            name: 'Finish a chapter',
            areaId: 'reading',
            target: 1,
            weekdays: 3,
            reminderMinutes: 720,
            sound: 'dew',
          ),
        );
        const journal = JournalReminder(evening: true, skipSaved: true);
        phone.store.setJournalReminder(journal, sound: 'silent');
        desktop.store.setSound('journal', 'tide');
        final reminder = phone.store.addReminder(
          ReminderDraft(
            title: 'Read',
            areaId: 'reading',
            start: day,
            times: [540, 900],
            rule: Recurrence(unit: RepeatUnit.day),
            sound: 'chime',
          ),
        );
        phone.store.writeDraft(
          day,
          const DaySnapshot(entry: (mood: 1, note: 'Private unsaved draft')),
        );
        desktop.store.addPlan(
          PlanDraft(title: 'Local', start: day, minutes: 10),
        );
        final privateDay = DateTime(2020, 1, 1);
        desktop.store
          ..setTrackerSettings(
            const TrackerSettings(counter: true, cycle: true, emoji: '🍒'),
          )
          ..saveCounter(privateDay, 3)
          ..saveCycleDay(privateDay, const TrackDay(flow: 1))
          ..addPlan(
            PlanDraft(
              title: 'Tickets',
              start: privateDay,
              minutes: 600,
              areaId: 'love',
            ),
          );
        final alarm = desktop.store.addAlarm(
          AlarmDraft(
            title: 'Wake up',
            start: day,
            minutes: 420,
            rule: Recurrence(unit: RepeatUnit.day),
            sound: 'tide',
          ),
        );
        final target = WorkTarget.subtask(sub);
        phone.store.startWorkTimer(
          target,
          now: now,
          endsAt: now.add(const Duration(hours: 1)),
          notify: true,
        );
        expect(phone.sync.pendingCount, 0);
        expect(phone.store.hasSyncEnabled, isFalse);
        Future<void> exchanged(bool Function() ready) async {
          for (var i = 0; i < 750; i++) {
            if (ready() &&
                phone.sync.pendingCount == 0 &&
                desktop.sync.pendingCount == 0) {
              return;
            }
            await Future<void>.delayed(const Duration(milliseconds: 25));
          }
          fail(
            'Delivery stalled: ${phone.channel.delivery.value} / ${desktop.channel.delivery.value}, pending ${phone.sync.pendingCount} / ${desktop.sync.pendingCount}',
          );
        }

        // Only the simulated Mac consents to the optional aggregate counter.
        desktop.store.setAnalyticsEnabled(desktop.auth.origin, true);
        await phone.channel.enable();
        expect(desktop.store.notes(), isEmpty);
        await desktop.channel.enable();
        final tomorrow = DateTime(2026, 12, 21);
        await exchanged(
          () =>
              desktop.store.notes().isNotEmpty &&
              desktop.store.readBetween(day, day).isNotEmpty &&
              desktop.store.readAreasBetween(prior, prior).isNotEmpty &&
              desktop.store.goalReward != null &&
              desktop.store.reminders().isNotEmpty &&
              phone.store.alarms().isNotEmpty &&
              phone.store.trackerSettings.counter &&
              phone.store
                      .readTracking(privateDay, privateDay)[privateDay]
                      ?.count ==
                  3 &&
              phone.store
                      .plansBetween(privateDay, privateDay)
                      .firstOrNull
                      ?.plan
                      .areaId ==
                  'love' &&
              phone.store.plansBetween(day, day).length == 2,
        );
        expect(phone.sync.diagnosticCounts.live['counterSettings'], 1);
        expect(
          phone.store.trackerSettings,
          const TrackerSettings(counter: true, emoji: '🍒'),
        );
        expect(phone.store.readTracking(privateDay, privateDay), {
          privateDay: const TrackDay(count: 3),
        });
        expect(
          phone.store.plansBetween(privateDay, privateDay).single.plan.title,
          'Tickets',
        );
        final silentCopy = phone.store.alarms().single;
        expect(silentCopy.draft.minutes, 420);
        expect(silentCopy.draft.sound, isNull);
        expect(phone.store.shouldRingAlarm(silentCopy), isFalse);
        expect(
          desktop.store.shouldRingAlarm(desktop.store.alarms().single),
          isTrue,
        );
        final remote = desktop.store.plansBetween(tomorrow, tomorrow).single;
        expect(remote.id, isNot(task));
        expect(remote.color, color);
        expect(remote.plan.title, 'Chapter');
        expect(remote.plan.notifyBefore, 10);
        final readingId = remote.plan.areaId!;
        expect(desktop.store.journalReminder, journal);
        expect(desktop.store.soundFor('journal'), 'tide');
        final copy = desktop.store.reminders().single;
        expect(copy.draft.areaId, readingId);
        expect(copy.draft.times, [540, 900]);
        expect(copy.draft.sound, isNull);
        desktop.store
          ..updateReminder(
            copy.id,
            ReminderDraft(
              title: copy.draft.title,
              areaId: readingId,
              start: day,
              times: [600],
              rule: copy.draft.rule,
              sound: 'orbit',
            ),
          )
          ..pauseReminder(copy.id, true);
        await exchanged(
          () => phone.store.reminderById(reminder)?.paused == true,
        );
        final paused = phone.store.reminders().single;
        expect(paused.draft.times, [600]);
        expect(paused.draft.sound, 'chime');
        phone.store.removeReminder(reminder);
        await exchanged(() => desktop.store.reminders().isEmpty);
        expect(desktop.store.readAreasBetween(prior, prior)[prior], {
          readingId: read,
        });
        final goal = desktop.store.weeklyGoals(prior).single;
        expect(goal.complete, isTrue);
        expect(goal.rule.areaId, readingId);
        expect(goal.rule.weekdays, 3);
        expect(goal.rule.reminderMinutes, 720);
        expect(goal.rule.sound, isNull);
        expect(desktop.store.goalReward?.id, goal.id);
        desktop.store.saveWeeklyGoal(
          tomorrow,
          GoalRule(name: 'Two chapters', areaId: readingId, target: 2),
          id: goal.id,
        );
        await exchanged(
          () => phone.store.weeklyGoals(tomorrow).single.rule.target == 2,
        );
        final nextRule = phone.store.weeklyGoals(tomorrow).single.rule;
        expect(nextRule.weekdays, 0);
        expect(nextRule.sound, 'dew');
        expect(phone.store.weeklyGoals(prior).single.rule.weekdays, 3);
        final edited = read.copyWith(note: 'Revised');
        desktop.store.saveDay(prior, blank, {readingId: edited});
        await exchanged(
          () =>
              phone.store.readAreasBetween(prior, prior)[prior]?['reading'] ==
              edited,
        );
        expect(
          phone.store.readAreasBetween(prior, prior)[prior],
          contains('love'),
        );
        expect(desktop.store.readDraft(day), isNull);
        final note = desktop.store.notes().single;
        expect(note.links.areas.single, remote.plan.areaId);
        expect(note.links.tasks.single.planId, remote.id);
        final mirror = WorkTarget.subtask(
          desktop.store.subtasks(remote.id, day).single.id,
        );
        expect(desktop.store.workTimer(mirror)!.notify, isFalse);
        desktop.store.pauseWorkTimer(
          mirror,
          now: now.add(const Duration(minutes: 7)),
        );
        await exchanged(() => phone.store.workTimer(target)?.startedAt == null);
        expect(
          phone.store.workTimer(target)!.accumulated,
          const Duration(minutes: 7),
        );
        expect(phone.store.pendingWorkTimers(now), isEmpty);
        expect(phone.sync.hasAppRulePeers, isTrue);
        expect(desktop.sync.hasAppRulePeers, isTrue);
        desktop.channel.pause();
        const settings = <String, Object>{
          'period': 'day',
          'minutes': 40,
          'enabled': true,
          'notifyBefore': 5,
        };
        final rule = phone.sync.saveAppRule(
          name: 'Focus',
          settings: settings,
          areaId: 'work',
        );
        phone.sync.bindAppRule('localOnlyId', rule);
        phone.store.pauseAlarm(silentCopy.id, true);
        phone.store.save(day, (mood: 5, note: 'Saved offline'));
        await until(() => phone.sync.pendingCount > 0);
        await phone.reopen();
        expect(phone.sync.enabled, isTrue);
        expect(phone.sync.boundAppRule('localOnlyId')?.id, rule.id);
        desktop.channel.resume();
        await exchanged(
          () =>
              desktop.sync.appRules.isNotEmpty &&
              desktop.store.alarms().single.paused &&
              desktop.store.readBetween(day, day)[day]?.note == 'Saved offline',
        );
        desktop.store.pauseAlarm(alarm, false);
        await exchanged(() => !phone.store.alarms().single.paused);
        expect(
          desktop.store.shouldRingAlarm(desktop.store.alarms().single),
          isTrue,
        );
        expect(
          phone.store.shouldRingAlarm(phone.store.alarms().single),
          isFalse,
        );
        desktop.store.removeAlarm(alarm);
        await exchanged(() => phone.store.alarms().isEmpty);
        final received = desktop.sync.appRules.single;
        expect(received.id, rule.id);
        expect(received.name, 'Focus');
        expect(received.areaId, 'work');
        expect(received.settings, settings);
        expect(desktop.sync.boundAppRule('localOnlyId'), isNull);
        desktop.sync.deleteAppRule(received.id);
        await exchanged(() => phone.sync.appRules.isEmpty);
        expect(phone.sync.boundAppRule('localOnlyId'), isNull);
        expect(phone.store.readDraft(day)!.entry.note, 'Private unsaved draft');
        expect(desktop.store.notes(), hasLength(1));
        expect(phone.store.analyticsEnabled(phone.auth.origin), isFalse);
        desktop.store.setAnalyticsEnabled(desktop.auth.origin, false);
        final fileDay = DateTime(2026, 12, 18);
        final audio = Uint8List(70000)..[953] = 17;
        desktop.store.saveDay(
          fileDay,
          (mood: 4, note: 'Voice note'),
          {},
          attachments: [
            DayAttachment.create(AttachmentKind.voice, audio, durationMs: 1400),
          ],
        );
        await desktop.channel.setAttachmentsEnabled(true);
        await exchanged(
          () =>
              desktop.trust.current?.attachments == true &&
              phone.store.readBetween(fileDay, fileDay)[fileDay]?.note ==
                  'Voice note',
        );
        expect(phone.store.readAttachments(fileDay, fileDay), isEmpty);
        await phone.channel.setAttachmentsEnabled(true);
        await exchanged(
          () => phone.store.readAttachments(fileDay, fileDay).isNotEmpty,
        );
        final voice = phone.store
            .readAttachments(fileDay, fileDay)[fileDay]!
            .single;
        expect(voice.durationMs, 1400);
        expect(phone.store.attachmentBytes(voice), audio);
        await phone.channel.setAttachmentsEnabled(false);
        await desktop.channel.setAttachmentsEnabled(false);
        await exchanged(
          () =>
              phone.trust.current?.attachments == false &&
              desktop.trust.current?.attachments == false,
        );
        await phone.channel.disable();
        await desktop.channel.disable();
        expect(phone.store.hasSyncEnabled, isFalse);
        await phone.trust.deleteProfile();
      }, _Loopback());
    },
    skip: credentials == null ? 'Run npm run test:client from backend/' : false,
    timeout: const Timeout(Duration(seconds: 90)),
  );
  test(
    'Queued edits arrive on cold start and interrupted settlement resumes without overlap',
    () {
      return HttpOverrides.runWithHttpOverrides(() async {
        final (phone, desktop) = await pairedJournals(credentials!);
        final day = DateTime(2026, 12, 20);
        await desktop.channel.enable();
        await desktop.close();

        await phone.channel.enable();
        final task = phone.store.addPlan(
          PlanDraft(title: 'Chapter', start: day, minutes: 590),
        );
        final original = phone.store.saveNote(
          title: 'Progress',
          body: 'From phone',
          links: NoteLinks(tasks: [(planId: task, day: null)]),
        );
        await until(() => phone.sync.queuedCount == 2);
        expect(phone.sync.pendingCount, 2);
        final outbound = phone.sync.deliveryStats;
        expect(outbound.pending, 2);
        expect(outbound.queued, 2);
        expect(outbound.expiresAt?.isUtc, isTrue);
        expect(outbound.recovering, isFalse);
        expect(outbound.lastExchangeAt, isNull);
        await phone.close();

        // Only the journal and the device vault survive an app restart.
        await desktop.coldStart((session) async {
          expect(desktop.store.notes(), isEmpty);
          var refreshed = false;
          session.onIncoming = () {
            refreshed = desktop.store.notes().isNotEmpty;
          };
          session.resume(desktop.store);
          await until(() => refreshed);
          final remote = desktop.store.plansBetween(day, day).single;
          final note = desktop.store.notes().single;
          expect(remote.plan.title, 'Chapter');
          expect(note.links.tasks.single.planId, remote.id);
          expect(note.body, 'From phone');
        });

        await desktop.reopen();
        final receivedAt = desktop.sync.deliveryStats.lastExchangeAt;
        expect(receivedAt?.isUtc, isTrue);
        final note = desktop.store.notes().single;
        desktop.store.saveNote(
          id: note.id,
          title: note.title,
          body: 'Edited on desktop',
          links: note.links,
        );
        await until(() => desktop.sync.queuedCount == 1);
        expect(desktop.sync.pendingCount, 1);
        final waiting = desktop.sync.deliveryStats;
        expect(waiting.lastExchangeAt, receivedAt);
        await desktop.close();
        final db = sqlite3.open(
          '${desktop.directory.path}/denoti.sqlite',
          mode: OpenMode.readOnly,
        );
        addTearDown(db.close);
        final queued = db
            .select('SELECT operation_id, queued_until FROM sync_pending')
            .single;
        expect(
          waiting.expiresAt?.millisecondsSinceEpoch,
          queued['queued_until'],
        );

        await phone.reopen();
        expect(phone.sync.queuedCount, 2);
        expect(phone.sync.deliveryStats, outbound);
        await until(
          () =>
              phone.sync.pendingCount == 0 &&
              phone.sync.settlementCount == 0 &&
              phone.store.notes().single.body == 'Edited on desktop',
        );
        expect(phone.store.notes().single.id, original.id);
        expect(phone.store.notes().single.links.tasks.single.planId, task);
        expect(phone.store.plansBetween(day, day).single.id, task);
        expect(phone.sync.conflicts, isEmpty);
        expect(phone.sync.deliveryStats.lastExchangeAt?.isUtc, isTrue);
        expect(phone.sync.deliveryStats.expiresAt, isNull);
        await phone.close();

        await desktop.reopen();
        expect(desktop.sync.queuedCount, 1);
        expect(desktop.sync.deliveryStats, waiting);
        // Invalidate the socket synchronously after the ACK transaction
        // commits, before the client can send the final settled frame.
        var interrupted = false;
        void interrupt() {
          if (desktop.sync.pendingCount == 0 &&
              desktop.sync.settlementCount > 0) {
            interrupted = true;
            desktop.channel.pause();
          }
        }

        desktop.sync.revision.addListener(interrupt);
        await until(() => interrupted);
        desktop.sync.revision.removeListener(interrupt);
        expect(desktop.sync.pendingCount, 0);
        expect(desktop.sync.settlementCount, 1);
        final delivered = desktop.sync.deliveryStats;
        expect(delivered.lastExchangeAt!.isAfter(receivedAt!), isTrue);
        expect(delivered.lastExchangeAt?.isUtc, isTrue);
        expect(delivered.pending, 0);
        expect(delivered.queued, 0);
        expect(delivered.expiresAt, isNull);
        await desktop.close();

        // The only remaining delivery state is routing metadata and expiry.
        expect(db.select('SELECT 1 FROM sync_pending'), isEmpty);
        expect(db.select('SELECT * FROM sync_settlements').single, {
          'profile_id': desktop.trust.profileId,
          'local_device_id': desktop.trust.deviceId,
          'device_id': phone.trust.deviceId,
          'operation_id': queued['operation_id'],
          'expires_at': queued['queued_until'],
        });
        await desktop.coldStart((session) async {
          session.resume(desktop.store);
          await until(
            () => db.select('SELECT 1 FROM sync_settlements').isEmpty,
          );
          expect(db.select('SELECT 1 FROM sync_pending'), isEmpty);
        });

        await desktop.reopen();
        expect(desktop.sync.pendingCount, 0);
        expect(desktop.sync.settlementCount, 0);
        // Clearing an old receipt after restart is not a new peer exchange.
        expect(desktop.sync.deliveryStats, delivered);
        expect(desktop.store.notes().single.id, note.id);
        expect(desktop.store.notes().single.body, 'Edited on desktop');
        expect(desktop.store.plansBetween(day, day), hasLength(1));
        expect(desktop.sync.conflicts, isEmpty);
        await desktop.close();
        await desktop.trust.deleteProfile();
      }, _Loopback());
    },
    skip: credentials == null ? 'Run npm run test:client from backend/' : false,
    timeout: const Timeout(Duration(seconds: 90)),
  );
  test(
    'Alternating cold starts deliver tasks both ways, a timer pause and a deletion',
    () {
      return HttpOverrides.runWithHttpOverrides(() async {
        // Spread the repeated trust refreshes across the test servers so the
        // per-IP limit remains enabled, including for the expiry scenarios.
        final (phone, desktop) = await pairedJournals(
          credentials!,
          originKey: 'origin',
        );
        final day = DateTime(2026, 12, 20);
        final start = day.add(const Duration(hours: 9));
        const elapsed = Duration(minutes: 12, seconds: 5);
        final pause = start.add(elapsed);
        List<PlanOccurrence> tasks(_JournalPeer peer) =>
            peer.store.plansBetween(day, day);

        await desktop.channel.enable();
        await desktop.close();
        await phone.channel.enable();
        final id = phone.store.addPlan(
          PlanDraft(title: 'Phone', start: day, minutes: 540),
        );
        final timer = WorkTarget.plan(id, day);
        phone.store.startWorkTimer(
          timer,
          now: start,
          endsAt: start.add(const Duration(hours: 1)),
          notify: true,
        );
        await until(() => phone.sync.queuedCount == 2);
        await phone.close();

        late WorkTarget mirror;
        await desktop.coldStart((session) async {
          expect(tasks(desktop), isEmpty);
          session.resume(desktop.store);
          await until(() => desktop.store.activeWorkTimer(pause) != null);
          final task = tasks(desktop).single;
          expect(task.plan.title, 'Phone');
          mirror = WorkTarget.plan(task.id, day);
          final received = desktop.store.workTimer(mirror)!;
          expect(received.startedAt, start);
          expect(received.notify, isFalse);

          // Close before either offline edit has a chance to reach the relay.
          session.pause();
          desktop.store.pauseWorkTimer(mirror, now: pause);
          desktop.store.addPlan(
            PlanDraft(title: 'Desktop', start: day, minutes: 660),
          );
        });

        await desktop.coldStart((session) async {
          expect(tasks(desktop), hasLength(2));
          expect(desktop.store.workTimer(mirror)!.accumulated, elapsed);
          session.resume(desktop.store);
          await until(() => session.syncChannel?.sync.queuedCount == 2);
        });

        await phone.coldStart((session) async {
          expect(tasks(phone).single.id, id);
          expect(phone.store.pendingWorkTimers(pause), hasLength(1));
          session.resume(phone.store);
          await until(
            () =>
                tasks(phone).length == 2 &&
                phone.store.workTimer(timer)?.accumulated == elapsed &&
                session.syncChannel?.sync.pendingCount == 0,
          );
          final plans = tasks(phone);
          expect(plans.singleWhere((t) => t.id == id).plan.title, 'Phone');
          final remote = plans.singleWhere((t) => t.plan.title == 'Desktop');
          expect(phone.store.workTimer(timer)!.startedAt, isNull);
          expect(phone.store.pendingWorkTimers(pause), isEmpty);
          phone.store.removePlan(remote, onlyThis: false);
          await until(() => session.syncChannel!.sync.queuedCount == 1);
        });

        await desktop.coldStart((session) async {
          expect(tasks(desktop), hasLength(2));
          session.resume(desktop.store);
          await until(
            () =>
                tasks(desktop).length == 1 &&
                session.syncChannel?.sync.pendingCount == 0 &&
                session.syncChannel?.sync.settlementCount == 0,
          );
          expect(tasks(desktop).single.id, mirror.planId);
          expect(desktop.store.workTimer(mirror)!.accumulated, elapsed);
          expect(session.syncChannel!.sync.conflicts, isEmpty);
        });
        await phone.reopen();
        await until(() => phone.drained);
        expect(tasks(phone).single.id, id);
        expect(phone.store.workTimer(timer)!.accumulated, elapsed);
        expect(phone.sync.conflicts, isEmpty);
        await phone.close();
        await phone.trust.deleteProfile();
      }, _Loopback());
    },
    skip: credentials == null ? 'Run npm run test:client from backend/' : false,
    timeout: const Timeout(Duration(seconds: 90)),
  );
  test(
    'Initial category selection withholds alarm history until the latest edit is allowed',
    () {
      return HttpOverrides.runWithHttpOverrides(() async {
        // Only this loopback fixture exposes the queue for the test profile.
        final (phone, desktop) = await pairedJournals(
          credentials!,
          originKey: 'expiryOrigin',
        );
        final phoneId = phone.trust.deviceId;
        final all = SyncCategory.values.toSet();
        bool drained() =>
            phone.drained &&
            desktop.drained &&
            !phone.channel.status.value.busy &&
            !desktop.channel.status.value.busy &&
            !phone.sync.needsSettlement(desktop.trust.deviceId) &&
            !desktop.sync.needsSettlement(phoneId);
        AlarmDraft alarm(int minutes) => AlarmDraft(
          title: 'Wake up',
          start: DateTime(2026, 12, 7),
          minutes: minutes,
          rule: Recurrence(unit: RepeatUnit.day),
        );

        try {
          final id = desktop.store.addAlarm(alarm(420));
          final note = desktop.saveNote('Shared', 'Initial');
          await phone.channel.setCategories(
            all.difference({SyncCategory.alarms}),
          );
          final restricted = phone.sync.categoryToken;
          await phone.channel.enable();
          await until(() => phone.trust.current?.categories == restricted);
          await desktop.channel.enable();
          await until(
            () =>
                desktop.trust.categoriesFor(phoneId) == restricted &&
                phone.store.notes().singleOrNull?.body == 'Initial' &&
                drained(),
          );
          expect(desktop.trust.supportsAlarms(phoneId), isTrue);
          expect(desktop.sync.canSendAlarmTo(phoneId), isFalse);
          expect(phone.store.alarms(), isEmpty);
          expect(phone.store.alarmRevision, 0);
          expect(await _serverQueue(desktop), isEmpty);

          await phone.close();
          desktop.store.updateAlarm(id, alarm(480));
          desktop.saveNote('Shared', 'Updated', id: note.id);
          await until(
            () =>
                desktop.sync.queuedCount == 1 &&
                desktop.sync.pendingCount == 1 &&
                desktop.sync.settlementCount == 0 &&
                !desktop.channel.status.value.busy,
          );
          expect(await _serverQueue(desktop), hasLength(1));
          await phone.reopen();
          await until(
            () =>
                phone.store.notes().singleOrNull?.body == 'Updated' &&
                drained(),
          );
          expect(phone.sync.categoryToken, restricted);
          expect(phone.store.alarms(), isEmpty);
          expect(await _serverQueue(desktop), isEmpty);

          await phone.channel.setCategories(all);
          final allowed = phone.sync.categoryToken;
          expect(allowed, isNot(restricted));
          await until(
            () =>
                desktop.trust.categoriesFor(phoneId) == allowed &&
                phone.store.alarms().singleOrNull?.draft.minutes == 480 &&
                drained(),
          );
          expect(desktop.sync.canSendAlarmTo(phoneId), isTrue);
          expect(phone.store.alarmRevision, 1);
          expect(phone.store.alarms().single.ringOn, desktop.trust.deviceId);
          for (final peer in [phone, desktop]) {
            expect(peer.store.notes(), hasLength(1));
            expect(peer.sync.conflicts, isEmpty);
          }
          expect(await _serverQueue(desktop), isEmpty);
        } finally {
          await phone.close();
          await desktop.close();
          await phone.trust.deleteProfile();
        }
      }, _Loopback());
    },
    skip: credentials == null ? 'Run npm run test:client from backend/' : false,
  );
  test(
    'Expired queue is rebuilt from current edits, deletions and offline conflicts',
    () {
      return HttpOverrides.runWithHttpOverrides(() async {
        final (phone, desktop) = await pairedJournals(
          credentials!,
          originKey: 'expiryOrigin',
        );
        final draft = phone.saveNote('Draft', 'Shared');
        final obsolete = phone.saveNote('Remove', 'Known on both devices');
        await phone.channel.enable();
        await desktop.channel.enable();
        await until(() => desktop.store.notes().length == 2 && phone.drained);
        final baseline = phone.sync.deliveryStats.lastExchangeAt;
        expect(baseline?.isUtc, isTrue);
        final remote = desktop.store.notes().singleWhere(
          (n) => n.title == 'Draft',
        );
        desktop.channel.pause();
        desktop.saveNote('Desktop title', remote.body, id: remote.id);
        await desktop.close();

        // Keep valid packets behind the expired head. Even these must be
        // retired before the returning device can receive the new snapshot.
        phone.saveNote('Phone title', 'Expires first', id: draft.id);
        await until(() => phone.sync.queuedCount == 1);
        phone.saveNote('Phone title', 'Out of date', id: draft.id);
        phone.store.deleteNote(obsolete.id);
        await until(() => phone.sync.queuedCount == 3);
        final backlog = phone.sync.deliveryStats;
        expect(backlog.lastExchangeAt, baseline);
        expect(backlog.queued, 3);
        phone.channel.pause();
        phone.saveNote('Phone title', 'Latest offline edit', id: draft.id);
        await phone.close();

        final db = sqlite3.open('${phone.directory.path}/denoti.sqlite');
        addTearDown(db.close);
        int firstLiveExpiry() =>
            db
                    .select(
                      'SELECT min(queued_until) AS expiry FROM sync_pending WHERE queued_until > 0',
                    )
                    .single['expiry']
                as int;
        expect(backlog.expiresAt?.millisecondsSinceEpoch, firstLiveExpiry());
        List<String> localQueue() => db
            .select('SELECT operation_id FROM sync_pending ORDER BY sequence')
            .map((row) => row['operation_id'] as String)
            .toList();
        final old = localQueue();
        expect(old, hasLength(3));
        expect(await _serverQueue(phone), old);
        expect(await _serverQueue(phone, expireFirst: true), old.skip(1));
        db.execute(
          'UPDATE sync_pending SET queued_until=0 WHERE operation_id=?',
          [old.first],
        );
        expect(db.updatedRows, 1);

        // Stop between the local rebuild and the first supersede request.
        // The retry must retire the whole old sequence, even the missing ID.
        await phone.reopen();
        final expired = phone.sync.deliveryStats;
        expect(expired.recovering, isTrue);
        expect(expired.pending, 3);
        expect(expired.queued, 2);
        expect(expired.expiresAt?.millisecondsSinceEpoch, firstLiveExpiry());
        var interrupted = false;
        void interrupt() {
          if (db.select('SELECT 1 FROM sync_replacements LIMIT 1').isNotEmpty) {
            interrupted = true;
            phone.channel.pause();
          }
        }

        phone.sync.revision.addListener(interrupt);
        await until(() => interrupted);
        phone.sync.revision.removeListener(interrupt);
        final recovery = phone.sync.deliveryStats;
        expect(recovery.recovering, isTrue);
        expect(recovery.lastExchangeAt, baseline);
        expect(recovery.queued, 0);
        expect(recovery.expiresAt, isNull);
        await phone.close();
        expect(
          db
              .select('SELECT operation_id FROM sync_replacements')
              .map((r) => r['operation_id']),
          unorderedEquals(old),
        );
        expect(await _serverQueue(phone), old.skip(1));
        await phone.reopen();
        expect(phone.sync.deliveryStats, recovery);
        await until(
          () => phone.sync.queuedCount == 2 && !localQueue().any(old.contains),
        );
        final rebuilt = phone.sync.deliveryStats;
        expect(rebuilt.recovering, isFalse);
        expect(rebuilt.lastExchangeAt, baseline);
        expect(rebuilt.queued, 2);
        expect(rebuilt.expiresAt?.isUtc, isTrue);
        expect(db.select('SELECT 1 FROM sync_replacements'), isEmpty);
        expect(await _serverQueue(phone), localQueue());
        await desktop.reopen();
        await until(
          () =>
              phone.drained &&
              desktop.drained &&
              phone.sync.conflicts.isNotEmpty &&
              desktop.sync.conflicts.isNotEmpty &&
              desktop.store.notes().length == 1,
        );
        for (final peer in [phone, desktop]) {
          final note = peer.store.notes().single;
          expect(note.id, peer == phone ? draft.id : remote.id);
          expect(note.body, 'Latest offline edit');
          final conflict = peer.sync.conflicts.single;
          expect(conflict.field, 'title');
          expect(
            conflict.variants.map((v) => v.value),
            unorderedEquals(['Phone title', 'Desktop title']),
          );
        }

        final conflict = desktop.sync.conflicts.single;
        final chosen = conflict.variants.singleWhere(
          (v) => v.value == 'Desktop title',
        );
        await desktop.sync.resolve(conflict, chosen.operationId);
        await until(
          () =>
              phone.sync.conflicts.isEmpty && phone.drained && desktop.drained,
        );
        expect(phone.store.notes().single.title, 'Desktop title');
        expect(phone.store.notes().single.body, 'Latest offline edit');
        expect(localQueue(), isEmpty);
        expect(db.select('SELECT 1 FROM sync_replacements'), isEmpty);
        expect(await _serverQueue(phone), isEmpty);
        await phone.close();
        await desktop.close();
        await phone.trust.deleteProfile();
      }, _Loopback());
    },
    skip: credentials == null ? 'Run npm run test:client from backend/' : false,
    timeout: const Timeout(Duration(seconds: 90)),
  );
  test(
    'Re-enrolling the same journal after 31 days preserves offline edits and remote deletions',
    () {
      return HttpOverrides.runWithHttpOverrides(() async {
        final (phone, desktop) = await pairedJournals(
          credentials!,
          originKey: 'expiryOrigin',
        );
        final kept = phone.saveNote('Keep', 'Original');
        final removed = phone.saveNote('Remove', 'Previously shared');
        await phone.channel.enable();
        await desktop.channel.enable();
        await until(() => desktop.store.notes().length == 2 && phone.drained);
        final copy = desktop.store.notes().singleWhere(
          (n) => n.title == kept.title,
        );
        final oldId = desktop.trust.deviceId;
        expect(desktop.sync.deliveryStats.lastExchangeAt, isNotNull);
        desktop.channel.pause();
        desktop.saveNote(copy.title, 'Edited offline', id: copy.id);
        await desktop.close();
        phone.store.deleteNote(removed.id);
        await until(() => phone.sync.queuedCount == 1);
        await phone.close();

        // The original recipient and its queued deletion have both expired.
        expect(
          await _serverQueue(phone, expireFirst: true, expireSession: oldId),
          isEmpty,
        );
        await expectLater(
          desktop.trust.restore(),
          throwsA(AuthFailure.unauthorized),
        );
        final grant = await _loginGoogle(desktop.auth);
        expect(grant.profileId, phone.trust.profileId);
        expect(grant.deviceId, isNot(oldId));
        await desktop.trust.forget();
        await desktop.trust.rememberLogin(grant);
        await desktop.trust.registerForAccount();
        await phone.trust.refreshDevices();
        expect(phone.trust.verifiedPeerIds, [desktop.trust.deviceId]);
        expect(desktop.trust.verifiedPeerIds, [phone.trust.deviceId]);
        await desktop.reopen();
        expect(desktop.sync.enabled, isFalse);
        expect(desktop.store.notes(), hasLength(2));
        expect(desktop.store.noteById(copy.id)!.body, 'Edited offline');
        await desktop.channel.enable();
        expect(desktop.sync.deliveryStats.lastExchangeAt, isNull);
        await phone.reopen();

        await until(
          () =>
              phone.drained &&
              desktop.drained &&
              desktop.store.notes().length == 1 &&
              phone.store.noteById(kept.id)?.body == 'Edited offline',
        );
        for (final peer in [phone, desktop]) {
          final note = peer.store.notes().single;
          expect(note.id, peer == phone ? kept.id : copy.id);
          expect(note.title, kept.title);
          expect(note.body, 'Edited offline');
          expect(peer.sync.conflicts, isEmpty);
          expect(peer.sync.deliveryStats.lastExchangeAt?.isUtc, isTrue);
        }
        expect(await _serverQueue(phone), isEmpty);
        await desktop.close();
        await phone.close();
        await phone.trust.deleteProfile();
      }, _Loopback());
    },
    skip: credentials == null ? 'Run npm run test:client from backend/' : false,
    timeout: const Timeout(Duration(seconds: 90)),
  );
  test(
    'Both journals restart after SQLite commit before ACK and settle once in each direction',
    () {
      return HttpOverrides.runWithHttpOverrides(() async {
        final (phone, desktop) = await pairedJournals(
          credentials!,
          originKey: 'replayOrigin',
        );
        try {
          await phone.channel.enable();
          await desktop.channel.enable();
          for (final (sender, receiver) in [
            (phone, desktop),
            (desktop, phone),
          ]) {
            final day = DateTime(2027, 1, sender == phone ? 2 : 3);
            await until(
              () => [sender, receiver].every(
                (peer) =>
                    peer.channel.delivery.value == DeliveryState.online &&
                    peer.drained,
              ),
            );
            // The incoming revision is published after commit, before sending ACK.
            receiver.sync.incomingRevision.addListener(receiver.channel.pause);
            final id = sender.store.addPlan(
              PlanDraft(title: 'Walk', start: day, minutes: 600),
            );
            await until(
              () =>
                  receiver.channel.status.value.paused &&
                  sender.sync.queuedCount == 1,
            );
            final receivedId = receiver.store.plansBetween(day, day).single.id;
            expect(sender.sync.pendingFor(receiver.trust.deviceId), 1);
            await sender.close();
            await receiver.close();
            final op = (await _serverQueue(sender, acknowledged: false)).single;

            await receiver.reopen();
            expect(receiver.store.plansBetween(day, day).single.id, receivedId);
            await until(
              () async => (await _serverQueue(
                receiver,
                acknowledged: true,
              )).contains(op),
            );
            expect(receiver.sync.incomingRevision.value, 0);
            await sender.reopen();
            await until(() => sender.drained && receiver.drained);
            expect(await _serverQueue(sender), isEmpty);
            for (final (peer, other, localId) in [
              (sender, receiver, id),
              (receiver, sender, receivedId),
            ]) {
              final task = peer.store.plansBetween(day, day).single;
              expect(
                (task.id, task.plan.title, task.plan.minutes),
                (localId, 'Walk', 600),
              );
              expect(peer.sync.pendingFor(other.trust.deviceId), 0);
              expect(peer.sync.needsSettlement(other.trust.deviceId), isFalse);
              expect(peer.sync.queuedCount, 0);
              expect(peer.sync.conflicts, isEmpty);
            }
          }
        } finally {
          await phone.close();
          await desktop.close();
          await phone.trust.deleteProfile();
        }
      }, _Loopback());
    },
    skip: credentials == null ? 'Run npm run test:client from backend/' : false,
  );
}
