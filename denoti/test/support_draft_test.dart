import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/support/support_draft.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/screenshot_fixture.dart';

SupportDraft _draft({
  String contact = '',
  String message = 'Питання 🙌',
  bool pending = false,
  SupportScreenshot? screenshot,
}) => SupportDraft(
  id: SupportDraft.newId(),
  topic: SupportTopic.idea,
  message: message,
  contact: contact,
  includeDevice: true,
  pending: pending,
  screenshot: screenshot,
);

Directory _directory() {
  final root = Directory.systemTemp.createTempSync('denoti-draft-test-');
  addTearDown(() => root.deleteSync(recursive: true));
  return root;
}

void main() {
  test('Rejects non-JPEG data, oversized files and excess caption units', () {
    for (final bytes in [
      Uint8List(0),
      Uint8List.fromList([5, 8, 7, 6, 4]),
      Uint8List(SupportScreenshot.maxBytes + 1),
    ]) {
      expect(() => SupportScreenshot.fromJpeg(bytes), throwsFormatException);
    }
    final image = SupportScreenshot.fromJpeg(supportJpeg());
    expect(_draft(screenshot: image, message: '🙌' * 350).valid, isTrue);
    expect(_draft(screenshot: image, message: '🙌' * 351).valid, isFalse);
    expect(_draft(message: '🙌' * 351).valid, isTrue);
  });

  test('Only the chosen profile restores its image and clears it on removal or delivery', () {
    final root = _directory();
    final store = JournalStore.open(root);
    final draft = _draft(screenshot: SupportScreenshot.fromJpeg(supportJpeg()));
    draft.save(store);
    draft.save(store);
    store.close();
    final reopened = JournalStore.open(root);
    addTearDown(reopened.close);
    expect(SupportDraft.load(reopened)!.screenshot!.bytes, supportJpeg());
    expect(SupportDraft.load(reopened, profile: 'second'), isNull);
    final dir = Directory('${root.path}/support-drafts');
    List<File> images() => dir
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.jpg'))
        .toList();
    final original = images().single;
    _draft(screenshot: SupportScreenshot.fromJpeg(supportJpeg()))
        .save(reopened);
    expect(original.existsSync(), isFalse);
    draft.save(reopened, profile: 'second');
    expect(images(), hasLength(2));
    _draft().save(reopened);
    expect(images(), hasLength(1));
    expect(SupportDraft.load(reopened)!.screenshot, isNull);
    expect(
      SupportDraft.load(reopened, profile: 'second')!.screenshot!.bytes,
      supportJpeg(),
    );
    SupportDraft.clear(reopened, profile: 'second');
    expect(images(), isEmpty);
  });

  test('A missing image cannot silently become a text-only submission', () {
    final root = _directory();
    final store = JournalStore.open(root);
    addTearDown(store.close);
    final draft = _draft(
      screenshot: SupportScreenshot.fromJpeg(supportJpeg()),
      pending: true,
    );
    draft.save(store);
    Directory('${root.path}/support-drafts')
        .listSync()
        .singleWhere((f) => f.path.endsWith('.jpg'))
        .deleteSync();
    final restored = SupportDraft.load(store)!;
    expect(restored.message, draft.message);
    expect(restored.pending, isTrue);
    expect(restored.id, draft.id);
    expect(restored.valid, isFalse);
    expect(restored.screenshot!.bytes, isNull);
  });

  test('Message and contact use the same UTF-16 bounds as the API', () {
    expect(_draft(message: ' \t \n ').validMessage, isFalse);
    expect(_draft(message: '😀' * 1000).validMessage, isTrue);
    expect(_draft(message: '😀' * 1001).validMessage, isFalse);
    expect(_draft(message: 'one\n\ttwo').validMessage, isTrue);
    expect(_draft(message: 'x\x00y').validMessage, isFalse);
    expect(_draft(message: 'x\ud800y').validMessage, isFalse);
    for (final valid in ['', ' \t ', ' abc+test@example.org ', '@name_1']) {
      expect(_draft(contact: valid).validContact, isTrue);
    }
    for (final invalid in [
      'test',
      'x@a',
      'foo @bar.com',
      'a\x7fb@x.net',
      '@abc',
      '@_test',
      '@user_',
      '@test.test',
      '@a\nbcde',
      '@${'a' * 33}',
      '${'a' * 160}@example.org',
    ]) {
      expect(_draft(contact: invalid).validContact, isFalse);
    }
    expect(_draft().id, isNot(_draft().id));
  });

  test('Opening an empty form changes neither preferences nor local state', () {
    final store = JournalStore.memory();
    addTearDown(store.close);
    expect(SupportDraft.load(store), isNull);
    SupportDraft.clear(store);
    expect(store.localJournalGeneration(), isNull);
    _draft().save(store);
    expect(SupportDraft.load(store)?.message, 'Питання 🙌');
    SupportDraft.clear(store);
    expect(SupportDraft.load(store), isNull);
    expect(store.hasSyncEnabled, isFalse);
  });

  test(
    'Offline draft survives restart but not journal copy or restoration',
    () {
      final root = _directory();
      final first = JournalStore.open(root);
      final draft = _draft(
        message: '  Напишіть, будь ласка 🙌\n',
        contact: 'draft@example.org',
      );
      _draft(message: 'earlier').save(first);
      draft.save(first);
      first.close();
      final reopened = JournalStore.open(root);
      final loaded = SupportDraft.load(reopened)!;
      expect(loaded.id, draft.id);
      expect(loaded.contact, draft.contact);
      expect(loaded.topic, draft.topic);
      expect(loaded.message, draft.message);
      expect(loaded.includeDevice, isTrue);
      expect(loaded.pending, isFalse);
      expect(reopened.hasSyncEnabled, isFalse);
      reopened.close();
      final journal = File('${root.path}/denoti.sqlite');
      final bytes = utf8.decode(
        journal.readAsBytesSync(),
        allowMalformed: true,
      );
      expect(bytes, isNot(contains(draft.contact)));
      expect(bytes, isNot(contains(draft.message.trim())));
      final copy = Directory('${root.path}/copy')..createSync();
      journal.renameSync('${copy.path}/denoti.sqlite');
      final imported = JournalStore.open(copy);
      addTearDown(imported.close);
      expect(SupportDraft.load(imported), isNull);
      final replacement = JournalStore.open(root);
      addTearDown(replacement.close);
      replacement.localJournalGeneration(create: true);
      expect(SupportDraft.load(replacement), isNull);
    },
  );

  test(
    'Pending drafts keep the original ID for a status-only check after restart',
    () {
      final root = _directory();
      final first = JournalStore.open(root);
      final draft = _draft(pending: true);
      draft.save(first);
      first.close();
      final reopened = JournalStore.open(root);
      addTearDown(reopened.close);
      final loaded = SupportDraft.load(reopened)!;
      expect(loaded.id, draft.id);
      expect(loaded.pending, isTrue);
      _draft(message: 'Edited').save(reopened);
      final edited = SupportDraft.load(reopened)!;
      expect(edited.id, isNot(draft.id));
      expect(edited.pending, isFalse);
    },
  );

  test(
    'Profiles cannot read or remove each other’s drafts or the local one',
    () {
      final root = _directory();
      final store = JournalStore.open(root);
      addTearDown(store.close);
      const profile = 'https://test.invalid/user-1';
      final partial = _draft(contact: 'unfinished@');
      final local = _draft();
      local.save(store);
      partial.save(store, profile: profile);
      expect(SupportDraft.load(store, profile: 'user-2'), isNull);
      expect(
        SupportDraft.load(store, profile: profile)?.contact,
        partial.contact,
      );
      final folder = Directory('${root.path}/support-drafts');
      expect(
        folder.listSync().map((f) => f.path).join(),
        isNot(contains('user-1')),
      );
      if (!Platform.isWindows) {
        expect(folder.statSync().mode & 0x3f, 0);
      }
      SupportDraft.clear(store, profile: profile);
      SupportDraft.clear(store, profile: profile);
      expect(SupportDraft.load(store, profile: profile), isNull);
      expect(SupportDraft.load(store)?.id, local.id);
      SupportDraft.clear(store);
      expect(folder.listSync(), isEmpty);
    },
  );

  test(
    'Damaged or oversized local drafts are never submitted or displayed',
    () {
      final root = _directory();
      final store = JournalStore.open(root);
      addTearDown(store.close);
      _draft().save(store);
      final file = Directory('${root.path}/support-drafts')
          .listSync()
          .whereType<File>()
          .single;
      for (final data in ['{', '{"id":false}', 'x' * 40000]) {
        file.writeAsStringSync(data);
        expect(SupportDraft.load(store), isNull);
      }
      _draft().save(store);
      expect(SupportDraft.load(store)?.valid, isTrue);
      File('${file.path}.pending').writeAsStringSync('interrupted');
      SupportDraft.clear(store);
      expect(file.parent.listSync(), isEmpty);
    },
  );
}
