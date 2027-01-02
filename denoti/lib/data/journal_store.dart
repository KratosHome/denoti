import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math' show Random;
import 'dart:typed_data';

import 'package:characters/characters.dart';
import 'package:cryptography/cryptography.dart' show Sha256;
import 'package:listen/listen.dart' show ValueListenable, ValueNotifier;
import 'package:sqlite3/sqlite3.dart';

import '../health/health_summary.dart';
import '../sync/change.dart';
import '../sync/journal_record.dart';
import '../sync/relay_client.dart';
import '../sync/sync_exchange.dart';
import 'area.dart';
import 'note_markdown.dart';
import 'preference_values.dart';
import 'recurrence.dart';
import 'trackers.dart';

export 'area.dart';
export 'recurrence.dart';
export 'trackers.dart';

part 'alarms.dart';
part 'analytics_consent.dart';
part 'area_closures.dart';
part 'attachments.dart';
part 'backup_changes.dart';
part 'day_drafts.dart';
part 'day_goals.dart';
part 'journal_reminder.dart';
part 'journal_sync.dart';
part 'notes.dart';
part 'note_folders.dart';
part 'note_sources.dart';
part 'note_sort.dart';
part 'plans.dart';
part 'reminders.dart';
part 'stats_snapshot.dart';
part 'sync_app_rules.dart';
part 'sync_attachments.dart';
part 'sync_area_entries.dart';
part 'sync_area_layout.dart';
part 'sync_exchange_data.dart';
part 'sync_goals.dart';
part 'sync_health_days.dart';
part 'sync_notes.dart';
part 'sync_note_folders.dart';
part 'sync_plans.dart';
part 'sync_preferences.dart';
part 'sync_reminders.dart';
part 'sync_alarms.dart';
part 'sync_counter.dart';
part 'sync_categories.dart';
part 'sync_relationship_links.dart';
part 'sync_screen_time.dart';
part 'sync_timers.dart';
part 'weekly_goals.dart';
part 'work_timers.dart';

typedef Entry = ({int? mood, String note});

class JournalStore {
  JournalStore._(this._db, this.supportDirectory)
    : _analytics = _AnalyticsConsent(supportDirectory);

  final Directory? supportDirectory;

  // Identifies this installation's current journal, including after an in-place
  // restore. Only a random namespace belongs here, never private sidecar data.
  String? localJournalGeneration({bool create = false}) {
    if (create) {
      _transaction(() {
        _db.execute('''
          CREATE TABLE IF NOT EXISTS local_journal_generation(
            id INTEGER PRIMARY KEY CHECK (id = 1), generation TEXT NOT NULL
          );
          INSERT OR IGNORE INTO local_journal_generation VALUES (1, lower(hex(randomblob(16))));
        ''');
      });
    } else if (_db
        .select(
          "SELECT 1 FROM sqlite_schema WHERE type='table' AND name='local_journal_generation'",
        )
        .isEmpty) {
      return null;
    }
    return _db
            .select(
              'SELECT generation FROM local_journal_generation WHERE id=1',
            )
            .firstOrNull?['generation']
        as String?;
  }

  final _AnalyticsConsent _analytics;
  ValueListenable<String?> get analyticsRecipient => _analytics.recipient;
  bool analyticsEnabled(Uri origin) =>
      analyticsRecipient.value == origin.origin;
  void setAnalyticsEnabled(Uri origin, bool enabled) =>
      _analytics.set(origin, enabled);

  static const _schemaVersion = 16;

  static bool isStorageFull(Object error) =>
      error is SqliteException && error.resultCode == SqlError.SQLITE_FULL;
  static bool isBusy(Object error) =>
      error is SqliteException &&
      (error.resultCode == SqlError.SQLITE_BUSY ||
          error.resultCode == SqlError.SQLITE_LOCKED);

  static const _defaults = [
    Area(id: 'work', scale: AreaScale.points),
    Area(id: 'sport', scale: AreaScale.faces),
    Area(id: 'love', scale: AreaScale.hearts),
    Area(id: 'sleep', scale: AreaScale.faces, visible: false),
  ];
  final Database _db;
  StreamController<void>? _backupEvents;
  bool _areaClosuresReady = false;
  int _alarmRevision = 0;
  final _noteSourcesRevision = ValueNotifier<int>(0);
  final _noteDaysRevision = ValueNotifier<int>(0);
  final _noteAreasRevision = ValueNotifier<int>(0);
  final _noteTasksRevision = ValueNotifier<int>(0);
  final _preferencesRevision = ValueNotifier<int>(0);
  final _workRevision = ValueNotifier<int>(0);
  final _healthRevision = ValueNotifier<int>(0);

  ValueListenable<int> get noteSourcesRevision => _noteSourcesRevision;
  ValueListenable<int> get noteDaysRevision => _noteDaysRevision;
  ValueListenable<int> get noteAreasRevision => _noteAreasRevision;
  ValueListenable<int> get noteTasksRevision => _noteTasksRevision;
  ValueListenable<int> get preferencesRevision => _preferencesRevision;
  ValueListenable<int> get workRevision => _workRevision;
  ValueListenable<int> get healthChanges => _healthRevision;

  static JournalStore open(Directory directory) {
    directory.createSync(recursive: true);
    return _initialize(
      sqlite3.open('${directory.path}/denoti.sqlite'),
      directory,
    );
  }

