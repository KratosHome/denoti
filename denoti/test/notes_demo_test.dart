import 'package:denoti/data/journal_store.dart';
import 'package:flutter_test/flutter_test.dart';

import 'notes_demo.dart';

void main() {
  test(
    'Notes demo covers nested folders, unfiled notes and multiple days once',
    () {
      final store = JournalStore.memory();
      addTearDown(store.close);
      final today = DateTime(2026, 12, 28);
      seedNotesDemo(store, today);
      expect(store.noteFolders(), hasLength(12));
      expect(store.notes(), hasLength(27));
      expect(store.noteFolderIds(), hasLength(24));
      expect(store.noteFolders().map((f) => f.color).toSet(), {
        0,
        1,
        2,
        3,
        null,
      });
      expect(store.notes(day: today), hasLength(7));
      expect(() => seedNotesDemo(store, today), throwsStateError);
      expect(store.notes(), hasLength(27));
    },
  );
}
