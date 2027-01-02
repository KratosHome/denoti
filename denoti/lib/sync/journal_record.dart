import 'dart:collection';
import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/dart.dart' show DartSha256;

import 'change.dart';

/// Full current field versions, not a history of edits. A newly paired peer
/// can start with any such snapshot, including outstanding conflicts.
typedef JournalFields = Map<String, String?>;

// The index is persisted as sync_items.priority. Append new kinds at the end.
const journalFields = <String, Set<String>>{
  'area': {'builtin', 'name', 'icon', 'question', 'scale', 'visible'},
  'plan': {'title', 'minutes', 'area', 'color', 'schedules', 'exceptions'},
  'subtask': {'plan', 'day', 'title', 'details'},
  'note': {'title', 'body', 'pinned', 'days', 'areas', 'tasks'},
  'day': {'day', 'mood', 'note'},
  'timer': {'timer'},
  'appRule': {'name', 'limit', 'link'},
  'areaFields': {'area', 'fields'},
  'areaOrder': {'order'},
  'areaEntry': {
    'area',
    'day',
    'rating',
    'note',
    'duration',
    'walk',
    'metric',
    'answers',
  },
  'areaClosure': {'area', 'day'},
  'goal': {'stop'},
  'goalVersion': {'goal', 'monday', 'rule', 'target', 'preferences'},
  'goalReward': {'award'},
  'journalReminder': {
    'morning',
    'noon',
    'evening',
    'customTime',
    'weekdays',
    'skipSaved',
  },
  'reminder': {'title', 'area', 'schedule', 'paused'},
  'planAlert': {'plan', 'slot', 'offset'},
  'goalAlert': {'goal', 'monday', 'goalTime'},
  'alarm': {'title', 'schedule', 'snooze', 'paused', 'ringOn'},
  'counterSettings': {'enabled', 'emoji'},
  'counterValue': {'day', 'source', 'delta'},
  'relationshipLink': {'plan', 'slot', 'linked'},
  'attachment': {'day', 'kind', 'media'},
  'preference': {'key', 'value'},
  'noteFolder': {'name', 'parent', 'position'},
  'noteFiling': {'note', 'folder', 'position'},
  'noteSort': {'scope', 'mode'},
  'noteFolderColor': {'folder', 'color'},
  'holidayPreference': {'key', 'value'},
  'statsPreference': {'key', 'value'},
  'healthDay': {'day', 'area', 'summary'},
  'workoutDay': {'day', 'summary'},
};

const _invalid = FormatException('Invalid journal record');
final _uuid = RegExp(r'^[0-9a-f]{8}(?:-[0-9a-f]{4}){3}-[0-9a-f]{12}$');
bool isJournalId(String id) => _uuid.hasMatch(id);

// End of the four-digit calendar years used by the journal (exclusive).
const _revisionTimeLimitMs = 253402300800000;

// v2 readers require exactly four items per field revision. UUIDv7 keeps the
// author's time inside the encrypted revision, separate from relay packet IDs.
// The 12-bit fraction of a millisecond preserves all 1,000 microsecond values.
String _timedRevisionId(int micros) {
  final random = SyncChange.uuid();
  if (micros < 0 || micros >= _revisionTimeLimitMs * 1000) return random;
  final millis = (micros ~/ 1000).toRadixString(16).padLeft(12, '0');
  final fraction = (micros % 1000 * 4096 ~/ 1000)
      .toRadixString(16)
      .padLeft(3, '0');
  return '${millis.substring(0, 8)}-${millis.substring(8)}-7$fraction${random.substring(18)}';
}

String journalDigest(List<int> bytes) =>
    base64Url.encode(const DartSha256().hashSync(bytes).bytes);

/// Natural keys (calendar date, built-in area or timer target) must agree
/// even if created independently on two devices in the same profile.
String journalId(String profile, String kind, String key) {
  final bytes = const DartSha256()
      .hashSync(utf8.encode(jsonEncode([profile, kind, key])))
      .bytes;
  final hex = bytes
      .take(16)
      .map((n) => n.toRadixString(16).padLeft(2, '0'))
      .join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-8${hex.substring(13, 16)}-a${hex.substring(17, 20)}-${hex.substring(20)}';
}

final class FieldRevision {
  FieldRevision(this.id, this.device, this.clock, this.value);
  final String id;
  final String device;
  final Map<String, int> clock;
  final String? value;

  int? get noteEditMicros => editMicros;

