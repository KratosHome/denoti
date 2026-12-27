import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:denoti/build_info.dart';
import 'package:denoti/ui/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'theme_screen_inventory.dart';

/// Keep only the checksums in Git. Full-resolution images stay in .local/audit.
class ThemeGallery {
  ThemeGallery(this.mode) {
    if (!['record', 'compare'].contains(mode)) {
      throw ArgumentError.value(mode, 'DENOTI_THEME_GALLERY');
    }
  }
  final String mode;
  final _finished = <String>{};
  final _hashes = <String, String>{};
  static final _baseline = File('test/goldens/theme-gallery.json');
  late final directory = Directory(
    '../.local/audit/$buildVersion/themes/$mode',
  );

  static Map<String, String> _expected() =>
      (jsonDecode(_baseline.readAsStringSync()) as Map).cast<String, String>();

  static void checkBaseline() => _validate(_expected());

  static void _validate(Map<String, String> hashes) {
    final ids = themeScreenIds();
    final sets = <String, Set<String>>{};
    for (final entry in hashes.entries) {
      final [platform, theme, file] = entry.key.split('/');
      expect(file, matches(r'^[a-z0-9-]+--[a-z0-9-]+\.png$'));
      expect(ids, contains(file.split('--').first));
      expect(base64Decode(entry.value), hasLength(32));
      sets.putIfAbsent('$platform/$theme', () => {}).add(file);
    }
    expect(sets, hasLength(AppTheme.values.length * 2));
    for (final platform in ['macOS', 'iOS']) {
      final reference = sets['$platform/${AppTheme.orbit.name}'];
      expect(
        reference,
        containsAll([
          'welcome--first-launch.png',
          'day--entry.png',
          'theme-picker--from-day.png',
          'theme-picker--holidays.png',
          'theme-picker--from-settings.png',
          for (final tab in ['plans', 'notes', 'stats', 'apps', 'settings'])
            '$tab--overview.png',
        ]),
      );
      // The platform-specific usage controls have different native hosts.
      final otherPlatform = platform == 'macOS' ? 'app-filter' : 'app-devices';
      expect(
        reference!.map((file) => file.split('--').first).toSet(),
        equals(ids.difference({otherPlatform})),
        reason: platform,
      );
      for (final theme in AppTheme.values) {
        expect(sets['$platform/${theme.name}'], equals(reference));
      }
    }
  }

  Future<void> add(
    TargetPlatform platform,
    AppTheme theme,
    String id,
    String state,
    Uint8List png,
  ) async {
    final path = '${platform.name}/${theme.name}/$id--$state.png';
    expect(path, matches(r'^[a-zA-Z]+/[a-z]+/[a-z0-9-]+--[a-z0-9-]+\.png$'));
    expect(_hashes, isNot(contains(path)));
    File('${directory.path}/$path')
      ..createSync(recursive: true)
      ..writeAsBytesSync(png);
    _hashes[path] = base64Encode((await Sha256().hash(png)).bytes);
  }

  void finish(TargetPlatform platform, AppTheme theme) =>
      _finished.add('${platform.name}/${theme.name}');

  void verify() {
    expect(_finished, hasLength(AppTheme.values.length * 2));
    _validate(_hashes);
    final paths = _hashes.keys.toList()..sort();
    final expected = mode == 'compare' ? _expected() : _hashes;
    final changed = {
      ...paths,
      ...expected.keys,
    }.where((p) => expected[p] != _hashes[p]).toList();
    final data = jsonEncode({
      'version': buildVersion,
      'titles': {for (final row in readThemeScreens()) row.id: row.action},
      'paths': paths,
      'changed': changed,
    }).replaceAll('<', r'\u003c');
    final template = File('test/support/theme_gallery.html').readAsStringSync();
    File('${directory.path}/index.html')
        .writeAsStringSync(template.replaceFirst('/*DATA*/', data));
    if (mode == 'record') {
      final sorted = {for (final p in paths) p: _hashes[p]};
      _baseline
        ..createSync(recursive: true)
        ..writeAsStringSync(
          '${const JsonEncoder.withIndent("  ").convert(sorted)}\n',
        );
    } else {
      expect(changed, isEmpty, reason: 'See ${directory.path}/index.html');
    }
  }
}
