import 'dart:convert';
import 'dart:typed_data';

import 'package:denoti/sync/change.dart';
import 'package:flutter_test/flutter_test.dart';

const _operation = '184d6501-fe06-48b5-b6a0-a8419b0ee4e1';
const _record = '21abf806-dcf9-4f53-b5ae-3735681fcde2';
const _phone = '6f1b00ff-8218-43af-9823-111225a4e0ed';
const _mac = '8697f614-1fe2-46e5-a7fc-20ffce74a75c';

SyncChange _change({
  String id = _operation,
  String recordId = _record,
  String deviceId = _phone,
  Map<String, int> version = const {_phone: 1},
  Map<String, String?> fields = const {'name': 'Спорт'},
  Map<String, Map<String, int>> fieldVersions = const {},
  bool deleted = false,
}) => SyncChange(
  id: id,
  recordId: recordId,
  deviceId: deviceId,
  version: version,
  fields: fields,
  fieldVersions: fieldVersions,
  deleted: deleted,
);

void main() {
  test('Wire image is compact UTF-8, ordered and independent of map insertion', () {
    final change = _change(
      version: {_mac: 3, _phone: 9},
      fields: {'question': null, 'name': 'Спорт', 'icon': '👟'},
    );
    final reversed = _change(
      version: {_phone: 9, _mac: 3},
      fields: {'icon': '👟', 'name': 'Спорт', 'question': null},
    );
    expect(change.encode(), reversed.encode());
    expect(
      utf8.decode(change.encode()),
      '{"v":1,"id":"$_operation","recordId":"$_record","deviceId":"$_phone",'
      '"version":{"$_phone":9,"$_mac":3},"fields":{"icon":"👟","name":"Спорт",'
      '"question":null},"deleted":false}',
    );
    final copy = SyncChange.decode(change.encode());
    expect(copy.id, _operation);
    expect(copy.recordId, _record);
    expect(copy.deviceId, _phone);
    expect(copy.version, change.version);
    expect(copy.fields, change.fields);
    expect(copy.fieldVersions, isEmpty);
    expect(copy.encode(), change.encode());
  });

  test('Field vectors are deeply immutable, ordered and optional for older packets', () {
    final clocks = {
      'question': {_phone: 4},
      'name': {_mac: 2, _phone: 4},
    };
    final change = _change(
      version: {_mac: 3, _phone: 4},
      fields: {'name': 'Біг', 'question': null, 'icon': 'walk'},
      fieldVersions: clocks,
    );
    clocks['name']!.clear();
    clocks.clear();
    expect(change.fieldVersions.keys, orderedEquals(['name', 'question']));
    expect(change.fieldVersions['name']!.keys, orderedEquals([_phone, _mac]));
    expect(() => change.fieldVersions.clear(), throwsUnsupportedError);
    expect(
      () => change.fieldVersions['name']![_phone] = 1,
      throwsUnsupportedError,
    );
    final decoded = SyncChange.decode(change.encode());
    expect(decoded.fieldVersions, {
      'name': {_phone: 4, _mac: 2},
      'question': {_phone: 4},
    });
    expect(decoded.encode(), change.encode());
    expect(utf8.decode(_change().encode()), isNot(contains('fieldVersions')));
  });

  test('Field vectors only claim valid causal history for patched fields', () {
    const version = {_phone: 3, _mac: 2};
    final equal = _change(version: version, fieldVersions: {'name': version});
    expect(SyncChange.decode(equal.encode()).fieldVersions['name'], version);
    for (final invalid in <Map<String, Map<String, int>>>[
      {'icon': version},
      {'deleted': version},
      {'name': {}},
      {
        'name': {_mac: 2},
      },
      {
        'name': {_phone: 2},
      },
      {
        'name': {_phone: 4},
      },
      {
        'name': {_phone: 3, _mac: 3},
      },
      {
        'name': {_phone: 3, _mac: 0},
      },
      {
        'name': {_phone: 3, _mac: -1},
      },
      {
        'name': {_phone: 3, _mac: 9007199254740992},
      },
      {
        'name': {_phone: 3, _record: 1},
      },
      {
        'name': {_phone: 3, 'not-id': 1},
      },
    ]) {
      expect(
        () => _change(version: version, fieldVersions: invalid),
        throwsFormatException,
      );
    }
    expect(
      () => _change(
        version: version,
        fields: {},
        deleted: true,
        fieldVersions: {'name': version},
      ),
      throwsFormatException,
    );
  });

  test(
    'Decoder rejects empty, malformed, duplicated and unsorted field vectors',
    () {
      final text = utf8.decode(_change(version: {_phone: 2, _mac: 3}).encode());
      for (final malformed in [
        'null',
        '{}',
        '[]',
        '{"name":"private"}',
        '{"name":{"$_phone":2.0}}',
        '{"name":{"$_phone":2,"$_phone":2}}',
        '{"name":{"$_phone":2},"name":{"$_phone":2}}',
        '{"name":{"$_mac":1,"$_phone":2}}',
        '{"name":{"$_phone":2,"$_mac":4}}',
        '{"name":{"$_phone":1}}',
      ]) {
        final frame = text.replaceFirst(
          '"deleted":',
          '"fieldVersions":$malformed,"deleted":',
        );
        expect(
          () => SyncChange.decode(utf8.encode(frame)),
          throwsFormatException,
        );
      }
    },
  );

  test('Constructor snapshots the maps and encoding never exposes a mutable buffer', () {
    final version = {_phone: 1};
    final fields = {'name': 'Спорт'};
    final op = _change(version: version, fields: fields);
    version.clear();
    fields['name'] = 'Робота';
    expect(op.version, {_phone: 1});
    expect(op.fields, {'name': 'Спорт'});
    expect(() => op.version[_phone] = 5, throwsUnsupportedError);
    expect(() => op.fields.clear(), throwsUnsupportedError);
    final image = op.encode();
    image[0] = 0;
    expect(SyncChange.decode(op.encode()).fields, op.fields);
  });

  test(
    'Removal, explicit keep and clearing a field are three distinct operations',
    () {
      final removed = _change(fields: {}, deleted: true);
      final kept = _change(fields: {});
      final cleared = _change(fields: {'question': null});
      expect(SyncChange.decode(removed.encode()).deleted, isTrue);
      expect(SyncChange.decode(kept.encode()).deleted, isFalse);
      expect(SyncChange.decode(kept.encode()).fields, isEmpty);
      expect(SyncChange.decode(cleared.encode()).fields, {'question': null});
      expect(() => _change(deleted: true), throwsFormatException);
      expect(
        () => _change(deleted: true, fields: {'name': null}),
        throwsFormatException,
      );
    },
  );

  test('IDs are opaque lower-case UUIDs, local IDs are distinct UUIDv4', () {
    final ids = {for (var i = 0; i < 100; ++i) SyncChange.uuid()};
    expect(ids, hasLength(100));
    expect(
      ids,
      everyElement(
        matches(
          RegExp(
            r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
          ),
        ),
      ),
    );
    for (final invalid in [
      '',
      'sport',
      _record.toUpperCase(),
      _record.substring(1),
      '$_record\n',
    ]) {
      expect(() => _change(id: invalid), throwsFormatException);
      expect(() => _change(recordId: invalid), throwsFormatException);
      expect(
        () => _change(deviceId: invalid, version: {invalid: 1}),
        throwsFormatException,
      );
      expect(
        () => _change(version: {_phone: 1, invalid: 1}),
        throwsFormatException,
      );
    }
  });

  test('Vector requires sender and at most 64 positive safe integers', () {
    final full = {
      _phone: 9007199254740991,
      for (var i = 0; i < 63; i++) SyncChange.uuid(): 1,
    };
    expect(SyncChange.decode(_change(version: full).encode()).version, full);
    for (final invalid in <Map<String, int>>[
      {},
      {_mac: 1},
      {_phone: 0},
      {_phone: 1, _mac: -1},
      {_phone: 9007199254740992},
      {...full, _mac: 1},
    ]) {
      expect(() => _change(version: invalid), throwsFormatException);
    }
  });

  test(
    'Dominance excludes equal vectors and independent edits in both directions',
    () {
      const a = {_phone: 2, _mac: 1};
      const b = {_phone: 1, _mac: 2};
      expect(SyncChange.dominates(a, b), isFalse);
      expect(SyncChange.dominates(b, a), isFalse);
      expect(SyncChange.dominates(a, {_mac: 1, _phone: 2}), isFalse);
      expect(SyncChange.dominates(a, {_phone: 2}), isTrue);
      expect(SyncChange.dominates(a, {_phone: 1, _mac: 1}), isTrue);
      expect(SyncChange.dominates({_phone: 3}, a), isFalse);
      expect(SyncChange.dominates(a, {}), isTrue);
      expect(SyncChange.dominates({}, {}), isFalse);
    },
  );

  test(
    'Only allowed area text can be sent, capped by UTF-8 and total wire bytes',
    () {
      for (final field in [
        'notes',
        'voice',
        'password',
        'cycle',
        'mood',
        'name.value',
        'Name',
      ]) {
        expect(() => _change(fields: {field: null}), throwsFormatException);
      }
      for (final value in ['Ж' * 2048, '🌿' * 1024, '\ufeffname']) {
        final bytes = _change(fields: {'name': value}).encode();
        expect(SyncChange.decode(bytes).fields['name'], value);
      }
      for (final value in ['A' * 4097, '🌿' * 1025, '\ud800', '\udfff']) {
        expect(() => _change(fields: {'name': value}), throwsFormatException);
      }
      final escaped = '\u0000' * 4096;
      expect(
        () => _change(
          fields: {'icon': escaped, 'name': escaped, 'question': escaped},
        ),
        throwsFormatException,
      );
    },
  );

  test('Noncanonical JSON including duplicate, unknown or nested fields is rejected', () {
    final text = utf8.decode(_change().encode());
    for (final malformed in [
      'null',
      '[]',
      '{}',
      ' $text',
      '$text\n',
      '\ufeff$text',
      text.replaceFirst('"v":1', '"v":2'),
      text.replaceFirst('"v":1', '"v":1,"v":1'),
      text.replaceFirst('"v":1', '"v":1,"extra":null'),
      text.replaceFirst('"v":1', '"v":1.0'),
      text.replaceFirst('"v":1,"id":"$_operation"', '"id":"$_operation","v":1'),
      text.replaceFirst('"$_phone":1', '"$_phone":1,"$_phone":1'),
      text.replaceFirst('"$_phone":1', '"$_phone":1.0'),
      text.replaceFirst('"$_phone":1', '"$_phone":"1"'),
      text.replaceFirst('"name":', '"name":null,"name":'),
      text.replaceFirst('"name":', r'"\u006eame":'),
      text.replaceFirst('"name":', '"notes":'),
      text.replaceFirst('"Спорт"', '{"name":"Спорт"}'),
      text.replaceFirst('"Спорт"', '["Спорт"]'),
      text.replaceFirst('"Спорт"', 'true'),
      text.replaceFirst('"deleted":false', '"deleted":null'),
      text.replaceFirst(',"deleted":false', ''),
    ]) {
      expect(
        () => SyncChange.decode(utf8.encode(malformed)),
        throwsFormatException,
      );
    }
  });

  test('Malformed frames and bad field types never leak content through error details', () {
    const sensitive = 'private content';
    final text = utf8.decode(_change().encode());
    for (final input in [
      Uint8List(0),
      Uint8List(65537),
      Uint8List.fromList([255, 254]),
      utf8.encode('{"$sensitive":'),
      utf8.encode(text.replaceFirst('"name":', '"$sensitive":')),
      utf8.encode(text.replaceFirst('"$_phone":1', '"$_phone":"$sensitive"')),
    ]) {
      expect(
        () => SyncChange.decode(input),
        throwsA(
          isA<FormatException>()
              .having((e) => e.source, 'source', isNull)
              .having(
                (e) => e.toString(),
                'message',
                isNot(contains(sensitive)),
              ),
        ),
      );
    }
  });
}