  int? get editMicros {
    if (id[14] != '7' || !'89ab'.contains(id[19])) return null;
    final millis = int.parse(
      id.substring(0, 8) + id.substring(9, 13),
      radix: 16,
    );
    final fraction = int.parse(id.substring(15, 18), radix: 16);
    final us = (fraction * 1000 + 4095) ~/ 4096;
    if (millis >= _revisionTimeLimitMs || us * 4096 ~/ 1000 != fraction) {
      return null;
    }
    return millis * 1000 + us;
  }

  List<Object?> toJson() => [id, device, clock, value];

  factory FieldRevision.parse(Object? raw) {
    if (raw case [
      String id,
      String device,
      Map<String, dynamic> seen,
      String? value,
    ]) {
      if (!isJournalId(id) ||
          !seen.containsKey(device) ||
          seen.length > 64 ||
          seen.entries.any(
            (e) =>
                !isJournalId(e.key) ||
                e.value is! int ||
                e.value < 1 ||
                e.value > 9007199254740991,
          )) {
        throw _invalid;
      }
      return FieldRevision(
        id,
        device,
        SplayTreeMap<String, int>.from(seen),
        value,
      );
    }
    throw _invalid;
  }
}

final class JournalRecord {
  JournalRecord(this.id, this.kind, this.heads);
  final String id;
  final String kind;
  final Map<String, List<FieldRevision>> heads;

  static const maxBytes = 16 * 1024 * 1024;
  String encode() => jsonEncode({
    'v': 2,
    'record': id,
    'kind': kind,
    'heads': SplayTreeMap.of(heads),
  });
  Uint8List bytes() => utf8.encode(encode());

  // Unranked +88 folders have no position clock. Keep their canonical
  // bytes intact and introduce the clock only on a later edit.
  static Set<String> _fields(String kind, Map<String, Object?> heads) =>
      kind == 'noteFolder' && !heads.containsKey('position')
      ? const {'name', 'parent'}
      : journalFields[kind]!;

  factory JournalRecord.decode(String text) {
    try {
      final raw = jsonDecode(text) as Map<String, dynamic>;
      final id = raw['record'] as String;
      final kind = raw['kind'] as String;
      final data = raw['heads'] as Map<String, dynamic>;
      final allowed = _fields(kind, data);
      if (!isJournalId(id) ||
          data.length != allowed.length + 1 ||
          !data.keys.toSet().containsAll({...allowed, 'deleted'})) {
        throw _invalid;
      }
      final heads = <String, List<FieldRevision>>{};
      final devices = <String>{};
      for (final e in data.entries) {
        final rawVersions = e.value as List;
        if (rawVersions.isEmpty || rawVersions.length > 64) throw _invalid;
        final versions = <FieldRevision>[];
        for (final raw in rawVersions) {
          final v = FieldRevision.parse(raw);
          devices.addAll(v.clock.keys);
          if (devices.length > 64 ||
              e.key == 'deleted' && v.value != '0' && v.value != '1' ||
              versions.any(
                (other) =>
                    other.id.compareTo(v.id) >= 0 ||
                    other.device == v.device ||
                    _covers(other, v) ||
                    _covers(v, other),
              )) {
            throw _invalid;
          }
          versions.add(v);
        }
        heads[e.key] = versions;
      }
      final result = JournalRecord(id, kind, heads);
      if (text != result.encode()) throw _invalid;
      return result;
    } on Object {
      throw _invalid;
    }
  }

  static bool _covers(FieldRevision a, FieldRevision b) =>
      b.clock.entries.every((e) => (a.clock[e.key] ?? 0) >= e.value);

  bool conflicting(String field) =>
      heads[field]!.any((v) => v.value != heads[field]!.first.value);
  bool get deleted =>
      !conflicting('deleted') && heads['deleted']!.first.value == '1';
  Iterable<String> get conflicts sync* {
    if (kind == 'timer') return;
    if (conflicting('deleted')) {
      yield 'deleted';
    } else if (!deleted) {
      for (final key in _fields(kind, heads)) {
        if (conflicting(key)) yield key;
      }
    }
  }

