import 'dart:collection';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

/// A single area operation. Absent fields are untouched, null clears a field.
/// With no fields, [deleted] distinguishes removal from choosing to keep the
/// record when resolving a concurrent edit and deletion.
final class SyncChange {
  SyncChange({
    required this.id,
    required this.recordId,
    required this.deviceId,
    required Map<String, int> version,
    required Map<String, String?> fields,
    Map<String, Map<String, int>> fieldVersions = const {},
    this.deleted = false,
  }) : version = _sorted(version, 64),
       fields = _sorted(fields, _allowed.length),
       fieldVersions = Map.unmodifiable(
         _sorted(
           fieldVersions,
           _allowed.length,
         ).map((field, clock) => MapEntry(field, _sorted(clock, 64))),
       ) {
    if (!_uuid.hasMatch(id) ||
        !_uuid.hasMatch(recordId) ||
        !this.version.containsKey(deviceId) ||
        (deleted && this.fields.isNotEmpty)) {
      throw _invalid;
    }
    for (final entry in this.version.entries) {
      if (!_uuid.hasMatch(entry.key) ||
          entry.value < 1 ||
          entry.value > 9007199254740991) {
        throw _invalid;
      }
    }
    for (final entry in this.fields.entries) {
      if (!_allowed.contains(entry.key)) throw _invalid;
      final value = entry.value;
      if (value == null) continue;
      if (value.length > 4096 ||
          value.runes.any((rune) => rune >= 0xd800 && rune <= 0xdfff) ||
          utf8.encode(value).length > 4096) {
        throw _invalid;
      }
    }
    for (final entry in this.fieldVersions.entries) {
      final clock = entry.value;
      if (!this.fields.containsKey(entry.key) ||
          clock[deviceId] != this.version[deviceId]) {
        throw _invalid;
      }
      for (final counter in clock.entries) {
        final bound = this.version[counter.key];
        if (bound == null || counter.value < 1 || counter.value > bound) {
          throw _invalid;
        }
      }
    }
    // A stable wire image lets duplicate IDs be compared byte-for-byte on retry.
    _bytes = utf8.encode(
      jsonEncode({
        'v': 1,
        'id': id,
        'recordId': recordId,
        'deviceId': deviceId,
        'version': this.version,
        'fields': this.fields,
        if (this.fieldVersions.isNotEmpty) 'fieldVersions': this.fieldVersions,
        'deleted': deleted,
      }),
    );
    if (_bytes.length > _maxBytes) throw _invalid;
  }

  final String id;
  final String recordId;
  final String deviceId;
  final Map<String, int> version;
  final Map<String, String?> fields;

  /// A patch can arrive before a change to another field on the same record.
  /// Fields without an explicit causal history use the record version.
  final Map<String, Map<String, int>> fieldVersions;
  final bool deleted;
  late final Uint8List _bytes;

  static const _allowed = {'name', 'icon', 'question'};
  static const _invalid = FormatException('Invalid sync change');
  static const _maxBytes = 65536;
  static final _uuid = RegExp(r'^[0-9a-f]{8}(?:-[0-9a-f]{4}){3}-[0-9a-f]{12}$');
  static final _random = Random.secure();

  static Map<String, T> _sorted<T>(Map<String, T> input, int limit) {
    if (input.length > limit) throw _invalid;
    try {
      return Map<String, T>.unmodifiable(SplayTreeMap<String, T>.of(input));
    } on TypeError {
      throw _invalid;
    }
  }

  Uint8List encode() => Uint8List.fromList(_bytes);

  static SyncChange decode(Uint8List bytes) {
    if (bytes.isEmpty || bytes.length > _maxBytes) throw _invalid;
    try {
      final data = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
      final hasClocks = data.containsKey('fieldVersions');
      if (data['v'] != 1 || data.length != (hasClocks ? 8 : 7)) throw _invalid;
      final change = SyncChange(
        id: data['id'] as String,
        recordId: data['recordId'] as String,
        deviceId: data['deviceId'] as String,
        version: Map<String, int>.from(data['version'] as Map),
        fields: Map<String, String?>.from(data['fields'] as Map),
        fieldVersions: hasClocks
            ? (data['fieldVersions'] as Map<String, dynamic>).map(
                (key, value) =>
                    MapEntry(key, Map<String, int>.from(value as Map)),
              )
            : const {},
        deleted: data['deleted'] as bool,
      );
      // Also rejects duplicate keys, alternate escapes, a BOM and extra space.
      if (bytes.length != change._bytes.length) throw _invalid;
      for (var i = 0; i < bytes.length; i++) {
        if (bytes[i] != change._bytes[i]) throw _invalid;
      }
      return change;
    } on Object {
      // JSON and type errors may include private field values.
      throw _invalid;
    }
  }

  static String uuid() {
    final bytes = List.generate(16, (_) => _random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes.map((n) => n.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-'
        '${hex.substring(16, 20)}-${hex.substring(20)}';
  }

  /// An absent coordinate is zero. Equal or concurrent vectors do not dominate.
  static bool dominates(Map<String, int> a, Map<String, int> b) {
    var greater = false;
    for (final key in {...a.keys, ...b.keys}) {
      final left = a[key] ?? 0;
      final right = b[key] ?? 0;
      if (left < right) return false;
      if (left > right) greater = true;
    }
    return greater;
  }
}
