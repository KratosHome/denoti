part of 'desktop_usage.dart';

/// Local aggregates are intentionally outside the journal, its export and sync.
final class _UsageStore {
  _UsageStore._(this._db);
  final Database _db;

  static File file(Directory directory) =>
      File('${directory.path}/AppUsage/usage.sqlite');

  static _UsageStore open(Directory? directory) {
    final path = directory == null ? null : file(directory);
    path?.parent.createSync(recursive: true);
    final db = path == null ? sqlite3.openInMemory() : sqlite3.open(path.path);
    try {
      db.execute('''
        PRAGMA busy_timeout = 250;
        CREATE TABLE IF NOT EXISTS tracking(
          id INTEGER PRIMARY KEY, enabled INTEGER NOT NULL, through_ms INTEGER NOT NULL
        );
        INSERT OR IGNORE INTO tracking VALUES (1, 0, 0);
        CREATE TABLE IF NOT EXISTS apps(
          id TEXT PRIMARY KEY, name TEXT NOT NULL, area_id TEXT, plan_id INTEGER, limit_json TEXT
        );
        CREATE TABLE IF NOT EXISTS daily(
          id TEXT NOT NULL, day INTEGER NOT NULL, ms INTEGER NOT NULL, matched INTEGER NOT NULL,
          PRIMARY KEY(id, day)
        );
        CREATE INDEX IF NOT EXISTS daily_day ON daily(day);
      ''');
      return _UsageStore._(db);
    } catch (_) {
      db.close();
      rethrow;
    }
  }

  void close() => _db.close();

  bool get enabled =>
      _db.select('SELECT enabled FROM tracking').single['enabled'] == 1;

  // Another window may miss a short opt-out between its samples.
  void setEnabled(bool value, DateTime now) => _db.execute(
    'UPDATE tracking SET enabled = ?1, through_ms = ?2 WHERE enabled != ?1',
    [value ? 1 : 0, now.millisecondsSinceEpoch],
  );

  T _write<T>(T Function() action) {
    _db.execute('BEGIN IMMEDIATE');
    try {
      final result = action();
      _db.execute('COMMIT');
      return result;
    } catch (_) {
      _db.execute('ROLLBACK');
      rethrow;
    }
  }

  bool setLink(String id, String? areaId, int? planId) => _write(() {
    if (areaId != null && planId != null) return false;
    final app = _db.select('SELECT plan_id FROM apps WHERE id = ?', [
      id,
    ]).singleOrNull;
    if (app == null) return false;
    if (app['plan_id'] != planId) {
      _db.execute('UPDATE daily SET matched = 0 WHERE id = ?', [id]);
    }
    _db.execute('UPDATE apps SET area_id = ?, plan_id = ? WHERE id = ?', [
      areaId,
      planId,
      id,
    ]);
    return true;
  });

  bool setLimit(Map<String, Object> settings) {
    final id = settings['id'];
    final remove = settings['remove'] == true;
    final limit = UsageLimit.decode([settings])[id];
    if (id is! String || (!remove && (limit == null || limit.restrictAccess))) {
      return false;
    }
    _db.execute('UPDATE apps SET limit_json = ? WHERE id = ?', [
      remove ? null : jsonEncode(limit!.settings()),
      id,
    ]);
    return _db.updatedRows == 1;
  }

  UsageLimit? _limit(Row app) {
    final data = app['limit_json'] as String?;
    return data == null
        ? null
        : UsageLimit.decode([jsonDecode(data)])[app['id']];
  }

  int _used(UsageLimit limit, DateTime today) {
    final range = limit.range(today);
    return _db
            .select(
              '''
      SELECT coalesce(sum(ms), 0) AS used FROM daily WHERE id = ? AND day BETWEEN ? AND ?
    ''',
              [
                limit.id,
                usageDayNumber(range.start),
                usageDayNumber(range.end),
              ],
            )
            .single['used']
        as int;
  }

  // A task and several of its subtasks may be running at once.
  int _matched(int? plan, int start, int end, List<PlanTimerInterval> timers) {
    if (plan == null) return 0;
    final relevant = timers.where((timer) => timer.planId == plan).toList()
      ..sort((a, b) => a.from.compareTo(b.from));
    var cursor = start, total = 0;
    for (final timer in relevant) {
      final until = min(timer.to ?? end, end);
      total += max(0, until - max(cursor, timer.from));
      cursor = max(cursor, until);
    }
    return total;
  }