  static JournalStore memory() => _initialize(sqlite3.openInMemory(), null);

  // Install the optional v16 tables and cancellation triggers from this app,
  // never from the selected archive. The native writer uses this same file.
  void prepareForRestore() => _transaction(() {
    _db.execute(_alarmCancellationSchema);
    _ensureOptionalTables();
  });

  void _ensureOptionalTables() {
    _ensurePlanColors();
    _db.execute(_areaClosuresSchema);
    _db.execute(_noteFolderSchema);
  }

  // Set by the native transaction. Even a subsequent device enrollment must
  // wait for the user to turn on exchange explicitly on a restored journal.
  bool get requiresSyncOptIn =>
      _db
          .select(
            "SELECT 1 FROM sqlite_schema WHERE type='table' AND name='journal_restore_policy'",
          )
          .isNotEmpty &&
      _db.select('SELECT 1 FROM journal_restore_policy WHERE id=1').isNotEmpty;

  void journalRestored() {
    _alarmRevision++;
    _preferencesRevision.value++;
    _healthRevision.value++;
  }

  static JournalStore _initialize(Database db, Directory? directory) {
    final store = JournalStore._(db, directory);
    try {
      db.execute('PRAGMA busy_timeout = 1500');
      db.execute('PRAGMA foreign_keys = ON');
      if (db.userVersion != _schemaVersion) {
        store._transaction(() => store._migrate(directory));
      }
      return store;
    } catch (_) {
      store.close();
      rethrow;
    }
  }

  // Keep the day reads on one SQLite snapshot. A busy writer must yield to
  // the UI immediately. Draft persistence happens after this synchronous read.
  T readSnapshot<T>(T Function() read) => withoutBusyWait(() {
    _db.execute('BEGIN DEFERRED');
    try {
      return read();
    } finally {
      if (!_db.autocommit) _db.execute('ROLLBACK');
    }
  });

  // Only for synchronous startup work that can be retried on a later frame.
  T withoutBusyWait<T>(T Function() action) {
    final timeout =
        _db.select('PRAGMA busy_timeout').single.values.single as int;
    _db.execute('PRAGMA busy_timeout = 0');
    try {
      return action();
    } finally {
      _db.execute('PRAGMA busy_timeout = $timeout');
    }
  }

  void _transaction(void Function() write) {
    _db.execute('BEGIN IMMEDIATE');
    try {
      write();
      _db.execute('COMMIT');
    } catch (_) {
      if (!_db.autocommit) _db.execute('ROLLBACK');
      rethrow;
    }
  }

