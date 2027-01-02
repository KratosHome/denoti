import 'dart:async';
import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/sync/change.dart';
import 'package:denoti/sync/journal_record.dart';
import 'package:denoti/ui/area_style.dart';
import 'package:denoti/ui/protection.dart';
import 'package:denoti/ui/sync_conflicts.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import 'journal_test_client.dart';

const _local = 'aaaaaaaa-1111-4111-8111-111111111111';
const _other = 'bbbbbbbb-2222-4222-8222-222222222222';
const _record = 'cccccccc-3333-4333-8333-333333333333';
const _area = 'dddddddd-4444-4444-8444-444444444444';

SyncConflict _conflict(
  String field,
  String? local,
  String? other, {
  String title = 'Спорт',
  String kind = 'area',
}) => SyncConflict(
  kind: kind,
  recordId: _record,
  field: field,
  title: title,
  variants: [
    SyncVariant(deviceId: _local, operationId: 'local', value: local),
    SyncVariant(deviceId: _other, operationId: 'remote', value: other),
  ],
);

class _Sync implements JournalSync {
  @override
  final ValueNotifier<int> revision = ValueNotifier<int>(0);
  @override
  int pendingCount = 2;
  @override
  SyncDeliveryStats get deliveryStats => (
    pending: pendingCount,
    queued: 0,
    expiresAt: null,
    lastExchangeAt: null,
    recovering: false,
  );
  @override
  String deviceId = _local;
  @override
  List<SyncConflict> conflicts = [_conflict('name', 'Біг', 'Рух')];
  final saved = <(String, String)>[];
  Completer<void>? pending;
  int changed = 0;

  @override
  String? referenceTitle(String kind, String id) => switch ((kind, id)) {
    ('plan', _record) => 'Читання',
    ('noteFolder', _record) => 'Зустрічі',
    ('area', _area) => 'Саморозвиток',
    _ => null,
  };

