import 'dart:async';
import 'dart:io';

import 'package:denoti/app_time/app_time_access.dart';
import 'package:denoti/app_time/desktop_usage.dart';
import 'package:denoti/app_time/usage_limit.dart';
import 'package:denoti/data/journal_store.dart';
import 'package:denoti/l10n/generated/strings_uk.dart';
import 'package:flutter_test/flutter_test.dart';

const editor = {'id': 'editor', 'name': 'Editor', 'idleMs': 0};
const reader = {'id': 'reader', 'name': 'Reader', 'idleMs': 0};

void main() {
  final s = StringsUk();
  final start = DateTime(2026, 12, 20);
  final end = DateTime(2026, 12, 24);
  late DateTime now;
  late JournalStore journal;
  late DesktopUsage usage;
  Object? foreground;
  late int samples;
  final alerts = <Object?>[];

  DesktopUsage sampler() => DesktopUsage(journal, now: () => now)..strings = s;
  Future<Map<String, Object>> report({bool? enabled}) =>
      usage.report(start, end, enabled: enabled);
  Future<List> apps() async => (await report())['apps'] as List;
  Future<UsageLimit> limit() async =>
      UsageLimit.decode((await report())['limits']).values.single;

  Future<void> enable(WidgetTester t) async {
    await report(enabled: true);
    await t.pump();
  }

  Future<void> tick(WidgetTester t, [int seconds = 3]) async {
    now = now.add(Duration(seconds: seconds));
    await t.pump(const Duration(seconds: 3));
  }

  void prepare([Directory? directory]) {
    now = DateTime(2026, 12, 20, 12);
    foreground = editor;
    samples = 0;
    alerts.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(AppTimeAccess.channel, (call) async {
          switch (call.method) {
            case 'desktopUsageStatus':
              return 'available';
            case 'desktopUsageSample':
              samples++;
              return foreground;
            case 'desktopClear':
              return true;
            case 'desktopNotify':
              alerts.add(call.arguments);
              return true;
            default:
              throw UnsupportedError(call.method);
          }
        });
    journal = directory == null
        ? JournalStore.memory()
        : JournalStore.open(directory);
    usage = sampler();
    addTearDown(() => journal.close());
  }

  testWidgets(
    'Switches apps across local midnight and skips lock, idle and sleep',
    (t) async {
      prepare();
      now = DateTime(2026, 12, 20, 23, 59, 58);
      await enable(t);
      foreground = reader;
      await tick(t);
      await tick(t);
      foreground = null;
      await tick(t);
      foreground = editor;
      await tick(t);
      await tick(t, 3600);
      foreground = {...editor, 'idleMs': 300000};
      await tick(t);
      foreground = reader;
      await tick(t);
      await tick(t);
      final rows = await apps();
      expect(rows, hasLength(2));
      expect(rows.first['bundleID'], 'reader');
      expect(rows.first['milliseconds'], 6000);
      expect(rows.last['days'], {'20261220': 2000, '20261221': 1000});
      final day = await usage.report(start, DateTime(2026, 12, 21));
      expect((day['apps'] as List).single['milliseconds'], 2000);
      usage.dispose();
    },
  );

  testWidgets(
    'Reports reuse one sampler and opt-out stops all foreground queries',
    (t) async {
      prepare();
      await enable(t);
      for (var i = 0; i < 20; i++) {
        await report();
        await tick(t);
      }
      expect(samples, 21);
      expect((await apps()).single['milliseconds'], 60000);
      await report(enabled: false);
      await t.pump(const Duration(minutes: 1));
      expect(samples, 21);
      usage.dispose();
    },
  );

  testWidgets(
    'A timer change after sleep or clock correction cannot revive a stale app',
    (t) async {
      prepare();
      final plan = journal.addPlan(
        PlanDraft(title: 'Test', start: now, minutes: 540),
      );
      final target = WorkTarget.plan(plan, now);
      await enable(t);
      await tick(t);
      now = now.add(const Duration(hours: 1));
      foreground = reader;
      journal.startWorkTimer(target, now: now);
      await tick(t);
      await tick(t);
      now = now.subtract(const Duration(hours: 2));
      foreground = editor;
      journal.pauseWorkTimer(target, now: now);
      await tick(t);
      await tick(t);
      final rows = await apps();
      usage.dispose();
      expect(
        {for (final row in rows) row['bundleID']: row['milliseconds']},
        {'editor': 6000, 'reader': 3000},
      );
    },
  );

  testWidgets(
    'Daylight saving transitions use elapsed time and local calendar days',
    (t) async {
      prepare();
      // Elapsed hours from midnight to the LA and Kyiv clock changes.
      for (final (day, hours) in [
        (DateTime(2026, 3, 8), 2),
        (DateTime(2026, 3, 29), 3),
        (DateTime(2026, 10, 25), 4),
        (DateTime(2026, 11, 1), 2),
      ]) {
        now = day.add(Duration(hours: hours, seconds: -2));
        final next = DateTime(day.year, day.month, day.day + 1);
        await enable(t);
        await tick(t);
        now = next.subtract(const Duration(seconds: 1));
        await tick(t, 0);
        await tick(t);
        final result = await usage.report(
          day,
          DateTime(next.year, next.month, next.day + 1),
          enabled: false,
        );
        expect((result['apps'] as List).single['days'], {
          '${usageDayNumber(day)}': 4000,
          '${usageDayNumber(next)}': 2000,
        });
      }
      usage.dispose();
    },
  );

  testWidgets(
    'Only overlapping task time is credited, without counting subtasks twice',
    (t) async {
      prepare();
      final plan = journal.addPlan(
        PlanDraft(title: 'Test', start: now, minutes: 540),
      );
      final sub = journal.addSubtask(plan, now, title: 'Part');
      final target = WorkTarget.plan(plan, now);
      await enable(t);
      await tick(t);
      journal.startWorkTimer(target, now: now);
      await tick(t);
      expect(usage.setLink('editor', planId: plan), isTrue);
      now = now.add(const Duration(seconds: 1));
      journal.startWorkTimer(
        WorkTarget.subtask(sub),
        now: now,
        endsAt: now.add(const Duration(seconds: 4)),
      );
      await tick(t);
      journal.pauseWorkTimer(target, now: now);
      await tick(t);
      final row = (await apps()).single;
      expect(row['milliseconds'], 13000);
      expect(row['taskDays'], {'20261220': 5000});
      expect(usage.setLink('editor', areaId: 'work'), isTrue);
      final linked = (await apps()).single;
      expect(linked['taskDays'], {'20261220': 0});
      expect(linked['areaID'], 'work');
      expect(linked['planID'], isNull);
      usage.dispose();
    },
  );

  testWidgets(
    'Limits include previous use, warn only on crossing, and reset on Monday',
    (t) async {
      prepare();
      await enable(t);
      await tick(t);
      const weekly = UsageLimit(
        id: 'editor',
        period: UsagePeriod.week,
        minutes: 6,
        enabled: true,
        notifyBefore: 5,
      );
      expect(usage.setLimit(weekly.settings()), isTrue);
      for (var i = 0; i < 120; i++) {
        await tick(t);
      }
      expect(alerts, [
        {'title': '${s.appLimit} · Editor', 'body': s.appLimitWarning(5)},
        {'title': '${s.appLimit} · Editor', 'body': s.appLimitReached},
      ]);
      expect((await limit()).usedMs, 363000);
      now = DateTime(2026, 12, 21);
      await tick(t);
      await tick(t);
      final old = await usage.report(start, now);
      expect(UsageLimit.decode(old['limits']).values.single.usedMs, 3000);
      expect(
        usage.setLimit({...weekly.settings(), 'restrictAccess': true}),
        isFalse,
      );
      expect(usage.setLimit({'id': 'editor', 'remove': true}), isTrue);
      expect((await report())['limits'], isEmpty);
      usage.dispose();
    },
  );

  testWidgets(
    'Custom limits stop at midnight and silent periods do not replay alerts',
    (t) async {
      prepare();
      now = DateTime(2026, 12, 20, 23, 59);
      await enable(t);
      await tick(t);
      final settings = {
        'id': 'editor',
        'minutes': 1,
        'enabled': true,
        'period': 'custom',
        'start': 20261220,
        'end': 20261220,
      };
      expect(usage.setLimit(settings), isTrue);
      for (var i = 0; i < 20; i++) {
        await tick(t);
      }
      expect(usage.setLimit({...settings, 'notifyBefore': 0}), isTrue);
      for (var i = 0; i < 20; i++) {
        await tick(t);
      }
      expect((await limit()).usedMs, 60000);
      expect(alerts, isEmpty);
      usage.dispose();
    },
  );

  testWidgets(
    'Opt-out invalidates an in-flight sample even after immediately re-enabling',
    (t) async {
      prepare();
      final pending = Completer<Object?>();
      foreground = pending.future;
      await enable(t);
      await report(enabled: false);
      foreground = reader;
      await enable(t);
      pending.complete(editor);
      await t.pump();
      await tick(t);
      expect((await apps()).single['bundleID'], 'reader');
      usage.dispose();
    },
  );

  testWidgets(
    'Other windows cannot count the gap across a quick opt-out and opt-in',
    (t) async {
      final dir = Directory.systemTemp.createTempSync('denoti_desktop_usage_');
      addTearDown(() => dir.deleteSync(recursive: true));
      prepare(dir);
      await enable(t);
      await tick(t);
      final second = sampler();
      await t.pump();
      await report(enabled: false);
      now = now.add(const Duration(seconds: 2));
      await t.pump(const Duration(seconds: 2));
      await enable(t);
      now = now.add(const Duration(seconds: 1));
      await t.pump(const Duration(seconds: 1));
      final row = (await apps()).single;
      second.dispose();
      usage.dispose();
      expect(row['milliseconds'], 4000);
    },
  );

  testWidgets(
    'Restart restores local tracking and parallel windows share a single total',
    (t) async {
      final dir = Directory.systemTemp.createTempSync('denoti_desktop_usage_');
      addTearDown(() => dir.deleteSync(recursive: true));
      prepare(dir);
      await enable(t);
      await tick(t);
      expect(usage.setLink('editor', areaId: 'work'), isTrue);
      const daily = UsageLimit(
        id: 'editor',
        period: UsagePeriod.day,
        minutes: 1,
        enabled: true,
        notifyBefore: 0,
      );
      expect(usage.setLimit(daily.settings()), isTrue);
      for (var i = 0; i < 19; i++) {
        await tick(t);
      }
      expect(alerts, hasLength(1));
      usage.dispose();
      now = now.add(const Duration(hours: 1));
      usage = sampler();
      final second = sampler();
      await t.pump();
      await tick(t);
      expect((await apps()).single['milliseconds'], 63000);
      expect((await limit()).usedMs, 63000);
      expect(alerts, hasLength(1));
      expect((await apps()).single['areaID'], 'work');
      await report(enabled: false);
      await tick(t);
      expect((await second.report(start, end))['enabled'], isFalse);
      second.dispose();
      usage.dispose();
      usage = sampler();
      await t.pump();
      await tick(t);
      expect((await apps()).single['milliseconds'], 63000);
      expect((await report())['enabled'], isFalse);
      usage.dispose();
    },
  );
}