  void _migrate(Directory? directory) {
    final version = _db.userVersion;
    if (version > _schemaVersion) {
      throw StateError('Unsupported journal database version $version');
    }
    if (version < 1) {
      _db.execute('''
        CREATE TABLE entries (
          day TEXT NOT NULL PRIMARY KEY,
          mood INTEGER CHECK (mood BETWEEN 1 AND 5),
          note TEXT NOT NULL
        );
        CREATE TABLE preferences (
          id INTEGER PRIMARY KEY CHECK (id = 1),
          started INTEGER NOT NULL DEFAULT 0 CHECK (started IN (0, 1)),
          language TEXT,
          skipped_imports INTEGER NOT NULL DEFAULT 0
        );
        INSERT INTO preferences(id) VALUES (1);
      ''');
      if (directory != null) _importLegacy(directory);
    }
    if (version < 2) {
      _db.execute('''
        CREATE TABLE areas (
          id TEXT NOT NULL PRIMARY KEY,
          name TEXT NOT NULL,
          scale TEXT NOT NULL CHECK (scale IN ('faces','points','hearts')),
          visible INTEGER NOT NULL CHECK (visible IN (0,1)),
          field TEXT NOT NULL,
          unit TEXT NOT NULL,
          position INTEGER NOT NULL CHECK (position >= 0)
        );
        CREATE TABLE area_entries (
          day TEXT NOT NULL REFERENCES entries(day) ON DELETE CASCADE,
          area_id TEXT NOT NULL REFERENCES areas(id),
          scale TEXT NOT NULL CHECK (scale IN ('faces','points','hearts')),
          rating INTEGER CHECK (rating BETWEEN 1 AND (CASE scale WHEN 'hearts' THEN 2 ELSE 5 END)),
          note TEXT NOT NULL,
          duration INTEGER CHECK (duration IS NULL OR
            (area_id = 'sport' AND duration BETWEEN 0 AND 1440) OR
            (area_id = 'sleep' AND duration BETWEEN 0 AND 24)),
          walk INTEGER NOT NULL CHECK (walk = 0 OR (area_id = 'sport' AND walk = 1)),
          metric INTEGER CHECK (metric BETWEEN 0 AND 999999),
          field TEXT NOT NULL,
          unit TEXT NOT NULL,
          PRIMARY KEY(day, area_id)
        );
      ''');
      for (final area in _defaults) {
        _db.execute(
          '''
          INSERT INTO areas(id, name, scale, visible, field, unit, position)
          VALUES (?, '', ?, ?, '', '', (SELECT count(*) FROM areas))
          ''',
          [area.id, area.scale.name, area.visible ? 1 : 0],
        );
      }
    }
    if (version < 3) {
      // Private days have no parent in entries and never mark a public calendar.
      _db.execute('''
        CREATE TABLE tracker_settings (
          id INTEGER PRIMARY KEY CHECK (id = 1),
          counter INTEGER NOT NULL CHECK (counter IN (0,1)),
          cycle INTEGER NOT NULL CHECK (cycle IN (0,1)),
          emoji TEXT NOT NULL CHECK (length(trim(emoji)) > 0),
          cycle_length INTEGER CHECK (cycle_length > 0),
          period_length INTEGER CHECK (period_length > 0),
          reminders INTEGER NOT NULL CHECK (reminders IN (0,1)),
          reminder_minutes INTEGER NOT NULL CHECK (reminder_minutes BETWEEN 0 AND 1439)
        );
        CREATE TABLE tracking (
          day TEXT NOT NULL PRIMARY KEY,
          count INTEGER NOT NULL CHECK (count BETWEEN 0 AND 999),
          flow INTEGER NOT NULL CHECK (flow BETWEEN 0 AND 3),
          feeling INTEGER NOT NULL CHECK (feeling BETWEEN 0 AND 3),
          pain INTEGER NOT NULL CHECK (pain IN (0,1)),
          tired INTEGER NOT NULL CHECK (tired IN (0,1)),
          bloating INTEGER NOT NULL CHECK (bloating IN (0,1))
        );
        CREATE TABLE periods (
          start TEXT NOT NULL PRIMARY KEY,
          end TEXT CHECK (end IS NULL OR end >= start)
        );
      ''');
      _writeTrackerSettings(const TrackerSettings());
    }
    if (version < 4) {
      // The cycle row only participates in ordering. Its entries remain private.
      _db.execute('''
        ALTER TABLE areas ADD COLUMN removed INTEGER NOT NULL DEFAULT 0
          CHECK (removed IN (0,1));
        INSERT INTO areas(id, name, scale, visible, field, unit, position, removed)
        SELECT 'cycle', '', 'faces', 1, '', '', (SELECT count(*) FROM areas), 1 - cycle
        FROM tracker_settings WHERE id = 1;
      ''');
    }
    if (version < 5) {
      _db.execute(_planSchema);
    } else if (version == 5) {
      _db.execute(_upgradePlanSchedules);
    }
    if (version < 7) {
      _db.execute(_reminderSchema);
    }
    if (version < 8) {
      _db.execute(_alarmSchema);
    }
    if (version < 9) {
      _db.execute('''
        ALTER TABLE preferences ADD COLUMN protection_required INTEGER NOT NULL
          DEFAULT 0 CHECK (protection_required IN (0, 1))
      ''');
    }
    if (version < 10) {
      _db.execute(_dayDraftSchema);
      _db.execute(_dayGoalsSchema);
    }
    if (version < 11) {
      // NULL inherits the built-in fields, while [] explicitly disables them.
      _db.execute('''
        ALTER TABLE areas ADD COLUMN icon TEXT NOT NULL DEFAULT '';
        ALTER TABLE areas ADD COLUMN question TEXT NOT NULL DEFAULT '';
        ALTER TABLE areas ADD COLUMN fields TEXT;
        ALTER TABLE area_entries ADD COLUMN answers TEXT NOT NULL DEFAULT '[]';
      ''');
    }
    if (version < 12) _db.execute(_attachmentSchema);
    if (version < 13) _db.execute(_journalReminderSchema);
    if (version < 14) _upgradeWeeklyGoals();
    if (version < 15) _db.execute(_noteSchema);
    if (version < 16) _db.execute(_workSchema);
    _db.userVersion = _schemaVersion;
  }

  void close() {
    final events = _backupEvents;
    _backupEvents = null;
    unawaited(events?.close());
    _analytics.dispose();
    _noteSourcesRevision.dispose();
    _noteDaysRevision.dispose();
    _noteAreasRevision.dispose();
    _noteTasksRevision.dispose();
    _preferencesRevision.dispose();
    _workRevision.dispose();
    _healthRevision.dispose();
    _db.close();
  }

  // Missing Keychain credentials after a restore must never silently open a journal.
  bool get requiresProtection =>
      _db
          .select('SELECT protection_required FROM preferences')
          .single['protection_required'] ==
      1;
  void setProtectionRequired(bool required) => _db.execute(
    'UPDATE preferences SET protection_required = ?',
    [required ? 1 : 0],
  );

  bool get started =>
      _db.select('SELECT started FROM preferences').single['started'] == 1;
  void markStarted() => _db.execute('UPDATE preferences SET started = 1');

  bool _hasTable(String name) => _db.select(
    "SELECT 1 FROM sqlite_schema WHERE type='table' AND name=?",
    [name],
  ).isNotEmpty;

  String? _theme({required bool local}) {
    final table = local ? 'local_appearance' : 'appearance';
    if (!_hasTable(table)) return null;
    return _db
            .select('SELECT theme FROM $table WHERE id=1')
            .firstOrNull?['theme']
        as String?;
  }

  bool get localThemeEnabled => _theme(local: true) != null;
  String? get themeKey => themePreference.key;

  ({String? key, bool local}) get themePreference {
    final local = _theme(local: true);
    return (key: local ?? _theme(local: false), local: local != null);
  }

  void _writeTheme(String key, {required bool local}) {
    final table = local ? 'local_appearance' : 'appearance';
    _db.execute('INSERT OR REPLACE INTO $table(id,theme) VALUES(1,?)', [key]);
  }

