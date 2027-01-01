import 'dart:async';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/health/health_access.dart';
import 'package:denoti/health/health_importer.dart';
import 'package:denoti/health/health_summary.dart';
import 'package:flutter_test/flutter_test.dart';

class _History extends HealthAccess {
  final start = Completer<DateTime?>();
  final events = StreamController<Map<DateTime, HealthDaySummary>>.broadcast(
    sync: true,
  );

  @override
  Future<DateTime?> historyStart(HealthType type) => start.future;

  @override
  Stream<Map<DateTime, HealthDaySummary>> watchHistory(HealthType type) {
    expect(type, HealthType.sleep);
    return events.stream;
  }
}

void main() {
  final older = DateTime(2026, 11, 1);
  final recent = DateTime(2026, 12, 30);
  const initial = HealthDaySummary(night: Duration(hours: 8));
  const edited = HealthDaySummary(night: Duration(hours: 7, minutes: 45));
  late JournalStore store;
  late _History access;
  late HealthImporter importer;

  setUp(() {
    store = JournalStore.memory()
      ..setHealthImportSettings('first', sleep: true, workouts: false)
      ..updateHealthDays(
        'first',
        older,
        recent,
        {older: initial, recent: initial},
        sleep: true,
        workouts: false,
      );
    access = _History();
    importer = HealthImporter(store, access: access)..attach('first');
  });
  tearDown(() async {
    importer.dispose();
    await access.events.close();
    store.close();
  });

  test(
    'a late permission boundary cannot start a read after account change',
    () async {
      importer.attach('second');
      access.start.complete(null);
      await Future<void>.delayed(Duration.zero);
      expect(access.events.hasListener, isFalse);
      expect(importer.loading, isFalse);
      expect(store.healthDays('second', older, recent), isEmpty);
      expect(store.healthDays('first', older, recent), hasLength(2));
    },
  );

  test(
    'limited history and an ambiguous first read preserve past days',
    () async {
      access.start.complete(recent);
      await Future<void>.delayed(Duration.zero);
      access.events.add({});
      expect(importer.empty, isTrue);
      expect(store.healthDays('first', older, recent), hasLength(2));
      access.events.add({recent: edited});
      expect(store.healthDays('first', older, recent), {
        older: initial,
        recent: edited,
      });
      access.events.add({});
      expect(store.healthDays('first', older, recent), {older: initial});
    },
  );

  test('locking ends observation and ignores later events', () async {
    access.start.complete(null);
    await Future<void>.delayed(Duration.zero);
    expect(access.events.hasListener, isTrue);
    importer.attach(null);
    expect(access.events.hasListener, isFalse);
    access.events.add({recent: edited});
    expect(store.healthDays('first', older, recent), {
      older: initial,
      recent: initial,
    });
  });
}
