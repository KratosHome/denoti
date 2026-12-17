import 'package:denoti/data/journal_store.dart';
import 'package:denoti/data/notification_schedule.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late JournalStore store;
  setUp(() {
    store = JournalStore.memory();
    addTearDown(store.close);
  });

  test('A counted month-end schedule keeps the 31st after a short month', () {
    for (final year in [2027, 2028]) {
      final start = DateTime(year, 1, 31);
      final id = store.addReminder(
        ReminderDraft(
          title: 'Monthly review',
          start: start,
          times: [540, 1080],
          rule: Recurrence(unit: RepeatUnit.month, monthDay: 31, count: 6),
        ),
      );
      final dates = plannedAlerts(store, start).map((item) => item.date);
      expect(dates, [
        for (final month in [1, 2, 3])
          for (final hour in [9, 18]) DateTime(year, month + 1, 0, hour),
      ]);
      store.pauseReminder(id, true);
      final resumed = DateTime(year, 3, 0, 9);
      expect(plannedAlerts(store, resumed), isEmpty);
      store.pauseReminder(id, false);
      expect(
        plannedAlerts(store, resumed).map((item) => item.date),
        dates.skip(3),
      );
      expect(plannedAlerts(store, DateTime(year, 3, 31, 18)), isEmpty);
      store.removeReminder(id);
    }
  });

  test(
    'Returning after the entire device queue expired refills future slots only',
    () {
      final start = DateTime(2026, 1, 1);
      final daily = store.addReminder(
        ReminderDraft(
          title: 'Daily',
          start: start,
          times: [540, 1080],
          rule: Recurrence(unit: RepeatUnit.day),
        ),
      );
      store.addReminder(
        ReminderDraft(
          title: 'Limited',
          start: start,
          times: [540, 1080],
          rule: Recurrence(unit: RepeatUnit.day, count: 6),
        ),
      );
      final first = plannedAlerts(store, start);
      expect(first, hasLength(60));
      final now = DateTime(2027, 7, 15, 9);
      expect(first.last.date.isBefore(now), isTrue);
      final refill = plannedAlerts(store, now);
      expect(refill, hasLength(60));
      expect(refill.first.date, DateTime(2027, 7, 15, 18));
      expect(refill.last.date, DateTime(2027, 8, 14, 9));
      expect(refill.map((slot) => slot.id).toSet(), hasLength(60));
      expect(refill.every((slot) => slot.reminder?.id == daily), isTrue);
    },
  );
}
