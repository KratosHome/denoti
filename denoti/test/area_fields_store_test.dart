import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

import 'v6_fixture.dart';

void main() {
  final day = DateTime(2026, 12, 17);
  const blank = (mood: null, note: '');
  const pages = AreaField(
    id: 'p',
    name: 'Сторінки',
    kind: AreaFieldKind.number,
    unit: 'стор.',
  );
  const topic = AreaField(id: 't', name: 'Тема', kind: AreaFieldKind.text);
  const done = AreaField(
    id: 'd',
    name: 'Прочитано?',
    kind: AreaFieldKind.yesNo,
  );
  const reading = Area(
    id: 'book',
    name: 'Читання',
    icon: '📚',
    question: 'Що запам’яталося?',
    scale: AreaScale.points,
    fields: [pages, topic, done],
  );
  const zero = AreaAnswer(field: pages, value: '0');
  const no = AreaAnswer(field: done, value: 'no');
  const text = AreaAnswer(field: topic, value: '  перший\n"розділ" 🌙  ');
  const saved = AreaEntry(scale: AreaScale.points, answers: [zero, no, text]);
  const work = Area(id: 'work', scale: AreaScale.points);

  late Directory dir;
  late String path;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('denoti_fields_');
    path = '${dir.path}/denoti.sqlite';
    addTearDown(() => dir.deleteSync(recursive: true));
  });

  JournalStore reopen() {
    final store = JournalStore.open(dir);
    addTearDown(store.close);
    return store;
  }

  test('Defaults resolve by id, removing them is durable and reversible', () {
    final store = JournalStore.open(dir);
    final fields = {
      for (final area in store.listAreas())
        area.id: area.fields.map((f) => f.id).toList(),
    };
    expect(fields, {
      'work': ['focus', 'meetings'],
      'sport': ['distance'],
      'love': ['together'],
      'sleep': <String>[],
    });
    store
      ..putArea(work.copyWith(fields: []))
      ..close();
    final reopened = reopen();
    expect(reopened.listAreas().first.fields, isEmpty);
    reopened.putArea(work);
    expect(reopened.listAreas().first, work);
    expect(reopened.listAreas().first.hashCode, work.hashCode);
  });

  test(
    'Historical zero, No and text keep their field snapshots after edits',
    () {
      JournalStore.open(dir)
        ..putArea(reading)
        ..saveDay(day, blank, {'book': saved})
        ..close();
      final store = reopen();
      final area = store.listAreas().last;
      expect(area, reading);
      expect(area.hashCode, reading.hashCode);
      expect(() => area.fields.clear(), throwsUnsupportedError);
      final replacement = reading.copyWith(
        icon: '📖',
        question: 'Враження?',
        fields: const [
          AreaField(id: 'p', name: 'Думки', kind: AreaFieldKind.text),
        ],
      );
      store
        ..putArea(replacement)
        ..removeArea('book')
        ..saveDay(day, (mood: 4, note: ''), {})
        ..restoreArea('book');
      expect(store.listAreas().last, replacement);
      final record = store.readAreasBetween(day, day)[day]!['book']!;
      expect(record, saved);
      expect(record.hashCode, saved.hashCode);
      expect(() => record.answers.clear(), throwsUnsupportedError);
      for (final answer in [zero, no]) {
        final entry = saved.copyWith(answers: [answer]);
        expect(entry.isEmpty, isFalse);
        expect(entry, isNot(saved));
        store.saveDay(day, blank, {'book': entry});
        expect(store.readAreasBetween(day, day)[day]!['book'], entry);
      }
      expect(saved.copyWith(answers: []).isEmpty, isTrue);
    },
  );

  test('Decimal precision, bounds and explicit yes/no are validated', () {
    bool valid(AreaField field, String value) =>
        AreaAnswer(field: field, value: value).valid;
    for (final value in ['0', '0.003', ',5', '7,25', '999999.000']) {
      expect(valid(pages, value), isTrue, reason: value);
    }
    for (final value in [
      '',
      '-1',
      'NaN',
      'Infinity',
      '2e3',
      '1,',
      '1.2345',
      '999999.001',
    ]) {
      expect(valid(pages, value), isFalse, reason: value);
    }
    expect(valid(work.fields.first, '24,00'), isTrue);
    expect(valid(work.fields.first, '24.001'), isFalse);
    expect(valid(work.fields.last, '3.5'), isFalse);
    expect(valid(work.fields.last, '0'), isTrue);
    const love = Area(id: 'love', scale: AreaScale.hearts);
    expect(valid(love.fields.single, '1440'), isTrue);
    expect(valid(love.fields.single, '1441'), isFalse);
    expect(valid(love.fields.single, '0.5'), isFalse);
    expect(valid(done, 'yes'), isTrue);
    expect(valid(done, '0'), isFalse);
    expect(valid(topic, ' '), isFalse);
  });

  test(
    'Draft preserves unfinished answers, failed save rolls back all rows',
    () {
      const partial = AreaAnswer(field: pages, value: '12,');
      const edited = DaySnapshot(
        entry: (mood: 3, note: 'Чернетка'),
        areas: {
          'book': AreaEntry(scale: AreaScale.points, answers: [partial, no]),
        },
      );
      JournalStore.open(dir)
        ..putArea(reading)
        ..saveDay(day, blank, {'book': saved})
        ..writeDraft(day, edited)
        ..close();
      final store = reopen();
      expect(store.readDraft(day)!.sameAs(edited), isTrue);
      expect(edited.valid, isFalse);
      expect(
        () => store.saveDay(day, edited.entry, edited.areas),
        throwsArgumentError,
      );
      expect(
        () => store.saveDay(day, blank, {
          'book': saved.copyWith(answers: [no, no]),
        }),
        throwsArgumentError,
      );
      expect(store.readAreasBetween(day, day)[day]!['book'], saved);
      expect(store.readBetween(day, day)[day], blank);
      expect(store.readDraft(day)!.sameAs(edited), isTrue);
      final corrected = saved.copyWith(
        answers: const [AreaAnswer(field: pages, value: '12,030')],
      );
      store.saveDay(day, blank, {'book': corrected});
      expect(store.readDraft(day), isNull);
      expect(store.readAreasBetween(day, day)[day]!['book'], corrected);
    },
  );

  for (final hide in [true, false]) {
    test(
      'Hiding area = $hide or removing field restores only invalid answer',
      () {
        const draft = DaySnapshot(
          areas: {
            'book': AreaEntry(
              scale: AreaScale.points,
              answers: [
                AreaAnswer(field: pages, value: '20.'),
                AreaAnswer(field: done, value: 'yes'),
              ],
            ),
          },
        );
        JournalStore.open(dir)
          ..putArea(reading)
          ..saveDay(day, blank, {'book': saved})
          ..writeDraft(day, draft)
          ..putArea(
            hide
                ? reading.copyWith(visible: false)
                : reading.copyWith(fields: [topic, done]),
          )
          ..close();
        final store = reopen();
        final restored = store.readDraft(day)!;
        expect(restored.valid, isTrue);
        expect(restored.areas['book']!.answers, [
          zero,
          draft.areas['book']!.answers.last,
        ]);
        expect(store.readAreasBetween(day, day)[day]!['book'], saved);
      },
    );
  }

  test(
    'An editable partial survives unrelated changes until its type changes',
    () {
      const draft = DaySnapshot(
        entry: (mood: null, note: 'Keep this'),
        areas: {
          'book': AreaEntry(
            scale: AreaScale.points,
            answers: [AreaAnswer(field: pages, value: '4,')],
          ),
        },
      );
      final store = reopen()
        ..putArea(reading)
        ..writeDraft(day, draft)
        ..putArea(work.copyWith(icon: '💼'));
      expect(store.readDraft(day)!.sameAs(draft), isTrue);
      store.putArea(
        reading.copyWith(
          fields: const [
            AreaField(id: 'p', name: 'Розділ', kind: AreaFieldKind.text),
          ],
        ),
      );
      final restored = store.readDraft(day)!;
      expect(restored.entry, draft.entry);
      expect(restored.areas, isEmpty);
      expect(restored.valid, isTrue);
    },
  );

  test('Distance and duration coexist with walk and sleep tracking', () {
    final store = reopen();
    final sport = store.listAreas().firstWhere((area) => area.id == 'sport');
    final records = {
      'sport': AreaEntry(
        scale: sport.scale,
        duration: 40,
        walk: true,
        answers: [AreaAnswer(field: sport.fields.single, value: '3,125')],
      ),
      'sleep': const AreaEntry(scale: AreaScale.faces, duration: 8),
    };
    store.saveDay(day, blank, records);
    expect(store.readAreasBetween(day, day)[day], records);
  });

  test('Invalid definitions cannot alter an existing area', () {
    final store = reopen()..putArea(reading);
    for (final fields in const [
      [pages, pages],
      [AreaField(id: '', name: 'N', kind: AreaFieldKind.number)],
      [AreaField(id: 'x', name: ' ', kind: AreaFieldKind.text)],
    ]) {
      expect(
        () => store.putArea(reading.copyWith(fields: fields)),
        throwsArgumentError,
      );
    }
    expect(store.listAreas().last, reading);
  });

  test('Migrating v10 leaves old metrics, long notes and drafts readable', () {
    final area = work.copyWith(field: 'Книги', unit: 'шт.');
    final record = AreaEntry(
      scale: AreaScale.points,
      note: 'Ж' * 2500,
      metric: 0,
      field: 'Сторінки',
      unit: 'стор.',
    );
    final draft = DaySnapshot(
      areas: {'work': record.copyWith(metric: 1000000)},
    );
    JournalStore.open(dir)
      ..putArea(area)
      ..saveDay(day, blank, {'work': record})
      ..writeDraft(day, draft)
      ..close();
    final db = sqlite3.open(path);
    restoreV10Fixture(db);
    expect(
      db.select('SELECT areas FROM day_drafts').single['areas'],
      isNot(contains('answers')),
    );
    db.close();
    final store = reopen();
    final oldArea = store.listAreas().first;
    expect(oldArea, area);
    expect(oldArea.allFields.map((f) => f.id), ['focus', 'meetings', 'legacy']);
    expect(oldArea.allFields.last.name, 'Книги');
    final original = store.readAreasBetween(day, day)[day]!['work']!;
    expect(original, record);
    expect(original.allAnswers.single.field.name, 'Сторінки');
    expect(original.allAnswers.single.value, '0');
    expect(store.readDraft(day)!.sameAs(draft), isTrue);
    expect(store.readDraft(day)!.valid, isFalse);
    store
      ..putArea(
        oldArea.copyWith(fields: oldArea.allFields, field: '', unit: ''),
      )
      ..saveDay(day, blank, {
        'work': original.copyWith(
          answers: original.allAnswers,
          metric: null,
          field: '',
          unit: '',
        ),
      });
    final migrated = store.readAreasBetween(day, day)[day]!['work']!;
    expect(migrated.allAnswers, original.allAnswers);
    expect(migrated.note, record.note);
    expect(store.listAreas().first.allFields, oldArea.allFields);
  });

  test('Conflict on final column rolls back the whole v11 migration', () {
    JournalStore.open(dir)
      ..saveDay(day, (mood: 3, note: 'Original'), {})
      ..close();
    final db = sqlite3.open(path);
    addTearDown(db.close);
    restoreV10Fixture(db);
    db.execute('ALTER TABLE area_entries ADD COLUMN answers TEXT');
    expect(() => JournalStore.open(dir), throwsA(isA<SqliteException>()));
    expect(db.userVersion, 10);
    final columns = db.select('PRAGMA table_info(areas)').map((r) => r['name']);
    for (final column in ['icon', 'fields', 'question']) {
      expect(columns, isNot(contains(column)));
    }
    expect(db.select('SELECT note FROM entries').single['note'], 'Original');
  });
}