  void setThemeKey(String key) {
    _transaction(() {
      _db.execute(_appearanceSchema);
      _writeTheme(key, local: localThemeEnabled);
    });
    _preferencesRevision.value++;
  }

  // NULL means no choice was made. An empty region explicitly selects the
  // system calendar, without saving the system's current country.
  ({bool? enabled, String? region, bool hasRegion}) get holidayPreferences =>
      _holidayPreferences(local: localThemeEnabled);

  ({bool? enabled, String? region, bool hasRegion}) _holidayPreferences({
    required bool local,
  }) {
    final row = _hasTable('holiday_appearance')
        ? _db.select(
            'SELECT enabled,region FROM holiday_appearance WHERE local=?',
            [local ? 1 : 0],
          ).firstOrNull
        : null;
    final enabled = row?['enabled'] as int?;
    final region = row?['region'] as String?;
    return (
      enabled: enabled == null ? null : enabled == 1,
      region: region == '' ? null : region,
      hasRegion: region != null,
    );
  }

  bool? get holidayThemesEnabled => holidayPreferences.enabled;
  String? get holidayCalendarRegion => holidayPreferences.region;
  bool get hasHolidayCalendarRegion => holidayPreferences.hasRegion;

  // This device's month and day stay outside the journal snapshot and sync.
  File? get _holidayBirthdayFile {
    final directory = supportDirectory;
    return directory == null
        ? null
        : File('${directory.path}/holiday-birthday-v1');
  }

  HolidayBirthday? _readBirthday() {
    final file = _holidayBirthdayFile;
    if (file == null) return null;
    try {
      if (!file.existsSync() || file.lengthSync() != 2) return null;
      final bytes = file.readAsBytesSync();
      if (bytes.length != 2) return null;
      final date = (month: bytes[0], day: bytes[1]);
      return isValidHolidayBirthday(date) ? date : null;
    } on FileSystemException {
      return null;
    }
  }

  late HolidayBirthday? _holidayBirthday = _readBirthday();
  HolidayBirthday? get holidayBirthday => _holidayBirthday;

  void setHolidayBirthday(HolidayBirthday? birthday) {
    if (birthday != null && !isValidHolidayBirthday(birthday)) {
      throw ArgumentError('Invalid birthday');
    }
    if (birthday == _holidayBirthday) return;
    final file = _holidayBirthdayFile;
    if (file != null) {
      final staging = File('${file.path}.pending');
      if (birthday == null) {
        if (staging.existsSync()) staging.deleteSync();
        try {
          file.deleteSync();
        } on PathNotFoundException {
          // The device setting was already removed.
        }
      } else {
        try {
          staging.writeAsBytesSync([birthday.month, birthday.day], flush: true);
          staging.renameSync(file.path);
        } finally {
          if (staging.existsSync()) staging.deleteSync();
        }
      }
    }
    _holidayBirthday = birthday;
    _preferencesRevision.value++;
  }

  void setHolidayThemesEnabled(bool enabled) =>
      _setHolidayPreference(enabled: enabled);

  void setHolidayCalendarRegion(String? region) {
    final code = region?.trim().toUpperCase().replaceAll('_', '-');
    if (code != null && !sharedHolidayRegions.contains(code)) {
      throw ArgumentError.value(region, 'region');
    }
    _setHolidayPreference(region: code ?? '');
  }

  void _setHolidayPreference({bool? enabled, String? region}) {
    var changed = false;
    _transaction(() {
      _db.execute(_holidayAppearanceSchema);
      _writeHolidayPreference(
        local: localThemeEnabled,
        enabled: enabled,
        region: region,
      );
      changed = _db.updatedRows != 0;
    });
    if (changed) _preferencesRevision.value++;
  }

  void _writeHolidayPreference({
    required bool local,
    bool? enabled,
    String? region,
  }) {
    final field = enabled == null ? 'region' : 'enabled';
    final value = enabled == null ? region! : (enabled ? 1 : 0);
    _db.execute(
      '''
      INSERT INTO holiday_appearance(local,$field) VALUES(?,?)
      ON CONFLICT(local) DO UPDATE SET $field=excluded.$field
      WHERE $field IS NOT excluded.$field
      ''',
      [local ? 1 : 0, value],
    );
  }

  // The override is never observed by the exchange. Keep receiving the
  // shared theme underneath it so turning it off needs no network round trip.
  void setLocalThemeEnabled(bool enabled) {
    if (localThemeEnabled == enabled) return;
    _transaction(() {
      _db.execute(_appearanceSchema);
      if (enabled) {
        _writeTheme(_theme(local: false) ?? 'orbit', local: true);
      } else {
        _db.execute('DELETE FROM local_appearance WHERE id=1');
      }
      if (_hasTable('holiday_appearance')) {
        _db.execute('DELETE FROM holiday_appearance WHERE local=1');
        if (enabled) {
          _db.execute('''
            INSERT INTO holiday_appearance(local,enabled,region)
            SELECT 1,enabled,region FROM holiday_appearance WHERE local=0
          ''');
        }
      }
    });
    _preferencesRevision.value++;
  }

  String? get language =>
      _db.select('SELECT language FROM preferences').single['language']
          as String?;

  void _writeLanguage(String? code) =>
      _db.execute('UPDATE preferences SET language = ?', [code]);

