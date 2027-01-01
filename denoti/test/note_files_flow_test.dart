import 'dart:convert';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/main.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _channel = MethodChannel('app.denoti.journal/markdown');
const _title = 'Подорож';
const _body = 'Краєвид **над хмарами** 🏔️\n\n- [x] Карта\n- [ ] Чай';
const _markdown = '# $_title\n\n$_body';
const _sourceName = 'Гірський маршрут.md';

Finder _key(String name) => find.byKey(ValueKey(name));

Map<String, Object> _file({String name = _sourceName, Uint8List? bytes}) => {
  'name': name,
  'bytes': bytes ?? utf8.encode(_markdown),
};

extension on WidgetTester {
  Future<void> choose(String id) async {
    final control = _key(id);
    expect(control, findsOneWidget, reason: id);
    if (control.hitTestable().evaluate().isEmpty) {
      await ensureVisible(control);
      await pumpAndSettle();
    }
    expect(control.hitTestable(), findsOneWidget, reason: id);
    await tap(control);
    await pumpAndSettle();
  }

  Future<void> openNotes(JournalStore store, {bool compactRtl = false}) async {
    view.devicePixelRatio = 1;
    view.physicalSize = compactRtl
        ? const Size(320, 568)
        : const Size(390, 844);
    addTearDown(view.reset);
    store.setLanguage(compactRtl ? 'ar' : 'uk');
    await pumpWidget(Denoti(store: store));
    await pumpAndSettle();
    await choose('tab-2');
    await choose('notes-tab-all');
  }

  Future<void> export(int id) async {
    await choose('note-menu-$id');
    await choose('note-export');
    expect(_key('note-export-name'), findsOneWidget);
  }

  String get filename =>
      widget<TextField>(_key('note-export-name')).controller!.text;

  Strings get strings => Strings.of(element(_key('notes-import')));
}

