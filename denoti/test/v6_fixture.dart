import 'package:sqlite3/sqlite3.dart';

void restoreV15Fixture(Database db) {
  db.execute('DROP TABLE work_timers; DROP TABLE plan_subtasks');
  db.userVersion = 15;
}

void restoreV14Fixture(Database db) {
  restoreV15Fixture(db);
  db.execute('''
    DROP TABLE note_tasks;
    DROP TABLE note_areas;
    DROP TABLE note_days;
    DROP TABLE notes;
  ''');
  db.userVersion = 14;
}

void restoreV13Fixture(Database db) {
  restoreV14Fixture(db);
  db.execute('''
    DROP TABLE goal_rewards;
    DROP TABLE goal_versions;
    DROP TABLE goals;
    CREATE TABLE day_goals (
      area_id TEXT NOT NULL REFERENCES areas(id),
      monday TEXT NOT NULL,
      target INTEGER NOT NULL CHECK (target BETWEEN 0 AND 7),
      minutes INTEGER NOT NULL,
      CHECK ((area_id = 'sport' AND minutes IN (10, 20, 30, 45)) OR
             (area_id = 'work' AND minutes = 0)),
      PRIMARY KEY (area_id, monday)
    );
  ''');
  db.userVersion = 13;
}

void restoreV12Fixture(Database db) {
  restoreV13Fixture(db);
  db.execute('DROP TABLE journal_reminder');
  db.userVersion = 12;
}

void restoreV11Fixture(Database db) {
  restoreV12Fixture(db);
  db.execute('DROP TABLE attachment_bytes; DROP TABLE attachments');
  db.userVersion = 11;
}

void restoreV10Fixture(Database db) {
  restoreV11Fixture(db);
  db.execute('''
    ALTER TABLE areas DROP COLUMN icon;
    ALTER TABLE areas DROP COLUMN question;
    ALTER TABLE areas DROP COLUMN fields;
    ALTER TABLE area_entries DROP COLUMN answers;
  ''');
  db.userVersion = 10;
}

void restoreV9Fixture(Database db) {
  restoreV10Fixture(db);
  db.execute('DROP TABLE day_drafts; DROP TABLE day_goals');
  db.userVersion = 9;
}

void restoreV8Fixture(Database db) {
  restoreV9Fixture(db);
  db.execute('ALTER TABLE preferences DROP COLUMN protection_required');
  db.userVersion = 8;
}

void restoreV7Fixture(Database db) {
  restoreV8Fixture(db);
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
