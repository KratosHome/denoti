import 'package:denoti/app_time/app_time_access.dart';
import 'package:denoti/app_time/usage_limit.dart';
import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings.dart';
import 'package:denoti/l10n/generated/strings_uk.dart';
import 'package:denoti/sync/change.dart';
import 'package:denoti/ui/app_limit_editor.dart';
import 'package:denoti/ui/app_time_page.dart';
import 'package:denoti/ui/sync_editor.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _key(String key) => find.byKey(ValueKey(key));

extension on WidgetTester {
  Future<void> choose(String key) async {
    final target = _key(key).last;
    await Scrollable.ensureVisible(element(target), alignment: .5);
    await pumpAndSettle();
    await tap(target);
    await pumpAndSettle();
  }

  bool get canSave => widget<ButtonStyleButton>(_key('app-limit-save')).enabled;
}

void main() {
  final today = DateTime(2026, 12, 21);
  final s = StringsUk();
  const daily = {'period': 'day', 'minutes': 60, 'enabled': true};
  const weekly = {'period': 'week', 'minutes': 85, 'enabled': false};
  late JournalStore store;
  late JournalSync sync;
  Map<String, Object>? saved;

  setUp(() async {
    saved = null;
    store = JournalStore.memory();
    final peer = SyncChange.uuid();
    sync = store.openSync(
      profileId: SyncChange.uuid(),
      deviceId: SyncChange.uuid(),
      peers: () => [peer],
      supportsAppRules: (_) => true,
      seal: (_, _, _) async => Uint8List(40),
    );
    addTearDown(() {
      sync.close();
      store.close();
    });
    await sync.enable();
  });

  Widget screen(Widget body) => MaterialApp(
    locale: const Locale('uk'),
    localizationsDelegates: Strings.localizationsDelegates,
    supportedLocales: Strings.supportedLocales,
    home: Scaffold(body: body),
  );

  Future<void> open(WidgetTester t, {bool ios = false}) async {
    await t.pumpWidget(screen(const SizedBox.shrink()));
    await t.pumpAndSettle();
    editUsageLimit(
      t.element(find.byType(Scaffold)),
      id: 'browser',
      today: today,
      label: const Text('Browser'),
      initial: UsageLimit.decode([
        {'id': 'browser', ...daily},
      ])['browser'],
      sync: sync,
      screenTime: ios,
    ).then((value) => saved = value);
    await t.pumpAndSettle();
  }

  testWidgets(
    'Limits stay local by default and the editor does not publish drafts',
    (t) async {
      await open(t);
      expect(
        t.widget<DropdownButton<String>>(_key('app-rule-picker')).value,
        '',
      );
      await t.choose('app-limit-save');
      expect(saved, {'id': 'browser', ...daily, 'appRuleId': ''});
      expect(sync.appRules, isEmpty);
    },
  );

  testWidgets(
    'A new rule needs an explicit name, never a native application label',
    (t) async {
      await open(t);
      await t.choose('app-rule-picker');
      await t.choose('app-rule-new');
      expect(
        t.widget<TextField>(_key('app-rule-name')).controller!.text,
        isEmpty,
      );
      await t.enterText(_key('app-rule-name'), '   ');
      await t.pumpAndSettle();
      expect(t.canSave, isFalse);
      await t.enterText(_key('app-rule-name'), '  Читання  ');
      await t.pumpAndSettle();
      await t.choose('app-limit-save');
      expect(saved, {
        'id': 'browser',
        ...daily,
        'appRuleId': 'new',
        'appRuleName': 'Читання',
      });
      expect(sync.appRules, isEmpty);
    },
  );

  testWidgets(
    'Pending settings are previewed and disconnect restores the current local limit',
    (t) async {
      final rule = sync.saveAppRule(name: 'Читання', settings: daily);
      sync.bindAppRule('browser', rule);
      sync.saveAppRule(id: rule.id, name: rule.name, settings: weekly);
      await open(t);
      expect(find.text(s.appRulePending), findsOneWidget);
      expect(
        t.widget<TextField>(_key('app-limit-minutes')).controller!.text,
        '25',
      );
      await t.choose('app-rule-picker');
      await t.choose('app-rule-local');
      expect(find.text(s.appRuleStopHint), findsOneWidget);
      await t.choose('app-limit-save');
      expect(saved, {'id': 'browser', ...daily, 'appRuleId': ''});
      expect(sync.boundAppRule('browser')?.id, rule.id);
    },
  );

  testWidgets(
    'Selecting a rule adopts its settings without enabling Screen Time blocking',
    (t) async {
      final rule = sync.saveAppRule(name: 'Читання', settings: weekly);
      await open(t, ios: true);
      await t.choose('app-rule-picker');
      await t.choose('app-rule-option-${rule.id}');
      expect(
        t.widget<SwitchListTile>(_key('app-limit-restrict')).value,
        isFalse,
      );
      await t.choose('app-limit-save');
      expect(saved, {
        'id': 'browser',
        ...weekly,
        'appRuleId': rule.id,
        'appRuleVersion': rule.version,
      });
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets('An edit cannot replace a newer rule revision', (t) async {
    final rule = sync.saveAppRule(name: 'Читання', settings: daily);
    sync.bindAppRule('browser', rule);
    await open(t);
    sync.saveAppRule(id: rule.id, name: rule.name, settings: weekly);
    await t.choose('app-limit-save');
    expect(saved, isNull);
    expect(find.text(s.syncStale), findsOneWidget);
    expect(t.canSave, isFalse);
  });

  testWidgets(
    'A shared monthly limit becomes an iOS goal without alert or restriction',
    (t) async {
      final rule = sync.saveAppRule(
        name: 'Читання',
        settings: {...daily, 'period': 'month', 'notifyBefore': 10},
      );
      await open(t, ios: true);
      await t.choose('app-rule-picker');
      await t.choose('app-rule-option-${rule.id}');
      expect(_key('app-limit-alerts'), findsNothing);
      expect(_key('app-limit-restrict'), findsNothing);
      await t.choose('app-limit-save');
      expect(saved!['period'], 'month');
      expect(saved, isNot(contains('notifyBefore')));
      expect(saved, isNot(contains('restrictAccess')));
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets('Turning sync off invalidates the open rule editor', (t) async {
    final rule = sync.saveAppRule(name: 'Читання', settings: daily);
    sync.bindAppRule('browser', rule);
    await open(t);
    await sync.disable();
    await t.choose('app-limit-save');
    expect(saved, isNull);
    expect(find.text(s.syncStale), findsOneWidget);
  });

  testWidgets(
    'Sharing an existing limit on an empty day keeps its journal link',
    (t) async {
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        AppTimeAccess.channel,
        (call) async {
          if (call.method == 'macAppIcon') return null;
          if (call.method == 'macSetUsageLimit') {
            expect(call.arguments, {'id': 'browser', ...daily});
            return true;
          }
          expect(call.method, 'macUsage');
          return {
            'enabled': true,
            'apps': [],
            'limits': [
              {
                ...daily,
                'id': 'browser',
                'name': 'Browser',
                'areaID': 'work',
                'usedMs': 0,
              },
            ],
          };
        },
      );
      await t.pumpWidget(
        screen(
          AppTimePage(store: store, sync: sync, today: today, onTasks: () {}),
        ),
      );
      await t.pumpAndSettle();
      await t.choose('app-limit-edit-browser');
      await t.choose('app-rule-picker');
      await t.choose('app-rule-new');
      await t.enterText(_key('app-rule-name'), 'Читання');
      await t.pumpAndSettle();
      await t.choose('app-limit-save');
      expect(sync.boundAppRule('browser')?.areaId, 'work');
      await t.pumpWidget(const SizedBox.shrink());
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets(
    'Screen Time reloads an incoming limit after cancelling the editor',
    (t) async {
      final messenger = t.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(
        SystemChannels.platform_views,
        (_) async => null,
      );
      messenger.setMockMethodCallHandler(
        AppTimeAccess.channel,
        (_) async => 'approved',
      );
      messenger.setMockMethodCallHandler(
        AppTimeAccess.links,
        (_) async => <String, int>{},
      );
      var rule = sync.saveAppRule(name: 'Читання', settings: daily);
      sync.bindAppRule('browser', rule);
      const channel = MethodChannel('app.denoti.journal/app-time-limits');
      messenger.setMockMethodCallHandler(channel, (call) async {
        expect(call.method, 'usageLimits');
        return [
          {'id': 'browser', ...rule.settings},
        ];
      });
      Widget page(int revision) => screen(
        AppTimePage(
          store: store,
          sync: sync,
          today: today,
          ruleRevision: revision,
          onTasks: () {},
        ),
      );
      await t.pumpWidget(page(0));
      await t.pumpAndSettle();
      await t.choose('app-limit-edit-browser');
      expect(syncEditors(store).value, 1);
      rule = sync.saveAppRule(id: rule.id, name: rule.name, settings: weekly);
      sync.bindAppRule('browser', rule);
      await t.pumpWidget(page(1));
      await t.pumpAndSettle();
      await t.tap(find.text(s.cancel));
      await t.pumpAndSettle();
      expect(syncEditors(store).value, 0);
      expect(t.widget<Switch>(_key('app-limit-toggle-browser')).value, isFalse);
      await t.choose('app-limit-edit-browser');
      expect(
        t.widget<TextField>(_key('app-limit-minutes')).controller!.text,
        '25',
      );
      await t.tap(find.text(s.cancel));
      await t.pumpAndSettle();
      await t.pumpWidget(const SizedBox.shrink());
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'Mac publishes settings and a journal link but keeps rule metadata out of native writes',
    (t) async {
      final writes = <Map>[];
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        AppTimeAccess.channel,
        (call) async {
          if (call.method == 'macAppIcon') return null;
          if (call.method == 'macSetUsageLimit') {
            writes.add(call.arguments as Map);
            return true;
          }
          if (call.method == 'macSetUsageLink') {
            expect(call.arguments, {'bundleID': 'browser', 'areaID': 'work'});
            return true;
          }
          expect(call.method, 'macUsage');
          return {
            'enabled': true,
            'apps': [
              {
                'bundleID': 'browser',
                'name': 'Browser',
                'areaID': 'work',
                'milliseconds': 60000,
                'days': {'20261221': 60000},
              },
            ],
            'limits': [
              if (writes.isNotEmpty)
                {...writes.last, 'name': 'Browser', 'usedMs': 60000},
            ],
          };
        },
      );
      await t.pumpWidget(
        screen(
          AppTimePage(store: store, sync: sync, today: today, onTasks: () {}),
        ),
      );
      await t.pumpAndSettle();
      await t.choose('app-time-limit-browser');
      await t.choose('app-rule-picker');
      await t.choose('app-rule-new');
      await t.enterText(_key('app-rule-name'), 'Читання');
      await t.pumpAndSettle();
      await t.choose('app-limit-save');
      final rule = sync.boundAppRule('browser')!;
      expect(rule.name, 'Читання');
      expect(rule.areaId, 'work');
      expect(rule.settings, daily);
      expect(writes.single, {'id': 'browser', ...daily});
      await t.choose('app-limit-edit-browser');
      await t.enterText(_key('app-limit-minutes'), '15');
      await t.pumpAndSettle();
      await t.choose('app-limit-save');
      expect(writes.last, {'id': 'browser', ...daily, 'minutes': 75});
      await t.choose('app-limit-toggle-browser');
      final updated = sync.appRules.single;
      expect(updated.id, rule.id);
      expect(updated.areaId, 'work');
      expect(updated.settings, {...daily, 'minutes': 75, 'enabled': false});
      expect(writes.last, {'id': 'browser', ...updated.settings});
      await t.choose('shared-app-rules');
      await t.choose('delete-app-rule-${rule.id}');
      await t.choose('confirm-delete-app-rule');
      expect(sync.appRules, isEmpty);
      expect(sync.boundAppRule('browser'), isNull);
      expect(find.text('Читання'), findsNothing);
      expect(_key('app-limit-item-browser'), findsOneWidget);
      expect(writes, hasLength(3));
      await t.pumpWidget(const SizedBox.shrink());
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );
}
