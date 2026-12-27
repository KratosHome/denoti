import 'dart:io';

/// The Markdown table is both the human review checklist and the ID registry.
/// A row describes a capture target, not proof that it was captured.
typedef ThemeScreen = ({
  String id,
  String file,
  String entry,
  String action,
  String states,
  String test,
});

List<ThemeScreen> readThemeScreens() {
  final inventory = File('../docs/theme-screens.md');
  final screens = <ThemeScreen>[];
  for (final line in inventory.readAsLinesSync()) {
    if (!line.startsWith('| `')) continue;
    final fields = line
        .split('|')
        .skip(1)
        .map((v) => v.trim().replaceAll('`', ''))
        .toList();
    if (fields.length != 6 ||
        fields.last.isNotEmpty ||
        fields.take(5).any((v) => v.isEmpty) ||
        fields[1].split(':').length != 2) {
      throw FormatException('Invalid theme screen row', line);
    }
    final [file, entry] = fields[1].split(':');
    screens.add((
      id: fields[0],
      file: file,
      entry: entry,
      action: fields[2],
      states: fields[3],
      test: fields[4],
    ));
  }
  return screens;
}

Set<String> themeScreenIds() => readThemeScreens().map((s) => s.id).toSet();