  void setLanguage(String? code) {
    _writeLanguage(code);
    _preferencesRevision.value++;
  }

  int get skippedImports =>
      _db
              .select('SELECT skipped_imports FROM preferences')
              .single['skipped_imports']
          as int;

  // A journal day is a calendar date, independent of UTC offsets and DST.
  static String _key(DateTime day) => day.toIso8601String().split('T').first;

  void _checkScheduleArea(String? id, {bool requireVisible = false}) {
    if (id == null) return;
    if (id == 'cycle' ||
        _db.select(
          'SELECT 1 FROM areas WHERE id = ? AND removed = 0 AND (? = 0 OR visible = 1)',
          [id, requireVisible ? 1 : 0],
        ).isEmpty) {
      throw ArgumentError.value(id, 'areaId', 'Unknown or unavailable area');
    }
  }

  TrackerSettings get trackerSettings {
    final row = _db.select('SELECT * FROM tracker_settings').single;
    return TrackerSettings(
      counter: row['counter'] == 1,
      cycle: row['cycle'] == 1,
      emoji: row['emoji'] as String,
      cycleLength: row['cycle_length'] as int?,
      periodLength: row['period_length'] as int?,
      reminders: row['reminders'] == 1,
      reminderMinutes: row['reminder_minutes'] as int,
    );
  }

  void setTrackerSettings(TrackerSettings value) {
    _transaction(() {
      final previous = trackerSettings;
      _writeTrackerSettings(value);
      if (value.cycle != previous.cycle) {
        _markRemoved('cycle', !value.cycle);
      }
      if (value.counter && !previous.counter) _markRemoved('love', false);
      if (previous.counter && !value.counter ||
          previous.cycle && !value.cycle) {
        _reconcileStoredDrafts();
      }
    });
  }

  void _writeTrackerSettings(TrackerSettings value) {
    if (value.emoji.trim().isEmpty) throw ArgumentError('Missing emoji');
    if ((value.cycleLength ?? 1) <= 0 || (value.periodLength ?? 1) <= 0) {
      throw ArgumentError('Lengths must be positive');
    }
    RangeError.checkValueInInterval(
      value.reminderMinutes,
      0,
      1439,
      'reminderMinutes',
    );
    _db.execute(
      '''
      INSERT OR REPLACE INTO tracker_settings(
        id, counter, cycle, emoji, cycle_length, period_length, reminders, reminder_minutes
      ) VALUES (1, ?, ?, ?, ?, ?, ?, ?)
    ''',
      [
        value.counter ? 1 : 0,
        value.cycle ? 1 : 0,
        value.emoji,
        value.cycleLength,
        value.periodLength,
        value.cycle && value.reminders ? 1 : 0,
        value.reminderMinutes,
      ],
    );
  }

  Map<DateTime, TrackDay> readTracking(DateTime first, DateTime last) {
    final rows = _db.select(
      'SELECT * FROM tracking WHERE day BETWEEN ? AND ? ORDER BY day',
      [_key(first), _key(last)],
    );
    return {
      for (final row in rows)
        DateTime.parse(row['day'] as String): _trackDay(row),
    };
  }

  static TrackDay _trackDay(Row row) => TrackDay(
    count: row['count'] as int,
    flow: row['flow'] as int,
    feeling: row['feeling'] as int,
    pain: row['pain'] == 1,
    tired: row['tired'] == 1,
    bloating: row['bloating'] == 1,
  );

  void saveCounter(DateTime day, int count) => _editTracking(
    day,
    enabled: (settings) => settings.counter,
    update: (current) => current.copyWith(count: count),
  );

  /// Apply taps to the latest committed count, including arrivals that have
  /// not been rendered yet. Patch the same value into any pending day draft.
  int adjustCounter(DateTime day, int delta) {
    int? count;
    _editTracking(
      day,
      enabled: (settings) => settings.counter,
      update: (current) {
        count ??= (current.count + delta).clamp(0, 999);
        return current.copyWith(count: count);
      },
    );
    return count!;
  }

  /// A cycle edit never writes the counter, even if [value] includes one.
  void saveCycleDay(DateTime day, TrackDay value) => _editTracking(
    day,
    enabled: (settings) => settings.cycle,
    update: (current) => value.copyWith(count: current.count),
  );

  void _editTracking(
    DateTime day, {
    required bool Function(TrackerSettings) enabled,
    required TrackDay Function(TrackDay) update,
  }) {
    if (day.year < 1 || dayDistance(day, DateTime.now()) < 0) {
      throw ArgumentError('Invalid tracker date');
    }
    _transaction(() {
      if (!enabled(trackerSettings)) throw StateError('Tracker disabled');
      _updateTracking(day, update);
    });
  }

  // Sync may receive a count before the preference or while the counter is
  // hidden. The caller owns the transaction and has validated the change.
  void _updateTracking(DateTime day, TrackDay Function(TrackDay) update) {
    final current = readTracking(day, day).values.firstOrNull;
    final tracking = update(current ?? const TrackDay());
    _writeTracking(_key(day), tracking);

    // The same date may have a pending day edit. Patch only the chosen
    // tracker in both versions without publishing the rest of the draft.
    final draft = readDraft(day);
    if (draft == null) return;
    final updated = draft.copyWith(tracking: update(draft.tracking));
    final saved = DaySnapshot(
      entry: readBetween(day, day).values.firstOrNull ?? (mood: null, note: ''),
      areas: readAreasBetween(day, day).values.firstOrNull ?? const {},
      tracking: tracking,
      attachments: readAttachments(day, day)[day] ?? const [],
    );
    if (updated.sameAs(saved)) {
      discardDraft(day);
    } else if (!updated.sameAs(draft)) {
      _writeDraft(day, updated);
    }
  }

