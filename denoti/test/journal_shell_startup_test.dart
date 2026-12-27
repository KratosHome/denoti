import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/ui/account_page.dart';
import 'package:denoti/ui/insights.dart';
import 'package:denoti/ui/journal_shell.dart';
import 'package:denoti/ui/notes_page.dart';
import 'package:denoti/ui/plans_page.dart';
import 'package:denoti/ui/protection.dart';
import 'package:denoti/ui/sync_editor.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _Account extends AccountSession {
  _Account(this.events) : super(null);
  final List<String> events;

  @override
  Map<String, String> get alarmPeers {
    events.add('alarmPeers');
    return super.alarmPeers;
  }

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

  final platforms = TargetPlatformVariant({
    TargetPlatform.iOS,
    TargetPlatform.macOS,
  });
  for (final reminders in [true, false]) {
    final target = reminders ? 'reminders' : 'a future task date';
    testWidgets('A cold notification shows $target on the first plans frame', (
      t,
    ) async {
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      final now = DateTime.now();
      final day = DateTime(now.year, now.month, now.day + 8);
      final id = store.addPlan(
        PlanDraft(title: 'Trip', start: day, minutes: 540),
      );
      final key = day.year * 10000 + day.month * 100 + day.day;
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        navigation,
        (_) async => reminders ? 'reminders' : 'task:$key',
      );
      await t.pumpWidget(shell(welcome: false));
      expect(find.byType(PlansPage, skipOffstage: false), findsNothing);
      await t.pump();
      final item = reminders ? 'reminder-add' : 'plan-open-$id';
      expect(find.byKey(ValueKey(item)), findsOneWidget);
    }, variant: platforms);
  }

  testWidgets(
    'Day mounts plans, notes and statistics only on demand and keeps each state',
    (t) async {
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = defaultTargetPlatform == TargetPlatform.iOS
          ? const Size(402, 874)
          : const Size(940, 650);
      addTearDown(t.view.reset);
      await t.pumpWidget(shell());
      final strings = Strings.of(t.element(find.byType(JournalShell)));
      await t.tap(find.text(strings.start));
      await t.pumpAndSettle();
      final plans = find.byType(PlansPage, skipOffstage: false);
      final stats = find.byType(StatsPage, skipOffstage: false);
      final notes = find.byType(NotesPage, skipOffstage: false);
      expect(plans, findsNothing);
      expect(stats, findsNothing);
      expect(notes, findsNothing);
      expect(events, isNot(contains('alarmPeers')));

      Future<void> choose(String key) async {
        await t.tap(find.byKey(ValueKey(key)));
        await t.pumpAndSettle();
      }

      await choose('tab-3');
      final calendar = t.state(stats);
      await choose('stats-calendar');
      expect(plans, findsNothing);
      expect(notes, findsNothing);
      await choose('tab-1');
      final tasks = t.state(plans);
      await choose('plan-next-week');
      await choose('tab-2');
      final notebook = t.state(notes);
      await choose('tab-0');
      expect(t.state(stats), same(calendar));
      expect(t.state(plans), same(tasks));
      expect(t.state(notes), same(notebook));
      await choose('tab-3');
      expect(t.widget<StatsPage>(stats).showCalendar, isTrue);
      await choose('tab-1');
      expect(find.byKey(const ValueKey('plan-today')), findsOneWidget);
    },
    variant: platforms,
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
