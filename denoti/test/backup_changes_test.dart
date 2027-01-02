import 'package:denoti/data/journal_store.dart';
import 'package:denoti/sync/change.dart';
import 'package:flutter_test/flutter_test.dart';

import 'journal_test_client.dart';

void main() {
  final day = DateTime(2027, 1, 2);

  test('Only committed journal edits notify automatic backups', () async {
    final store = JournalStore.memory();
    addTearDown(store.close);
    var edits = 0;
    final changes = store.watchBackupChanges().listen((_) => edits++);
    addTearDown(changes.cancel);

    expect(
      () => store.saveDay(
        day,
        (mood: 4, note: 'Rolled back'),
        {'work': const AreaEntry(scale: AreaScale.points, rating: 99)},
      ),
      throwsRangeError,
    );
    store.setThemeKey('porcelain');
    await Future<void>.delayed(Duration.zero);
    expect(edits, 0);

    store.saveDay(
      day,
      (mood: 4, note: 'Saved'),
      {'work': const AreaEntry(scale: AreaScale.points, note: 'Done')},
    );
    await Future<void>.delayed(Duration.zero);
    expect(edits, 1);
    store.setAreaClosed('work', day, true, now: day);
    await Future<void>.delayed(Duration.zero);
    expect(edits, 2, reason: 'Changes to WITHOUT ROWID tables count');
    store.setAreaClosed('work', day, true, now: day);
    await Future<void>.delayed(Duration.zero);
    expect(edits, 2, reason: 'Ignored inserts are not edits');
    store.setAreaClosed('work', day, false, now: day);
    await Future<void>.delayed(Duration.zero);
    expect(edits, 3);
  });

  test(
    'Sync metadata and duplicate delivery do not count as journal edits',
    () async {
      final a = SyncChange.uuid(), b = SyncChange.uuid();
      final phone = JournalTestClient(a, b);
      final mac = JournalTestClient(b, a);
      await phone.sync.enable();
      await mac.sync.enable();
      var edits = 0;
      final changes = mac.store.watchBackupChanges().listen((_) => edits++);
      addTearDown(changes.cancel);
      await mac.sync.prepare();
      await Future<void>.delayed(Duration.zero);
      expect(edits, 0);
      phone.store.save(day, (mood: 4, note: 'From phone'));
      await phone.send(mac);
      await mac.sync.prepare();
      await Future<void>.delayed(Duration.zero);
      expect(edits, 1);
    },
  );

  test('Observers can detach, resume and outlive the connection', () async {
    final store = JournalStore.memory();
    var edits = 0;
    final first = store.watchBackupChanges().listen((_) => edits++);
    final second = store.watchBackupChanges().listen((_) => edits++);
    await first.cancel();
    store.save(day, (mood: 3, note: 'Saved'));
    await Future<void>.delayed(Duration.zero);
    expect(edits, 1);
    await second.cancel();
    store.save(day, (mood: 3, note: 'Inactive'));
    final next = store.watchBackupChanges().listen((_) => edits++);
    await Future<void>.delayed(Duration.zero);
    expect(edits, 1);
    store.save(day, (mood: 3, note: 'Resumed'));
    await Future<void>.delayed(Duration.zero);
    expect(edits, 2);
    final done = next.asFuture<void>();
    store.close();
    await done;
  });
}
