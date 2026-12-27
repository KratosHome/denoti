// Run from denoti/ with dart run tool/sync_startup_benchmark.dart 500
// or compile the same entry point with dart build cli -t for AOT measurements.
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/sync/change.dart';

Future<void> main(List<String> args) async {
  final count = args.isEmpty ? 500 : int.parse(args.single);
  final directory = Directory.systemTemp.createTempSync('denoti-sync-bench-');
  final profile = SyncChange.uuid();
  final device = SyncChange.uuid();
  final peers = [SyncChange.uuid(), SyncChange.uuid()];
  var packets = 0;

  JournalSync connect(JournalStore store) => store.openSync(
    profileId: profile,
    deviceId: device,
    peers: () => peers,
    supportsAppRules: (_) => true,
    supportsAreaEntries: (_) => true,
    supportsGoals: (_) => true,
    supportsReminders: (_) => true,
    supportsAlarms: (_) => true,
    supportsCounter: (_) => true,
    supportsRelationships: (_) => true,
    supportsPreferences: (_) => true,
    supportsAttachments: (_) => true,
    peerCategories: (_) => 'v1',
    seal: (_, _, _) async {
      packets++;
      return Uint8List(40);
    },
  );

  try {
    final seed = JournalStore.open(directory);
    try {
      seed
        ..markStarted()
        ..setLanguage('uk')
        ..setThemeKey('matcha');
      final dates = List.generate(180, (i) => DateTime(2026, 12, 27 - i));
      for (final (i, day) in dates.indexed) {
        seed.saveDay(
          day,
          (mood: 4, note: 'Entry $i'),
          {'work': const AreaEntry(scale: AreaScale.points, rating: 4)},
        );
      }
      for (var i = 0; i < count; i++) {
        seed.saveNote(
          title: 'Note $i',
          body: 'A' * 1000,
          links: NoteLinks(days: [dates[i % dates.length]]),
        );
      }
      final sync = connect(seed);
      try {
        await sync.enable();
        await sync.prepare();
        if (packets == 0) throw StateError('Empty baseline');
      } finally {
        sync.close();
      }
    } finally {
      seed.close();
    }

    final elapsed = <int>[], longest = <int>[];
    for (var i = -3; i < 20; i++) {
      final store = JournalStore.open(directory);
      final sync = connect(store);
      try {
        if (!sync.enabled) throw StateError('Sync did not resume');
        packets = 0;
        await Future<void>.delayed(const Duration(milliseconds: 3));
        final watch = Stopwatch();
        var last = 0, maxGap = 0;
        void sample() {
          final now = watch.elapsedMicroseconds;
          if (now - last > maxGap) maxGap = now - last;
          last = now;
        }

        final timer = Timer.periodic(
          const Duration(milliseconds: 1),
          (_) => sample(),
        );
        try {
          watch.start();
          await sync.prepare();
          watch.stop();
          sample();
        } finally {
          timer.cancel();
        }
        if (packets != 0) throw StateError('Unchanged data was sent again');
        if (i >= 0) {
          elapsed.add(watch.elapsedMicroseconds);
          longest.add(maxGap);
        }
      } finally {
        sync.close();
        store.close();
      }
    }
    void report(String name, List<int> times) {
      times.sort();
      final median = (times[9] + times[10]) / 2000;
      stdout.writeln('$name (ms)  median=$median  p90=${times[17] / 1000}');
    }

    report('prepare', elapsed);
    report('max event-loop gap', longest);
  } finally {
    directory.deleteSync(recursive: true);
  }
}