  @override
  Future<void> resolve(SyncConflict conflict, String operationId) async {
    saved.add((conflict.field, operationId));
    await pending?.future;
    conflicts.remove(conflict);
    pendingCount++;
    revision.value++;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Finder _key(String id) => find.byKey(ValueKey('sync-$id'));

extension on WidgetTester {
  Future<Strings> open(
    JournalSync sync, {
    ProtectionController? protection,
    ValueNotifier<JournalSync?>? activeSync,
    Size size = const Size(390, 700),
    double scale = 1,
  }) async {
    view.devicePixelRatio = 1;
    view.physicalSize = size;
    platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(view.reset);
    addTearDown(platformDispatcher.clearTextScaleFactorTestValue);
    if (sync is _Sync) addTearDown(sync.revision.dispose);
    final app = MaterialApp(
      locale: const Locale('uk'),
      supportedLocales: Strings.supportedLocales,
      localizationsDelegates: Strings.localizationsDelegates,
      theme: ThemeData.dark(),
      home: Scaffold(
        body: SyncConflictSection(
          sync: sync,
          activeSync: activeSync,
          deviceNames: const {_other: 'iOS · BBBBBB'},
          onChanged: () {
            if (sync is _Sync) sync.changed++;
          },
        ),
      ),
    );
    await pumpWidget(
      protection == null
          ? app
          : ProtectionScope(notifier: protection, child: app),
    );
    await pumpAndSettle();
    return Strings.of(element(_key('conflicts')));
  }

  Future<void> pressConflict(Finder item) async {
    if (item.evaluate().isEmpty) {
      await scrollUntilVisible(
        item,
        160,
        scrollable: find.byType(Scrollable).last,
      );
    }
    if (item.hitTestable().evaluate().isEmpty) {
      await Scrollable.ensureVisible(element(item), alignment: .5);
      await pumpAndSettle();
    }
    await tap(item);
    await pumpAndSettle();
  }
}

void main() {
  testWidgets('Folder color conflicts display swatch names instead of IDs', (
    t,
  ) async {
    final sync = _Sync()
      ..conflicts = [
        _conflict(
          'color',
          null,
          '2',
          kind: 'noteFolderColor',
          title: 'Зустрічі',
        ),
      ];
    final s = await t.open(sync);
    await t.pressConflict(_key('conflicts'));
    expect(find.text('Зустрічі'), findsOneWidget);
    expect(find.text(s.notesFolderColor), findsOneWidget);
    expect(find.text(s.colorAuto), findsOneWidget);
    expect(find.text(s.colorMint), findsOneWidget);
    await t.pressConflict(_key('choose-color-remote'));
    await t.pressConflict(_key('confirm'));
    expect(sync.saved, [('color', 'remote')]);
  });

  testWidgets('Sort conflicts show the folder and translated sort modes', (
    t,
  ) async {
    final sync = _Sync()
      ..conflicts = [
        _conflict(
          'mode',
          'manual',
          'reverseName',
          kind: 'noteSort',
          title: 'folders:$_record',
        ),
      ];
    final s = await t.open(sync);
    await t.pressConflict(_key('conflicts'));
    expect(find.text('Зустрічі · ${s.notesSubfolders}'), findsOneWidget);
    expect(find.text(s.notesSorting), findsOneWidget);
    expect(find.text(s.notesSortManual), findsOneWidget);
    expect(find.text('${s.notesSortName}  ↓'), findsOneWidget);
    expect(find.textContaining(_record), findsNothing);
    await t.pressConflict(_key('choose-mode-remote'));
    await t.pressConflict(_key('confirm'));
    expect(sync.saved, [('mode', 'remote')]);
  });
  testWidgets('Folder choices show names and the unfiled option', (t) async {
    final sync = _Sync()
      ..conflicts = [
        _conflict(
          'folder',
          _record,
          null,
          kind: 'noteFiling',
          title: 'План роботи',
        ),
      ];
    final s = await t.open(sync);
    await t.pressConflict(_key('conflicts'));
    expect(find.text('Зустрічі'), findsOneWidget);
    expect(find.text(s.notesUnfiled), findsOneWidget);
    expect(find.text(_record), findsNothing);
  });

  testWidgets('Defer preserves both texts and highlights disjoint edits', (
    t,
  ) async {
    const local = 'Зустріч о 15:00 у парку з 👩‍💻';
    const other = 'Зустріч о 17:00 у парку з 👨‍💻';
    final sync = _Sync()
      ..pendingCount = 0
      ..conflicts = [_conflict('note', local, other, kind: 'day')];
    final s = await t.open(sync);
    expect(find.text('${s.syncNeedsChoice} · 1'), findsOneWidget);
    expect(find.text('${s.syncToSend} · 0'), findsOneWidget);
    await t.pressConflict(_key('conflicts'));
    final span = t.widget<Text>(find.text(local)).textSpan! as TextSpan;
    expect(
      span.children!
          .whereType<TextSpan>()
          .where((e) => e.style?.decoration == TextDecoration.underline)
          .map((e) => e.text),
      ['15:00', '👩‍💻'],
    );
    await t.pressConflict(_key('later'));
    expect(sync.saved, isEmpty);
    expect(find.text(s.syncCompare), findsOneWidget);
    await t.pressConflict(_key('conflicts'));
    expect(find.text(local), findsOneWidget);
    expect(find.text(other), findsOneWidget);
  });

  for (final (field, choice, action) in const [
    ('body', 'Сад', 'choose the other text'),
    ('deleted', '0', 'keep the edited note'),
    ('deleted', '1', 'delete the edited note'),
  ]) {
    testWidgets(
      'Defer a note conflict, reopen both journals and $action',
      (t) async {
        final root = Directory.systemTemp.createTempSync('denoti-choice-');
        addTearDown(() => root.deleteSync(recursive: true));
        JournalTestClient open(String id, String peer) => JournalTestClient(
          id,
          peer,
          directory: Directory('${root.path}/$id'),
        )..noteFolders = true;
        var local = open(_local, _other);
        var peer = open(_other, _local);
        await local.sync.enable();
        await peer.sync.enable();
        final day = DateTime(2027, 1, 2);
        final links = NoteLinks(days: [day]);
        final folder = local.store.createNoteFolder('Подорожі');
        final original = local.store.saveNote(
          title: 'Прогулянка',
          body: 'Парк',
          links: links,
          initialFolderId: folder,
        );
        await local.send(peer, confirm: true);
        expect(peer.store.orderedFolderNotes(folder), [
          peer.store.notes().single.id,
        ]);

        void edit(JournalStore store, String body) {
          final note = store.notes().single;
          store.saveNote(
            id: note.id,
            title: note.title,
            body: body,
            links: note.links,
          );
        }

        if (field == 'deleted') {
          local.store.deleteNote(original.id);
        } else {
          edit(local.store, 'Озеро');
        }
        edit(peer.store, 'Сад');
        await peer.sync.prepare();
        await local.send(peer, confirm: true);
        await peer.send(local, confirm: true);

        Future<Strings> compare() async {
          final s = await t.open(
            local.sync,
            size: defaultTargetPlatform == TargetPlatform.iOS
                ? const Size(390, 844)
                : const Size(1080, 740),
          );
          expect(find.text('${s.syncNeedsChoice} · 1'), findsOneWidget);
          await t.pressConflict(_key('conflicts'));
          expect(find.text('Прогулянка'), findsOneWidget);
          if (field == 'deleted') {
            expect(find.text(s.syncKeep), findsOneWidget);
            expect(find.text(s.syncRemoved), findsOneWidget);
            expect(peer.store.notes().single.body, 'Сад');
          } else {
            expect(find.text('Озеро'), findsOneWidget);
            expect(find.text('Сад'), findsOneWidget);
          }
          return s;
        }

        await compare();
        await t.pressConflict(_key('later'));
        final record = local.sync.conflicts.single.recordId;
        await t.pumpWidget(const SizedBox.shrink());
        local.close();
        peer.close();
        local = open(_local, _other);
        peer = open(_other, _local);
        final s = await compare();
        for (final client in [local, peer]) {
          final c = client.sync.conflicts.single;
          expect((c.kind, c.recordId, c.field), ('note', record, field));
        }
        final winner = local.sync.conflicts.single.variants.singleWhere(
          (v) => v.value == choice,
        );
        await t.pressConflict(_key('choose-$field-${winner.operationId}'));
        final selection = switch (choice) {
          '0' => s.syncKeep,
          '1' => s.syncRemoved,
          _ => choice,
        };
        expect(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.text(selection),
          ),
          findsOneWidget,
        );
        expect(local.sync.conflicts, hasLength(1));
        await t.pressConflict(_key('confirm'));
        expect(find.text(s.syncNoConflicts), findsOneWidget);

        await local.send(peer, confirm: true);
        await peer.send(local, confirm: true);
        for (final client in [local, peer]) {
          final store = client.store;
          expect(client.sync.conflicts, isEmpty);
          if (choice == '1') {
            expect(store.notes(), isEmpty);
            expect(store.notes(day: day), isEmpty);
            expect(store.orderedFolderNotes(folder), isEmpty);
          } else {
            final note = store.notes().single;
            expect(
              (note.title, note.body, note.links),
              ('Прогулянка', 'Сад', links),
            );
            expect(store.notes(day: day).single.id, note.id);
            expect(store.orderedFolderNotes(folder), [note.id]);
          }
        }
      },
      variant: TargetPlatformVariant({
        TargetPlatform.iOS,
        TargetPlatform.macOS,
      }),
    );
  }

  Future<
    ({JournalStore store, JournalSync sync, JournalRecord remote, Strings s})
  >
  noteConflict(WidgetTester t, {double scale = 1}) async {
    final store = JournalStore.memory();
    final sync = store.openSync(
      profileId: _area,
      deviceId: _local,
      peers: () => [_other],
      seal: (_, _, _) async => Uint8List(40),
    );
    addTearDown(() {
      sync.close();
      store.close();
    });
    await sync.enable();
    final base = JournalRecord(_record, 'note', {}).edit(_other, {
      'title': 'Прогулянка',
      'body': 'Парк',
      'pinned': '1',
      'areas': '[]',
      'days': '["2026-12-27"]',
      'tasks': '[]',
    });
    expect(await sync.receive(_other, SyncChange.uuid(), base.bytes()), isTrue);
    final note = store.notes().single;
    store.saveNote(
      id: note.id,
      title: note.title,
      body: 'Озеро',
      links: note.links,
    );
    await sync.prepare();
    final remote = base.edit(_other, {'body': 'Сад'});
    expect(
      await sync.receive(_other, SyncChange.uuid(), remote.bytes()),
      isTrue,
    );
    final s = await t.open(sync, scale: scale, size: const Size(360, 740));
    await t.pressConflict(_key('conflicts'));
    return (store: store, sync: sync, remote: remote, s: s);
  }

  testWidgets('Manual merge previews text and links before saving', (t) async {
    final (:store, :sync, :s, remote: _) = await noteConflict(t, scale: 1.5);
    await t.pressConflict(find.text(s.syncMergeManually));
    final input = _key('merge-text');
    final initial = t.widget<TextField>(input).controller!.text;
    expect(initial, contains('Озеро'));
    expect(initial, contains('Сад'));
    t.view.viewInsets = const FakeViewPadding(bottom: 296);
    await t.pumpAndSettle();
    await t.enterText(input, 'Сад біля озера');
    await t.pressConflict(_key('preview'));
    t.view.resetViewInsets();
    await t.pumpAndSettle();
    expect(find.text('Сад біля озера'), findsOneWidget);
    expect(
      find.textContaining(
        DateFormat.yMMMd('uk').format(DateTime(2026, 12, 27)),
      ),
      findsOneWidget,
    );
    expect(sync.conflicts, hasLength(1));
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(t.widget<TextField>(input).controller!.text, 'Сад біля озера');
    await t.pressConflict(_key('preview'));
    await t.pressConflict(find.text(s.back));
    expect(t.widget<TextField>(input).controller!.text, 'Сад біля озера');
    await t.pressConflict(_key('preview'));
    await t.pressConflict(_key('confirm'));
    expect(sync.conflicts, isEmpty);
    final merged = store.notes().single;
    expect(merged.body, 'Сад біля озера');
    expect(merged.links.days, [DateTime(2026, 12, 27)]);
    expect(merged.pinned, isTrue);
    expect(find.text(s.syncNoConflicts), findsOneWidget);
  });

  testWidgets('A stale manual merge preserves the unsaved draft for copying', (
    t,
  ) async {
    final (:store, :sync, :s, :remote) = await noteConflict(t);
    await t.pressConflict(find.text(s.syncMergeManually));
    await t.enterText(_key('merge-text'), 'Мій варіант');
    await t.pressConflict(_key('preview'));
    final changed = remote.edit(_other, {'body': 'Третій варіант'});
    expect(
      await sync.receive(_other, SyncChange.uuid(), changed.bytes()),
      isTrue,
    );
    await t.pumpAndSettle();
    await t.pressConflict(_key('confirm'));
    expect(find.text(s.syncStale), findsOneWidget);
    final draft = t.widget<TextField>(_key('merge-text'));
    expect(draft.controller!.text, 'Мій варіант');
    expect(draft.readOnly, isTrue);
    expect(_key('confirm'), findsNothing);
    await t.pressConflict(find.text(s.syncCompare));
    expect(find.text('Третій варіант'), findsOneWidget);
    expect(sync.conflicts, hasLength(1));
    expect(store.notes(), hasLength(1));
  });

  testWidgets('Keep both creates a second note only on confirmation', (
    t,
  ) async {
    final (:store, :sync, :s, remote: _) = await noteConflict(t);
    await t.pressConflict(find.text(s.syncKeepBoth));
    expect(find.text(s.syncOriginal), findsOneWidget);
    expect(find.text(s.syncCopy), findsOneWidget);
    await t.pressConflict(find.text(s.cancel));
    expect(store.notes(), hasLength(1));
    expect(sync.conflicts, hasLength(1));
    await t.pressConflict(find.text(s.syncKeepBoth));
    await t.pressConflict(_key('confirm'));
    expect(sync.conflicts, isEmpty);
    expect(store.notes().map((n) => n.body), unorderedEquals(['Озеро', 'Сад']));
    expect(store.notes().map((n) => n.id).toSet(), hasLength(2));
  });

  testWidgets('A newer incoming edit invalidates the open note preview', (
    t,
  ) async {
    final (:store, :sync, :s, :remote) = await noteConflict(t);
    await t.pressConflict(find.text(s.syncKeepBoth));
    final changed = remote.edit(_other, {'body': 'Ліс'});
    expect(
      await sync.receive(_other, SyncChange.uuid(), changed.bytes()),
      isTrue,
    );
    await t.pumpAndSettle();
    await t.pressConflict(_key('confirm'));
    expect(find.text(s.syncStale), findsOneWidget);
    expect(find.text('Ліс'), findsOneWidget);
    expect(find.text('Сад'), findsNothing);
    expect(store.notes(), hasLength(1));
    expect(sync.conflicts, hasLength(1));
  });

  testWidgets(
    'Area order, day text, mood and task title can be chosen independently',
    (t) async {
      final phone = defaultTargetPlatform == TargetPlatform.iOS;
      const day = '2026-12-21';
      const localNote = 'Прогулянка біля озера.\nЗустріч із друзями.';
      const remoteNote = 'Прогулянка біля озера.\nВечірнє тренування.';
      final sync = _Sync()
        ..conflicts = [
          _conflict(
            'order',
            '["sport","work","sleep","$_area"]',
            '["$_area","sleep","work","sport"]',
            kind: 'areaOrder',
            title: '',
          ),
          _conflict('note', localNote, remoteNote, kind: 'day', title: day),
          _conflict('mood', '2', '5', kind: 'day', title: day),
          _conflict(
            'title',
            'Купити книгу',
            'Взяти книгу',
            kind: 'plan',
            title: 'Купити книгу',
          ),
        ];
      final s = await t.open(
        sync,
        size: phone ? const Size(320, 568) : const Size(1080, 760),
        scale: phone ? 1.6 : 1,
      );
      await t.pressConflict(_key('conflicts'));
      await t.pressConflict(_key('choose-order-remote'));
      final localOrder = '${s.sport}\n${s.work}\n${s.sleep}\nСаморозвиток';
      final remoteOrder = 'Саморозвиток\n${s.sleep}\n${s.work}\n${s.sport}';
      expect(find.text(localOrder), findsOneWidget);
      expect(find.text(remoteOrder), findsNWidgets(2));
      expect(find.textContaining('["'), findsNothing);
      expect(find.textContaining('DDDDDDDD'), findsNothing);
      expect(find.textContaining(_area), findsNothing);
      await t.pressConflict(_key('confirm'));

      await t.pressConflict(_key('choose-note-local'));
      expect(find.text(localNote), findsNWidgets(2));
      expect(find.text(remoteNote), findsOneWidget);
      await t.pressConflict(_key('confirm'));
      await t.pressConflict(_key('choose-mood-remote'));
      expect(find.text(s.mood2), findsOneWidget);
      expect(find.text(s.mood5), findsNWidgets(2));
      await t.pressConflict(_key('confirm'));
      await t.pressConflict(_key('choose-title-remote'));
      expect(find.text('Взяти книгу'), findsNWidgets(2));
      await t.pressConflict(_key('confirm'));
      expect(sync.saved, [
        ('order', 'remote'),
        ('note', 'local'),
        ('mood', 'remote'),
        ('title', 'remote'),
      ]);
      expect(find.text(s.syncNoConflicts), findsOneWidget);
      expect(t.takeException(), isNull);
    },
    variant: TargetPlatformVariant({TargetPlatform.iOS, TargetPlatform.macOS}),
  );

  for (final theme in [true, false]) {
    testWidgets(
      'Preference conflicts show the choices for ${theme ? "theme" : "language"}',
      (t) async {
        final sync = _Sync()
          ..conflicts = [
            _conflict(
              'value',
              theme ? 'orbit' : null,
              theme ? 'matcha' : 'en',
              title: theme ? 'theme' : 'language',
              kind: 'preference',
            ),
          ];
        final s = await t.open(sync, size: const Size(320, 568));
        await t.pressConflict(_key('conflicts'));
        expect(find.text(theme ? s.themeTitle : s.language), findsWidgets);
        expect(
          find.text(theme ? s.themeOrbit : s.systemLanguage),
          findsOneWidget,
        );
        expect(find.text(theme ? s.themeMatcha : 'English'), findsOneWidget);
        await t.pressConflict(_key('choose-value-remote'));
        await t.pressConflict(_key('confirm'));
        expect(sync.saved, [('value', 'remote')]);
      },
    );
  }

  for (final (key, local, remote) in const [
    ('holidayEnabled', '0', '1'),
    ('holidayRegion', 'CA-QC', null),
    ('holidayRegion', null, 'PL'),
  ]) {
    testWidgets(
      'Holiday conflict and confirmation localize $key ($local to $remote)',
      (t) async {
        final sync = _Sync()
          ..conflicts = [
            _conflict(
              'value',
              local,
              remote,
              title: key,
              kind: 'holidayPreference',
            ),
          ];
        final s = await t.open(sync, size: const Size(320, 568));
        await t.pressConflict(_key('conflicts'));
        final field = key == 'holidayEnabled'
            ? s.holidayEnabled
            : s.holidayCalendar;
        final (first, second) = switch (local) {
          '0' => (s.settingsOff, s.settingsOn),
          'CA-QC' => ('Квебек', s.holidayAutomatic),
          _ => (s.holidayAutomatic, 'Польща'),
        };
        expect(find.text(s.holidayCatalog), findsOneWidget);
        expect(find.text(field), findsOneWidget);
        expect(find.text(first), findsOneWidget);
        expect(find.text(second), findsOneWidget);
        expect(find.text(key), findsNothing);
        await t.pressConflict(_key('choose-value-remote'));
        final dialog = find.byType(AlertDialog);
        for (final value in [s.holidayCatalog, field, second]) {
          expect(
            find.descendant(of: dialog, matching: find.text(value)),
            findsOneWidget,
          );
        }
        await t.pressConflict(_key('confirm'));
        expect(sync.saved, [('value', 'remote')]);
        expect(sync.conflicts, isEmpty);
      },
    );
  }

  testWidgets(
    'Attachment conflicts show sizes and duration without exposing the payload',
    (t) async {
      final sync = _Sync()
        ..conflicts = [
          _conflict(
            'media',
            '["private-digest",121000,2048]',
            '["private-digest-2",8000,1024]',
            title: '2026-12-27/voice',
            kind: 'attachment',
          ),
        ];
      final s = await t.open(sync, size: const Size(360, 660));
      await t.pressConflict(_key('conflicts'));
      expect(find.textContaining(s.mediaVoice), findsWidgets);
      expect(find.text('2:01 · 2 KiB'), findsOneWidget);
      expect(find.textContaining('private-digest'), findsNothing);
      expect(find.text('0:08 · 1 KiB'), findsOneWidget);
      await t.pressConflict(_key('choose-media-remote'));
      expect(find.textContaining('private-digest'), findsNothing);
      await t.pressConflict(_key('confirm'));
      expect(sync.saved, [('media', 'remote')]);
    },
  );

  testWidgets('Goal rules show the week, area and requirement before saving', (
    t,
  ) async {
    final sync = _Sync()
      ..conflicts = [
        _conflict(
          'rule',
          '["","work",0]',
          '["Ранок","sport",20]',
          kind: 'goalVersion',
          title: 'Рух · Ранок · 2026-12-21',
        ),
      ];
    final s = await t.open(sync);
    await t.pressConflict(_key('conflicts'));
    final monday = DateFormat.yMMMd(s.localeName)
        .format(DateTime(2026, 12, 21));
    expect(find.text('Рух · Ранок · $monday'), findsOneWidget);
    expect(find.text(s.goalRuleTitle), findsOneWidget);
    expect(
      find.text('${s.dayGoalWork} · ${s.work} · ${s.goalNoteDays}'),
      findsOneWidget,
    );
    final walk = 'Ранок · ${s.sport} · ${s.goalWalkFrom} 20 ${s.minutes}';
    expect(find.text(walk), findsOneWidget);
    expect(find.textContaining('["'), findsNothing);
    await t.pressConflict(_key('choose-rule-remote'));
    expect(find.text(walk), findsWidgets);
    await t.pressConflict(_key('confirm'));
    expect(sync.saved, [('rule', 'remote')]);
  });

  testWidgets('Goal conflicts separate frequency, preferences and end date', (
    t,
  ) async {
    final sync = _Sync()
      ..conflicts = [
        _conflict(
          'target',
          '2',
          '4',
          kind: 'goalVersion',
          title: ' · 2026-12-21',
        ),
        _conflict(
          'preferences',
          '0',
          '5',
          kind: 'goalVersion',
          title: 'Рух · 2026-12-21',
        ),
        _conflict('stop', null, '2026-12-28', kind: 'goal', title: ''),
      ];
    final s = await t.open(sync, size: const Size(320, 568), scale: 2);
    await t.pressConflict(_key('conflicts'));
    final date = DateFormat.yMMMd(s.localeName);
    await t.pressConflict(_key('choose-target-remote'));
    expect(
      find.text('${s.dayGoalWeek} · ${date.format(DateTime(2026, 12, 21))}'),
      findsWidgets,
    );
    expect(find.text(s.dayGoalFrequency), findsWidgets);
    expect(find.text('4'), findsWidgets);
    await t.pressConflict(_key('confirm'));
    await t.pressConflict(_key('choose-preferences-remote'));
    expect(find.text(s.goalPrefs), findsWidgets);
    expect(find.text('${s.goalPark} · ${s.goalFriends}'), findsWidgets);
    expect(find.text(s.syncCleared), findsOneWidget);
    await t.pressConflict(_key('confirm'));
    await t.pressConflict(_key('choose-stop-local'));
    expect(find.text(s.dayGoalWeek), findsWidgets);
    expect(find.text(s.scheduleEndTitle), findsWidgets);
    expect(find.text(s.repeatUnlimited), findsWidgets);
    expect(find.text(date.format(DateTime(2026, 12, 28))), findsOneWidget);
    await t.pressConflict(_key('confirm'));
    expect(sync.saved, [
      ('target', 'remote'),
      ('preferences', 'remote'),
      ('stop', 'local'),
    ]);
    expect(t.takeException(), isNull);
  });

  testWidgets(
    'Area conflicts show readable ratings and answers instead of JSON',
    (t) async {
      final sync = _Sync()
        ..conflicts = [
          _conflict(
            'rating',
            '{"scale":"points","rating":4}',
            '{"scale":"points","rating":2}',
            kind: 'areaEntry',
          ),
          _conflict(
            'answers',
            '[]',
            '[{"field":{"id":"pages","name":"Сторінки","kind":"number","unit":"шт."},"value":"12"}]',
            kind: 'areaEntry',
          ),
        ];
      final s = await t.open(sync);
      await t.pressConflict(_key('conflicts'));
      expect(find.text('4 / 5'), findsOneWidget);
      expect(find.text('2 / 5'), findsOneWidget);
      await t.pressConflict(_key('choose-rating-remote'));
      await t.pressConflict(_key('confirm'));
      expect(find.text(s.areaFieldsTitle), findsOneWidget);
      expect(find.text('Сторінки · 12 шт.'), findsOneWidget);
      expect(find.textContaining('"field"'), findsNothing);
    },
  );

  testWidgets('Conflicting colors and linked tasks show labels and titles', (
    t,
  ) async {
    final sync = _Sync()
      ..conflicts = [
        _conflict('color', null, '${0xff76ddc1}', kind: 'plan'),
        _conflict('tasks', '[]', '[["$_record",null]]', kind: 'note'),
      ];
    final s = await t.open(sync);
    await t.pressConflict(_key('conflicts'));
    expect(find.text(s.planColor), findsOneWidget);
    expect(find.text(s.colorAuto), findsOneWidget);
    expect(find.text(s.colorMint), findsOneWidget);
    await t.pressConflict(_key('choose-color-remote'));
    await t.pressConflict(_key('confirm'));
    expect(find.text(s.notesForTask), findsOneWidget);
    expect(find.text(s.syncCleared), findsOneWidget);
    expect(find.text('Читання'), findsOneWidget);
    expect(find.textContaining(_record), findsNothing);
  });

  testWidgets(
    'Session expiry removes conflict values and cancels confirmation',
    (t) async {
      final sync = _Sync();
      final active = ValueNotifier<JournalSync?>(sync);
      addTearDown(active.dispose);
      final s = await t.open(sync, activeSync: active);
      await t.pressConflict(_key('conflicts'));
      await t.pressConflict(_key('choose-name-local'));
      active.value = null;
      await t.pumpAndSettle();
      expect(find.text('Біг'), findsNothing);
      expect(find.text(s.authSessionEnded), findsWidgets);
      expect(_key('confirm'), findsNothing);
      await t.pressConflict(find.text(s.close));
      expect(sync.saved, isEmpty);
    },
  );
  testWidgets(
    'The queue and individual fields update only after confirmation',
    (t) async {
      final sync = _Sync();
      final s = await t.open(sync);
      expect(find.text('${s.syncNeedsChoice} · 1'), findsOneWidget);
      expect(find.text('${s.syncToSend} · 2'), findsOneWidget);
      await t.pressConflict(_key('conflicts'));
      expect(find.text(s.syncAreaName), findsOneWidget);
      expect(find.text('Спорт'), findsOneWidget);
      expect(find.text('Біг'), findsOneWidget);
      expect(find.text('Рух'), findsOneWidget);
      expect(find.text(s.syncLocalVersion), findsOneWidget);
      expect(find.text('iOS · BBBBBB'), findsOneWidget);
      await t.pressConflict(_key('choose-name-local'));
      await t.pressConflict(find.text(s.cancel));
      expect(sync.saved, isEmpty);

      await t.pressConflict(_key('choose-name-remote'));
      sync.pendingCount = 1;
      sync.revision.value++;
      await t.pumpAndSettle();
      await t.pressConflict(_key('confirm'));
      expect(sync.saved, [('name', 'remote')]);
      expect(sync.changed, 1);
      expect(find.text(s.syncNoConflicts), findsOneWidget);
      await t.pressConflict(find.byTooltip(s.back));
      expect(find.text('${s.syncNeedsChoice} · 0'), findsOneWidget);
      expect(find.text('${s.syncToSend} · 2'), findsOneWidget);
    },
  );

  testWidgets('Confirmation becomes stale if another edit reaches this field', (
    t,
  ) async {
    final sync = _Sync();
    final s = await t.open(sync);
    await t.pressConflict(_key('conflicts'));
    await t.pressConflict(_key('choose-name-local'));
    sync.conflicts = [_conflict('name', 'Біг', 'Тренування')];
    sync.revision.value++;
    await t.pumpAndSettle();
    await t.pressConflict(_key('confirm'));
    expect(sync.saved, isEmpty);
    expect(sync.changed, 0);
    expect(find.text(s.syncStale), findsOneWidget);
    expect(find.text('Тренування'), findsOneWidget);
  });

  testWidgets(
    'A blocked or replaced protection generation cancels confirmation',
    (t) async {
      final store = JournalStore.memory();
      addTearDown(store.close);
      final access =
          ProtectionController(
              store,
              const OptionalMethodChannel('test/conflicts'),
            )
            ..enabled = true
            ..loading = false
            ..locked = false;
      addTearDown(access.dispose);
      final sync = _Sync();
      await t.open(sync, protection: access);
      await t.pressConflict(_key('conflicts'));
      await t.pressConflict(_key('choose-name-remote'));
      access.lock();
      access.locked = false;
      await t.pressConflict(_key('confirm'));
      expect(sync.saved, isEmpty);
      access.obscured = true;
      await t.pressConflict(_key('choose-name-local'));
      expect(_key('confirm'), findsNothing);
      expect(sync.changed, 0);
    },
  );

  testWidgets(
    'Icons, deletion and empty values are understandable on small landscape screens',
    (t) async {
      final sync = _Sync()
        ..conflicts = [
          _conflict('icon', 'book', 'sport'),
          _conflict('question', null, 'Як минув день?'),
          _conflict('deleted', '0', '1', title: ''),
        ];
      final s = await t.open(sync, size: const Size(580, 300), scale: 1.6);
      await t.pressConflict(_key('conflicts'));
      await t.pressConflict(_key('choose-icon-remote'));
      expect(find.byIcon(areaIcons['sport']!.$1), findsWidgets);
      await t.pressConflict(_key('confirm'));
      await t.pressConflict(_key('choose-question-local'));
      expect(find.text(s.syncCleared), findsWidgets);
      await t.pressConflict(_key('confirm'));
      await t.pressConflict(_key('choose-deleted-remote'));
      expect(find.text(s.syncRemoved), findsWidgets);
      expect(find.text('${s.syncEntry} · CCCCCCCC'), findsWidgets);
      await t.pressConflict(_key('confirm'));
      expect(sync.saved, [
        ('icon', 'remote'),
        ('question', 'local'),
        ('deleted', 'remote'),
      ]);
      expect(sync.changed, 3);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'An asynchronous failure keeps both versions available for retry',
    (t) async {
      final sync = _Sync()..pending = Completer<void>();
      final s = await t.open(sync, size: const Size(820, 620));
      await t.pressConflict(_key('conflicts'));
      await t.pressConflict(_key('choose-name-local'));
      await t.tap(_key('confirm'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 500));
      expect(
        t.widget<OutlinedButton>(_key('choose-name-local')).onPressed,
        isNull,
      );
      sync.pending!.completeError(StateError('stale'));
      await t.pumpAndSettle();
      expect(sync.changed, 0);
      expect(find.text(s.syncStale), findsOneWidget);
      expect(find.text('Біг'), findsOneWidget);
      expect(find.text('Рух'), findsOneWidget);
    },
  );
}
