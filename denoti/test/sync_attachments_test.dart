import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/sync/change.dart';
import 'package:denoti/sync/journal_record.dart';
import 'package:flutter_test/flutter_test.dart';

typedef _Packet = (String, Uint8List);

const _limit = 5 * 1024 * 1024;
const _empty = (mood: null, note: '');
final _day = DateTime(2026, 12, 27);

DayAttachment _voice(Uint8List bytes) =>
    DayAttachment.create(AttachmentKind.voice, bytes, durationMs: 1234);
DayAttachment _ink(int value) => DayAttachment.create(
  AttachmentKind.ink,
  Uint8List.fromList([value, 0, 255]),
);

JournalRecord _record(_Packet packet) =>
    JournalRecord.decode(utf8.decode(packet.$2));

class _Client {
  _Client(this.id, String peer, {Directory? directory})
    : store = directory == null
          ? JournalStore.memory()
          : JournalStore.open(directory) {
    sync = store.openSync(
      profileId: _profile,
      deviceId: id,
      peers: () => [peer],
      supportsAttachments: (_) => compatible,
      seal: (target, operation, bytes) async {
        expect(target, peer);
        // Keep fragments intact until JournalSync receives the last one.
        _outgoing.add((operation, Uint8List.fromList(bytes)));
        return Uint8List(40);
      },
    );
    addTearDown(close);
  }

  static final _profile = SyncChange.uuid();
  final String id;
  final JournalStore store;
  late final JournalSync sync;
  final _outgoing = <_Packet>[];
  bool compatible = true;
  bool _closed = false;

  void close() {
    if (_closed) return;
    _closed = true;
    sync.close();
    store.close();
  }

  void save(List<DayAttachment> files, {String note = ''}) =>
      store.saveDay(_day, (mood: null, note: note), {}, attachments: files);

  List<DayAttachment> get files =>
      store.readAttachments(_day, _day)[_day] ?? [];
  Uint8List bytes(AttachmentKind kind) =>
      store.attachmentBytes(files.singleWhere((a) => a.kind == kind));

  Future<List<_Packet>> take() async {
    await sync.prepare();
    final result = [..._outgoing];
    _outgoing.clear();
    return result;
  }

  Future<bool> accept(_Client from, _Packet packet) =>
      sync.receive(from.id, packet.$1, packet.$2);

  Future<void> send(_Client other) async {
    for (final packet in await take()) {
      expect(await other.accept(this, packet), isTrue);
      expect(await other.accept(this, packet), isTrue);
    }
  }
}

