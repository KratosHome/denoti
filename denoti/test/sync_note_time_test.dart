import 'dart:typed_data';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/sync/change.dart';
import 'package:flutter_test/flutter_test.dart';

class _Device {
  _Device(String profile, this.id, List<String> ids) {
    sync = store.openSync(
      profileId: profile,
      deviceId: id,
      peers: () => ids.where((other) => other != id).toList(),
      seal: (target, op, bytes) async {
        (_packets[target] ??= []).add((op, Uint8List.fromList(bytes)));
        return Uint8List(40);
      },
    );
    addTearDown(() {
      sync.close();
      store.close();
    });
  }

  final String id;
  final store = JournalStore.memory();
  late final JournalSync sync;
  final _packets = <String, List<(String, Uint8List)>>{};

  Future<void> deliver(_Device peer, {bool reverse = false}) async {
    final packets = _packets.remove(peer.id)!;
    for (final (op, bytes) in reverse ? packets.reversed : packets) {
      expect(await peer.sync.receive(id, op, bytes), isTrue);
      expect(await peer.sync.receive(id, op, bytes), isTrue);
    }
  }
}

// Separate author timestamps even when the host clock has coarse resolution.
Future<void> _after(DateTime stamp) async {
  while (!DateTime.now().isAfter(stamp)) {
    await Future<void>.delayed(const Duration(milliseconds: 1));
  }
}

void main() {
  late _Device mac, phone, tablet;
  setUp(() async {
    final profile = SyncChange.uuid();
    final ids = List.generate(3, (_) => SyncChange.uuid());
    [mac, phone, tablet] = [for (final id in ids) _Device(profile, id, ids)];
    for (final device in [mac, phone, tablet]) {
      await device.sync.enable();
    }
  });

  test(
    'Opposite delivery orders preserve the same newest-first list',
    () async {
      final first = mac.store.saveNote(
        title: 'A',
        body: 'First',
        links: const NoteLinks(),
      );
      await mac.sync.prepare();
      await _after(first.updatedAt);
      final second = mac.store.saveNote(
        title: 'B',
        body: 'Second',
        links: const NoteLinks(),
      );
      await mac.sync.prepare();
      await mac.deliver(phone);
      await mac.deliver(tablet, reverse: true);
      for (final device in [mac, phone, tablet]) {
        expect(device.store.notes().map((n) => (n.title, n.updatedAt)), [
          ('B', second.updatedAt),
          ('A', first.updatedAt),
        ]);
        expect(device.sync.conflicts, isEmpty);
      }
    },
  );

  test(
    'A late offline edit keeps its original time through stale replay',
    () async {
      final original = mac.store.saveNote(
        title: 'A',
        body: 'Original',
        links: const NoteLinks(),
      );
      await mac.sync.prepare();
      await mac.deliver(phone);
      await _after(original.updatedAt);
      final edit = phone.store.saveNote(
        id: phone.store.notes().single.id,
        title: 'A',
        body: 'Offline',
        links: const NoteLinks(),
      );
      await _after(edit.updatedAt);
      final later = mac.store.saveNote(
        title: 'B',
        body: 'Later',
        links: const NoteLinks(),
      );
      await mac.sync.prepare();
      // The phone only reconnects after B was created. The third device
      // receives the newer version of A before the original ever arrives.
      await phone.sync.prepare();
      await phone.deliver(mac);
      await phone.deliver(tablet);
      await mac.deliver(phone);
      await mac.deliver(tablet);
      for (final device in [mac, phone, tablet]) {
        expect(device.store.notes().map((n) => (n.body, n.updatedAt)), [
          ('Later', later.updatedAt),
          ('Offline', edit.updatedAt),
        ]);
        expect(device.sync.conflicts, isEmpty);
      }
    },
  );

  test('Pins and link-only saves leave the text timestamp unchanged', () async {
    final original = mac.store.saveNote(
      title: 'A',
      body: 'Original',
      links: const NoteLinks(),
    );
    await mac.sync.prepare();
    await mac.deliver(phone);
    await mac.deliver(tablet);
    await _after(original.updatedAt);
    final id = phone.store.notes().single.id;
    final day = DateTime(2026, 12, 29);
    phone.store.setNotePinned(id, true);
    phone.store.setNoteDay(id, day, linked: true);
    final links = NoteLinks(days: [day], areas: ['sport']);
    phone.store.saveNote(
      id: id,
      title: original.title,
      body: original.body,
      links: links,
    );
    await phone.sync.prepare();
    await phone.deliver(mac);
    await phone.deliver(tablet);
    for (final device in [mac, phone, tablet]) {
      final note = device.store.notes().single;
      expect(note.pinned, isTrue);
      expect(note.links, links);
      expect(note.updatedAt, original.updatedAt);
      expect(device.sync.conflicts, isEmpty);
    }
  });
}
