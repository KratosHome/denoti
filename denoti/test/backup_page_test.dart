import 'dart:async';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/main.dart';
import 'package:denoti/ui/alarm_session.dart';
import 'package:denoti/ui/alerts.dart';
import 'package:denoti/ui/journal_shell.dart';
import 'package:denoti/ui/native_services.dart';
import 'package:denoti/ui/protection.dart';
import 'package:denoti/ui/sync_editor.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import 'password_focus.dart';

const channel = MethodChannel('app.denoti.journal/backup');
const passphrase = 'Фіолетовий ліс у горах';
const date = 1797671600000;
Finder keyed(String id) => find.byKey(ValueKey(id));

extension on WidgetTester {
  void expectWholeWords(String text) {
    final label = renderObject<RenderParagraph>(find.text(text));
    for (final word in RegExp(r'\S+').allMatches(text)) {
      final boxes = label.getBoxesForSelection(
        TextSelection(baseOffset: word.start, extentOffset: word.end),
      );
      expect(
        boxes.map((box) => box.top).toSet(),
        hasLength(1),
        reason: word[0],
      );
    }
  }

  Future<void> choose(Finder item) async {
    await Scrollable.ensureVisible(element(item), alignment: .5);
    await pumpAndSettle();
    await tap(item);
    await pumpAndSettle();
  }

  Future<Strings> openStorage({
    JournalStore? journal,
    bool welcome = false,
    Size size = const Size(360, 680),
  }) async {
    view.devicePixelRatio = 1;
    view.physicalSize = size;
    addTearDown(view.reset);
    final store = (journal ?? JournalStore.memory())..setLanguage('uk');
    addTearDown(store.close);
    if (!welcome) store.markStarted();
    await pumpWidget(Denoti(store: store));
    await pumpAndSettle();
    final s = Strings.of(element(find.byType(Scaffold).first));
    if (welcome) {
      await choose(find.text(s.sync));
    } else {
      await choose(keyed('tab-4'));
      await choose(keyed('settings-storage'));
    }
    expect(find.text(s.settingsSyncInfo), findsOneWidget);
    expect(find.text(s.syncOnlineOnly), findsNothing);
    return s;
  }

  Future<void> fill(String value, {String? repeat}) async {
    await enterText(keyed('protection-backup-password'), value);
    if (repeat != null) {
      await enterText(keyed('protection-backup-repeat'), repeat);
    }
    await pumpAndSettle();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(
    () => (FontLoader(
      'Manrope',
    )..addFont(rootBundle.load('assets/Manrope.ttf'))).load(),
  );
  late List<MethodCall> calls;
  late Future<Object?> Function(MethodCall) handle;
  late bool requested;
  int? automaticStamp;
  late Future<bool> Function() readPreference;
  late Future<bool> Function(bool) writePreference;
  late Future<int?> Function() resume;
  late Future<Object?> Function(String) folderRequest;
  late List<String> folderCalls;
  late List<int> deadlines;
  late int resumes;
  setUp(() {
    calls = [];
    requested = false;
    automaticStamp = null;
    readPreference = () async => requested;
    writePreference = (value) async => requested = value;
    resume = () async => null;
    folderRequest = (_) async => null;
    folderCalls = [];
    deadlines = [];
    resumes = 0;
    handle = (call) async => call.method == 'lastModified' ? null : date;
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method.endsWith('Folder')) {
        expectSync(call.arguments, isNull);
        folderCalls.add(call.method);
        return folderRequest(call.method);
      }
      if (call.method == 'lastAutomaticModified') {
        expectSync(call.arguments, isNull);
        return automaticStamp;
      }
      if (call.method == 'getAutomaticBackupRequested') {
        expectSync(call.arguments, isNull);
        return readPreference();
      }
      if (call.method == 'setAutomaticBackupRequested') {
        return writePreference(call.arguments as bool);
      }
      if (call.method == 'resumeAutomaticSession') {
        expectSync(call.arguments, isNull);
        resumes++;
        return resume();
      }
      if (call.method == 'scheduleAutomaticBackup') {
        deadlines.add(call.arguments as int);
        return null;
      }
      calls.add(call);
      return handle(call);
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
  });

  final automatic = keyed('backup-automatic');
  Switch preference(WidgetTester t) => t.widget<Switch>(automatic);

  testWidgets(
    'Automatic backup preference survives reopening without touching the archive',
    (t) async {
      final s = await t.openStorage(size: passwordWindow);
      await t.choose(keyed('storage-backup'));
      expect(preference(t).value, isFalse);
      for (final value in [true, false]) {
        await t.choose(automatic);
        expect(preference(t).value, value);
        expect(requested, value);
        final semantics = t.getSemantics(automatic);
        expect(semantics, isSemantics(hasTapAction: true, isToggled: value));
        expect(semantics.label, contains(s.backupAutomatic));
        expect(semantics.label, contains(s.backupAutomaticHint));
        await t.binding.handlePopRoute();
        await t.pumpAndSettle();
        await t.choose(keyed('storage-backup'));
        expect(preference(t).value, value);
        expect(find.text(s.backupAutomaticHint), findsOneWidget);
        expect(find.text(s.backupSuccess), findsNothing);
      }
      expect(calls.map((c) => c.method), List.filled(3, 'lastModified'));
    },
    variant: passwordPlatforms,
  );

  testWidgets(
    'Automatic backup label stays readable when resizing with large text',
    (t) async {
      final s = await t.openStorage(size: passwordWindow);
      await t.choose(keyed('storage-backup'));
      t.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      for (final size in [const Size(320, 568), const Size(980, 720)]) {
        t.view.physicalSize = size;
        await t.pumpAndSettle();
        await t.ensureVisible(automatic);
        await t.pumpAndSettle();
        t.expectWholeWords(s.backupAutomatic);
        expect(automatic.hitTestable(), findsOneWidget);
        final previous = preference(t).value;
        await t.choose(find.text(s.backupAutomatic));
        expect(preference(t).value, !previous);
        expect(t.takeException(), isNull);
      }
    },
    variant: passwordPlatforms,
  );

  testWidgets('A preference read failure still allows both exports and retry', (
    t,
  ) async {
    automaticStamp = date + 1000;
    handle = (call) async =>
        call.method == 'lastModified' ? date : 'copy.denoti';
    readPreference = () async => throw PlatformException(code: 'unavailable');
    final s = await t.openStorage();
    await t.choose(keyed('storage-backup'));
    expect(find.text(s.backupAutomaticReadError), findsOneWidget);
    expect(automatic, findsNothing);
    await t.choose(find.text(s.backupExport));
    expect(find.text(s.backupExportSuccess), findsOneWidget);
    await t.choose(find.text(s.backupAutomaticExport));
    expect(find.text(s.backupExportSuccess), findsOneWidget);
    readPreference = () async => true;
    await t.choose(find.text(s.retry));
    expect(preference(t).value, isTrue);
    expect(find.text(s.backupAutomaticReadError), findsNothing);
    expect(calls.map((c) => c.method), [
      'lastModified',
      'export',
      'exportAutomatic',
    ]);
  });