  _Alert? record(
    _App app,
    int start,
    int end,
    List<PlanTimerInterval> timers,
  ) => _write(() {
    final state = _db.select('SELECT * FROM tracking').single;
    if (state['enabled'] != 1) return null;
    // Concurrent windows share a cursor. A clock correction starts a new span.
    final through = state['through_ms'] as int;
    var cursor = through > end + 6000 ? start : max(start, through);
    if (cursor >= end) return null;
    _db.execute('UPDATE tracking SET through_ms = ?', [end]);
    _db.execute(
      '''
      INSERT INTO apps(id, name) VALUES (?, ?)
      ON CONFLICT(id) DO UPDATE SET name = excluded.name WHERE name != excluded.name
    ''',
      [app.id, app.name],
    );
    final row = _db.select('SELECT * FROM apps WHERE id = ?', [app.id]).single;
    final limit = _limit(row);
    final lead = limit?.notifyBefore;
    _Alert? alert;
    while (cursor < end) {
      final date = DateTime.fromMillisecondsSinceEpoch(cursor);
      final day = usageDayNumber(date);
      final midnight = DateTime(date.year, date.month, date.day + 1);
      final until = min(end, midnight.millisecondsSinceEpoch);
      final ms = until - cursor;
      final matched = _matched(row['plan_id'] as int?, cursor, until, timers);
      _db.execute(
        '''
        INSERT INTO daily(id, day, ms, matched) VALUES (?, ?, ?, ?)
        ON CONFLICT(id, day) DO UPDATE SET ms = ms + excluded.ms, matched = matched + excluded.matched
      ''',
        [app.id, day, ms, matched],
      );
      if (limit != null &&
          limit.enabled &&
          lead != null &&
          (limit.custom == null ||
              (day >= usageDayNumber(limit.custom!.start) &&
                  day <= usageDayNumber(limit.custom!.end)))) {
        final used = _used(limit, date);
        bool crossed(int minutes) {
          final target = minutes * Duration.millisecondsPerMinute;
          return used - ms < target && used >= target;
        }

        if (crossed(limit.minutes)) {
          alert = (name: app.name, lead: 0);
        } else if (lead > 0 && crossed(limit.minutes - lead)) {
          alert = (name: app.name, lead: lead);
        }
      }
      cursor = until;
    }
    return alert;
  });

  Map<String, Object> summary(DateTime from, DateTime to, DateTime today) {
    final rows = _db.select(
      '''
      SELECT a.*, d.day, d.ms, d.matched FROM daily d JOIN apps a ON a.id = d.id
      WHERE d.day >= ? AND d.day < ? ORDER BY d.day, a.name
    ''',
      [usageDayNumber(from), usageDayNumber(to)],
    );
    final apps = <String, Map<String, Object>>{};
    for (final row in rows) {
      final id = row['id'] as String;
      final app = apps.putIfAbsent(
        id,
        () => {
          'bundleID': id,
          'name': row['name'] as String,
          'milliseconds': 0,
          'areaID': ?row['area_id'],
          'planID': ?row['plan_id'],
          'days': <String, int>{},
          'taskDays': <String, int>{},
        },
      );
      final ms = row['ms'] as int;
      final day = row['day'].toString();
      app['milliseconds'] = (app['milliseconds'] as int) + ms;
      (app['days'] as Map<String, int>)[day] = ms;
      (app['taskDays'] as Map<String, int>)[day] = row['matched'] as int;
    }
    return {
      'apps': apps.values.toList()
        ..sort(
          (a, b) =>
              (b['milliseconds'] as int).compareTo(a['milliseconds'] as int),
        ),
      'limits': [
        for (final row in _db.select(
          'SELECT * FROM apps WHERE limit_json IS NOT NULL ORDER BY name',
        ))
          if (_limit(row) case final limit?)
            {
              ...limit.settings(),
              'name': row['name'],
              'areaID': ?row['area_id'],
              'planID': ?row['plan_id'],
              'usedMs': _used(limit, today),
            },
      ],
    };
  }
}