  void _writeTracking(String key, TrackDay value) {
    if (value.isEmpty) {
      _db.execute('DELETE FROM tracking WHERE day = ?', [key]);
      return;
    }
    RangeError.checkValueInInterval(value.count, 0, 999, 'count');
    RangeError.checkValueInInterval(value.flow, 0, 3, 'flow');
    RangeError.checkValueInInterval(value.feeling, 0, 3, 'feeling');
    _db.execute(
      '''
      INSERT OR REPLACE INTO tracking(day, count, flow, feeling, pain, tired, bloating)
      VALUES (?, ?, ?, ?, ?, ?, ?)
    ''',
      [
        key,
        value.count,
        value.flow,
        value.feeling,
        value.pain ? 1 : 0,
        value.tired ? 1 : 0,
        value.bloating ? 1 : 0,
      ],
    );
  }

  List<Period> periods() => [
    for (final row in _db.select('SELECT * FROM periods ORDER BY start'))
      Period(
        start: DateTime.parse(row['start'] as String),
        end: row['end'] == null ? null : DateTime.parse(row['end'] as String),
      ),
  ];

  /// Both ends are inclusive. Pass the original start for edits, even if unchanged.
  void putPeriod(Period value, {DateTime? replacing}) {
    final today = DateTime.now();
    final start = value.start;
    final end = value.end;
    if (start.year < 1 ||
        dayDistance(start, today) < 0 ||
        (end != null &&
            (dayDistance(start, end) < 0 || dayDistance(end, today) < 0))) {
      throw ArgumentError('Invalid period dates');
    }
    final first = _key(start);
    final last = end == null ? null : _key(end);
    _transaction(() {
      if (replacing != null) {
        removePeriod(replacing);
        if (_db.updatedRows == 0) throw ArgumentError('Missing period');
      }
      final overlap = _db.select(
        '''
        SELECT 1 FROM periods WHERE (end IS NULL OR end >= ?)
          AND (? IS NULL OR start <= ?) LIMIT 1
      ''',
        [first, last, last],
      );
      if (overlap.isNotEmpty) throw ArgumentError('Overlapping periods');
      _db.execute('INSERT INTO periods(start, end) VALUES (?, ?)', [
        first,
        last,
      ]);
    });
  }

  void removePeriod(DateTime start) =>
      _db.execute('DELETE FROM periods WHERE start = ?', [_key(start)]);

  // Only published diary days belong in the calendar. A private tracker
  // event or a draft alone has no row in entries.
  bool hasEntriesThrough(DateTime today) => _db.select(
    'SELECT 1 FROM entries WHERE day <= ? LIMIT 1',
    [_key(today)],
  ).isNotEmpty;

  Map<DateTime, Entry> readBetween(DateTime first, DateTime last) {
    final rows = _db.select(
      'SELECT day, mood, note FROM entries WHERE day BETWEEN ? AND ? ORDER BY day',
      [_key(first), _key(last)],
    );
    return {
      for (final row in rows)
        DateTime.parse(row['day'] as String): (
          mood: row['mood'] as int?,
          note: row['note'] as String,
        ),
    };
  }

  /// History and the restore picker can also request removed definitions.
  List<Area> listAreas({bool includeRemoved = false}) {
    final rows = _db.select(
      'SELECT * FROM areas WHERE removed = 0 OR ? ORDER BY position',
      [includeRemoved ? 1 : 0],
    );
    return rows.map(_area).toList();
  }

  // Hidden and archived definitions are needed when browsing older records.
  List<Area> historyAreas() => _db
      .select('''
    SELECT * FROM areas
    WHERE id <> 'cycle' AND (
      (removed = 0 AND visible = 1)
      OR id IN (SELECT area_id FROM area_entries)
    )
    ORDER BY removed, position
  ''')
      .map(_area)
      .toList();

  static Area _area(Row row) => Area(
    id: row['id'] as String,
    name: row['name'] as String,
    scale: AreaScale.values.byName(row['scale'] as String),
    visible: row['visible'] == 1,
    field: row['field'] as String,
    unit: row['unit'] as String,
    icon: row['icon'] as String,
    question: row['question'] as String,
    fields: row['fields'] == null
        ? null
        : _readList(row['fields'], AreaField.fromJson),
  );

  // SQLite stores a JSON string, while a decoded draft already has the list.
  static List<T> _readList<T>(
    Object? value,
    T Function(Map<String, dynamic>) decode,
  ) {
    if (value == null || value == '[]') return List<T>.empty();
    final list = value is String ? jsonDecode(value) : value;
    return List<T>.unmodifiable(
      (list as List).cast<Map<String, dynamic>>().map(decode),
    );
  }

  void putArea(Area value, {DateTime? now}) {
    var timersPaused = false;
    _transaction(() {
      _putArea(value);
      if (!value.visible) {
        timersPaused = _pauseAreaTimers(value.id, now ?? DateTime.now());
      }
      _reconcileStoredDrafts();
    });
    if (timersPaused) _workRevision.value++;
  }

