import 'package:sqlite3/sqlite3.dart';

void restoreV7Fixture(Database db) {
  db.execute('DROP TABLE alarms');
  db.userVersion = 7;
}

void restoreV6Fixture(Database db) {
  restoreV7Fixture(db);
  db.execute('''
    DROP TABLE reminders;
    DROP TABLE sound_settings;
    DROP TABLE notification_sounds;
    ALTER TABLE plan_schedules DROP COLUMN notify_before;
    ALTER TABLE plan_days DROP COLUMN notify_before;
  ''');
  db.userVersion = 6;
}
