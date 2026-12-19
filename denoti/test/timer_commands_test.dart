import 'dart:convert';
import 'dart:io';

import 'package:denoti/data/journal_store.dart';
import 'package:denoti/data/notification_schedule.dart';
import 'package:denoti/l10n/generated/strings_uk.dart';
import 'package:denoti/ui/timer_commands.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final day = DateTime(2026, 12, 18);
  final start = DateTime(2026, 12, 18, 9, 0, 0, 123, 456);
  DateTime at(int seconds) => start.add(Duration(seconds: seconds));
  final labels = timerLabels(StringsUk());
  final area = WorkTarget.area('work', day);
  late Directory dir;
  late JournalStore store;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('denoti_commands_');
    addTearDown(() => dir.deleteSync(recursive: true));
    store = JournalStore.open(dir);
    addTearDown(() => store.close());
  });

  void reopen() {
    store.close();
    store = JournalStore.open(dir);
  }

  WorkTarget task(int hour, {bool remind = false}) => WorkTarget.plan(
    store.addPlan(
      PlanDraft(
        title: 'Confidential task $hour',
        start: day,
        minutes: hour * 60,
        notifyBefore: remind ? 0 : null,
      ),
    ),
    day,
  );

  Map<String, dynamic> command(String action, Map timer, int seconds) {
    final request = jsonEncode({'action': action, 'timer': timer});
    final result = runTimerCommand(store, request, at: at(seconds));
    return jsonDecode(result) as Map<String, dynamic>;
  }

  test(
    'host snapshot contains timing, keys and labels without private text',
    () {
      expect(timerSnapshot(store, start, labels), isNull);
      final plan = task(10);
      final child = WorkTarget.subtask(
        store.addSubtask(
          plan.planId!,
          day,
          title: 'Confidential subtask',
          details: 'Private details',
        ),
      );
      final next = task(11);
      store.startWorkTimer(child, now: start, endsAt: at(60), notify: true);
      final snapshot = timerSnapshot(store, at(3), labels)!;
      expect(snapshot, {
        'key': child.key,
        'startedUs': start.microsecondsSinceEpoch,
        'elapsedUs': 0,
        'endsUs': at(60).microsecondsSinceEpoch,
        'nextKey': next.key,
        'canControl': true,
        'labels': {
          'timer': 'Таймер',
          'pause': 'Пауза',
          'resume': 'Продовжити',
          'next': 'Наступна',
          'expired': 'Час вийшов',
        },
      });
      final result = command('next', snapshot, 5);
      expect(result['applied'], isTrue);
      expect(
        result['cancel'],
        'denoti.timer.${plan.planId}.20261218.${child.subtaskId}',
      );
      expect(result['snapshot']['key'], next.key);
      expect(
        store.workTimer(child)!.elapsed(at(15)),
        const Duration(seconds: 5),
      );
      expect(store.subtaskById(child.subtaskId!)!.details, 'Private details');
      expect(store.plansBetween(day, day).every((p) => !p.done), isTrue);
      expect(jsonEncode(result), isNot(contains('Confidential')));
    },
  );

  test(
    'pause and resume survive a cold start and cancel only the timer alert',
    () {
      final plan = task(10, remind: true);
      store.startWorkTimer(plan, now: start, endsAt: at(60), notify: true);
      final running = timerSnapshot(store, at(1), labels)!;
      final alerts = plannedAlerts(store, start, timerBody: labels['expired']);
      expect(alerts, hasLength(2));
      reopen();
      final pause = command('pause', running, 7);
      expect(pause['applied'], isTrue);
      expect(
        pause['cancel'],
        alerts.singleWhere((a) => a.timerTarget == plan).id,
      );
      expect(pause['snapshot'], {
        'key': plan.key,
        'elapsedUs': 7000000,
        'canControl': true,
        'labels': labels,
      });
      reopen();
      final pending = plannedAlerts(store, at(8), timerBody: labels['expired']);
      expect(pending.single.id, 'denoti.plan.${plan.planId}.20261218');
      expect(timerSnapshot(store, at(9), labels), isNull);
      final paused = timerSnapshot(store, at(9), labels, pausedKey: plan.key)!;
      expect(paused, pause['snapshot']);
      final resume = command('resume', paused, 10);
      expect(resume['applied'], isTrue);
      expect(resume.containsKey('cancel'), isFalse);
      expect(resume['snapshot']['startedUs'], at(10).microsecondsSinceEpoch);
      expect(command('resume', paused, 11)['applied'], isFalse);
      expect(command('pause', running, 12)['applied'], isFalse);
      expect(
        store.workTimer(plan)!.elapsed(at(15)),
        const Duration(seconds: 12),
      );
      expect(store.pendingWorkTimers(at(15)), isEmpty);
    },
  );

  test('next rechecks the queue before pausing or canceling an alert', () {
    final current = task(10);
    final skipped = task(11);
    final replacement = task(12);
    store.startWorkTimer(current, now: start, endsAt: at(60), notify: true);
    final original = timerSnapshot(store, start, labels)!;
    expect(original['nextKey'], skipped.key);
    store.setPlanDone(
      store.plansBetween(day, day).singleWhere((p) => p.id == skipped.planId),
      true,
    );
    final stale = command('next', original, 5);
    expect(stale['applied'], isFalse);
    expect(stale.containsKey('cancel'), isFalse);
    expect(stale['snapshot']['nextKey'], replacement.key);
    expect(store.pendingWorkTimers(at(6)).single.target, current);
    expect(store.workTimer(replacement), isNull);
    final next = command('next', stale['snapshot'], 8);
    expect(next['applied'], isTrue);
    expect(next['cancel'], 'denoti.timer.${current.planId}.20261218');
    expect(next['snapshot']['key'], replacement.key);
    expect(next['snapshot'].containsKey('nextKey'), isFalse);
    expect(command('next', stale['snapshot'], 9)['applied'], isFalse);
    expect(
      store.workTimer(current)!.elapsed(at(12)),
      const Duration(seconds: 8),
    );
    expect(
      store.workTimer(replacement)!.elapsed(at(12)),
      const Duration(seconds: 4),
    );
  });

  test('protection blocks old commands and omits the next task key', () {
    task(11);
    store.startWorkTimer(area, now: start, endsAt: at(60), notify: true);
    final allowed = timerSnapshot(store, start, labels)!;
    store.setProtectionRequired(true);
    reopen();
    final locked = timerSnapshot(store, at(1), labels)!;
    expect(locked['canControl'], isFalse);
    expect(locked.containsKey('nextKey'), isFalse);
    for (final action in ['pause', 'next']) {
      expect(command(action, allowed, 5), {
        'applied': false,
        'snapshot': locked,
      });
    }
    store.setProtectionRequired(false);
    expect(command('pause', locked, 6)['applied'], isFalse);
    expect(store.pendingWorkTimers(at(8)).single.target, area);
  });

  test('closed areas cannot be restored or resumed by an old button', () {
    store.startWorkTimer(area, now: start);
    final pause = command('pause', timerSnapshot(store, start, labels)!, 3);
    expect(pause['applied'], isTrue);
    store.setAreaClosed('work', day, true, now: at(4));
    reopen();
    expect(timerSnapshot(store, at(5), labels, pausedKey: area.key), isNull);
    expect(command('resume', pause['snapshot'], 5), {
      'applied': false,
      'snapshot': null,
    });
    expect(store.workTimer(area)!.elapsed(at(9)), const Duration(seconds: 3));
  });

  test('expiry invalidates an old pause without closing the task', () {
    final plan = task(10);
    store.startWorkTimer(plan, now: start, endsAt: at(15), notify: true);
    final running = timerSnapshot(store, start, labels)!;
    expect(command('pause', running, 15), {'applied': false, 'snapshot': null});
    expect(timerSnapshot(store, at(16), labels, pausedKey: plan.key), isNull);
    expect(store.workTimer(plan)!.elapsed(at(20)), const Duration(seconds: 15));
    expect(store.plansBetween(day, day).single.done, isFalse);
  });
}