  void _putArea(Area value) {
    if (value.id == 'cycle') {
      throw ArgumentError('Use tracker settings to configure the cycle');
    }
    if (value.id.trim().isEmpty ||
        (value.name.trim().isEmpty &&
            !_defaults.any((a) => a.id == value.id))) {
      throw ArgumentError('An area requires an id and a display name');
    }
    final ids = <String>{};
    for (final field in value.allFields) {
      if (!field.valid || !ids.add(field.id)) {
        throw ArgumentError('An area requires valid fields with unique ids');
      }
    }
    _db.execute(
      '''
      INSERT INTO areas(id, name, scale, visible, field, unit, icon, question, fields, position)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, (SELECT count(*) FROM areas))
      ON CONFLICT(id) DO UPDATE SET
        name = excluded.name, scale = excluded.scale, visible = excluded.visible,
        field = excluded.field, unit = excluded.unit, icon = excluded.icon,
        question = excluded.question, fields = excluded.fields
      WHERE areas.removed = 0
    ''',
      [
        value.id,
        value.name,
        value.scale.name,
        value.visible ? 1 : 0,
        value.field,
        value.unit,
        value.icon,
        value.question,
        jsonEncode(value.fields),
      ],
    );
    if (_db.updatedRows == 0) {
      throw StateError('Restore the removed area before editing it');
    }
  }

  void _markRemoved(String id, bool removed) {
    _db.execute(
      removed
          ? 'UPDATE areas SET removed = 1 WHERE id = ?'
          : 'UPDATE areas SET removed = 0, visible = 1 WHERE id = ?',
      [id],
    );
    if (_db.updatedRows == 0) {
      throw ArgumentError.value(id, 'id', 'Unknown area');
    }
  }

  // Archived areas retain existing note links, but stop accepting new ones.
  bool _linkedAreaChanging(String id, {required bool removed}) => _db.select(
    'SELECT 1 FROM areas WHERE id = ?1 AND removed <> ?2 '
    'AND EXISTS (SELECT 1 FROM note_areas WHERE area_id = ?1)',
    [id, removed ? 1 : 0],
  ).isNotEmpty;

  void removeArea(String id, {DateTime? now}) {
    late bool linked;
    _transaction(() {
      linked = _linkedAreaChanging(id, removed: true);
      _markRemoved(id, true);
      _pauseAreaTimers(id, now ?? DateTime.now());
      if (id == 'cycle') {
        _db.execute('UPDATE tracker_settings SET cycle = 0, reminders = 0');
      } else if (id == 'love') {
        _db.execute('UPDATE tracker_settings SET counter = 0');
      }
      _reconcileStoredDrafts();
    });
    if (linked) _noteAreasRevision.value++;
    _workRevision.value++;
  }

  void restoreArea(String id) {
    late bool linked;
    _transaction(() {
      linked = _linkedAreaChanging(id, removed: false);
      _markRemoved(id, false);
      if (id == 'cycle') {
        _db.execute(
          'UPDATE tracker_settings SET cycle = 1, reminders = 0 WHERE cycle = 0',
        );
      }
    });
    if (linked) _noteAreasRevision.value++;
  }

  void moveArea(String id, int newIndex) {
    _transaction(() {
      final rows = _db.select(
        'SELECT id, position FROM areas WHERE removed = 0 ORDER BY position',
      );
      final oldIndex = rows.indexWhere((row) => row['id'] == id);
      if (oldIndex == -1) throw ArgumentError.value(id, 'id', 'Unknown area');
      RangeError.checkValidIndex(newIndex, rows, 'newIndex');
      if (newIndex == oldIndex) return;
      final down = oldIndex < newIndex;
      // Indices refer to the active list. The database also keeps removed rows.
      final from = rows[oldIndex]['position'] as int;
      final to = rows[newIndex]['position'] as int;
      _db.execute(
        '''
        UPDATE areas
        SET position = CASE WHEN id = ? THEN ? ELSE position + ? END
        WHERE position BETWEEN ? AND ?
      ''',
        [id, to, down ? -1 : 1, down ? from : to, down ? to : from],
      );
    });
  }

  Map<DateTime, Map<String, AreaEntry>> readAreasBetween(
    DateTime first,
    DateTime last,
  ) {
    final rows = _db.select(
      '''
      SELECT e.* FROM area_entries e JOIN areas a ON a.id = e.area_id
      WHERE e.day BETWEEN ? AND ? ORDER BY e.day, a.position
    ''',
      [_key(first), _key(last)],
    );
    final result = <DateTime, Map<String, AreaEntry>>{};
    for (final row in rows) {
      final day = DateTime.parse(row['day'] as String);
      (result[day] ??= {})[row['area_id'] as String] = _areaEntry(row);
    }
    return result;
  }

  static AreaEntry _areaEntry(Map<String, dynamic> row) => AreaEntry(
    scale: AreaScale.values.byName(row['scale'] as String),
    rating: row['rating'] as int?,
    note: row['note'] as String,
    duration: row['duration'] as int?,
    walk: row['walk'] == 1,
    metric: row['metric'] as int?,
    field: row['field'] as String,
    unit: row['unit'] as String,
    answers: _readList(row['answers'], AreaAnswer.fromJson),
  );

  void save(DateTime day, Entry entry) => _writeEntry(_key(day), entry, false);