void main() {
  late _Client mac, phone;
  final audio = Uint8List.fromList([0, 1, 2, 200, 255]);
  final next = DateTime(2026, 12, 28);
  setUp(() {
    final a = SyncChange.uuid(), b = SyncChange.uuid();
    mac = _Client(a, b);
    phone = _Client(b, a);
  });

  Future<void> optIn() async {
    for (final client in [mac, phone]) {
      await client.sync.enable();
      client.sync.setAttachmentsEnabled(true);
      await client.sync.prepare();
    }
  }

  test(
    'Each device must opt in and only saved media can leave the journal',
    () async {
      final voice = _voice(audio);
      mac.save([voice]);
      mac.store.writeDraft(next, DaySnapshot(attachments: [_ink(42)]));
      for (final client in [mac, phone]) {
        await client.sync.enable();
        expect(client.sync.attachmentsEnabled, isFalse);
        expect(await client.take(), isEmpty);
      }
      mac.sync.setAttachmentsEnabled(true);
      final packet = (await mac.take()).single;
      final record = _record(packet);
      expect(record.kind, 'attachment');
      expect(record.values(), {
        'day': '2026-12-27',
        'kind': 'voice',
        'media': jsonEncode([
          journalDigest(audio),
          1234,
          audio.length,
          base64.encode(audio),
        ]),
      });
      expect(record.encode(), isNot(contains(voice.id)));
      expect(await phone.accept(mac, packet), isFalse);
      expect(phone.store.readBetween(_day, next), isEmpty);
      expect(phone.store.readAttachments(_day, next), isEmpty);
      phone.sync.setAttachmentsEnabled(true);
      expect(await phone.take(), isEmpty);
      expect(await phone.accept(mac, packet), isTrue);
      expect(await phone.accept(mac, packet), isTrue);
      expect(phone.store.readBetween(_day, next), {_day: _empty});
      expect(phone.files.single.durationMs, 1234);
      expect(phone.bytes(AttachmentKind.voice), audio);
      expect(phone.store.readDraft(next), isNull);
      expect(await phone.take(), isEmpty);
      expect(
        mac.store.readDraft(next)!.attachments.single.kind,
        AttachmentKind.ink,
      );
    },
  );

  test(
    'Older devices get the text and an upgrade backfills both files once',
    () async {
      mac.compatible = false;
      mac.save([_voice(audio), _ink(3)], note: 'Text');
      await optIn();
      final text = (await mac.take()).single;
      expect(_record(text).kind, 'day');
      expect(await phone.accept(mac, text), isTrue);
      expect(phone.store.readBetween(_day, _day)[_day]?.note, 'Text');
      expect(phone.files, isEmpty);
      mac.compatible = true;
      final packets = await mac.take();
      expect(packets.map(_record).map((r) => r.kind), [
        'attachment',
        'attachment',
      ]);
      for (final packet in packets.reversed) {
        expect(await phone.accept(mac, packet), isTrue);
      }
      expect(phone.bytes(AttachmentKind.voice), audio);
      expect(phone.bytes(AttachmentKind.ink), [3, 0, 255]);
      expect(await mac.take(), isEmpty);
      expect(await phone.take(), isEmpty);
    },
  );

  test(
    'Opting out retires only pending media and keeps both local copies',
    () async {
      await optIn();
      mac.save([_voice(audio), _ink(3)], note: 'Keep');
      await mac.sync.prepare();
      expect(mac.sync.pendingCount, 3);
      mac.sync.setAttachmentsEnabled(false);
      await mac.sync.prepare();
      expect(mac.sync.pendingCount, 1);
      expect(mac.files, hasLength(2));
      expect(mac.store.readBetween(_day, _day)[_day]?.note, 'Keep');
    },
  );

  test('Re-enabling journal sync requires a new attachment opt-in', () async {
    await optIn();
    mac.save([_ink(8)]);
    await mac.send(phone);
    await mac.sync.disable();
    await mac.sync.enable();
    expect(mac.sync.attachmentsEnabled, isFalse);
    mac.save([_ink(9)]);
    expect(await mac.take(), isEmpty);
    expect(phone.bytes(AttachmentKind.ink), [8, 0, 255]);
    mac.sync.setAttachmentsEnabled(true);
    await mac.send(phone);
    expect(phone.bytes(AttachmentKind.ink), [9, 0, 255]);
  });

  test('Voice and ink travel independently and an old replay cannot restore either file', () async {
    await optIn();
    mac.save([_voice(audio)]);
    phone.save([_ink(4)]);
    final first = (await mac.take()).single;
    expect(await phone.accept(mac, first), isTrue);
    await phone.send(mac);
    for (final device in [mac, phone]) {
      expect(device.files, hasLength(2));
      expect(device.bytes(AttachmentKind.voice), audio);
      expect(device.bytes(AttachmentKind.ink), [4, 0, 255]);
      expect(device.sync.conflicts, isEmpty);
    }
    final ink = phone.files.singleWhere((a) => a.kind == AttachmentKind.ink);
    phone.save([ink]);
    await phone.send(mac);
    expect(mac.files.single.kind, AttachmentKind.ink);
    expect(
      await phone.sync.receive(mac.id, SyncChange.uuid(), first.$2),
      isTrue,
    );
    expect(phone.files.single.kind, AttachmentKind.ink);
    mac.store.deleteDay(_day);
    await mac.send(phone);
    expect(phone.files, isEmpty);
    expect(phone.store.readBetween(_day, _day), isEmpty);
  });

  test(
    'Replacement and deletion preserve a draft sharing the original bytes',
    () async {
      await optIn();
      mac.save([_ink(1)]);
      await mac.send(phone);
      final local = phone.files.single;
      final draft = DaySnapshot(
        entry: (mood: 3, note: 'Draft'),
        attachments: [local],
      );
      phone.store.writeDraft(_day, draft);
      mac.save([_ink(2)]);
      await mac.send(phone);
      expect(phone.bytes(AttachmentKind.ink), [2, 0, 255]);
      expect(phone.store.attachmentBytes(local), [1, 0, 255]);
      mac.save([]);
      await mac.send(phone);
      expect(phone.files, isEmpty);
      expect(phone.store.readDraft(_day)!.sameAs(draft), isTrue);
      expect(phone.store.attachmentBytes(local), [1, 0, 255]);
      expect(await phone.take(), isEmpty);
      phone.store.discardDraft(_day);
      expect(() => phone.store.attachmentBytes(local), throwsStateError);
    },
  );

  test(
    'Bad metadata, length, encoding or digest cannot replace a saved file',
    () async {
      await optIn();
      mac.save([_ink(5)]);
      final original = (await mac.take()).single;
      expect(await phone.accept(mac, original), isTrue);
      final before = phone.files.single;
      mac.save([_ink(6)]);
      final valid = (await mac.take()).single;
      final record = _record(valid);
      final bytes = mac.bytes(AttachmentKind.ink);
      final digest = journalDigest(bytes);
      final data = base64.encode(bytes);
      final invalid = <JournalFields>[
        {'day': '2026-02-30'},
        {'day': '2026-12-28'},
        {'kind': 'voice'},
        {'kind': 'unknown'},
        {'media': null},
        {'media': '[]'},
        {
          'media': jsonEncode([digest, 1, bytes.length, data]),
        },
        {
          'media': jsonEncode([digest, 0, bytes.length + 1, data]),
        },
        {
          'media': jsonEncode([digest, 0, bytes.length, '***']),
        },
        {
          'media': jsonEncode([journalDigest(audio), 0, bytes.length, data]),
        },
        {
          'media': jsonEncode([
            digest,
            0,
            bytes.length,
            base64.encode([7, 0, 255]),
          ]),
        },
      ];
      for (final patch in invalid) {
        final malformed = record.edit(mac.id, patch);
        expect(
          await phone.sync.receive(mac.id, valid.$1, malformed.bytes()),
          isFalse,
        );
        expect(phone.store.readAttachments(_day, next), {
          _day: [before],
        });
        expect(phone.store.attachmentBytes(before), [5, 0, 255]);
        expect(phone.sync.conflicts, isEmpty);
      }
      expect(await phone.accept(mac, valid), isTrue);
      expect(phone.bytes(AttachmentKind.ink), bytes);
    },
  );

  test('A 5 MiB recording resumes after restart and commits only after the last valid part', () async {
    final directory = Directory.systemTemp.createTempSync('denoti_media_');
    addTearDown(() => directory.deleteSync(recursive: true));
    phone.close();
    phone = _Client(phone.id, mac.id, directory: directory);
    await optIn();
    final payload = Uint8List(_limit)
      ..[0] = 42
      ..[_limit - 1] = 99;
    mac.save([_voice(payload)]);
    final parts = await mac.take();
    expect(mac.sync.oversizedAttachmentCount, 0);
    expect(parts.length, greaterThan(2));
    for (final (_, bytes) in parts) {
      expect(bytes.length, lessThanOrEqualTo(65536));
      expect(ascii.decode(bytes.sublist(0, 3)), 'D3/');
    }
    expect(await phone.accept(mac, parts.last), isFalse);
    expect(await phone.accept(mac, parts.first), isTrue);
    expect(await phone.accept(mac, parts.first), isTrue);
    expect(phone.files, isEmpty);
    phone.close();
    phone = _Client(phone.id, mac.id, directory: directory);
    expect(phone.sync.enabled, isTrue);
    expect(phone.sync.attachmentsEnabled, isTrue);
    for (final packet in parts.skip(1).take(parts.length - 2)) {
      expect(await phone.accept(mac, packet), isTrue);
    }
    expect(phone.store.readBetween(_day, _day), isEmpty);
    final (operation, bytes) = parts.last;
    final damaged = Uint8List.fromList(bytes)..[bytes.length - 1] ^= 1;
    expect(await phone.sync.receive(mac.id, operation, damaged), isFalse);
    expect(phone.files, isEmpty);
    expect(await phone.accept(mac, parts.last), isTrue);
    expect(await phone.accept(mac, parts.last), isTrue);
    final received = phone.bytes(AttachmentKind.voice);
    expect(received.length, _limit);
    expect(journalDigest(received), journalDigest(payload));
    expect(phone.files.single.durationMs, 1234);
    phone.close();
    phone = _Client(phone.id, mac.id, directory: directory);
    expect(
      journalDigest(phone.bytes(AttachmentKind.voice)),
      journalDigest(payload),
    );
    expect(await phone.take(), isEmpty);
  }, timeout: const Timeout(Duration(seconds: 90)));

  test('Unstarted fragments can be retried after consent returns', () async {
    await optIn();
    final payload = Uint8List(70000)..[999] = 17;
    mac.save([_voice(payload)]);
    final parts = await mac.take();
    expect(parts.length, greaterThan(1));
    phone.sync.setAttachmentsEnabled(false);
    expect(await phone.accept(mac, parts.first), isFalse);
    phone.sync.setAttachmentsEnabled(true);
    for (final packet in parts) {
      expect(await phone.accept(mac, packet), isTrue);
    }
    expect(phone.bytes(AttachmentKind.voice), payload);
  });

  test(
    'Only the unacknowledged part is needed when consent is restored',
    () async {
      await optIn();
      mac.save([_voice(Uint8List(70000))]);
      final parts = await mac.take();
      expect(parts, hasLength(2));
      expect(await phone.accept(mac, parts.first), isTrue);
      phone.sync.setAttachmentsEnabled(false);
      expect(await phone.accept(mac, parts.last), isFalse);
      expect(phone.store.readBetween(_day, _day), isEmpty);
      phone.sync.setAttachmentsEnabled(true);
      expect(await phone.accept(mac, parts.last), isTrue);
      expect(await phone.accept(mac, parts.last), isTrue);
      expect(phone.bytes(AttachmentKind.voice).length, 70000);
      mac.save([_voice(Uint8List(70001))]);
      await mac.send(phone);
      expect(phone.bytes(AttachmentKind.voice).length, 70001);
    },
  );

  test('An oversized local file is excluded without blocking the other kind or text', () async {
    await optIn();
    final big = _voice(Uint8List(_limit + 1));
    mac.save([big]);
    expect(await mac.take(), isEmpty);
    expect(mac.sync.oversizedAttachmentCount, 1);
    mac.save([big, _ink(4)], note: 'Text');
    await mac.send(phone);
    expect(phone.store.readBetween(_day, _day)[_day]?.note, 'Text');
    expect(phone.files.single.kind, AttachmentKind.ink);
    expect(phone.sync.oversizedAttachmentCount, 0);
    phone.save([...phone.files, _voice(audio)], note: 'Text');
    await phone.send(mac);
    expect(mac.bytes(AttachmentKind.voice).length, _limit + 1);
    expect(mac.sync.oversizedAttachmentCount, 1);
  });

  test(
    'An oversized replacement withdraws the old attachment from its peer',
    () async {
      await optIn();
      mac.save([_voice(audio)]);
      await mac.send(phone);
      expect(phone.bytes(AttachmentKind.voice), audio);
      mac.save([_voice(Uint8List(_limit + 1))]);
      await mac.send(phone);
      expect(phone.files, isEmpty);
      expect(mac.sync.oversizedAttachmentCount, 1);
      mac.save([_voice(audio)]);
      await mac.send(phone);
      expect(phone.bytes(AttachmentKind.voice), audio);
      expect(mac.sync.oversizedAttachmentCount, 0);
    },
  );

  test(
    'Concurrent changes to one drawing resolve without changing the voice note',
    () async {
      await optIn();
      mac.save([_voice(audio), _ink(1)]);
      await mac.send(phone);
      for (final device in [mac, phone]) {
        final voice = device.files.singleWhere(
          (file) => file.kind == AttachmentKind.voice,
        );
        device.save([voice, _ink(device == mac ? 2 : 3)]);
      }
      await phone.sync.prepare();
      await mac.send(phone);
      await phone.send(mac);
      for (final device in [mac, phone]) {
        final conflict = device.sync.conflicts.single;
        expect(conflict.kind, 'attachment');
        expect(conflict.field, 'media');
        expect(conflict.variants, hasLength(2));
      }
      final conflict = phone.sync.conflicts.single;
      final winner = conflict.variants.singleWhere((v) => v.deviceId == mac.id);
      await phone.sync.resolve(conflict, winner.operationId);
      await phone.send(mac);
      for (final device in [mac, phone]) {
        expect(device.sync.conflicts, isEmpty);
        expect(device.bytes(AttachmentKind.ink), [2, 0, 255]);
        expect(device.bytes(AttachmentKind.voice), audio);
      }
    },
  );

  for (final keep in [true, false]) {
    test(
      'Concurrent removal and replacement resolve to ${keep ? 'keep' : 'delete'} after renewed consent',
      () async {
        await optIn();
        mac.save([_ink(1)]);
        await mac.send(phone);
        mac.save([]);
        phone.save([_ink(2)]);
        await phone.sync.prepare();
        await mac.send(phone);
        await phone.send(mac);
        for (final client in [mac, phone]) {
          final conflict = client.sync.conflicts.single;
          expect(conflict.kind, 'attachment');
          expect(conflict.field, 'deleted');
          expect(
            conflict.variants.map((v) => v.value),
            unorderedEquals(['1', '0']),
          );
        }

        // Resolve on the device where the local change lost.
        final resolver = keep ? mac : phone;
        final other = keep ? phone : mac;
        String choice(SyncConflict conflict) => conflict.variants
            .singleWhere((v) => v.deviceId == other.id)
            .operationId;
        final stale = resolver.sync.conflicts.single;
        resolver.sync.setAttachmentsEnabled(false);
        expect(resolver.sync.conflicts, isEmpty);
        await expectLater(
          resolver.sync.resolve(stale, choice(stale)),
          throwsStateError,
        );
        resolver.sync.setAttachmentsEnabled(true);
        final current = resolver.sync.conflicts.single;
        await resolver.sync.resolve(current, choice(current));
        final result = (await resolver.take()).single;
        final record = _record(result);
        final flag = record.heads['deleted']!.single;
        final media = record.heads['media']!.single;
        expect(flag.value, keep ? '0' : '1');
        expect(media.value, keep ? isNotNull : isNull);
        expect(media.id, flag.id);
        expect(media.device, flag.device);
        expect(media.clock, flag.clock);
        expect(await other.accept(resolver, result), isTrue);
        for (final client in [mac, phone]) {
          expect(client.sync.conflicts, isEmpty);
          if (keep) {
            expect(client.bytes(AttachmentKind.ink), [2, 0, 255]);
          } else {
            expect(client.files, isEmpty);
            expect(client.store.readBetween(_day, _day), isEmpty);
          }
        }
      },
    );
  }
}
