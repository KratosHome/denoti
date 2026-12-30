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
    final generation = create
        ? store.localJournalGeneration(create: true)
        : store.withoutBusyWait(store.localJournalGeneration);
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

  Future<DateTime?> firstChoiceDay() async {
    final scope = await _scope();
    if (scope == null) return null;
    final raw = await HealthAccess.channel
        .invokeMapMethod<String, String>('first${_suffix}Day', {'scope': scope})
        .timeout(readTimeout);
    if (raw == null) throw const FormatException();
    if (raw.isEmpty) return null;
    final value = raw['day'];
    final date = DateTime.tryParse(value ?? '');
    if (raw.length != 1 ||
        date == null ||
        date.year < 1 ||
        date.year > 9999 ||
        _day(date) != value) {
      throw const FormatException();
    }
    return date;
  }

  Future<Map<DateTime, Map<String, String>>> readAcceptedBetween(
    DateTime first,
    DateTime last,
  ) async {
    // Count calendar dates, including a leap year or a clock change.
    final start = DateTime.utc(first.year, first.month, first.day);
    final end = DateTime.utc(last.year, last.month, last.day);
    if (first.year < 1 ||
        last.year > 9999 ||
        end.isBefore(start) ||
        end.difference(start).inDays >= 366) {
      throw ArgumentError('Invalid date range');
    }
    final scope = await _scope();
    if (scope == null) return const {};
    final from = _day(first);
    final through = _day(last);
    final raw = await HealthAccess.channel
        .invokeMethod<Object?>('read${_suffix}Range', {
          'scope': scope,
          'first': from,
          'last': through,
        })
        .timeout(readTimeout);
    if (raw is! Map<Object?, Object?>) throw const FormatException();
    final result = <DateTime, Map<String, String>>{};
    for (final entry in raw.entries) {
      final key = entry.key;
      final choices = entry.value;
      if (key is! String ||
          key.compareTo(from) < 0 ||
          key.compareTo(through) > 0 ||
          choices is! Map<Object?, Object?>) {
        throw const FormatException();
      }
      final day = DateTime.tryParse(key);
      if (day == null || _day(day) != key) throw const FormatException();
      final accepted = <String, String>{};
      for (final choice in choices.entries) {
        final id = choice.key;
        final value = choice.value;
        if (value == 'skipped') continue;
        if (id is! String || value is! String || !_validChoice(id, value)) {
          throw const FormatException();
        }
        accepted[id] = value;
      }
      if (accepted.isNotEmpty) result[day] = Map.unmodifiable(accepted);
    }
    return Map.unmodifiable(result);
  }

  bool _validChoice(String key, String value) {
    if (_type == HealthType.workouts) {
      return value == 'accepted' && key.trim().isNotEmpty && !key.contains(',');
    }
    if (value != 'night' && value != 'nap') return false;
    var previous = '';
    for (final id in key.split(',')) {
      if (id.trim() != id || id.compareTo(previous) <= 0) return false;
      previous = id;
    }
    return true;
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