  void _writeEntry(String key, Entry entry, bool hasDetails) {
    if (entry.mood case final int mood) {
      RangeError.checkValueInInterval(mood, 1, 5, 'mood');
    } else if (!hasDetails && entry.note.trim().isEmpty) {
      throw ArgumentError(
        'An entry needs a mood, a note, an area or an attachment',
      );
    }
    _db.execute(
      '''
      INSERT INTO entries(day, mood, note) VALUES (?, ?, ?)
      ON CONFLICT(day) DO UPDATE SET mood = excluded.mood, note = excluded.note
    ''',
      [key, entry.mood, entry.note],
    );
  }

  /// Replaces the active day. Include hidden areas to keep their data.
  /// Removed areas retain their last saved values until restored.
  /// Omitted tracking and attachments preserve their saved values.
  void saveDay(
    DateTime day,
    Entry entry,
    Map<String, AreaEntry> areas, {
    TrackDay? tracking,
    List<DayAttachment>? attachments,
  }) {
    final key = _key(day);
    _transaction(() {
      if (areas.containsKey('cycle')) {
        throw ArgumentError('Cycle details belong in private tracking');
      }
      final removed = _db.select(
        '''
        SELECT a.id, e.day FROM areas a
        LEFT JOIN area_entries e ON e.area_id = a.id AND e.day = ?
        WHERE a.removed = 1
        ''',
        [key],
      );
      final ids = removed.map((r) => r['id'] as String).toSet();
      final records = areas.entries
          .where((e) => !e.value.isEmpty && !ids.contains(e.key))
          .toList();
      final hasAreas =
          records.isNotEmpty || removed.any((r) => r['day'] != null);
      if (tracking != null) _writeTracking(key, tracking);
      final hasAttachments =
          attachments?.isNotEmpty ??
          _db.select('SELECT 1 FROM attachments WHERE saved_day = ? LIMIT 1', [
            key,
          ]).isNotEmpty;
      if ((tracking != null || attachments != null) &&
          entry.mood == null &&
          entry.note.trim().isEmpty &&
          !hasAreas &&
          !hasAttachments) {
        discardDraft(day);
        _db.execute('DELETE FROM entries WHERE day = ?', [key]);
        return;
      }
      _writeEntry(key, entry, hasAreas || hasAttachments);
      if (attachments != null) {
        _replaceAttachments(key, attachments, draft: false);
      }
      // Promote shared media before releasing the last reference in the draft.
      discardDraft(day);
      _db.execute(
        'DELETE FROM area_entries WHERE day = ? AND area_id IN (SELECT id FROM areas WHERE removed = 0)',
        [key],
      );
      if (records.isEmpty) return;
      final insert = _db.prepare('''
        INSERT INTO area_entries(day, area_id, scale, rating, note, duration, walk, metric, field, unit, answers)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      ''');
      try {
        for (final record in records) {
          final id = record.key;
          final value = record.value;
          _validate(id, value);
          insert.execute([
            key,
            id,
            value.scale.name,
            value.rating,
            value.note,
            value.duration,
            value.walk ? 1 : 0,
            value.metric,
            value.field,
            value.unit,
            jsonEncode(value.answers),
          ]);
        }
      } finally {
        insert.close();
      }
      _awardSavedWeek(day);
    });
  }

  static void _validate(String id, AreaEntry value) {
    if (value.rating case final int rating) {
      RangeError.checkValueInInterval(
        rating,
        1,
        value.scale.maxRating,
        'rating',
      );
    }
    if (value.duration case final int duration) {
      final max = AreaEntry.maxDuration(id);
      RangeError.checkValueInInterval(duration, 0, max, 'duration');
    }
    if (value.walk && id != 'sport') {
      throw ArgumentError('Walk is only available in the sport area');
    }
    if (value.metric case final int metric) {
      RangeError.checkValueInInterval(metric, 0, AreaEntry.maxMetric, 'metric');
    }
    if (!value.validAnswers) throw ArgumentError('Invalid area answers');
  }

  // The initial schema and import commit together. The JSON files remain untouched.
  void _importLegacy(Directory directory) {
    if (File('${directory.path}/started').existsSync()) markStarted();
    final entries = Directory('${directory.path}/entries');
    if (!entries.existsSync()) return;

    final pattern = RegExp(r'^(\d{4}-\d{2}-\d{2})\.json$');
    var skipped = 0;
    for (final file in entries.listSync(followLinks: false).whereType<File>()) {
      final name = file.uri.pathSegments.last;
      if (!name.endsWith('.json')) continue;
      final key = pattern.firstMatch(name)?.group(1);
      final day = key == null ? null : DateTime.tryParse(key);
      if (day == null || _key(day) != key) {
        skipped++;
        continue;
      }
      try {
        final data = jsonDecode(utf8.decode(file.readAsBytesSync()));
        if (data case {'mood': int? mood, 'note': String note}
            when mood == null
                ? note.trim().isNotEmpty
                : mood >= 1 && mood <= 5) {
          _db.execute(
            'INSERT INTO entries(day, mood, note) VALUES (?, ?, ?) ON CONFLICT(day) DO NOTHING',
            [key, mood, note],
          );
        } else {
          skipped++;
        }
      } on FormatException {
        skipped++;
      }
    }
    _db.execute('UPDATE preferences SET skipped_imports = ?', [skipped]);
  }
}
