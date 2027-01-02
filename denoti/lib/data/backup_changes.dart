part of 'journal_store.dart';

// Match the restorable tables in DenotiBackup.swift. Sync housekeeping, device
// settings and imported health data must not postpone a journal backup.
const _backupTables = [
  'entries',
  'areas',
  'tracker_settings',
  'tracking',
  'periods',
  'area_entries',
  'day_drafts',
  'attachments',
  'attachment_bytes',
  'plans',
  'plan_schedules',
  'plan_days',
  'goals',
  'goal_versions',
  'goal_rewards',
  'notes',
  'note_days',
  'note_areas',
  'note_tasks',
  'plan_subtasks',
  'work_timers',
  'journal_reminder',
  'reminders',
  'alarms',
  'plan_colors',
  'area_closures',
  'note_folders',
  'note_filings',
  'note_folder_order',
  'note_folder_colors',
];

extension BackupChanges on JournalStore {
  /// Track committed edits on this connection, including WITHOUT ROWID tables.
  /// A temporary counter rolls back with the edit and never enters a snapshot.
  Stream<void> watchBackupChanges() {
    final current = _backupEvents;
    if (current != null) return current.stream;
    final install = StringBuffer();
    final remove = StringBuffer();
    for (final table in _backupTables) {
      for (final action in ['INSERT', 'UPDATE', 'DELETE']) {
        final name = 'backup_${table}_$action';
        install.write('''
          CREATE TEMP TRIGGER IF NOT EXISTS $name AFTER $action ON main.$table
          BEGIN UPDATE backup_revision SET revision=revision+1; END;
        ''');
        remove.write('DROP TRIGGER IF EXISTS temp.$name;');
      }
    }
    _transaction(() {
      _ensureOptionalTables();
      _db.execute('''
        CREATE TEMP TABLE IF NOT EXISTS backup_revision(revision INTEGER);
        DELETE FROM temp.backup_revision;
        INSERT INTO temp.backup_revision VALUES (0);
        $install
      ''');
    });
    var last = 0;
    final events = _backupEvents = StreamController<void>.broadcast();
    final changes = _db.commits.listen((_) {
      if (events.isClosed) return;
      try {
        final row = _db
            .select('SELECT revision FROM temp.backup_revision')
            .single;
        final revision = row['revision'] as int;
        if (last == revision) return;
        last = revision;
        events.add(null);
      } on Object catch (error, stack) {
        events.addError(error, stack);
      }
    });
    events.onCancel = () {
      unawaited(changes.cancel());
      if (_backupEvents != events) return;
      _backupEvents = null;
      unawaited(events.close());
      _db.execute('$remove DROP TABLE IF EXISTS temp.backup_revision;');
    };
    return events.stream;
  }
}