  testWidgets(
    'Automatic backup write is exclusive and a failure keeps the saved choice',
    (t) async {
      final pending = Completer<bool>();
      var writes = 0;
      requested = true;
      writePreference = (value) {
        writes++;
        expect(value, isFalse);
        return pending.future;
      };
      final s = await t.openStorage(size: passwordWindow);
      await t.choose(keyed('storage-backup'));
      await t.ensureVisible(automatic);
      await t.pumpAndSettle();
      await t.tap(automatic);
      await t.pump();
      expect(preference(t).onChanged, isNull);
      await t.tap(automatic);
      expect(writes, 1);
      pending.completeError(
        PlatformException(code: 'unavailable', message: 'private'),
      );
      await t.pumpAndSettle();
      expect(preference(t).value, isTrue);
      expect(find.text(s.backupAutomaticError), findsOneWidget);
      expect(find.textContaining('private'), findsNothing);
      writePreference = (value) async => requested = value;
      await t.choose(automatic);
      expect(preference(t).value, isFalse);
      expect(find.text(s.backupAutomaticError), findsNothing);
      expect(calls.single.method, 'lastModified');
    },
  );

  final day = DateTime(2027, 1, 2);
  const delay = Duration(minutes: 5);
  Iterable<MethodCall> writes() =>
      calls.where((c) => c.method == 'createAutomatic');

  Future<Strings> startAutomatic(
    WidgetTester t,
    JournalStore store, {
    bool create = false,
  }) async {
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    requested = true;
    handle = (call) async {
      if (call.method == 'lastModified' && create) return null;
      if (call.method == 'createAutomatic') return automaticStamp = date + 1000;
      if (call.method == 'exportAutomatic') return 'test.denoti';
      if (call.method == 'create' || call.method == 'verify') {
        return {'modified': date, 'keySaved': true};
      }
      return date;
    };
    final s = await t.openStorage(journal: store, size: passwordWindow);
    await t.choose(keyed('storage-backup'));
    expect(find.text(s.backupAutomaticUnlock), findsOneWidget);
    await t.fill(passphrase, repeat: create ? passphrase : null);
    await t.choose(keyed('protection-backup-submit'));
    expect(calls.last.method, create ? 'create' : 'verify');
    expect(calls.last.arguments, {
      'password': passphrase,
      if (create) 'expected': null,
      'automatic': true,
    });
    expect(find.text(s.backupAutomaticActive), findsOneWidget);
    return s;
  }

  final chooseFolder = keyed('backup-folder-choose');
  final removeFolder = keyed('backup-folder-remove');
  final retryFolder = keyed('backup-folder-retry');
  const getFolder = 'getAutomaticBackupFolder';
  const pickFolder = 'chooseAutomaticBackupFolder';
  const clearFolder = 'removeAutomaticBackupFolder';
  const saveFolder = 'saveAutomaticBackupToFolder';

  void expectTime(Strings s, String location, int? stamp) {
    final time = keyed('backup-$location-time');
    final label = location == 'device'
        ? s.backupAutomaticLatest
        : s.backupFolderLatest;
    final value = stamp == null
        ? s.backupTimeUnknown
        : DateFormat.yMMMd(s.localeName)
              .add_Hm()
              .format(DateTime.fromMillisecondsSinceEpoch(stamp));
    expect(
      find.descendant(of: time, matching: find.text(label)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: time, matching: find.text(value)),
      findsOneWidget,
    );
  }

  testWidgets(
    'Folder selection is optional and survives cancellation and reopening',
    (t) async {
      String? selected;
      String? choice = 'Мої копії';
      folderRequest = (method) async {
        if (method == pickFolder) {
          if (choice == null) return null;
          selected = choice;
        }
        if (method == clearFolder) {
          selected = null;
          return true;
        }
        return selected == null
            ? null
            : {
                'name': selected,
                'pending': false,
                if (selected == 'Мої копії') 'lastSavedAt': date,
              };
      };
      final s = await t.openStorage(size: passwordWindow);
      await t.choose(keyed('storage-backup'));
      expect(folderCalls, isEmpty);
      expect(chooseFolder, findsNothing);
      await t.choose(automatic);
      expect(find.text(s.backupFolderLocal), findsOneWidget);
      expectTime(s, 'device', null);
      expect(find.text(s.backupFolderLatest), findsNothing);
      expect(find.text(s.backupFolderHint), findsOneWidget);
      expect(s.backupFolderHint, contains('7'));
      await t.choose(chooseFolder);
      expect(find.text('Мої копії'), findsOneWidget);
      expect(find.text(s.backupFolderChange), findsOneWidget);
      choice = null;
      await t.choose(chooseFolder);
      expect(find.text('Мої копії'), findsOneWidget);
      expectTime(s, 'folder', date);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      await t.choose(keyed('storage-backup'));
      expect(find.text('Мої копії'), findsOneWidget);
      expectTime(s, 'folder', date);
      choice = 'Щоденник';
      await t.choose(chooseFolder);
      expect(find.text('Щоденник'), findsOneWidget);
      expectTime(s, 'folder', null);
      await t.choose(removeFolder);
      expect(find.text(s.backupFolderLocal), findsOneWidget);
      expect(find.text(s.backupFolderLatest), findsNothing);
      expect(removeFolder, findsNothing);
      expect(folderCalls, [
        getFolder,
        pickFolder,
        pickFolder,
        getFolder,
        pickFolder,
        clearFolder,
      ]);
      expect(writes(), isEmpty);
      expect(preference(t).value, isTrue);
      await t.pumpWidget(const SizedBox.shrink());
    },
    variant: passwordPlatforms,
  );

  testWidgets(
    'Folder delivery retries the verified copy without another journal write',
    (t) async {
      final store = JournalStore.memory();
      var offline = true;
      const earlier = date - 3600000;
      const delivered = date + 7200000;
      automaticStamp = earlier;
      folderRequest = (method) async => {
        'name': 'Архів',
        'pending': method == saveFolder && offline,
        'lastSavedAt': offline ? earlier : delivered,
      };
      final s = await startAutomatic(t, store);
      expectTime(s, 'device', earlier);
      expectTime(s, 'folder', earlier);
      for (final location in ['device', 'folder']) {
        final indicator = keyed('backup-$location-time');
        final label = location == 'device'
            ? s.backupAutomaticLatest
            : s.backupFolderLatest;
        final labelPosition = t.getTopLeft(find.text(label));
        final timePosition = t.getTopLeft(
          find.descendant(of: indicator, matching: find.byType(Text)).last,
        );
        if (passwordWindow.width < 500) {
          expect(timePosition.dy, greaterThan(labelPosition.dy));
        } else {
          expect(timePosition.dy, labelPosition.dy);
        }
      }
      store.save(day, (mood: 3, note: 'Committed'));
      await t.pump();
      await t.pump(delay);
      await t.pumpAndSettle();
      expect(writes(), hasLength(1));
      expect(folderCalls.last, saveFolder);
      expectTime(s, 'device', date + 1000);
      expectTime(s, 'folder', earlier);
      expect(find.text(s.backupFolderWriteError), findsOneWidget);
      expect(find.text(s.backupAutomaticFailed), findsNothing);
      expect(find.text(s.backupAutomaticExport), findsOneWidget);
      offline = false;
      await t.choose(retryFolder);
      expect(folderCalls.where((m) => m == saveFolder), hasLength(2));
      expect(writes(), hasLength(1));
      expect(find.text(s.backupFolderWriteError), findsNothing);
      expect(find.text('Архів'), findsOneWidget);
      expectTime(s, 'device', date + 1000);
      expectTime(s, 'folder', delivered);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      await t.choose(keyed('storage-backup'));
      expectTime(s, 'device', date + 1000);
      expectTime(s, 'folder', delivered);
      await t.pumpWidget(const SizedBox.shrink());
    },
    variant: passwordPlatforms,
  );