void _expectMarkdownOnly(MethodCall call, String name) {
  expect(call.method, 'save');
  final data = call.arguments as Map;
  expect(data.keys, unorderedEquals(['name', 'bytes']));
  expect(data['name'], name);
  expect(data['bytes'], isA<Uint8List>());
  expect(data['bytes'], orderedEquals(utf8.encode(_markdown)));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late JournalStore store;
  late List<MethodCall> calls;
  Object? reply;

  setUp(() {
    store = JournalStore.memory()..markStarted();
    addTearDown(store.close);
    calls = [];
    reply = null;
    messenger.setMockMethodCallHandler(_channel, (call) async {
      calls.add(call);
      final result = reply;
      if (result is PlatformException) throw result;
      return result;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(_channel, null));
  });

  JournalNote linkedNote() {
    final day = DateTime(2034, 3, 8);
    final task = store.addPlan(
      PlanDraft(title: 'Приватна назва задачі', start: day, minutes: 900),
    );
    final note = store.saveNote(
      title: _title,
      body: _body,
      links: NoteLinks(
        days: [day],
        areas: const ['sport'],
        tasks: [(planId: task, day: null)],
      ),
    );
    store.setNotePinned(note.id, true);
    return store.noteById(note.id)!;
  }

  void expectUnchanged(JournalNote original) {
    final current = store.noteById(original.id)!;
    expect(current.title, original.title);
    expect(current.body, original.body);
    expect(current.links, original.links);
    expect(current.pinned, original.pinned);
    expect(current.updatedAt, original.updatedAt);
  }

  for (final (platform, size) in [
    (TargetPlatform.iOS, const Size(320, 568)),
    (TargetPlatform.macOS, const Size(1080, 780)),
  ]) {
    testWidgets('Markdown imports from Folders use the current destination', (
      t,
    ) async {
      final parent = store.createNoteFolder('Подорожі');
      final folder = store.createNoteFolder(
        'Маршрути до гірських озер',
        parentId: parent,
      );
      await t.openNotes(store);
      t.view.physicalSize = size;
      await t.pumpAndSettle();
      await t.choose('notes-tab-folders');
      reply = _file();
      await t.choose('notes-import');
      expect(store.notes(), isEmpty);
      await t.choose('note-import-confirm');
      final unfiled = store.notes().single;
      expect(store.noteFolderIds()[unfiled.id], isNull);
      await t.choose('note-back');
      await t.choose('folder-none');
      expect(_key('note-open-${unfiled.id}'), findsOneWidget);
      expect(_key('notes-import'), findsOneWidget);
      await t.choose('folder-back');
      await t.choose('folder-$parent');
      await t.choose('folder-$folder');
      await t.choose('notes-import');
      expect(store.notes(), hasLength(1));
      await t.choose('note-import-confirm');
      final copy = store.notes().singleWhere((n) => n.id != unfiled.id);
      expect(store.noteFolderIds(), {copy.id: folder});
      expect(copy.body, _body);
      expect(copy.links.isEmpty, isTrue);
      await t.choose('note-back');
      expect(_key('note-open-${copy.id}'), findsOneWidget);
      expect(_key('note-open-${unfiled.id}'), findsNothing);
      expect(calls.map((call) => call.method), ['pick', 'pick']);
    }, variant: TargetPlatformVariant.only(platform));
  }

  testWidgets('Canceling the picker or read-only preview creates no data', (
    t,
  ) async {
    await t.openNotes(store);
    final s = t.strings;
    await t.choose('notes-import');
    expect(calls.single.method, 'pick');
    expect(calls.single.arguments, isNull);
    expect(_key('note-import-confirm'), findsNothing);
    expect(store.notes(), isEmpty);

    reply = _file();
    await t.choose('notes-import');
    expect(find.textContaining(_sourceName), findsOneWidget);
    expect(find.text(s.notesFilePreview), findsOneWidget);
    expect(find.text(s.notesFileDuplicate), findsNothing);
    expect(_key('note-import-confirm'), findsOneWidget);
    expect(_key('note-body'), findsNothing);
    expect(_key('note-edit'), findsNothing);
    expect(store.notes(), isEmpty);
    await t.choose('note-file-cancel');
    expect(_key('notes-import'), findsOneWidget);
    expect(calls.map((call) => call.method), ['pick', 'pick']);
    expect(store.notes(), isEmpty);
  });

  testWidgets('Each explicit import opens a separate unlinked Markdown copy', (
    t,
  ) async {
    final existing = linkedNote();
    await t.openNotes(store);
    final s = t.strings;
    reply = _file();
    final ids = {existing.id};
    for (var i = 0; i < 2; i++) {
      await t.choose('notes-import');
      expect(store.notes(), hasLength(ids.length));
      expect(find.text(s.notesFileDuplicate), findsOneWidget);
      await t.choose('note-preview-check-1');
      expect(store.notes(), hasLength(ids.length));
      expectUnchanged(existing);
      await t.choose('note-import-confirm');
      final copy = store.notes().where((note) => !ids.contains(note.id)).single;
      ids.add(copy.id);
      expect(copy.title, _title);
      expect(copy.body, _body);
      expect(copy.links.isEmpty, isTrue);
      expect(copy.pinned, isFalse);
      expect(_key('note-menu-${copy.id}'), findsOneWidget);
      expect(_key('note-edit'), findsOneWidget);
      expect(_key('note-body'), findsNothing);
      await t.choose('note-back');
      expect(_key('note-open-${copy.id}'), findsOneWidget);
    }
    expect(calls.map((call) => call.method), ['pick', 'pick']);
    expect(store.notes(), hasLength(3));
    expectUnchanged(existing);
  });

  testWidgets('Invalid files and size errors allow repicking on compact RTL', (
    t,
  ) async {
    await t.openNotes(store, compactRtl: true);
    final s = t.strings;
    for (final (input, message) in [
      (_file(name: 'Нотатка.pdf'), s.notesFileInvalid),
      (_file(bytes: Uint8List.fromList([0xc3, 0x28])), s.notesFileInvalid),
      (_file(bytes: Uint8List(0)), s.notesFileEmpty),
      (PlatformException(code: 'tooLarge'), s.notesFileTooLarge),
    ]) {
      reply = input;
      await t.choose(calls.isEmpty ? 'notes-import' : 'note-file-repick');
      expect(find.text(message), findsOneWidget);
      expect(store.notes(), isEmpty);
      expect(_key('note-import-confirm'), findsNothing);
    }
    reply = _file(name: 'رحلة.markdown');
    await t.choose('note-file-repick');
    expect(store.notes(), isEmpty);
    await t.choose('note-import-confirm');
    expect(store.notes().single.body, _body);
    expect(calls, hasLength(5));
    expect(
      calls.every((c) => c.method == 'pick' && c.arguments == null),
      isTrue,
    );
    await t.choose('note-back');
  });

  testWidgets(
    'List export sends only UTF-8 Markdown and reports the saved name',
    (t) async {
      final note = linkedNote();
      await t.openNotes(store);
      final s = t.strings;
      await t.export(note.id);
      expect(find.text(s.notesFileExportHint), findsOneWidget);
      expect(t.filename, '$_title.md');
      expect(calls, isEmpty);
      await t.enterText(_key('note-export-name'), 'Спогади');
      await t.pumpAndSettle();
      reply = 'Спогади (1).md';
      await t.choose('note-export-save');
      _expectMarkdownOnly(calls.single, 'Спогади.md');
      expect(_key('note-export-name'), findsNothing);
      expect(find.textContaining('Спогади (1).md'), findsOneWidget);
      await t.choose('note-file-back');
      expect(_key('note-open-${note.id}'), findsOneWidget);
      expect(store.notes(), hasLength(1));
      expectUnchanged(note);
    },
  );

  testWidgets('Reader export stays open on cancel and retries failed writes', (
    t,
  ) async {
    final note = linkedNote();
    await t.openNotes(store, compactRtl: true);
    final s = t.strings;
    await t.choose('note-open-${note.id}');
    await t.export(note.id);
    final name = t.filename;
    await t.choose('note-export-save');
    expect(t.filename, name);
    expect(_key('note-file-back'), findsNothing);
    await t.choose('note-file-cancel');
    expect(_key('note-edit'), findsOneWidget);
    expect(calls, hasLength(1));
    expectUnchanged(note);

    await t.export(note.id);
    reply = PlatformException(code: 'write');
    await t.choose('note-export-save');
    expect(_key('note-file-back'), findsNothing);
    expect(find.text(s.notesFileWriteError), findsOneWidget);
    expect(t.filename, name);
    expectUnchanged(note);
    reply = '$_title.md';
    await t.choose('note-export-save');
    expect(calls, hasLength(3));
    for (final call in calls) {
      _expectMarkdownOnly(call, '$_title.md');
    }
    await t.choose('note-file-back');
    expect(_key('note-edit'), findsOneWidget);
    await t.choose('note-back');
    expect(store.notes(), hasLength(1));
    expectUnchanged(note);
  });
}
