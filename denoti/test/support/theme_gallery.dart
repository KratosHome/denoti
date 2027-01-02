import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:denoti/build_info.dart';
import 'package:denoti/ui/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'theme_screen_inventory.dart';
import 'theme_stats_health_scenes.dart';

/// Keep only the checksums in Git. Full-resolution images stay in .local/audit.
class ThemeGallery {
  ThemeGallery(this.mode, this.names) {
    if (!['record', 'compare', 'holidays'].contains(mode)) {
      throw ArgumentError.value(mode, 'DENOTI_THEME_GALLERY');
    }
  }
  final String mode;
  final Map<String, String> names;
  final _finished = <String>{};
  final _hashes = <String, String>{};
  static final _baseline = File('test/goldens/theme-gallery.json');
  late final directory = Directory(
    '../.local/audit/$buildVersion/themes/$mode',
  );

  static Map<String, String> _expected() {
    final hashes = (jsonDecode(_baseline.readAsStringSync()) as Map)
        .cast<String, String>();
    // Older snapshots included Shchedryk in the standard gallery.
    hashes.removeWhere(
      (path, _) => path.split('/')[1] == AppTheme.shchedryk.name,
    );
    return hashes;
  }

  static void checkBaseline() =>
      _validate(_expected(), AppTheme.standard.map((theme) => theme.name));

  static void _validate(Map<String, String> hashes, Iterable<String> themes) {
    expect(themes, isNotEmpty);
    final ids = themeScreenIds();
    final sets = <String, Set<String>>{};
    for (final entry in hashes.entries) {
      final [platform, theme, file] = entry.key.split('/');
      expect(file, matches(r'^[a-z0-9-]+--[a-z0-9-]+\.png$'));
      expect(ids, contains(file.split('--').first));
      expect(base64Decode(entry.value), hasLength(32));
      sets.putIfAbsent('$platform/$theme', () => {}).add(file);
    }
    expect(sets, hasLength(themes.length * 2));
    for (final platform in ['macOS', 'iOS']) {
      final reference = sets['$platform/${themes.first}'];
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
      final otherPlatform = platform == 'macOS'
          ? {
              'app-filter',
              'phone-usage-date',
              'phone-usage-time',
              ...healthSceneIds,
            }
          : {'app-devices'};
      expect(
        reference!.map((file) => file.split('--').first).toSet(),
        equals(ids.difference(otherPlatform)),
        reason: platform,
      );
      for (final theme in themes) {
        expect(sets['$platform/$theme'], equals(reference));
      }
    }
  }

  Future<void> add(
    TargetPlatform platform,
    String theme,
    String id,
    String state,
    Uint8List png,
  ) async {
    final path = '${platform.name}/$theme/$id--$state.png';
    expect(path, matches(r'^[a-zA-Z]+/[a-zA-Z]+/[a-z0-9-]+--[a-z0-9-]+\.png$'));
    expect(_hashes, isNot(contains(path)));
    File('${directory.path}/$path')
      ..createSync(recursive: true)
      ..writeAsBytesSync(png);
    _hashes[path] = base64Encode((await Sha256().hash(png)).bytes);
  }

  void finish(TargetPlatform platform, String theme) =>
      _finished.add('${platform.name}/$theme');

  void verify() {
    expect(_finished, hasLength(names.length * 2));
    _validate(_hashes, names.keys);
    if (mode == 'holidays') {
      // The pilot must include every scenario of the standard gallery.
      final reference = _expected().keys.where(
        (p) => p.split('/')[1] == 'orbit',
      );
      for (final name in names.keys) {
        expect(
          _hashes.keys,
          containsAll(
            reference.map((p) => p.replaceFirst('/orbit/', '/$name/')),
          ),
        );
      }
    }
    final paths = _hashes.keys.toList()..sort();
    final expected = mode == 'compare' ? _expected() : _hashes;
    final changed = {
      ...paths,
      ...expected.keys,
    }.where((p) => expected[p] != _hashes[p]).toList();
    final data = jsonEncode({
      'version': buildVersion,
      'holidays': mode == 'holidays',
      'names': names,
      'titles': {for (final row in readThemeScreens()) row.id: row.action},
      'paths': paths,
      'changed': changed,
    }).replaceAll('<', r'\u003c');
    final template = File('test/support/theme_gallery.html').readAsStringSync();
    File('${directory.path}/index.html')
        .writeAsStringSync(template.replaceFirst('/*DATA*/', data));
    if (mode == 'record' || mode == 'holidays') {
      final sorted = {for (final p in paths) p: _hashes[p]};
      // Holiday captures are pending visual approval and never replace the
      // checked-in standard references.
      final output = mode == 'record'
          ? _baseline
          : File('${directory.path}/holiday-gallery.json');
      output
        ..createSync(recursive: true)
        ..writeAsStringSync(
          '${const JsonEncoder.withIndent("  ").convert(sorted)}\n',
        );
    } else {
      expect(changed, isEmpty, reason: 'See ${directory.path}/index.html');
    }
  }
}
