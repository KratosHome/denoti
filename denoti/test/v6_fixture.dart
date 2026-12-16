import 'package:sqlite3/sqlite3.dart';

/// Remove only the 06 additions when building a legacy database for tests.
void restoreV6Fixture(Database db) {
  db.execute('''
    DROP TABLE reminders;
    DROP TABLE sound_settings;
    DROP TABLE notification_sounds;
    ALTER TABLE plan_schedules DROP COLUMN notify_before;
    ALTER TABLE plan_days DROP COLUMN notify_before;
  ''');
  db.userVersion = 6;
}
