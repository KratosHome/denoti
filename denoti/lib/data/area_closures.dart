part of 'journal_store.dart';

// Optional on v16. Reading an older journal must not create a table.
const _areaClosuresSchema = '''
  CREATE TABLE IF NOT EXISTS area_closures (
    day TEXT NOT NULL,
    area_id TEXT NOT NULL REFERENCES areas(id) ON DELETE CASCADE,
    PRIMARY KEY (day, area_id)
  ) WITHOUT ROWID
''';

extension AreaClosureStore on JournalStore {
  bool get _hasAreaClosures {
    if (!_areaClosuresReady) {
      _areaClosuresReady = _db
          .select(
            "SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = 'area_closures'",
          )
          .isNotEmpty;
    }
    return _areaClosuresReady;
  }

  bool isAreaClosed(String areaId, DateTime day) =>
      _hasAreaClosures &&
      _db.select('SELECT 1 FROM area_closures WHERE day = ? AND area_id = ?', [
        JournalStore._key(day),
        areaId,
      ]).isNotEmpty;

  bool setAreaClosed(
    String areaId,
    DateTime day,
    bool closed, {
    required DateTime now,
    DateTime? journalToday,
  }) {
    // Only the current My Day window may change earlier dates. A callback
    // captured before midnight must not act on a different window.
    final today = _planDay(now.toLocal());
    final selected = _planDay(day);
    final first = journalToday == null ? today : _planDay(today, -5);
    if (areaId == 'cycle' ||
        (journalToday != null && _planDay(journalToday) != today) ||
        selected.isBefore(first) ||
        selected.isAfter(today)) {
      return false;
    }
    final date = JournalStore._key(day);
    if (!closed && !_hasAreaClosures) return false;
    var changed = false;
    _transaction(() {
      if (_db.select(
        'SELECT 1 FROM areas WHERE id = ? AND removed = 0 AND visible = 1',
        [areaId],
      ).isEmpty) {
        return;
      }
      if (!_areaClosuresReady) _db.execute(_areaClosuresSchema);
      _db.execute(
        closed
            ? 'INSERT INTO area_closures(day, area_id) VALUES (?, ?) ON CONFLICT DO NOTHING'
            : 'DELETE FROM area_closures WHERE day = ? AND area_id = ?',
        [date, areaId],
      );
      changed = _db.updatedRows > 0;
      if (!changed || !closed) return;
      final target = WorkTarget.area(areaId, day);
      final timer = workTimer(target);
      if (timer == null || !timer.runningAt(now)) return;
      _pauseTimer(timer, now);
    });
    if (changed) {
      _areaClosuresReady = true;
      _workRevision.value++;
    }
    return changed;
  }
}
