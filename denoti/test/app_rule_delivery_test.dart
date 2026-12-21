import 'package:denoti/app_time/app_rule_delivery.dart';
import 'package:denoti/app_time/app_time_access.dart';
import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings_uk.dart';
import 'package:denoti/sync/change.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _daily = {'period': 'day', 'minutes': 60, 'enabled': true};
const _updated = {'period': 'week', 'minutes': 120, 'enabled': true};

void main() {
  final s = StringsUk();
  late JournalSync sync;
  var active = true;
  final calls = <MethodCall>[];
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final mac = TargetPlatformVariant.only(TargetPlatform.macOS);

  setUp(() async {
    active = true;
    calls.clear();
    final store = JournalStore.memory();
    addTearDown(store.close);
    final peer = SyncChange.uuid();
    sync = store.openSync(
      profileId: SyncChange.uuid(),
      deviceId: SyncChange.uuid(),
      peers: () => [peer],
      supportsAppRules: (_) => true,
      seal: (_, _, _) async => Uint8List(40),
    );
    addTearDown(sync.close);
    await sync.enable();
  });

  void pending(
    String app, {
    bool allowed = false,
    Map<String, Object> settings = _updated,
  }) {
    final rule = sync.saveAppRule(name: 'Focus', settings: _daily);
    sync.bindAppRule(app, rule, alertsAllowed: allowed);
    sync.saveAppRule(
      id: rule.id,
      name: 'Focus',
      settings: settings,
      areaId: 'work',
    );
  }

  Future<bool> apply() => applyAppRules(sync, s, active: () => active);

  testWidgets(
    'An approved rule updates limit and link once using the local ID',
    (t) async {
      pending(
        'editor',
        allowed: true,
        settings: {..._updated, 'notifyBefore': 10},
      );
      messenger.setMockMethodCallHandler(AppTimeAccess.channel, (call) async {
        calls.add(call);
        return true;
      });
      expect(await apply(), isTrue);
      expect(await apply(), isFalse);
      final os = defaultTargetPlatform == TargetPlatform.android
          ? 'android'
          : 'mac';
      expect(calls.map((c) => c.method), [
        '${os}SetUsageLimit',
        '${os}SetUsageLink',
      ]);
      expect(calls.first.arguments, {
        'id': 'editor',
        ..._updated,
        'notifyBefore': 10,
        'alertTitle': s.appLimit,
        'reachedText': s.appLimitReached,
        'warningText': s.appLimitWarning(10),
      });
      expect(calls.last.arguments, {'bundleID': 'editor', 'areaID': 'work'});
      expect(sync.appRulePending('editor'), isFalse);
      expect(sync.appRuleAlertsAllowed('editor'), isTrue);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.macOS,
      TargetPlatform.android,
    }),
  );

  testWidgets('A failed link write leaves the revision eligible for retry', (
    t,
  ) async {
    pending('editor');
    var fail = true;
    messenger.setMockMethodCallHandler(AppTimeAccess.channel, (call) async {
      if (call.method == 'macSetUsageLink' && fail) {
        throw PlatformException(code: 'storage');
      }
      return true;
    });
    expect(await apply(), isFalse);
    expect(sync.appRulePending('editor'), isTrue);
    fail = false;
    expect(await apply(), isTrue);
    expect(sync.appRulePending('editor'), isFalse);
  }, variant: mac);

  testWidgets('Remote alerts need approval on the receiving device', (t) async {
    pending('editor', settings: {..._updated, 'notifyBefore': 0});
    messenger.setMockMethodCallHandler(AppTimeAccess.channel, (call) async {
      calls.add(call);
      return true;
    });
    expect(await apply(), isFalse);
    expect(calls, isEmpty);
    expect(sync.appRulePending('editor'), isTrue);
  }, variant: mac);

  testWidgets('A paused session stops before the next native write', (t) async {
    pending('editor');
    messenger.setMockMethodCallHandler(AppTimeAccess.channel, (call) async {
      calls.add(call);
      active = false;
      return true;
    });
    expect(await apply(), isFalse);
    expect(await apply(), isFalse);
    expect(calls.single.method, 'macSetUsageLimit');
    expect(sync.appRulePending('editor'), isTrue);
  }, variant: mac);

  testWidgets(
    'Screen Time keeps protected limits and strips alerts from monthly goals',
    (t) async {
      pending('protected');
      pending('missing');
      pending(
        'goal',
        settings: {..._daily, 'period': 'month', 'notifyBefore': 5},
      );
      messenger.setMockMethodCallHandler(screenTimeLimitsChannel, (call) async {
        if (call.method == 'usageLimits') {
          return [
            {'id': 'protected', ..._daily, 'restrictAccess': true},
            {'id': 'goal', ..._daily},
          ];
        }
        calls.add(call);
        return true;
      });
      expect(await apply(), isTrue);
      expect(calls.single.method, 'setUsageLimit');
      expect(calls.single.arguments, {
        'id': 'goal',
        ..._daily,
        'period': 'month',
      });
      expect(sync.appRulePending('protected'), isTrue);
      expect(sync.appRulePending('missing'), isTrue);
      expect(sync.appRulePending('goal'), isFalse);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );
}
