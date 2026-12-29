import 'dart:convert';

import 'package:cryptography/cryptography.dart' show Sha256;

import '../data/journal_store.dart';
import 'health_access.dart';

/// Device-only decisions. A profile, a restored diary and a different health
/// category must never be able to read or reset each other's choices.
abstract base class HealthChoiceJournal {
  const HealthChoiceJournal(this.store, this.profile, this._type);

  final JournalStore store;
  final String profile;
  final HealthType _type;
  static const readTimeout = Duration(seconds: 15);

  String get _suffix => switch (_type) {
    HealthType.sleep => 'SleepChoices',
    HealthType.workouts => 'WorkoutChoices',
  };

  Future<String?> _scope({bool create = false}) async {
    final generation = store.localJournalGeneration(create: create);
    if (generation == null) return null;
    final digest = await Sha256().hash(
      utf8.encode('denoti.${_type.name}.v1/$generation/$profile'),
    );
    return digest.bytes
        .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
        .join();
  }

  String _day(DateTime day) => day.toIso8601String().split('T').first;

  Future<Map<String, String>> readValues(DateTime day) async {
    final scope = await _scope();
    if (scope == null) return const {};
    final raw = await HealthAccess.channel
        .invokeMapMethod<String, String>('read$_suffix', {
          'scope': scope,
          'day': _day(day),
        })
        .timeout(readTimeout);
    if (raw == null) throw const FormatException();
    return raw;
  }

  Future<void> writeValues(DateTime day, Map<String, String> entries) async {
    final scope = await _scope(create: entries.isNotEmpty);
    if (scope == null && entries.isEmpty) return;
    if (scope == null) throw StateError('Journal unavailable');
    await HealthAccess.channel.invokeMethod<void>('write$_suffix', {
      'scope': scope,
      'day': _day(day),
      'choices': entries,
    });
  }

  Future<void> clearDay(DateTime day) => writeValues(day, const {});

  Future<void> clear() async {
    final scope = await _scope();
    if (scope == null) return;
    await HealthAccess.channel.invokeMethod<void>('clear$_suffix', {
      'scope': scope,
    });
  }
}
