import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/sync/change.dart';
import 'package:denoti/sync/journal_record.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

// Each report row has a name, one or more field lists, and a description.
Map<String, List<String>> _inventory(String header) {
  final lines = File('../docs/sync-coverage.md').readAsLinesSync();
  final names = RegExp(r'`(\w+)`');
  final result = <String, List<String>>{};
  var reading = false;
  for (final line in lines) {
    if (line.startsWith('| $header |')) {
      reading = true;
      continue;
    }
    if (!line.startsWith('|')) reading = false;
    if (!reading || !line.startsWith('| `')) continue;
    final cells = line.substring(1, line.length - 1).split('|');
    final name = names.firstMatch(cells.first)!.group(1)!;
    expect(result, isNot(contains(name)), reason: 'Duplicate row for $name');
    result[name] = [
      for (final cell in cells.sublist(1, cells.length - 1))
        for (final match in names.allMatches(cell)) match.group(1)!,
    ];
  }
  return result;
}

void main() {
  test('New record kinds keep the priorities stored by build 94', () {
    expect(journalFields.keys.skip(23).take(5), [
      'preference',
      'noteFolder',
      'noteFiling',
      'noteSort',
      'noteFolderColor',
    ]);
  });

  test(
    'Every journal column has exactly one coverage classification',
    () async {
      final dir = Directory.systemTemp.createTempSync('denoti-coverage-');
      addTearDown(() => dir.deleteSync(recursive: true));
      final store = JournalStore.open(dir);
      addTearDown(store.close);
      final day = DateTime(2026, 12, 26);
      store.localJournalGeneration(create: true);
      store.setThemeKey('moon');
      store.setHolidayThemesEnabled(true);
      store.setNoteSort('all', NoteSort.name);
      expect(store.setAreaClosed('work', day, true, now: day), isTrue);
      final sync = store.openSync(
        profileId: SyncChange.uuid(),
        deviceId: SyncChange.uuid(),
        peers: () => const [],
        seal: (_, _, _) async => fail('No peers in the schema check'),
      );
      addTearDown(sync.close);
      await sync.enable(waitForPeer: true);

      final db = sqlite3.open(
        '${dir.path}/denoti.sqlite',
        mode: OpenMode.readOnly,
      );
      addTearDown(db.close);
      expect(db.userVersion, 16);
      final columns = <String, List<String>>{};
      for (final row in db.select("""
        SELECT t.name AS tbl, c.name AS col
        FROM sqlite_schema t JOIN pragma_table_xinfo(t.name) c
        WHERE t.type = 'table' AND t.name NOT GLOB 'sqlite_*'
        ORDER BY t.name, c.cid
      """)) {
        (columns[row['tbl'] as String] ??= []).add(row['col'] as String);
      }
      final inventory = _inventory('SQLite');
      final summary = File('../docs/sync-coverage.md').readAsStringSync();
      final columnCount = columns.values.expand((names) => names).length;
      expect(
        summary,
        contains('| **Разом** | **${columns.length}** | **$columnCount** |'),
      );
      expect(inventory.keys, unorderedEquals(columns.keys));
      for (final entry in columns.entries) {
        expect(
          inventory[entry.key],
          unorderedEquals(entry.value),
          reason: entry.key,
        );
      }
    },
  );

  test('The audit lists all record kinds and their exact v2 fields', () {
    final inventory = _inventory('JournalRecord');
    final summary = File('../docs/sync-coverage.md').readAsStringSync();
    final fieldCount = journalFields.values.expand((fields) => fields).length;
    expect(
      summary,
      contains(
        RegExp('визначає ${journalFields.length} тип(?:и|ів)? і $fieldCount '),
      ),
    );
    expect(inventory.keys, unorderedEquals(journalFields.keys));
    for (final entry in journalFields.entries) {
      expect(
        inventory[entry.key],
        unorderedEquals(entry.value),
        reason: entry.key,
      );
    }
  });
}