  testWidgets('Folder errors keep the last choice and redact native paths', (
    t,
  ) async {
    folderRequest = (method) async {
      if (method != getFolder) {
        throw PlatformException(
          code: 'unavailable',
          message: '/private/location',
        );
      }
      return {'name': 'Архів', 'pending': false};
    };
    final s = await t.openStorage(size: passwordWindow);
    await t.choose(keyed('storage-backup'));
    await t.choose(automatic);
    await t.fill(passphrase);
    await t.choose(chooseFolder);
    expect(find.text(s.backupFolderError), findsOneWidget);
    expect(find.text('Архів'), findsOneWidget);
    expect(find.textContaining('private'), findsNothing);
    expect(find.text(passphrase), findsNothing);
    await t.choose(retryFolder);
    expect(find.text(s.backupFolderError), findsNothing);
    await t.choose(removeFolder);
    expect(find.text('Архів'), findsOneWidget);
    expect(find.text(s.backupFolderError), findsOneWidget);
    await t.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('A pending folder write can be detached after a cold start', (
    t,
  ) async {
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    requested = true;
    resume = () async => 0;
    final pending = Completer<Object?>();
    folderRequest = (method) async {
      if (method == saveFolder) return pending.future;
      if (method == clearFolder) return true;
      return {'name': 'Архів', 'pending': true};
    };
    final s = await t.openStorage(size: passwordWindow);
    expect(folderCalls, [getFolder, saveFolder]);
    await t.tap(keyed('storage-backup'));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    await t.pump();
    expect(find.text('Архів'), findsOneWidget);
    await t.ensureVisible(removeFolder);
    await t.pump();
    await t.tap(removeFolder);
    await t.pump();
    expect(folderCalls.last, clearFolder);
    pending.complete({'name': 'Архів', 'pending': false, 'lastSavedAt': date});
    await t.pumpAndSettle();
    expect(find.text(s.backupFolderLocal), findsOneWidget);
    expect(find.text(s.backupFolderLatest), findsNothing);
    expect(writes(), isEmpty);
    await t.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('A late folder delivery cannot restore a removed selection', (
    t,
  ) async {
    final store = JournalStore.memory();
    final pending = Completer<Object?>();
    folderRequest = (method) async {
      if (method == saveFolder) return pending.future;
      if (method == clearFolder) return true;
      return {'name': 'Архів', 'pending': false};
    };
    final s = await startAutomatic(t, store);
    store.save(day, (mood: 4, note: 'Latest'));
    await t.pump();
    await t.pump(delay);
    await t.pump();
    await t.ensureVisible(removeFolder);
    await t.pump();
    await t.tap(removeFolder);
    await t.pump();
    expect(folderCalls.last, clearFolder);
    pending.complete({'name': 'Архів', 'pending': true});
    await t.pumpAndSettle();
    expect(find.text(s.backupFolderLocal), findsOneWidget);
    expect(find.text(s.backupFolderWriteError), findsNothing);
    await t.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('A long folder name wraps when resizing with large text', (
    t,
  ) async {
    final longName = 'Щоденник-' * 18;
    automaticStamp = date;
    folderRequest = (_) async => {
      'name': longName,
      'pending': false,
      'lastSavedAt': date,
    };
    final s = await t.openStorage(size: passwordWindow);
    await t.choose(keyed('storage-backup'));
    await t.choose(automatic);
    t.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    for (final size in [const Size(320, 568), const Size(980, 720)]) {
      t.view.physicalSize = size;
      await t.pumpAndSettle();
      expect(find.text(longName), findsOneWidget);
      expectTime(s, 'device', date);
      expectTime(s, 'folder', date);
      await t.ensureVisible(chooseFolder);
      await t.pumpAndSettle();
      expect(chooseFolder.hitTestable(), findsOneWidget);
      expect(find.text(s.backupFolderRemove), findsOneWidget);
      expect(t.takeException(), isNull);
    }
    await t.pumpWidget(const SizedBox.shrink());
  }, variant: passwordPlatforms);

  testWidgets(
    'Keychain resumes on cold start without opening settings or sending a password',
    (t) async {
      final store = JournalStore.memory()..markStarted();
      addTearDown(store.close);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      requested = true;
      resume = () async => 0;
      await t.pumpWidget(Denoti(store: store));
      await t.pumpAndSettle();
      expect(resumes, 1);
      await t.pump(delay);
      expect(calls, isEmpty);
      store.save(day, (mood: 4, note: 'After startup'));
      await t.pump();
      expect(deadlines.single, greaterThan(0));
      await t.pump(delay);
      expect(calls.single.method, 'createAutomatic');
      expect(calls.single.arguments, isNull);
      await t.pumpWidget(const SizedBox.shrink());
    },
    variant: passwordPlatforms,
  );

  testWidgets('Restart preserves the remaining time without a full new delay', (
    t,
  ) async {
    final store = JournalStore.memory()..markStarted();
    addTearDown(store.close);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    requested = true;
    resume = () async =>
        DateTime.now().add(const Duration(minutes: 2)).millisecondsSinceEpoch;
    await t.pumpWidget(Denoti(store: store));
    await t.pumpAndSettle();
    await t.pump(const Duration(minutes: 1));
    expect(writes(), isEmpty);
    await t.pump(const Duration(seconds: 61));
    expect(writes(), hasLength(1));
    await t.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('A pending backup survives a restart and waits for unlock', (
    t,
  ) async {
    final store = JournalStore.memory()..markStarted();
    await startAutomatic(t, store);
    store.save(day, (mood: null, note: 'Before restart'));
    await t.pump();
    expect(deadlines.single, greaterThan(0));
    await t.pumpWidget(const SizedBox.shrink());
    resumes = 0;
    calls.clear();
    resume = () async => 1;
    const protection = MethodChannel('test.backup.unlock');
    final messenger = t.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      protection,
      (call) async => {
        'accepted': true,
        'enabled': true,
        'biometric': false,
        'delay': 0,
        'kind': 'none',
        'retryAfter': 0,
      },
    );
    addTearDown(() => messenger.setMockMethodCallHandler(protection, null));
    await t.pumpWidget(Denoti(store: store, protectionChannel: protection));
    await t.pumpAndSettle();
    final access = ProtectionScope.of(t.element(find.byType(Scaffold).first));
    expect(access.locked, isTrue);
    expect(resumes, 0);
    expect(writes(), isEmpty);
    expect(await access.run('unlock'), isNull);
    await t.pumpAndSettle();
    expect(resumes, 1);
    expect(writes(), hasLength(1));
    expect(
      calls.any((c) => c.method == 'verify' || c.method == 'create'),
      isFalse,
    );
    resume = () async => 0;
    access.lock();
    await t.pumpAndSettle();
    expect(calls.last.method, 'endAutomaticSession');
    expect(await access.run('unlock'), isNull);
    await t.pumpAndSettle();
    expect(resumes, 2);
    await t.pump(delay);
    expect(writes(), hasLength(1));
    await t.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('An edit during Keychain lookup restarts an overdue deadline', (
    t,
  ) async {
    final store = JournalStore.memory();
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    requested = true;
    final pending = Completer<int>();
    resume = () => pending.future;
    final s = await t.openStorage(journal: store);
    await t.choose(keyed('storage-backup'));
    expect(find.text(s.backupAutomaticKeyPending), findsOneWidget);
    store.save(day, (mood: 4, note: 'Newer edit'));
    await t.pump();
    pending.complete(1);
    await t.pumpAndSettle();
    expect(find.text(s.backupAutomaticActive), findsOneWidget);
    await t.pump(const Duration(minutes: 4));
    expect(writes(), isEmpty);
    await t.pump(const Duration(minutes: 1));
    expect(writes(), hasLength(1));
    await t.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Disabling while Keychain is loading ignores a late session', (
    t,
  ) async {
    final store = JournalStore.memory();
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    requested = true;
    final pending = Completer<int>();
    resume = () => pending.future;
    final s = await t.openStorage(journal: store);
    await t.choose(keyed('storage-backup'));
    await t.choose(automatic);
    expect(calls.last.method, 'endAutomaticSession');
    pending.complete(1);
    await t.pumpAndSettle();
    store.save(day, (mood: 4, note: 'Disabled'));
    await t.pump();
    await t.pump(delay);
    expect(writes(), isEmpty);
    expect(find.text(s.backupAutomaticActive), findsNothing);
    await t.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'Keychain failures keep manual verification available and never display secrets',
    (t) async {
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      requested = true;
      resume = () async =>
          throw PlatformException(code: 'keychain', message: 'private');
      var saved = false;
      handle = (call) async => call.method == 'verify'
          ? {'modified': date, 'keySaved': saved}
          : date;
      final s = await t.openStorage(size: passwordWindow);
      await t.choose(keyed('storage-backup'));
      expect(find.text(s.backupAutomaticKeyError), findsOneWidget);
      expect(find.textContaining('private'), findsNothing);
      for (final value in [false, true]) {
        saved = value;
        await t.fill(passphrase);
        await t.choose(keyed('protection-backup-submit'));
        expect(find.text(s.backupSuccess), findsOneWidget);
        expect(
          find.text(s.backupAutomaticKeyError),
          saved ? findsNothing : findsOneWidget,
        );
        expect(
          find.text(s.backupAutomaticActive),
          saved ? findsOneWidget : findsNothing,
        );
      }
      writePreference = (value) async {
        requested = value;
        throw PlatformException(code: 'keyRemoval', message: 'private');
      };
      await t.choose(automatic);
      expect(preference(t).value, isFalse);
      expect(find.text(s.backupAutomaticKeyRemovalError), findsOneWidget);
      expect(find.textContaining('private'), findsNothing);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await t.pumpAndSettle();
      expect(find.text(s.backupAutomaticKeyRemovalError), findsNothing);
      expect(resumes, 1);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'Five quiet minutes after the last committed edit save one separate backup',
    (t) async {
      final store = JournalStore.memory();
      final s = await startAutomatic(t, store, create: true);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      await t.pump(delay);
      expect(writes(), isEmpty);
      store.save(day, (mood: 4, note: 'First'));
      await t.pump();
      await t.pump(const Duration(minutes: 4));
      store.writeDraft(
        day,
        const DaySnapshot(entry: (mood: null, note: 'Draft')),
      );
      await t.pump();
      await t.pump(const Duration(minutes: 4));
      store.setThemeKey('porcelain');
      await t.pump();
      await t.pump(const Duration(seconds: 59));
      expect(writes(), isEmpty);
      await t.pump(const Duration(seconds: 1));
      await t.pumpAndSettle();
      expect(writes().single.arguments, isNull);
      await t.pump(delay * 2);
      expect(writes(), hasLength(1));
      await t.choose(keyed('storage-backup'));
      expect(find.textContaining(s.backupAutomaticLatest), findsOneWidget);
      await t.choose(find.text(s.backupAutomaticExport));
      expect(calls.last.method, 'exportAutomatic');
      expect(calls.last.arguments, {'expected': date + 1000});
      expect(find.text(s.backupExportSuccess), findsOneWidget);
      await t.pumpWidget(const SizedBox.shrink());
    },
    variant: passwordPlatforms,
  );

  testWidgets(
    'Disabling automatic backups cancels the timer and requires a new verification',
    (t) async {
      final store = JournalStore.memory();
      final s = await startAutomatic(t, store);
      store.save(day, (mood: 4, note: 'First'));
      await t.pump();
      await t.choose(automatic);
      expect(calls.last.method, 'endAutomaticSession');
      await t.choose(automatic);
      expect(find.text(s.backupAutomaticUnlock), findsOneWidget);
      store.save(day, (mood: 4, note: 'Second'));
      await t.pump();
      await t.pump(delay * 2);
      expect(writes(), isEmpty);
    },
  );

  testWidgets('Locking the journal ends the session before the timer fires', (
    t,
  ) async {
    final store = JournalStore.memory();
    await startAutomatic(t, store);
    store.save(day, (mood: 3, note: 'Locked'));
    await t.pump();
    ProtectionScope.of(t.element(automatic))
      ..enabled = true
      ..lock();
    await t.pump();
    expect(calls.where((c) => c.method == 'endAutomaticSession'), hasLength(1));
    await t.pump(delay);
    expect(writes(), isEmpty);
    await t.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('A stale session waits for verification before retrying', (
    t,
  ) async {
    final store = JournalStore.memory();
    final s = await startAutomatic(t, store);
    handle = (call) async {
      if (call.method == 'createAutomatic' && writes().length == 1) {
        throw PlatformException(code: 'stale');
      }
      if (call.method == 'verify') return {'modified': date, 'keySaved': true};
      return date + 1000;
    };
    store.save(day, (mood: null, note: 'Saved'));
    await t.pump();
    await t.pump(delay);
    await t.pumpAndSettle();
    expect(find.text(s.backupAutomaticUnlock), findsOneWidget);
    expect(calls.last.method, 'endAutomaticSession');
    await t.pump(delay);
    expect(writes(), hasLength(1));
    await t.fill(passphrase);
    await t.choose(keyed('protection-backup-submit'));
    expect(writes(), hasLength(2));
    expect(find.text(s.backupAutomaticActive), findsOneWidget);
    expect(find.text(s.backupAutomaticExport), findsOneWidget);
    await t.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('A later edit retries a failed write after a new quiet period', (
    t,
  ) async {
    final store = JournalStore.memory();
    final s = await startAutomatic(t, store);
    handle = (call) async => throw PlatformException(code: 'unavailable');
    store.save(day, (mood: 4, note: 'First'));
    await t.pump();
    await t.pump(delay);
    await t.pump(delay);
    expect(writes(), hasLength(1));
    handle = (call) async => date + 1000;
    store.save(day, (mood: 4, note: 'Second'));
    await t.pump();
    await t.pump(delay);
    await t.pumpAndSettle();
    expect(writes(), hasLength(2));
    expect(find.text(s.backupAutomaticFailed), findsNothing);
    await t.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('An edit during a backup schedules another without overlapping', (
    t,
  ) async {
    final store = JournalStore.memory();
    await startAutomatic(t, store);
    final pending = Completer<int>();
    handle = (call) async =>
        writes().length == 1 ? pending.future : date + 2000;
    store.save(day, (mood: 4, note: 'First'));
    await t.pump();
    await t.pump(delay);
    expect(writes(), hasLength(1));
    store.save(day, (mood: 4, note: 'Second'));
    await t.pump();
    await t.pump(delay);
    expect(writes(), hasLength(1));
    pending.complete(date + 1000);
    await t.pumpAndSettle();
    expect(writes(), hasLength(2));
    await t.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'A failed automatic backup retains the previous export and permits retry',
    (t) async {
      final store = JournalStore.memory();
      automaticStamp = date - 3600000;
      final s = await startAutomatic(t, store);
      handle = (call) async =>
          throw PlatformException(code: 'unavailable', message: 'private');
      store.save(day, (mood: null, note: 'Saved'));
      await t.pump();
      await t.pump(delay);
      await t.pumpAndSettle();
      expect(find.text(s.backupAutomaticFailed), findsOneWidget);
      expectTime(s, 'device', date - 3600000);
      expect(find.text(s.backupAutomaticExport), findsOneWidget);
      expect(find.textContaining('private'), findsNothing);
      handle = (call) async => date + 1000;
      await t.choose(find.text(s.retry));
      expect(writes(), hasLength(2));
      expect(find.text(s.backupAutomaticFailed), findsNothing);
      expectTime(s, 'device', date + 1000);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'Overdue backup waits for the foreground without losing the edit',
    (t) async {
      final store = JournalStore.memory();
      await startAutomatic(t, store);
      store.save(day, (mood: null, note: 'Saved'));
      await t.pump();
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await t.pump(delay);
      expect(writes(), isEmpty);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await t.pumpAndSettle();
      expect(writes(), hasLength(1));
      await t.pumpWidget(const SizedBox.shrink());
    },
    variant: passwordPlatforms,
  );

  for (final replace in [false, true]) {
    testWidgets(
      'A concurrent change stops ${replace ? 'replacement' : 'creation'} until refresh',
      (t) async {
        int? stamp = replace ? date : null;
        handle = (call) async {
          if (call.method == 'lastModified') return stamp;
          throw PlatformException(code: 'stale');
        };
        final s = await t.openStorage(size: passwordWindow);
        await t.choose(keyed('storage-backup'));
        if (replace) await t.choose(find.text(s.backupReplace));
        await t.fill(passphrase, repeat: passphrase);
        stamp = date + 1000;
        final submit = keyed('protection-backup-submit');
        await t.choose(submit);
        expect(find.text(s.backupExportStale), findsOneWidget);
        expect(find.text(s.backupCreateError), findsNothing);
        expect(find.text(s.backupSuccess), findsNothing);
        expect(submit, findsNothing);
        expect(find.byType(TextField), findsNothing);
        await t.choose(find.text(s.retry));
        expect(calls.map((call) => call.method), [
          'lastModified',
          'create',
          'lastModified',
        ]);
        expect(find.text(s.backupVerify), findsOneWidget);
        expect(t.widget<FilledButton>(submit).onPressed, isNull);
        expect(find.text(passphrase), findsNothing);
      },
      variant: passwordPlatforms,
    );

    testWidgets(
      'Password focus when ${replace ? 'replacing' : 'creating'} a backup',
      (t) async {
        if (replace) handle = (_) async => date;
        final s = await t.openStorage(size: passwordWindow);
        await t.choose(keyed('storage-backup'));
        if (replace) await t.choose(find.text(s.backupReplace));
        await t.fill(passphrase, repeat: passphrase);
        await checkPasswordFocus(t, [
          'backup-password',
          'backup-repeat',
        ], submit: keyed('protection-backup-submit'));
        expect(calls.map((call) => call.method), ['lastModified']);
      },
      variant: passwordPlatforms,
    );
  }

  testWidgets('The backup heading keeps words intact at larger text sizes', (
    t,
  ) async {
    final s = await t.openStorage(size: const Size(375, 667));
    await t.choose(keyed('storage-backup'));
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    for (final scale in [1.0, 2.0]) {
      t.platformDispatcher.textScaleFactorTestValue = scale;
      await t.pumpAndSettle();
      t.expectWholeWords(s.backupTitle);
      expect(t.takeException(), isNull);
    }
  }, variant: passwordPlatforms);

  for (final existing in [false, true]) {
    final operation = existing ? 'verify' : 'create';
    testWidgets(
      'iPhone storage settings reopen the keyboard on tap to $operation a backup',
      (t) async {
        if (existing) handle = (_) async => date;
        final s = await t.openStorage(size: passwordWindow);
        await t.choose(keyed('storage-backup'));

        final password = keyed('protection-backup-password');
        final keyboard = t.testTextInput;
        await t.tap(password);
        await t.pump();
        expect(keyboard.isVisible, isTrue);
        expect(keyboard.setClientArgs!['obscureText'], isTrue);

        // Hide the keyboard without moving the cursor out of the field.
        keyboard.hide();
        await t.pump(const Duration(milliseconds: 100));
        expect(keyboard.hasAnyClients, isTrue);
        await t.tap(password);
        await t.pump();
        expect(keyboard.isVisible, isTrue);
        keyboard.enterText(passphrase);
        await t.pump();
        if (!existing) {
          await keyboard.receiveAction(TextInputAction.next);
          await t.pumpAndSettle();
          expect(keyboard.isVisible, isTrue);
          expect(keyboard.setClientArgs!['obscureText'], isTrue);
          keyboard.enterText(passphrase);
          await t.pump();
        }
        expect(calls, hasLength(1));
        expect(keyboard.setClientArgs!['inputAction'], 'TextInputAction.done');
        await keyboard.receiveAction(TextInputAction.done);
        await t.pumpAndSettle();
        expect(calls.map((c) => c.method), ['lastModified', operation]);
        expect(find.text(s.backupSuccess), findsOneWidget);
        await t.binding.handlePopRoute();
        await t.pumpAndSettle();
        expect(keyed('storage-backup'), findsOneWidget);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );
  }

  testWidgets('Welcome only explains exchange and never reads backups', (
    t,
  ) async {
    final s = await t.openStorage(welcome: true);
    expect(find.text(s.backupTitle), findsNothing);
    expect(calls, isEmpty);
  });

  testWidgets('No Apple backup controls without Apple services', (t) async {
    debugAppleServicesOverride = false;
    final s = await t.openStorage();
    expect(find.text(s.backupTitle), findsNothing);
    expect(calls, isEmpty);
  });

  testWidgets(
    'A separate passphrase and verified create are required for success',
    (t) async {
      final s = await t.openStorage();
      expect(calls, isEmpty);
      await t.choose(keyed('storage-backup'));
      expect(calls.single.method, 'lastModified');
      final submit = keyed('protection-backup-submit');
      for (final value in ['abc', '            ', 'different password']) {
        await t.fill(
          value,
          repeat: value == 'different password' ? passphrase : value,
        );
        expect(t.widget<FilledButton>(submit).onPressed, isNull);
      }
      expect(find.text(s.protectMismatch), findsOneWidget);
      await t.fill(passphrase, repeat: passphrase);
      final pending = Completer<int?>();
      handle = (_) => pending.future;
      await t.ensureVisible(submit);
      await t.pumpAndSettle();
      await t.tap(submit);
      await t.pump();
      expect(find.text(s.backupSuccess), findsNothing);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(calls.last.method, 'create');
      expect(calls.last.arguments, {'password': passphrase, 'expected': null});
      pending.complete(date);
      await t.pumpAndSettle();
      expect(find.text(s.backupSuccess), findsOneWidget);
      expect(find.text(passphrase), findsNothing);
      expect(find.text(s.backupVerify), findsOneWidget);
      expect(calls, hasLength(2));
    },
  );

  testWidgets('A failed status read never implies a missing copy', (t) async {
    handle = (_) async => throw PlatformException(code: 'unavailable');
    final s = await t.openStorage();
    await t.choose(keyed('storage-backup'));
    expect(find.text(s.backupReadError), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    handle = (_) async => date;
    await t.choose(find.text(s.retry));
    expect(find.text(s.backupVerify), findsOneWidget);
    expect(calls.map((call) => call.method), ['lastModified', 'lastModified']);
  });

  testWidgets(
    'Verifying never replaces a backup, and errors do not expose data',
    (t) async {
      handle = (call) async {
        if (call.method == 'verify') {
          throw PlatformException(code: 'invalidBackup', message: 'sensitive');
        }
        return date;
      };
      final s = await t.openStorage();
      await t.choose(keyed('storage-backup'));
      await t.fill(passphrase);
      await t.choose(find.text(s.backupVerify));
      expect(calls.last.method, 'verify');
      expect(find.text(s.backupVerifyError), findsOneWidget);
      expect(find.textContaining('sensitive'), findsNothing);
      expect(find.text(s.backupSuccess), findsNothing);
      handle = (_) async => date;
      await t.fill(passphrase);
      await t.choose(find.text(s.backupVerify));
      expect(find.text(s.backupSuccess), findsOneWidget);
      expect(calls.map((c) => c.method), ['lastModified', 'verify', 'verify']);
    },
  );

  testWidgets(
    'Replacement requires a new matching password and the known version',
    (t) async {
      handle = (call) async {
        if (call.method == 'create') throw PlatformException(code: 'tooLarge');
        return date;
      };
      final s = await t.openStorage();
      await t.choose(keyed('storage-backup'));
      await t.choose(find.text(s.backupReplace));
      expect(find.text(s.backupReplacePrompt), findsOneWidget);
      await t.choose(find.text(s.cancel));
      expect(calls, hasLength(1));
      await t.choose(find.text(s.backupReplace));
      await t.fill(passphrase, repeat: passphrase);
      await t.choose(keyed('protection-backup-submit'));
      expect(calls.last.arguments, {'password': passphrase, 'expected': date});
      expect(find.text(s.backupTooLarge), findsOneWidget);
      expect(find.text(s.backupSuccess), findsNothing);
      await t.choose(find.text(s.cancel));
      expect(find.text(s.backupVerify), findsOneWidget);
    },
  );

  testWidgets('Local backup opens independently and clears unfinished input', (
    t,
  ) async {
    final s = await t.openStorage();
    await t.choose(keyed('storage-backup'));
    expect(find.text(s.backupIntro), findsOneWidget);
    expect(find.textContaining('Перед підключенням'), findsNothing);
    await t.fill(passphrase, repeat: passphrase);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(keyed('storage-backup'), findsOneWidget);

    await t.choose(keyed('storage-backup'));
    expect(calls.map((c) => c.method), ['lastModified', 'lastModified']);
    expect(find.text(passphrase), findsNothing);
    final submit = keyed('protection-backup-submit');
    expect(t.widget<FilledButton>(submit).onPressed, isNull);
  });

  testWidgets(
    'An existing file is never treated as evidence of a successful restore',
    (t) async {
      final s = await t.openStorage();
      handle = (call) async => call.method == 'verify' ? null : date;
      await t.choose(keyed('storage-backup'));
      expect(find.text(s.backupSuccess), findsNothing);
      await t.fill(passphrase);
      await t.choose(find.text(s.backupVerify));
      expect(find.text(s.backupVerifyError), findsOneWidget);
      expect(find.text(s.backupSuccess), findsNothing);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(keyed('storage-backup'), findsOneWidget);
      expect(calls.map((c) => c.method), ['lastModified', 'verify']);
    },
  );

  testWidgets(
    'Only an existing copy can be exported, including right after creation',
    (t) async {
      final s = await t.openStorage();
      await t.choose(keyed('storage-backup'));
      final save = keyed('protection-backup-export');
      expect(save, findsNothing);
      await t.fill(passphrase, repeat: passphrase);
      await t.choose(keyed('protection-backup-submit'));
      expect(find.text(s.backupExportHint), findsOneWidget);
      handle = (_) async => 'Denoti-2026-12-19-111320-dce845c1.denoti';
      await t.choose(save);
      expect(calls.map((c) => c.method), ['lastModified', 'create', 'export']);
      expect(calls.last.arguments, {'expected': date});
      expect(find.text(s.backupExportSuccess), findsOneWidget);
      await t.choose(find.text(s.backupReplace));
      expect(save, findsNothing);
      expect(find.text(s.backupExportSuccess), findsNothing);
      await t.choose(find.text(s.cancel));
      expect(save, findsOneWidget);
    },
  );

  testWidgets(
    'Export sends just the displayed version, waits for the picker and permits cancellation',
    (t) async {
      final pending = Completer<String?>();
      handle = (call) {
        if (call.method == 'lastModified') return Future.value(date);
        return pending.future;
      };
      final s = await t.openStorage(size: passwordWindow);
      await t.choose(keyed('storage-backup'));
      final save = keyed('protection-backup-export');
      expect(find.text(s.backupExport), findsOneWidget);
      await t.fill(passphrase);
      await t.ensureVisible(save);
      await t.pumpAndSettle();
      await t.tap(save);
      await t.pump();
      await t.pump(const Duration(milliseconds: 150));
      expect(calls.map((c) => c.method), ['lastModified', 'export']);
      expect(t.widget<FilledButton>(save).onPressed, isNull);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(find.text(passphrase), findsNothing);
      await t.binding.handlePopRoute();
      await t.pump();
      expect(save, findsOneWidget);
      expect(calls.map((c) => c.method), ['lastModified', 'export']);
      expect(calls.last.arguments, {'expected': date});
      pending.complete(null);
      await t.pumpAndSettle();
      expect(find.text(s.backupExportSuccess), findsNothing);
      expect(find.text(s.backupExportError), findsNothing);
      expect(find.text(s.backupSuccess), findsNothing);
      handle = (_) async => 'Denoti.denoti';
      await t.choose(save);
      expect(find.text(s.backupExportSuccess), findsOneWidget);
      expect(find.text(s.backupSuccess), findsNothing);
      handle = (_) async => null;
      await t.choose(save);
      expect(find.text(s.backupExportSuccess), findsNothing);
      expect(calls.where((c) => c.method == 'export'), hasLength(3));
    },
    variant: passwordPlatforms,
  );

  testWidgets('A changed copy must be reloaded before another export', (
    t,
  ) async {
    handle = (_) async => date;
    final s = await t.openStorage();
    await t.choose(keyed('storage-backup'));
    final save = keyed('protection-backup-export');
    handle = (_) async =>
        throw PlatformException(code: 'unavailable', message: 'private path');
    await t.choose(save);
    expect(find.text(s.backupExportError), findsOneWidget);
    expect(find.textContaining('private path'), findsNothing);
    handle = (_) async => throw PlatformException(code: 'stale');
    await t.choose(save);
    expect(find.text(s.backupExportStale), findsOneWidget);
    expect(save, findsNothing);
    expect(find.text(s.backupReplace), findsNothing);
    handle = (_) async => date + 1000;
    await t.choose(find.text(s.retry));
    expect(calls.last.method, 'lastModified');
    handle = (_) async => 'Second.denoti';
    await t.choose(save);
    expect(calls.last.arguments, {'expected': date + 1000});
    expect(find.text(s.backupExportSuccess), findsOneWidget);
    expect(find.text(s.backupExportStale), findsNothing);
  });

  const picked = {
    'id': 'test-selection',
    'name': 'Denoti-2026-12-28-115207-b1dbc923.denoti',
    'modified': date,
  };
  final pick = keyed('protection-backup-import');
  final input = keyed('protection-import-password');
  final check = keyed('protection-import-check');

  final restore = keyed('protection-import-restore');
  final password = keyed('protection-restore-password');
  final confirm = keyed('protection-restore-confirm');

  Future<Strings> confirmPage(WidgetTester t, JournalStore store) async {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    const activity = MethodChannel('app.denoti.journal/timer-activity');
    messenger.setMockMethodCallHandler(
      alarmsChannel,
      (_) async => {'mode': 'alarm', 'status': 'ok'},
    );
    messenger.setMockMethodCallHandler(alertsChannel, (_) async => 'ok');
    messenger.setMockMethodCallHandler(activity, (_) async => null);
    addTearDown(() {
      for (final channel in [activity, alertsChannel, alarmsChannel]) {
        messenger.setMockMethodCallHandler(channel, null);
      }
    });
    handle = (call) async => switch (call.method) {
      'pickImport' => picked,
      'previewImport' => {'entries': 1, 'attachments': 0},
      _ => null,
    };
    final s = await t.openStorage(size: passwordWindow, journal: store);
    await t.choose(keyed('storage-backup'));
    await t.choose(pick);
    expect(restore, findsNothing);
    await t.enterText(input, passphrase);
    await t.choose(check);
    await t.choose(restore);
    expect(find.text(s.backupRestoreWarning), findsOneWidget);
    expect(find.text(s.backupRestoreAlarms), findsOneWidget);
    expect(t.widget<TextField>(password).controller!.text, isEmpty);
    expect(t.widget<FilledButton>(confirm).onPressed, isNull);
    return s;
  }

  testWidgets(
    'Restore requires an explicit action after preview and can be cancelled',
    (t) async {
      final store = JournalStore.memory();
      final s = await confirmPage(t, store);
      await t.enterText(password, passphrase);
      await t.pumpAndSettle();
      await checkPasswordFocus(t, ['restore-password'], submit: confirm);
      await t.showKeyboard(password);
      await t.testTextInput.receiveAction(TextInputAction.done);
      await t.pumpAndSettle();
      expect(calls.last.method, 'previewImport');
      await t.choose(find.text(s.cancel));
      expect(find.text(s.backupSuccess), findsOneWidget);
      expect(find.text(passphrase), findsNothing);
      await t.choose(restore);
      expect(t.widget<TextField>(password).controller!.text, isEmpty);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      await t.choose(find.text(s.close));
      expect(calls.map((c) => c.method), [
        'lastModified',
        'pickImport',
        'previewImport',
        'discardImport',
      ]);
      expect(store.requiresSyncOptIn, isFalse);
    },
    variant: passwordPlatforms,
  );

  testWidgets(
    'A wrong second password can be retried. Only one commit runs with delivery paused',
    (t) async {
      final store = JournalStore.memory();
      final day = DateUtils.dateOnly(DateTime.now());
      store.save(day, (mood: null, note: 'Before restore'));
      final s = await confirmPage(t, store);
      handle = (call) async =>
          throw PlatformException(code: 'invalidPassword', message: 'secret');
      await t.enterText(password, 'wrong again');
      await t.pumpAndSettle();
      await t.choose(confirm);
      expect(find.text(s.backupRestorePasswordError), findsOneWidget);
      expect(find.textContaining('secret'), findsNothing);
      expect(find.text('wrong again'), findsNothing);
      expect(store.readBetween(day, day)[day]!.note, 'Before restore');
      final pending = Completer<bool>();
      handle = (call) => pending.future;
      await t.enterText(password, passphrase);
      await t.pumpAndSettle();
      final submit = t.widget<FilledButton>(confirm).onPressed!;
      submit();
      submit();
      await t.pump();
      await t.pump(const Duration(milliseconds: 16));
      expect(syncEditors(store).value, greaterThan(0));
      expect(find.byType(JournalShell, skipOffstage: false), findsNothing);
      expect(find.text(s.backupRestoreProgress), findsOneWidget);
      expect(find.text(passphrase), findsNothing);
      expect(calls.map((c) => c.method), [
        'lastModified',
        'pickImport',
        'previewImport',
        'restoreImport',
        'restoreImport',
      ]);
      expect(calls.last.arguments, {
        'id': picked['id'],
        'password': passphrase,
        'confirmed': true,
      });
      store.save(day, (mood: null, note: 'After restore'));
      pending.complete(true);
      await t.pumpAndSettle();
      expect(syncEditors(store).value, 0);
      expect(find.text(s.backupRestoreSuccess), findsOneWidget);
      expect(find.byType(JournalShell), findsOneWidget);
      expect(store.readBetween(day, day)[day]!.note, 'After restore');
      expect(calls.last.method, 'restoreImport');
    },
    variant: passwordPlatforms,
  );

  testWidgets('Failed transaction returns to the original journal', (t) async {
    final store = JournalStore.memory();
    final day = DateTime(2026, 1, 8);
    store.save(day, (mood: 4, note: 'Original'));
    final s = await confirmPage(t, store);
    handle = (call) async {
      if (call.method == 'discardImport') return null;
      throw PlatformException(code: 'restoreFailed', message: 'private path');
    };
    await t.enterText(password, passphrase);
    await t.pumpAndSettle();
    await t.choose(confirm);
    expect(find.text(s.backupRestoreError), findsOneWidget);
    expect(find.textContaining('private path'), findsNothing);
    expect(find.text(s.backupRestoreSuccess), findsNothing);
    await t.choose(find.text(s.close));
    expect(calls.last.method, 'discardImport');
    expect(store.readBetween(day, day)[day]!.note, 'Original');
    expect(store.requiresSyncOptIn, isFalse);
    expect(find.byType(JournalShell), findsOneWidget);
  });

  testWidgets(
    'An external file can be checked without an existing local backup',
    (t) async {
      handle = (call) async => switch (call.method) {
        'pickImport' => picked,
        'previewImport' => {'entries': 27, 'attachments': 3},
        _ => null,
      };
      final s = await t.openStorage(size: passwordWindow);
      await t.choose(keyed('storage-backup'));
      await t.fill(passphrase, repeat: passphrase);
      await t.choose(pick);
      expect(calls.last.method, 'pickImport');
      expect(calls.last.arguments, isNull);
      expect(find.text(passphrase), findsNothing);
      expect(find.text(picked['name']! as String), findsOneWidget);
      expect(find.text(s.backupCreate), findsNothing);
      expect(t.widget<FilledButton>(check).onPressed, isNull);
      await t.enterText(input, passphrase);
      await t.pumpAndSettle();
      await checkPasswordFocus(t, ['import-password'], submit: check);
      await t.choose(check);
      expect(calls.last.arguments, {
        'id': picked['id'],
        'password': passphrase,
      });
      expect(find.text(s.backupSuccess), findsOneWidget);
      expect(find.text(s.backupImportWarning), findsOneWidget);
      expect(find.text(s.backupImportAttachments), findsOneWidget);
      expect(find.text('27'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      expect(find.text(s.backupReplace), findsNothing);
      await t.choose(find.text(s.close));
      expect(find.text(s.backupCreate), findsOneWidget);
      expect(find.text(passphrase), findsNothing);
      expect(calls.map((c) => c.method), [
        'lastModified',
        'pickImport',
        'previewImport',
        'discardImport',
      ]);
    },
    variant: passwordPlatforms,
  );

  testWidgets('A cancelled or rejected file never displaces a local backup', (
    t,
  ) async {
    handle = (call) async => call.method == 'lastModified' ? date : null;
    final s = await t.openStorage();
    await t.choose(keyed('storage-backup'));
    await t.fill(passphrase);
    final choosing = Completer<Object?>();
    handle = (_) => choosing.future;
    await t.ensureVisible(pick);
    await t.pumpAndSettle();
    await t.tap(pick);
    await t.pump();
    expect(t.widget<FilledButton>(pick).onPressed, isNull);
    expect(find.text(passphrase), findsNothing);
    await t.binding.handlePopRoute();
    await t.pump();
    choosing.complete(null);
    await t.pumpAndSettle();
    expect(find.text(s.backupImportReadError), findsNothing);
    expect(find.text(s.backupVerify), findsOneWidget);
    for (final failure in {
      'unavailable': s.backupImportReadError,
      'invalidBackup': s.backupImportReadError,
      'tooLarge': s.backupImportTooLarge,
      'incompatible': s.backupImportIncompatible,
    }.entries) {
      handle = (_) async =>
          throw PlatformException(code: failure.key, message: 'sensitive path');
      await t.choose(pick);
      expect(find.text(failure.value), findsOneWidget);
      expect(find.textContaining('sensitive'), findsNothing);
      expect(find.text(s.backupExport), findsOneWidget);
      expect(find.text(s.backupSuccess), findsNothing);
    }
    handle = (_) async => picked;
    await t.choose(pick);
    await t.enterText(input, passphrase);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(calls.last.method, 'discardImport');
    expect(calls.last.arguments, {'id': picked['id']});
    expect(find.text(passphrase), findsNothing);
    expect(find.text(s.backupVerify), findsOneWidget);
    expect(calls.map((c) => c.method), [
      'lastModified',
      ...List.filled(6, 'pickImport'),
      'discardImport',
    ]);
  });

  testWidgets('Retry checks the same selection and never double-submits', (
    t,
  ) async {
    handle = (call) async {
      if (call.method == 'lastModified') {
        throw PlatformException(code: 'unavailable');
      }
      if (call.method == 'pickImport') return picked;
      throw PlatformException(code: 'invalidBackup', message: 'private data');
    };
    final s = await t.openStorage();
    await t.choose(keyed('storage-backup'));
    expect(find.text(s.backupReadError), findsOneWidget);
    await t.choose(pick);
    expect(find.text(s.backupImportHint), findsOneWidget);
    await t.enterText(input, 'wrong password');
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pumpAndSettle();
    expect(find.text(s.backupVerifyError), findsOneWidget);
    expect(find.text('wrong password'), findsNothing);
    expect(find.textContaining('private data'), findsNothing);
    expect(find.text(s.backupImportAttachments), findsNothing);
    final pending = Completer<Object?>();
    handle = (_) => pending.future;
    await t.enterText(input, passphrase);
    await t.pumpAndSettle();
    final onTap = t.widget<FilledButton>(check).onPressed!;
    onTap();
    onTap();
    await t.pump();
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.text(passphrase), findsNothing);
    expect(find.text(s.backupVerifyError), findsNothing);
    await t.binding.handlePopRoute();
    await t.pump();
    expect(calls.map((c) => c.method), [
      'lastModified',
      'pickImport',
      'previewImport',
      'previewImport',
    ]);
    pending.complete({'entries': 0, 'attachments': 0});
    await t.pumpAndSettle();
    expect(find.text(s.backupImportWarning), findsOneWidget);
    expect(find.text('0'), findsNWidgets(2));
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.text(s.backupReadError), findsOneWidget);
    expect(calls.last.method, 'discardImport');
    expect(calls, hasLength(5));
  });

  testWidgets(
    'An incompatible or stale selection is closed without showing counts',
    (t) async {
      final s = await t.openStorage();
      await t.choose(keyed('storage-backup'));
      for (final code in ['incompatible', 'stale', 'malformed']) {
        handle = (call) async {
          if (call.method == 'pickImport') return picked;
          if (call.method == 'discardImport') return null;
          if (code == 'malformed') return {'entries': -1, 'attachments': 10};
          throw PlatformException(code: code);
        };
        await t.choose(pick);
        await t.enterText(input, passphrase);
        await t.choose(check);
        expect(
          find.text(
            code == 'incompatible'
                ? s.backupImportIncompatible
                : s.backupImportReadError,
          ),
          findsOneWidget,
        );
        expect(find.byType(TextField), findsNothing);
        expect(find.text(s.backupSuccess), findsNothing);
        expect(find.text(s.backupImportAttachments), findsNothing);
        await t.choose(find.text(s.close));
        expect(calls.last.method, 'discardImport');
      }
    },
  );

  testWidgets('A late file selection is released if the screen closes', (
    t,
  ) async {
    final pending = Completer<Object?>();
    handle = (call) async =>
        call.method == 'pickImport' ? pending.future : null;
    await t.openStorage();
    await t.choose(keyed('storage-backup'));
    await t.tap(pick);
    await t.pump();
    await t.pumpWidget(const SizedBox.shrink());
    pending.complete(picked);
    await t.pumpAndSettle();
    expect(calls.map((c) => c.method), [
      'lastModified',
      'pickImport',
      'discardImport',
    ]);
    expect(t.takeException(), isNull);
  });

  testWidgets(
    'File names and an enlarged preview fit a narrow screen and a resized window',
    (t) async {
      final s = await t.openStorage();
      t.platformDispatcher.textScaleFactorTestValue = 1.85;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      t.view.physicalSize = const Size(320, 568);
      await t.pumpAndSettle();
      await t.choose(keyed('storage-backup'));
      handle = (call) async => call.method == 'pickImport'
          ? {...picked, 'name': '${"ДовгаНазва" * 12}.denoti'}
          : {'entries': 1270, 'attachments': 82};
      await t.choose(pick);
      expect(find.textContaining(s.backupImportDate), findsOneWidget);
      t.view.physicalSize = const Size(700, 320);
      t.view.viewInsets = const FakeViewPadding(bottom: 165);
      await t.enterText(input, passphrase);
      await t.pumpAndSettle();
      await t.choose(check);
      t.view.viewInsets = FakeViewPadding.zero;
      for (final size in [const Size(320, 568), const Size(1040, 780)]) {
        t.view.physicalSize = size;
        await t.pumpAndSettle();
        expect(find.text(s.backupImportWarning), findsOneWidget);
        expect(find.text('1270'), findsOneWidget);
        expect(t.takeException(), isNull);
      }
      await t.choose(restore);
      for (final size in [const Size(320, 568), const Size(1040, 780)]) {
        t.view.physicalSize = size;
        await t.pumpAndSettle();
        expect(find.text(s.backupRestoreWarning), findsOneWidget);
        expect(t.widget<FilledButton>(confirm).onPressed, isNull);
        expect(t.takeException(), isNull);
      }
      await t.choose(find.text(s.cancel));
      await t.choose(find.text(s.close));
    },
  );

  testWidgets('Backup form fits large text and landscape with keyboard', (
    t,
  ) async {
    final s = await t.openStorage();
    t.platformDispatcher.textScaleFactorTestValue = 1.65;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    t.view.physicalSize = const Size(320, 568);
    await t.pumpAndSettle();
    await t.choose(keyed('storage-backup'));
    expect(find.text(s.backupIntro), findsOneWidget);
    t.view.physicalSize = const Size(700, 320);
    t.view.viewInsets = const FakeViewPadding(bottom: 165);
    await t.pumpAndSettle();
    await t.fill(passphrase, repeat: passphrase);
    await t.choose(keyed('protection-backup-submit'));
    expect(find.text(s.backupSuccess), findsOneWidget);
    handle = (_) async => 'Denoti.denoti';
    await t.choose(keyed('protection-backup-export'));
    expect(find.text(s.backupExportSuccess), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
