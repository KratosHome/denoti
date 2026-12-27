import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/ui/account_page.dart';
import 'package:denoti/ui/journal_shell.dart';
import 'package:denoti/ui/protection.dart';
import 'package:denoti/ui/sync_editor.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _Account extends AccountSession {
  _Account(this.events) : super(null);
  final List<String> events;

  @override
  void resume(JournalStore store) {
    events.add('resume');
    super.resume(store);
  }

  @override
  void dispose() {
    expect(hasListeners, isFalse);
    events.add('dispose');
    super.dispose();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late JournalStore store;
  late ProtectionController protection;
  late List<String> events;
  const navigation = MethodChannel('app.denoti.journal/navigation');
  setUp(() {
    events = [];
    store = JournalStore.memory()..markStarted();
    addTearDown(store.close);
    protection = ProtectionController(store, protectionChannel)
      ..hasOpened = true
      ..loading = false
      ..locked = false;
    addTearDown(protection.dispose);
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(navigation, (call) async {
      events.add(call.method);
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(navigation, null));
  });

  Widget shell({bool welcome = true}) => ProtectionScope(
    notifier: protection,
    child: MaterialApp(
      localizationsDelegates: Strings.localizationsDelegates,
      supportedLocales: Strings.supportedLocales,
      home: JournalShell(
        store: store,
        repeatWelcome: welcome,
        createAccount: () {
          events.add('create');
          return _Account(events);
        },
      ),
    ),
  );

  for (final welcome in [true, false]) {
    final screen = welcome ? 'welcome' : 'day';
    testWidgets(
      'The first $screen frame and notification check precede delivery',
      (t) async {
        t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
        t.binding.addPostFrameCallback((_) => events.add('frame'));
        await t.pumpWidget(shell(welcome: welcome));
        expect(events, ['frame', 'takePending', 'create', 'resume']);
        if (welcome) {
          final strings = Strings.of(t.element(find.byType(JournalShell)));
          await t.tap(find.text(strings.start));
        }
        await t.pumpAndSettle();
        expect(find.byKey(const ValueKey('day-build')), findsOneWidget);
        await t.pumpWidget(const SizedBox.shrink());
        syncEditors(store).value++;
        syncEditors(store).value--;
        expect(events, ['frame', 'takePending', 'create', 'resume', 'dispose']);
      },
    );
  }

  testWidgets('A lock at the end of the first frame prevents account startup', (
    t,
  ) async {
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    protection.enabled = true;
    t.binding.addPostFrameCallback((_) => protection.lock());
    await t.pumpWidget(shell());
    await t.pumpAndSettle();
    expect(events, isEmpty);
  });

  testWidgets('Delivery rechecks editors opened during the first frame', (
    t,
  ) async {
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    final editors = syncEditors(store);
    t.binding.addPostFrameCallback((_) => editors.value++);
    await t.pumpWidget(shell());
    expect(events, isNot(contains('resume')));
    editors.value--;
    await t.pumpAndSettle();
    expect(events.where((e) => e == 'resume'), hasLength(1));
  });

  testWidgets('Rebuilds and remounts keep one delivery subscription', (
    t,
  ) async {
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    for (var i = 0; i < 2; i++) {
      events.clear();
      await t.pumpWidget(shell());
      await t.pumpWidget(shell());
      await withSyncEditor(store, () async {});
      await t.pumpWidget(const SizedBox.shrink());
      expect(events, ['takePending', 'create', 'resume', 'resume', 'dispose']);
    }
  });
}