  JournalFields values({JournalFields? previous}) {
    final result = <String, String?>{
      for (final field in _fields(kind, heads))
        field:
            conflicting(field) &&
                previous != null &&
                previous.containsKey(field)
            ? previous[field]
            : heads[field]!.first.value,
    };
    // Two valid offline edits may each clear a different required field.
    // Keep a nonempty projection while leaving the other choice unresolved.
    final required = switch (kind) {
      'day' => const ['mood', 'note'],
      'note' => const ['title', 'body'],
      _ => const <String>[],
    };
    if (required.isNotEmpty &&
        required.every((f) => (result[f] ?? '').trim().isEmpty)) {
      for (final field in required) {
        if (!conflicting(field)) continue;
        final nonempty = heads[field]!
            .where((v) => (v.value ?? '').trim().isNotEmpty)
            .firstOrNull;
        if (nonempty != null) {
          result[field] = nonempty.value;
          break;
        }
      }
    }
    return result;
  }

  /// A normal edit can update this device's version, but cannot silently
  /// choose among concurrent versions. Only resolve() joins all of them.
  JournalRecord edit(
    String device,
    JournalFields patch, {
    bool deleted = false,
    bool resolving = false,
    int? noteEditMicros,
    bool derivedTimerPause = false,
  }) {
    final result = {...heads};
    final noteEdit =
        kind == 'note' &&
        (patch.containsKey('title') || patch.containsKey('body'));
    // Older clients delete completed work. Timestamp explicit removals so
    // an upgraded peer can distinguish them from that automatic cleanup.
    final workRemoval = deleted && (kind == 'timer' || kind == 'subtask');
    final operation =
        kind == 'healthDay' ||
            kind == 'workoutDay' ||
            noteEdit ||
            workRemoval ||
            (kind == 'timer' && derivedTimerPause)
        ? _timedRevisionId(
            noteEditMicros ?? DateTime.now().microsecondsSinceEpoch,
          )
        : SyncChange.uuid();
    for (final e in {...patch, 'deleted': deleted ? '1' : '0'}.entries) {
      final before = heads[e.key] ?? const <FieldRevision>[];
      final ambiguous =
          before.isNotEmpty &&
          (conflicting(e.key) ||
              // Media and its tombstone share a clock, even when two
              // different files both have a live deletion flag.
              kind == 'attachment' &&
                  e.key == 'deleted' &&
                  conflicting('media')) &&
          !resolving &&
          kind != 'timer';
      final clock = SplayTreeMap<String, int>();
      final keep = <FieldRevision>[];
      for (final v in before) {
        if (ambiguous && v.device != device) {
          keep.add(v);
          continue;
        }
        for (final c in v.clock.entries) {
          if ((clock[c.key] ?? 0) < c.value) clock[c.key] = c.value;
        }
      }
      final last = before.fold<int>(
        0,
        (best, v) => (v.clock[device] ?? 0) > best ? v.clock[device]! : best,
      );
      clock[device] = last + 1;
      if (clock.length > 64 || last >= 9007199254740991) {
        throw StateError('Version limit exceeded');
      }
      keep.add(FieldRevision(operation, device, clock, e.value));
      result[e.key] = keep..sort((a, b) => a.id.compareTo(b.id));
    }
    return JournalRecord(id, kind, result);
  }

  JournalRecord merge(JournalRecord incoming, String localDevice) {
    if (incoming.kind != kind || incoming.id != id) throw _invalid;
    // Late packets from before manual ordering cannot clear a newer rank.
    final merged = {...heads};
    for (final e in incoming.heads.entries) {
      final known = heads[e.key] ?? const <FieldRevision>[];
      final candidates = [...known];
      for (final v in e.value) {
        final localCounter = v.clock[localDevice] ?? 0;
        if (localCounter > 0 &&
            !known.any((h) => (h.clock[localDevice] ?? 0) >= localCounter)) {
          throw _invalid;
        }
        final same = known.where((h) => h.id == v.id).firstOrNull;
        if (same != null) {
          if (jsonEncode(same) != jsonEncode(v)) throw _invalid;
          continue;
        }
        if (known.any((h) => _covers(h, v) && _covers(v, h))) throw _invalid;
        if (known.any((h) => _covers(h, v))) continue;
        if (v.device == localDevice) throw _invalid;
        candidates.removeWhere((h) => _covers(v, h));
        if (candidates.any((h) => h.device == v.device)) throw _invalid;
        candidates.add(v);
      }
      if (candidates.length > 64) throw _invalid;
      merged[e.key] = candidates..sort((a, b) => a.id.compareTo(b.id));
    }
    if (merged.values
            .expand((list) => list)
            .expand((v) => v.clock.keys)
            .toSet()
            .length >
        64) {
      throw _invalid;
    }
    return JournalRecord(id, kind, merged);
  }
}
