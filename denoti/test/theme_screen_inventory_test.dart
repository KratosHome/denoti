import 'dart:io';

import 'package:denoti/ui/tabs.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/theme_screen_inventory.dart';

// Count explicit call sites per file and API, without depending on line numbers.
// Matching the inventory does not mean a page was reached or its pixels reviewed.
final _trivia = RegExp(
  r'//[^\n]*|/\*[\s\S]*?\*/|'
  r'"""[\s\S]*?"""|'
  r"'''[\s\S]*?'''|"
  r'"(?:\\.|[^"\\])*"|'
  r"'(?:\\.|[^'\\])*'",
);

final _navigation = RegExp(
  r'\b('
  r'show(?:Dialog|AdaptiveDialog|GeneralDialog|CupertinoDialog|'
  r'ModalBottomSheet|CupertinoModalPopup|BottomSheet|DatePicker|'
  r'DateRangePicker|TimePicker|Menu|Search|AboutDialog|LicensePage)|'
  r'MaterialPageRoute|CupertinoPageRoute|PageRouteBuilder|RawDialogRoute|'
  r'DialogRoute|ModalBottomSheetRoute|GoRoute|PopupMenuButton|DropdownButton|'
  r'MenuAnchor|DropdownMenu|OverlayEntry|'
  r'(?:push|restorablePush)(?:Named|ReplacementNamed|Replacement)?'
  r'(?:AndRemoveUntil)?|'
  r'_sheet|_actions|_choose'
  r')\s*(?:<[\w\s,.?<>]+>)?\s*\(',
);

Iterable<String> _calls(String file, String source) sync* {
  final code = source.replaceAll(_trivia, ' ');
  for (final match in _navigation.allMatches(code)) {
    final api = match[1]!;
    if (api.startsWith('_')) {
      // Four generic sheet builders group several different destinations.
      const wrappers = {
        'ui/plan_actions': '_actions',
        'ui/insights': '_choose',
        'ui/area_settings': '_sheet',
        'ui/area_preview': '_sheet',
        'ui/period_history': '_sheet',
      };
      if (wrappers[file] != api) continue;
      final prefix = code.substring(
        code.lastIndexOf('\n', match.start) + 1,
        match.start,
      );
      if (prefix.trimLeft().startsWith('Future<')) continue;
    }
    yield '$file:$api';
  }
}

void main() {
  test('Screen IDs, scenario anchors and corresponding tests are present', () {
    final rows = readThemeScreens();
    expect(rows, isNotEmpty);
    final ids = <String>{};
    for (final row in rows) {
      expect(row.id, matches(RegExp(r'^[a-z][a-z0-9]*(-[a-z0-9]+)*$')));
      expect(ids.add(row.id), isTrue, reason: 'Duplicate screen ${row.id}');
      final source = File('lib/${row.file}.dart');
      expect(source.existsSync(), isTrue, reason: '${row.id} → ${source.path}');
      if (row.entry.startsWith('#')) {
        final symbol = RegExp.escape(row.entry.substring(1));
        expect(
          source.readAsStringSync(),
          matches(RegExp('\\b$symbol\\b')),
          reason: '${row.id} → ${row.entry}',
        );
      }
      final test = File('test/${row.test}_test.dart');
      expect(test.existsSync(), isTrue, reason: '${row.id} → ${test.path}');
    }
    final tabs = rows.where((s) => s.entry == 'tab').map((s) => s.id).toList();
    expect(tabs, hasLength(JournalTabs.items.length));
    final shell = File('lib/ui/journal_shell.dart').readAsStringSync();
    final names = RegExp(r'enum\s+_Tab\s*\{([^}]+)\}')
        .firstMatch(shell.replaceAll(_trivia, ' '))![1]!;
    expect(
      tabs,
      names.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty),
    );
  });

  test('Map each explicit navigation, dialog, sheet and picker call', () {
    final delta = <String, int>{};
    void adjust(String key, int amount) =>
        delta.update(key, (n) => n + amount, ifAbsent: () => amount);
    for (final row in readThemeScreens()) {
      if (row.entry.startsWith('#') || row.entry == 'tab') continue;
      for (final api in row.entry.split('+')) {
        if (api == 'page') {
          adjust('${row.file}:MaterialPageRoute', -1);
          adjust('${row.file}:push', -1);
        } else {
          adjust('${row.file}:$api', -1);
        }
      }
    }
    final files = Directory('lib')
        .listSync(recursive: true, followLinks: false);
    for (final file in files.whereType<File>()) {
      final path = file.path.replaceAll(r'\', '/');
      if (!path.endsWith('.dart') || path.startsWith('lib/l10n/')) continue;
      final name = path.substring(4, path.length - 5);
      for (final key in _calls(name, file.readAsStringSync())) {
        adjust(key, 1);
      }
    }
    delta.removeWhere((_, n) => n == 0);
    expect(
      delta,
      isEmpty,
      reason:
          'Update ../docs/theme-screens.md. '
          'Positive = missing entries, negative = stale entries.',
    );
  });

  test(
    'Inventory ignores sample text and retains repeated and multiline calls',
    () {
      expect(
        _calls('demo', r'''
      // showDialog<bool>(...)
      /* Navigator.pushNamed(...) */
      final label = 'showMenu(...)';
      final body = "showModalBottomSheet<int>(context)";
      await showDialog<
        Map<String, List<int>>
      >(context: context);
      await showDialog(context: context);
      Navigator.of(context).pushNamed('/next');
    '''),
        ['demo:showDialog', 'demo:showDialog', 'demo:pushNamed'],
      );
    },
  );
}
