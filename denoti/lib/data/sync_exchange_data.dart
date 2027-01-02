part of 'journal_store.dart';

const _publicAreas = {'work', 'sport', 'sleep'};
// One bit per projection, in dependency order. A timer tick or a color
// edit must not cause the entire notes archive to be read.
const _watchedTables = {
  'area': ['areas'],
  'plan': ['plans', 'plan_schedules', 'plan_days', 'plan_colors'],
  'subtask': ['plan_subtasks'],
  'note': ['notes', 'note_days', 'note_areas', 'note_tasks'],
  'day': ['entries'],
  'timer': ['work_timers'],
  'areaFields': ['areas'],
  'areaOrder': ['areas'],
  'areaEntry': ['area_entries'],
  'areaClosure': ['area_closures'],
  'goal': ['goals', 'goal_versions'],
  'goalVersion': ['goal_versions'],
  'goalReward': ['goal_rewards', 'goal_versions'],
  'journalReminder': ['journal_reminder'],
  'reminder': ['reminders'],
  'planAlert': ['plan_schedules', 'plan_days'],
  'goalAlert': ['goal_versions'],
  'alarm': ['alarms', 'alarm_routes'],
  'counterSettings': ['tracker_settings'],
  'counterValue': ['tracking'],
  'relationshipLink': ['plan_schedules', 'plan_days'],
  'attachment': ['attachments', 'attachment_bytes'],
  'preference': ['appearance', 'preferences'],
  'noteFolder': ['note_folders', 'note_folder_order'],
  'noteFiling': ['note_filings'],
  'noteSort': ['note_sort'],
  'noteFolderColor': ['note_folder_colors'],
  'holidayPreference': ['holiday_appearance'],
  'statsPreference': ['stats_layout'],
  'healthDay': ['health_days'],
  'workoutDay': ['health_workouts'],
};
int _bit(String kind) => 1 << _watchedTables.keys.toList().indexOf(kind);
const _chunkSize = 60 * 1024;
const _badSnapshot = FormatException('Invalid journal snapshot');

// Each optional family has independent targets and sealed packets. Clients
// which cannot decode a family must still be able to drain the other queues.
enum _PeerFeature {
  rules('rule', {'appRule'}),
  areas('area', {'areaFields', 'areaOrder', 'areaEntry', 'areaClosure'}),
  goals('goal', {'goal', 'goalVersion', 'goalReward'}),
  reminders('reminder', {
    'journalReminder',
    'reminder',
    'planAlert',
    'goalAlert',
  }),
  alarms('alarm', {'alarm'}),
  counter('counter', {'counterSettings'}),
  relationships('relationship', {'counterValue', 'relationshipLink'}),
  attachments('attachment', {'attachment'}),
  preferences('preference', {'preference'}),
  holidayPreferences('holiday_preference', {'holidayPreference'}),
  statsPreferences('stats_preference', {'statsPreference'}),
  noteFolders('folder', {'noteFolder', 'noteFiling'}),
  noteSort('noteSort', {'noteSort'}),
  noteFolderColors('folderColor', {'noteFolderColor'}),
  health('health', {'healthDay'}),
  workouts('workout', {'workoutDay'});

  const _PeerFeature(this.table, this.kinds);
  final String table;
  final Set<String> kinds;
  String get targets => 'sync_${table}_targets';
  String get packets => 'sync_${table}_packets';
  String get sqlKinds => kinds.map((kind) => "'$kind'").join(',');

  bool supported(JournalSync sync, String peer) => switch (this) {
    rules => sync._supportsAppRules(peer),
    areas => sync._areaSupport?.call(peer) ?? false,
    health =>
      areas.supported(sync, peer) && sync._healthSupport?.call(peer) == true,
    workouts =>
      health.supported(sync, peer) && sync._workoutSupport?.call(peer) == true,
    goals =>
      sync._areaSupport?.call(peer) == true &&
          sync._goalSupport?.call(peer) == true,
    reminders =>
      goals.supported(sync, peer) && sync._reminderSupport?.call(peer) == true,
    alarms =>
      reminders.supported(sync, peer) && sync._alarmSupport?.call(peer) == true,
    counter =>
      reminders.supported(sync, peer) &&
          sync._counterSupport?.call(peer) == true,
    relationships =>
      counter.supported(sync, peer) &&
          sync._relationshipSupport?.call(peer) == true,
    preferences => sync._preferenceSupport?.call(peer) == true,
    holidayPreferences =>
      preferences.supported(sync, peer) &&
          sync._holidayPreferenceSupport?.call(peer) == true,
    statsPreferences =>
      preferences.supported(sync, peer) &&
          sync._statsPreferenceSupport?.call(peer) == true,
    noteFolders => sync._noteFolderSupport?.call(peer) == true,
    noteSort =>
      noteFolders.supported(sync, peer) &&
          sync._noteSortSupport?.call(peer) == true,
    noteFolderColors =>
      noteFolders.supported(sync, peer) &&
          sync._noteFolderColorSupport?.call(peer) == true,
    attachments =>
      sync.attachmentsEnabled && sync._attachmentSupport?.call(peer) == true,
  };

  static _PeerFeature? forKind(String kind) =>
      values.where((feature) => feature.kinds.contains(kind)).firstOrNull;
}

bool _healthRecord(String kind) => kind == 'healthDay' || kind == 'workoutDay';

bool _goalRecord(String kind) =>
    kind == 'goalAlert' || _PeerFeature.goals.kinds.contains(kind);

bool _folderDependent(String kind) =>
    kind == 'noteFiling' || kind == 'noteSort' || kind == 'noteFolderColor';

typedef _StoredItem = ({
  JournalRecord record,
  String? local,
  JournalFields values,
  bool deleted,
});

String _wireReference(Database db, String scope, String kind, String localId) {
  if (kind == 'area' && _publicAreas.contains(localId)) return localId;
  final row = db.select(
    'SELECT record_id FROM sync_items WHERE scope=? AND kind=? AND local_id=?',
    [scope, kind, localId],
  ).firstOrNull;
  return row?['record_id'] as String? ??
      (throw StateError('Unknown local reference'));
}

/// The journal marks itself dirty in the *same SQLite statement* as an editor
/// write, including direct SQL and cascades. Sealing and the network run later
/// without a database lock. A restart always reconciles the current journal.
class _ExchangeData {
  _ExchangeData(this.owner) {
    if (store.hasSyncEnabled && _consented()) _attach();
  }

  final JournalSync owner;
  JournalStore get store => owner._store;
  Database get db => owner._db;
  String get deviceId => owner.deviceId;
  String get scope => owner._scope;
  bool enabled = false;
  int _generation = 0;
  StreamSubscription<SqliteUpdate>? _subscription;
  Future<void>? _preparing;
  (int, int)? _preparingGeneration;
  int _pauseEpoch = 0;
  bool _reopening = false;

  bool _consented() =>
      db.select('SELECT 1 FROM sync_consent WHERE scope=?', [scope]).isNotEmpty;

  // Existing v1 consent only allows live delivery.
  bool get queuedDelivery => db.select(
    'SELECT 1 FROM sync_queue_consent WHERE scope=?',
    [scope],
  ).isNotEmpty;

  void _schema() {
    final existing = db
        .select(
          "SELECT name FROM sqlite_schema WHERE type='table' AND name IN ('sync_paused_kinds','sync_health_targets','sync_workout_targets')",
        )
        .map((row) => row['name'])
        .toSet();
    final legacy = !existing.contains('sync_paused_kinds');
    store._ensurePlanColors();
    store._ensureAlarmCancellations();
    db.execute(_alarmRoutesSchema);
    db.execute(_areaClosuresSchema);
    db.execute('''
      CREATE TABLE IF NOT EXISTS sync_consent(
        scope TEXT PRIMARY KEY, dirty INTEGER NOT NULL DEFAULT 0
      );
      CREATE TABLE IF NOT EXISTS sync_queue_consent(
        scope TEXT PRIMARY KEY REFERENCES sync_consent(scope) ON DELETE CASCADE
      ) WITHOUT ROWID;
      CREATE TABLE IF NOT EXISTS sync_app_bindings(
        scope TEXT NOT NULL REFERENCES sync_consent(scope) ON DELETE CASCADE,
        app_id TEXT NOT NULL, rule_id TEXT NOT NULL, applied TEXT NOT NULL,
        alerts INTEGER NOT NULL DEFAULT 0,
        PRIMARY KEY(scope,app_id)
      ) WITHOUT ROWID;
      CREATE TABLE IF NOT EXISTS sync_items(
        scope TEXT NOT NULL, record_id TEXT NOT NULL, kind TEXT NOT NULL,
        local_id TEXT, payload TEXT NOT NULL, projection TEXT NOT NULL,
        removed INTEGER NOT NULL, conflicted INTEGER NOT NULL, priority INTEGER NOT NULL,
        PRIMARY KEY(scope,record_id), UNIQUE(scope,kind,local_id)
      ) WITHOUT ROWID;
      CREATE INDEX IF NOT EXISTS sync_conflicted ON sync_items(scope,conflicted);
      CREATE TABLE IF NOT EXISTS sync_plan_bases(
        scope TEXT NOT NULL REFERENCES sync_consent(scope) ON DELETE CASCADE,
        record_id TEXT NOT NULL, clock TEXT NOT NULL, days TEXT NOT NULL,
        PRIMARY KEY(scope,record_id,clock),
        FOREIGN KEY(scope,record_id) REFERENCES sync_items(scope,record_id) ON DELETE CASCADE
      );
      CREATE TABLE IF NOT EXISTS sync_targets(
        scope TEXT NOT NULL, peer TEXT NOT NULL, PRIMARY KEY(scope,peer)
      ) WITHOUT ROWID;
      CREATE TABLE IF NOT EXISTS sync_known(
        scope TEXT NOT NULL, peer TEXT NOT NULL, record_id TEXT NOT NULL,
        PRIMARY KEY(scope,peer,record_id)
      ) WITHOUT ROWID;
      CREATE TABLE IF NOT EXISTS sync_jobs(
        scope TEXT NOT NULL, peer TEXT NOT NULL, record_id TEXT NOT NULL,
        PRIMARY KEY(scope,peer,record_id),
        FOREIGN KEY(scope,record_id) REFERENCES sync_items(scope,record_id)
      ) WITHOUT ROWID;
      CREATE TABLE IF NOT EXISTS sync_paused_kinds(
        scope TEXT NOT NULL, peer TEXT NOT NULL, kind TEXT NOT NULL,
        PRIMARY KEY(scope,peer,kind),
        FOREIGN KEY(scope,peer) REFERENCES sync_targets(scope,peer) ON DELETE CASCADE
      ) WITHOUT ROWID;
      CREATE TEMP VIEW IF NOT EXISTS sync_ready_jobs AS
        SELECT j.scope,j.peer,j.record_id,i.kind,i.payload,i.priority,i.local_id
        FROM sync_jobs j JOIN sync_items i USING(scope,record_id)
        WHERE NOT EXISTS (SELECT 1 FROM sync_paused_kinds p
          WHERE p.scope=j.scope AND p.peer=j.peer AND p.kind=i.kind);
      CREATE TABLE IF NOT EXISTS sync_inbox(
        scope TEXT NOT NULL, peer TEXT NOT NULL, operation TEXT NOT NULL, digest TEXT NOT NULL,
        PRIMARY KEY(scope,peer,operation)
      ) WITHOUT ROWID;
      CREATE TABLE IF NOT EXISTS sync_parts(
        scope TEXT NOT NULL, peer TEXT NOT NULL, transfer TEXT NOT NULL, position INTEGER NOT NULL,
        total INTEGER NOT NULL, part BLOB NOT NULL,
        PRIMARY KEY(scope,peer,transfer,position)
      ) WITHOUT ROWID;
    ''');
    db.execute(_categorySettings);
    db.execute(_categorySchema);
    db.execute(_screenSchema);
    db.execute(_healthSchema);
    db.execute(_attachmentSyncSchema);
    db.execute(_appearanceSchema);
    db.execute(_holidayAppearanceSchema);
    db.execute(_statsLayoutSchema);
    db.execute(_noteFolderSchema);
    db.execute(_noteSortSchema);
    for (final feature in _PeerFeature.values) {
      db.execute('''
      CREATE TABLE IF NOT EXISTS ${feature.targets}(
        scope TEXT NOT NULL, peer TEXT NOT NULL, PRIMARY KEY(scope,peer),
        FOREIGN KEY(scope,peer) REFERENCES sync_targets(scope,peer) ON DELETE CASCADE
      ) WITHOUT ROWID;
      CREATE TABLE IF NOT EXISTS ${feature.packets}(
        sequence INTEGER PRIMARY KEY REFERENCES sync_pending(sequence) ON DELETE CASCADE
      );
      ''');
    }
    if (!db
        .select('PRAGMA table_info(sync_attachment_packets)')
        .any((r) => r['name'] == 'record_id')) {
      db.execute(
        'ALTER TABLE sync_attachment_packets ADD COLUMN record_id TEXT',
      );
    }
    if (legacy && _consented()) _restoreLegacyTargets();
    if (existing.contains('sync_health_targets') &&
        !existing.contains('sync_workout_targets') &&
        _consented()) {
      recoverRecentHealth();
    }
  }

  // Before +96 a temporary capability loss removed the corresponding targets.
  // Recover only established routes, before the first capture. Any unsent
  // changes and subsequent offline edits then follow the normal job path.
  void _restoreLegacyTargets() {
    for (final route in db.select(
      '''SELECT peer,active FROM sync_targets JOIN sync_category_routes USING(scope,peer)
         WHERE scope=? AND active<>0 AND seed=0''',
      [scope],
    )) {
      final peer = route['peer'] as String;
      if (_expired(peer)) continue;
      final active = route['active'] as int;
      // sync_known includes packets that never arrived. Only a complete
      // version sent back by this same peer proves it had the exact clocks.
      late final received = _legacyRows(
        'SELECT digest FROM sync_inbox WHERE scope=? AND peer=?',
        [scope, peer],
      ).map((r) => r['digest'] as String).toSet();
      for (final feature in _PeerFeature.values) {
        if (feature == _PeerFeature.attachments ||
            _kindMask(feature.kinds) & active == 0 ||
            _hasTarget(feature, peer)) {
          continue;
        }
        final retry = <String>[];
        var matched = false;
        final records = _legacyRows(
          '''
          SELECT i.record_id, CASE WHEN i.removed=0 AND i.conflicted=0
            AND length(CAST(i.payload AS BLOB))<=?3 THEN i.payload END AS payload
          FROM sync_items i WHERE i.scope=?1 AND i.kind IN (${feature.sqlKinds})
            AND i.kind IN (${_categoryKinds(active)}) AND ${_canSeed('?2')}
        ''',
          [scope, peer, _chunkSize],
        );
        for (final row in records) {
          if (received.isEmpty) continue;
          final payload = row['payload'] as String?;
          if (payload != null &&
              received.contains(journalDigest(utf8.encode(payload)))) {
            matched = true;
          } else {
            retry.add(row['record_id'] as String);
          }
        }
        if (!matched) continue;
        db.execute('INSERT INTO ${feature.targets}(scope,peer) VALUES(?,?)', [
          scope,
          peer,
        ]);
        _markPaused(feature, peer);
        for (final id in retry) {
          db.execute(
            'INSERT OR IGNORE INTO sync_jobs(scope,peer,record_id) VALUES(?,?,?)',
            [scope, peer, id],
          );
        }
      }
    }
  }

  // Stream the one-time comparison without loading the archive into memory.
  Iterable<Row> _legacyRows(String sql, List<Object?> args) sync* {
    final statement = db.prepare(sql);
    try {
      final rows = statement.selectCursor(args);
      while (rows.moveNext()) {
        yield rows.current;
      }
    } finally {
      statement.close();
    }
  }

  void activate({required bool waitForPeer}) {
    if (enabled && queuedDelivery) return;
    if (owner._closed || (!waitForPeer && owner._peers().isEmpty)) {
      throw StateError('No verified devices');
    }
    if (enabled) {
      owner._commit(_allowQueue);
    } else {
      _attach(enableQueue: true);
    }
    store._preferencesRevision.value++;
    owner._revision.value++;
  }

  void _allowQueue() => db.execute(
    'INSERT OR IGNORE INTO sync_queue_consent(scope) VALUES(?)',
    [scope],
  );

  // Signing in again after the refresh grant expires creates a new device
  // ID. On explicit opt-in, keep this journal's record IDs and field clocks
  // from its last active enrollment in the same profile. Never inherit
  // consent, peer knowledge, trust, transport IDs or sealed packets.
  void _resumeRecords() {
    if (db.select('SELECT 1 FROM sync_items WHERE scope=? LIMIT 1', [
      scope,
    ]).isNotEmpty) {
      return;
    }
    final previous = db
        .select(
          '''
      SELECT c.scope FROM sync_consent c JOIN sync_queue_consent q USING(scope)
      WHERE c.scope LIKE ? AND c.scope<>? ORDER BY c.rowid DESC LIMIT 1
    ''',
          ['${owner.profileId}/%', scope],
        )
        .firstOrNull;
    if (previous == null) return;
    db.execute(
      '''
      INSERT INTO sync_items(scope,record_id,kind,local_id,payload,projection,removed,conflicted,priority)
      SELECT ?,record_id,kind,local_id,payload,projection,removed,conflicted,priority
      FROM sync_items WHERE scope=? AND kind<>'attachment'
    ''',
      [scope, previous['scope']],
    );
  }

  void _attach({bool enableQueue = false}) {
    owner._commit(() {
      _schema();
      if (enableQueue) _resumeRecords();
      db.execute('INSERT OR IGNORE INTO sync_consent(scope) VALUES(?)', [
        scope,
      ]);
      if (enableQueue) _allowQueue();
      final masks = <String, int>{};
      for (final entry in _watchedTables.entries) {
        for (final table in entry.value) {
          masks[table] = (masks[table] ?? 0) | _bit(entry.key);
        }
      }
      for (final MapEntry(key: table, value: mask) in masks.entries) {
        for (final action in ['INSERT', 'UPDATE', 'DELETE']) {
          final sharedOnly = table == 'holiday_appearance'
              ? "WHEN ${action == 'DELETE' ? 'OLD' : 'NEW'}.local=0"
              : '';
          db.execute('''
            CREATE TEMP TRIGGER IF NOT EXISTS denoti_${table}_$action AFTER $action ON main.$table
            $sharedOnly
            BEGIN
              UPDATE sync_consent SET dirty=dirty | $mask WHERE (dirty & $mask)<>$mask;
            END
          ''');
        }
      }
      db.execute('UPDATE sync_consent SET dirty=? WHERE scope=?', [
        (1 << _watchedTables.length) - 1,
        scope,
      ]);
    });
    enabled = true;
    _reopening = !enableQueue;
    _subscription = db.updates.listen((event) {
      if (enabled && event.tableName == 'sync_consent' && _dirty != 0) {
        owner._revision.value++;
      }
    });
  }

  int get _dirty =>
      db.select('SELECT dirty FROM sync_consent WHERE scope=?', [
            scope,
          ]).firstOrNull?['dirty']
          as int? ??
      0;

  void deactivate() {
    if (owner._closed) return;
    owner._commit(() {
      db.execute(
        'DELETE FROM sync_delivery_status WHERE profile_id=? AND local_device_id=?',
        [owner.profileId, deviceId],
      );
      if (!enabled) return;
      if (attachmentsAllowed) clearAttachmentTransfers();
      db.execute('DELETE FROM sync_consent WHERE scope=?', [scope]);
      cancel(null);
      owner._outbox.clear();
    });
    close();
    store._preferencesRevision.value++;
    owner._revision.value++;
  }

  void cancel(String? peer) {
    if (!enabled) return;
    // A suspended receiver may already have acknowledged earlier fragments.
    // Keep them for the sender's next retry unless that pair was revoked.
    for (final table in [
      'sync_jobs',
      'sync_targets',
      'sync_category_routes',
      'sync_screen_routes',
      if (peer != null) 'sync_parts',
    ]) {
      db.execute(
        'DELETE FROM $table WHERE scope=?${peer == null ? '' : ' AND peer=?'}',
        [scope, ?peer],
      );
    }
  }

  void close() {
    enabled = false;
    _generation++;
    unawaited(_subscription?.cancel());
    _subscription = null;
  }

  int pending([String? peer]) => !enabled
      ? 0
      : db.select(
              'SELECT count(*) AS n FROM sync_ready_jobs WHERE scope=?${peer == null ? '' : ' AND peer=?'}',
              [scope, ?peer],
            ).single['n']
            as int;

  String reference(String kind, String localId) =>
      _wireReference(db, scope, kind, localId);

  String local(String kind, String wireId) {
    if (kind == 'area' && _publicAreas.contains(wireId)) return wireId;
    final row = db.select(
      'SELECT local_id FROM sync_items WHERE scope=? AND record_id=? AND kind=?',
      [scope, wireId, kind],
    ).firstOrNull;
    return row?['local_id'] as String? ??
        (throw StateError('Unknown journal reference'));
  }

  String? referenceTitle(String kind, String id) {
    if (!enabled) return null;
    try {
      final key = local(kind, id);
      if (kind == 'noteFolder') {
        return db.select('SELECT name FROM note_folders WHERE id=?', [
              key,
            ]).firstOrNull?['name']
            as String?;
      }
      if (kind == 'note') return store.noteById(int.parse(key))?.displayTitle;
      if (kind == 'area') {
        final name = owner._local(key)?.area.name;
        return name == null || name.isEmpty ? key : name;
      }
      if (kind == 'plan') {
        return db.select(
              'SELECT title FROM plan_schedules WHERE plan_id=? ORDER BY start DESC LIMIT 1',
              [key],
            ).firstOrNull?['title']
            as String?;
      }
    } on StateError {
      return null;
    }
    return null;
  }

  bool contains(String id) => db.select(
    'SELECT 1 FROM sync_items WHERE scope=? AND record_id=?',
    [scope, id],
  ).isNotEmpty;

  JournalFields _projection(Row row) =>
      Map<String, String?>.from(jsonDecode(row['projection'] as String) as Map);

  _StoredItem _item(Row row) => (
    record: JournalRecord.decode(row['payload'] as String),
    local: row['local_id'] as String?,
    values: _projection(row),
    deleted: row['removed'] == 1,
  );

  _StoredItem? _lookup(String id) {
    final row = db.select(
      'SELECT * FROM sync_items WHERE scope=? AND record_id=?',
      [scope, id],
    ).firstOrNull;
    return row == null ? null : _item(row);
  }

  void _save(
    JournalRecord state,
    String? key,
    JournalFields projection,
    bool removed, {
    String? except,
    bool queue = true,
    _StoredItem? previous,
  }) {
    db.execute(
      '''
      INSERT INTO sync_items(scope,record_id,kind,local_id,payload,projection,removed,conflicted,priority)
      VALUES(?,?,?,?,?,?,?,?,?)
      ON CONFLICT(scope,record_id) DO UPDATE SET local_id=excluded.local_id,payload=excluded.payload,
        projection=excluded.projection,removed=excluded.removed,conflicted=excluded.conflicted
    ''',
      [
        scope,
        state.id,
        state.kind,
        key,
        state.encode(),
        jsonEncode(projection),
        removed ? 1 : 0,
        state.conflicts.isEmpty ? 0 : 1,
        journalFields.keys.toList().indexOf(state.kind),
      ],
    );
    if (state.kind == 'noteFiling' && !removed && key != null) {
      rememberFilingKey(key);
    }
    if (!queue || removed && _goalRecord(state.kind)) return;
    _enqueueRecord(state.kind, state.id, except: except);
    if (state.kind == 'plan' &&
        !removed &&
        previous != null &&
        !previous.deleted) {
      queueReopenedWork(previous, projection);
    }
  }

  void _enqueueRecord(String kind, String recordId, {String? except}) {
    final targets = _PeerFeature.forKind(kind)?.targets ?? 'sync_targets';
    final flag = SyncCategory._flag(kind);
    db.execute(
      '''
      INSERT OR IGNORE INTO sync_jobs(scope,peer,record_id)
      SELECT t.scope,t.peer,? FROM $targets t
      LEFT JOIN sync_category_routes c ON t.scope=c.scope AND t.peer=c.peer
      WHERE t.scope=? AND t.peer IS NOT ? AND (?4=0 OR (coalesce(c.active, ?) & ?4)<>0)
    ''',
      [recordId, scope, except, flag, _allCategories],
    );
  }

  Iterable<SyncConflict> conflicts() sync* {
    if (!enabled) return;
    for (final row in db.select(
      'SELECT * FROM sync_items WHERE scope=? AND conflicted=1',
      [scope],
    )) {
      if (!localAllows(row['kind'] as String)) continue;
      final item = _item(row);
      for (final field in item.record.conflicts) {
        yield SyncConflict(
          recordId: item.record.id,
          kind: item.record.kind,
          areaRef: _PeerFeature.areas.kinds.contains(item.record.kind)
              ? item.values['area']
              : null,
          field: field,
          title: switch (item.record.kind) {
            'attachment' => attachmentKey(item.values),
            'preference' ||
            'holidayPreference' ||
            'statsPreference' => item.values['key']!,
            'noteFiling' => referenceTitle('note', item.values['note']!) ?? '',
            'noteSort' => item.values['scope']!,
            'noteFolderColor' =>
              referenceTitle('noteFolder', item.values['folder']!) ?? '',
            'planAlert' ||
            'goalAlert' ||
            'relationshipLink' => alertTitle(item),
            'goal' || 'goalVersion' || 'goalReward' => goalTitle(item),
            _ =>
              item.values['title'] ??
                  item.values['name'] ??
                  item.values['day'] ??
                  '',
          },
          variants: List.unmodifiable(
            item.record.heads[field]!.map(
              (v) => SyncVariant(
                deviceId: v.device,
                operationId: v.id,
                value: v.value,
              ),
            ),
          ),
        );
      }
    }
  }

  Map<String, JournalFields> _readAreas() {
    final result = <String, JournalFields>{};
    for (final row in db.select(
      "SELECT * FROM areas WHERE id NOT IN ('cycle','love')",
    )) {
      final a = JournalStore._area(row);
      final builtin = _publicAreas.contains(a.id);
      if (builtin &&
          row['removed'] == 0 &&
          a == JournalStore._defaults.singleWhere((d) => d.id == a.id) &&
          !contains(journalId(owner.profileId, 'area', a.id))) {
        continue;
      }
      result[a.id] = {
        'builtin': builtin ? a.id : null,
        'name': a.name,
        'icon': a.icon,
        'question': a.question,
        'scale': a.scale.name,
        'visible': a.visible ? '1' : '0',
      };
    }
    return result;
  }

  String _applyArea(String? key, JournalFields values, bool removed) {
    final builtin = values['builtin'];
    if (builtin != null && !_publicAreas.contains(builtin) ||
        values['visible'] != '0' && values['visible'] != '1' ||
        values.entries.any(
          (e) =>
              e.key != 'builtin' && (e.value == null || e.value!.length > 4096),
        )) {
      throw _badSnapshot;
    }
    final id = key ?? builtin ?? 'synced-${SyncChange.uuid()}';
    if (_publicAreas.contains(id) ? id != builtin : builtin != null) {
      throw _badSnapshot;
    }
    final old = owner._local(id);
    final next = (old?.area ?? Area(id: id, scale: AreaScale.points)).copyWith(
      name: values['name'],
      icon: values['icon'],
      question: values['question'],
      scale: AreaScale.values.byName(values['scale']!),
      visible: values['visible'] == '1',
    );
    if (old?.removed == true) store._markRemoved(id, false);
    store._putArea(next);
    if (removed) store._markRemoved(id, true);
    if (removed || !next.visible) store._pauseAreaTimers(id, DateTime.now());
    store._reconcileStoredDrafts();
    return id;
  }

  // On restart every kind is dirty. A separate SELECT per kind can scan the
  // same scope repeatedly. Read projections in primary-key order once, then
  // keep the dependency order below and fetch payloads only for changed rows.
  Map<String, Map<String, Row>> _previousProjections(_NoteDelta? delta) {
    final ids = delta?.ids;
    final notes = ids == null
        ? ''
        : ids.isEmpty
        ? "AND kind<>'note'"
        : "AND (kind<>'note' OR local_id IN (${List.filled(ids.length, '?').join(',')}))";
    final result = <String, Map<String, Row>>{};
    for (final row in db.select(
      '''
      SELECT kind, local_id, record_id, removed, projection
      FROM sync_items WHERE scope=? AND local_id IS NOT NULL $notes
      ORDER BY record_id
      ''',
      [scope, ...?ids],
    )) {
      final kind = row['kind'] as String;
      (result[kind] ??= {})[row['local_id'] as String] = row;
    }
    return result;
  }

  void _capture({
    Set<String>? only,
    bool all = false,
    _NoteDelta? delta,
    bool derivedTimerPause = false,
  }) {
    final mask = (1 << _watchedTables.length) - 1;
    final changed = all ? mask : _dirty;
    if (changed == 0) return;
    final snapshot = only == null && changed == mask
        ? _previousProjections(delta)
        : null;

    _StoredItem previousItem(Row row) => snapshot == null
        ? _item(row)
        : _lookup(row['record_id'] as String) ?? (throw _badSnapshot);

    var withdrewGoals = false;
    final noteDelta = snapshot == null ? null : delta;
    final noteTimes = noteDelta?.editTimes ?? <String, int>{};
    final inheritedAlerts = <String>{};
    final inheritedRelationships = <String>{};
    for (final kind in _watchedTables.keys) {
      if ((changed & _bit(kind)) == 0) continue;
      if (only != null && !only.contains(kind)) continue;
      if (kind == 'attachment' && !attachmentsAllowed) continue;
      final previous = snapshot != null
          ? snapshot[kind] ?? const <String, Row>{}
          : {
              for (final r in db.select(
                'SELECT * FROM sync_items WHERE scope=? AND kind=? AND local_id IS NOT NULL',
                [scope, kind],
              ))
                r['local_id'] as String: r,
            };
      final data = switch (kind) {
        'area' => _readAreas(),
        'plan' => readPlans(),
        'subtask' => readSubtasks(),
        'note' => noteDelta?.notes ?? _noteProjections(db, scope, noteTimes),
        'day' => readDays(),
        'timer' => readTimers(),
        'areaFields' => readAreaFields(),
        'areaOrder' => readAreaOrder(),
        'areaEntry' => readAreaEntries(),
        'areaClosure' => readAreaClosures(),
        'goal' => readGoals(),
        'goalVersion' => readGoalVersions(),
        'goalReward' => readGoalReward(),
        'journalReminder' => readJournalReminder(),
        'reminder' => readReminders(),
        'planAlert' => readPlanAlerts(),
        'goalAlert' => readGoalAlerts(),
        'alarm' => readAlarms(),
        'counterSettings' => readCounterSettings(),
        'counterValue' => readCounterValues(previous.values),
        'relationshipLink' => readRelationshipLinks(),
        'attachment' => readSavedAttachments(),
        'preference' => readPreferences(previous),
        'holidayPreference' => readHolidayPreferences(),
        'statsPreference' => readStatsPreferences(),
        'healthDay' => readHealthDays(),
        'workoutDay' => readWorkoutDays(),
        'noteFolder' => readNoteFolders(),
        'noteFiling' => readNoteFilings(),
        'noteSort' => readNoteSorts(),
        'noteFolderColor' => readFolderColors(),
        _ => throw _badSnapshot,
      };
      for (final key in {...data.keys, ...previous.keys}) {
        final values = data[key];
        // Unset or unrecognized settings never erase a peer's explicit choice.
        if (SyncCategory.preferences.kinds.contains(kind) && values == null) {
          continue;
        }
        if (kind == 'noteSort' &&
            values == null &&
            !deletedFolderOwner(_sortOwner(key))) {
          continue;
        }
        // A private goal leaves the local projection without publishing a
        // tombstone. Retain its ID and clocks if it later becomes public.
        if (values == null && _goalRecord(kind)) {
          final row = previous[key]!;
          if (row['removed'] == 0 &&
              privateGoal(kind, key, previousItem(row).values)) {
            db.execute(
              'UPDATE sync_items SET removed=1 WHERE scope=? AND record_id=?',
              [scope, row['record_id']],
            );
            withdrewGoals = true;
          }
          continue;
        }
        final allowed = journalFields[kind]!;
        if (values != null &&
            (values.length != allowed.length ||
                !allowed.containsAll(values.keys))) {
          throw _badSnapshot;
        }
        final previousRow = previous[key];
        // A fresh installation must not turn off an existing counter.
        if (kind == 'counterSettings' &&
            previousRow == null &&
            values?['enabled'] == '0') {
          continue;
        }
        // Missing links on pre-upgrade devices carry no unlink intent.
        if (kind == 'relationshipLink' &&
            previousRow == null &&
            !inheritedRelationships.contains(key) &&
            values?['linked'] == '0') {
          continue;
        }
        // A silent default is not an edit unless it replaces an active
        // schedule that a legacy peer would otherwise carry forward.
        if (previousRow == null &&
            !inheritedAlerts.contains(key) &&
            (kind == 'planAlert' && values?['offset'] == null ||
                kind == 'goalAlert' && values?['goalTime'] == '[0,1260]')) {
          continue;
        }
        final removed =
            values == null ||
            kind == 'area' && owner._local(key)?.removed == true;
        if (previousRow != null &&
            (previousRow['removed'] == 1) == removed &&
            (values == null ||
                previousRow['projection'] == jsonEncode(values))) {
          continue;
        }
        final old = previousRow == null ? null : previousItem(previousRow);
        final patch = <String, String?>{
          if (values != null)
            for (final e in values.entries)
              if (old == null || old.values[e.key] != e.value) e.key: e.value,
        };
        if (old != null && patch.isEmpty && old.deleted == removed) continue;
        if (kind == 'areaOrder' && onlyAppendedAreas(old, patch)) continue;
        if (values != null && _PeerFeature.noteFolders.kinds.contains(kind)) {
          // Only +88 folders can omit the position clock. A move must
          // record the reset even if the old folder had no manual ranks.
          if (kind == 'noteFolder' &&
              old == null &&
              values['position'] == null) {
            patch.remove('position');
          } else if (patch.containsKey('parent') ||
              patch.containsKey('folder')) {
            patch['position'] = values['position'];
          }
        }
        if (kind == 'attachment' && removed) {
          // The remote version was never installed over a larger local file.
          if (old?.values['media'] == null) continue;
          patch['media'] = null;
        }
        if (_healthRecord(kind) && removed) {
          // Tombstones must not carry an earlier day's measurements.
          patch['summary'] = null;
          old!.values['summary'] = null;
        }
        if (inheritedAlertSlot(kind, old, patch) case final slot?) {
          inheritedAlerts.add(slot);
        }
        if (inheritedRelationshipSlot(kind, old, patch) case final slot?) {
          inheritedRelationships.add(slot);
        }
        // A note and a day require at least one non-empty field. Concurrent
        // clears must remain independent versions, not form an empty record.
        if (values != null && old != null) {
          if (kind == 'areaEntry' && clearsAreaEntry(old.values, values)) {
            // One surviving value protects against parallel clears. Keep
            // unrelated unchanged fields out of the edit's conflict set.
            final keep = _entryContent.firstWhere(
              (f) => _hasEntryValue(f, values[f]),
            );
            patch[keep] = values[keep];
          }
          if (kind == 'note' &&
              [
                'title',
                'body',
              ].any((f) => patch.containsKey(f) && patch[f]!.trim().isEmpty)) {
            patch.addAll({'title': values['title'], 'body': values['body']});
          }
          if (kind == 'day' &&
              ((patch.containsKey('mood') && patch['mood'] == null) ||
                  (patch.containsKey('note') &&
                      patch['note']!.trim().isEmpty))) {
            patch.addAll({'note': values['note'], 'mood': values['mood']});
          }
        }
        final stable =
            kind == 'day' ||
            kind == 'timer' ||
            kind == 'goalVersion' ||
            kind == 'goalReward' ||
            kind == 'counterSettings' ||
            _healthRecord(kind) ||
            kind == 'attachment' ||
            SyncCategory.preferences.kinds.contains(kind) ||
            _folderDependent(kind) ||
            _PeerFeature.relationships.kinds.contains(kind) ||
            kind == 'journalReminder' ||
            kind == 'planAlert' ||
            kind == 'goalAlert' ||
            _PeerFeature.areas.kinds.contains(kind) ||
            kind == 'area' && _publicAreas.contains(key);
        final id =
            old?.record.id ??
            (kind == 'noteFolder'
                ? key
                : stable
                ? journalId(owner.profileId, kind, key)
                : SyncChange.uuid());
        final state = (old?.record ?? JournalRecord(id, kind, {})).edit(
          deviceId,
          patch,
          deleted: removed,
          resolving: kind == 'areaOrder' || removed && _folderDependent(kind),
          noteEditMicros: kind == 'note' ? noteTimes[key] : null,
          derivedTimerPause: derivedTimerPause,
        );
        if (kind == 'plan' && old != null) {
          rememberPlanBase(old.record, state);
        }
        if (kind == 'attachment' && old != null) {
          _retirePackets(_PeerFeature.attachments, recordId: state.id);
          if (removed) old.values['media'] = null;
          pruneAttachmentVariants(state);
        }
        // If a public reminder moved into a private area, withdraw only
        // its former public data and detach the private local row.
        _save(
          state,
          removed && kind == 'reminder' ? null : key,
          values ?? old!.values,
          removed,
          previous: old,
        );
      }
    }
    if (withdrewGoals) {
      // Already sealed packets cannot be inspected. Rebuild both affected
      // queues from still-public projections, including after offline edits.
      for (final feature in [_PeerFeature.goals, _PeerFeature.reminders]) {
        for (final row in db.select(
          'SELECT peer FROM ${feature.targets} WHERE scope=?',
          [scope],
        )) {
          _retire(feature, row['peer'] as String);
        }
      }
    }
    _clean();
  }

  void _clean() => db.execute(
    'UPDATE sync_consent SET dirty=0 WHERE scope=? AND dirty<>0',
    [scope],
  );

  // Tombstones are needed by returning replicas. A brand new device has
  // no reason to receive the old contents of a deleted note.
  void _remember(String peer, String id) => db.execute(
    'INSERT OR IGNORE INTO sync_known(scope,peer,record_id) VALUES(?,?,?)',
    [scope, peer, id],
  );

  // A durable job refers to the latest record and all its field clocks.
  // Rebuild only the affected direction, including an unexpired suffix
  // which may depend on a missing parent or an earlier fragment.
  static const _automatic = '''
    profile_id=? AND local_device_id=? AND device_id=?
    AND NOT EXISTS (SELECT 1 FROM sync_seen s
      WHERE s.scope=? AND s.operation_id=sync_pending.operation_id)
  ''';

  List<String> _route(String peer) => [owner.profileId, deviceId, peer, scope];

  // Match the sync_pending_expiry index. A server lease takes precedence
  // over the local deadline kept in case the queued response was lost.
  int? _deadline(String peer) =>
      db.select('''
    SELECT min(COALESCE(queued_until,attempt_until)) AS deadline
    FROM sync_pending WHERE $_automatic
  ''', _route(peer)).single['deadline']
          as int?;

  bool _expired(String peer) {
    final deadline = _deadline(peer);
    return deadline != null &&
        deadline <= DateTime.now().millisecondsSinceEpoch;
  }

  DateTime? get nextRecoveryAt {
    if (!enabled || !queuedDelivery) return null;
    int? earliest;
    for (final peer in owner._peers()) {
      final deadline = _deadline(peer);
      if (deadline != null && (earliest == null || deadline < earliest)) {
        earliest = deadline;
      }
    }
    return earliest == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(earliest, isUtc: true);
  }

  bool get needsRecovery =>
      enabled && queuedDelivery && owner._peers().any(_expired);

  void _replacePackets(String peer) {
    resetScreenOffer(peer);
    final route = _route(peer);
    db.execute('''
      INSERT INTO sync_replacements(profile_id,local_device_id,device_id,operation_id)
      SELECT profile_id,local_device_id,device_id,operation_id
      FROM sync_pending WHERE $_automatic
    ''', route);
    db.execute('DELETE FROM sync_pending WHERE $_automatic', route);
  }

  void retireUnsupported(String peer) {
    owner._commit(() {
      reconcileCategories(peer);
      pauseUnsupportedScreen(peer);
      for (final feature in _PeerFeature.values) {
        if (!feature.supported(owner, peer)) _pauseFeature(feature, peer);
      }
    });
  }

  bool _hasTarget(_PeerFeature feature, String peer) => db.select(
    'SELECT 1 FROM ${feature.targets} WHERE scope=? AND peer=?',
    [scope, peer],
  ).isNotEmpty;

  void _markPaused(_PeerFeature feature, String peer) {
    db.execute(
      '''INSERT OR IGNORE INTO sync_paused_kinds(scope,peer,kind) VALUES
         ${feature.kinds.map((kind) => "(?1,?2,'$kind')").join(',')}''',
      [scope, peer],
    );
  }

  // Keep the initialized target so edits still coalesce by record ID across
  // restarts. Only packets without a receipt need to become jobs again.
  void _pauseFeature(_PeerFeature feature, String peer) {
    if (!_hasTarget(feature, peer)) return;
    // File support also represents explicit consent.
    if (feature == _PeerFeature.attachments) {
      _retire(feature, peer);
      return;
    }
    _markPaused(feature, peer);
    // An older build can enqueue packets even when a pause already exists.
    final packets =
        '''
      FROM sync_pending JOIN ${feature.packets} USING(sequence)
      LEFT JOIN sync_category_records r USING(sequence)
      WHERE $_automatic
    ''';
    final route = _route(peer);
    final reset = db
        .select(
          '''SELECT MAX(CASE WHEN r.sequence IS NULL OR COALESCE(queued_until,attempt_until)<=?
         THEN 1 ELSE 0 END) AS reset $packets''',
          [DateTime.now().millisecondsSinceEpoch, ...route],
        )
        .single['reset'];
    if (reset == null) return;
    // Expired or unindexed legacy packets require a fresh family baseline.
    if (reset == 1) {
      _retire(feature, peer);
      return;
    }
    db.execute(
      '''INSERT OR IGNORE INTO sync_jobs(scope,peer,record_id)
         SELECT ?,device_id,r.record_id $packets''',
      [scope, ...route],
    );
    _retirePackets(feature, peer: peer);
  }

  void _clearPause(String peer, String kinds) => db.execute(
    'DELETE FROM sync_paused_kinds WHERE scope=? AND peer=? AND kind IN ($kinds)',
    [scope, peer],
  );

  // Cancel just this family's pending transfers, including any staged
  // fragments, without disturbing other jobs for the same destination.
  void _retire(_PeerFeature feature, String peer) {
    _clearPause(peer, feature.sqlKinds);
    db.execute('DELETE FROM ${feature.targets} WHERE scope=? AND peer=?', [
      scope,
      peer,
    ]);
    db.execute(
      '''
      DELETE FROM sync_jobs WHERE scope=?1 AND peer=?2 AND record_id IN
        (SELECT record_id FROM sync_items WHERE scope=?1 AND kind IN (${feature.sqlKinds}))
    ''',
      [scope, peer],
    );
    _retirePackets(feature, peer: peer);
  }

  // A replaced recording may have hundreds of encrypted fragments. Cancel
  // just that record without re-seeding other days or the other media kind.
  void _retirePackets(_PeerFeature feature, {String? peer, String? recordId}) {
    assert(
      peer != null || (feature == _PeerFeature.attachments && recordId != null),
    );
    final packets =
        '''
      profile_id=? AND local_device_id=? ${peer == null ? '' : 'AND device_id=?'}
      AND sequence IN (SELECT sequence FROM ${feature.packets}
        ${recordId == null ? '' : 'WHERE record_id=?'})
    ''';
    final route = [owner.profileId, deviceId, ?peer, ?recordId];
    if (queuedDelivery) {
      db.execute('''
        INSERT OR IGNORE INTO sync_replacements(profile_id,local_device_id,device_id,operation_id)
        SELECT profile_id,local_device_id,device_id,operation_id
        FROM sync_pending WHERE $packets AND COALESCE(queued_until,attempt_until) IS NOT NULL
      ''', route);
    }
    db.execute('DELETE FROM sync_pending WHERE $packets', route);
  }

  static String _canSeed(String peer) =>
      '''
    (i.removed=0 OR i.kind NOT IN (${_PeerFeature.goals.sqlKinds},'goalAlert')) AND
    (i.removed=0 OR i.kind='area' OR i.conflicted=1 OR EXISTS(
      SELECT 1 FROM sync_known k WHERE k.scope=i.scope AND k.peer=$peer AND k.record_id=i.record_id
    ))
  ''';

  void _seed(
    Map<String, Set<_PeerFeature>> features,
    Set<String> expiredPeers,
  ) {
    for (final MapEntry(key: peer, value: supported) in features.entries) {
      if (!isJournalId(peer) || peer == deviceId) throw _badSnapshot;
      db.execute('INSERT OR IGNORE INTO sync_targets(scope,peer) VALUES(?,?)', [
        scope,
        peer,
      ]);
      final first = db.updatedRows != 0;
      final expired = expiredPeers.contains(peer);
      final choices = _routeChoices(peer)!;
      final active = choices['active'] as int;
      final seed = choices['seed'] as int;
      final paused = db
          .select(
            'SELECT kind FROM sync_paused_kinds WHERE scope=? AND peer=?',
            [scope, peer],
          )
          .map((r) => r['kind'] as String)
          .toSet();
      final allowedKinds = <String>{'attachment'};
      final include = <String>[];
      if (first || expired) {
        include.add(
          "i.kind NOT IN (${_PeerFeature.values.map((f) => f.sqlKinds).join(',')})",
        );
      }
      final resumed = supported.where((f) => f.kinds.any(paused.contains));
      if (resumed.isNotEmpty) {
        final kinds = resumed.map((f) => f.sqlKinds).join(',');
        // A record created and deleted during the pause may never have
        // reached this device. Apply the same visibility rules as a seed.
        db.execute(
          '''DELETE FROM sync_jobs WHERE scope=?1 AND peer=?2 AND EXISTS (
            SELECT 1 FROM sync_items i WHERE i.scope=?1 AND i.record_id=sync_jobs.record_id
            AND i.kind IN ($kinds) AND NOT (${_canSeed('?2')}))''',
          [scope, peer],
        );
        _clearPause(peer, kinds);
      }
      for (final feature in supported) {
        db.execute(
          'INSERT OR IGNORE INTO ${feature.targets}(scope,peer) VALUES(?,?)',
          [scope, peer],
        );
        if (db.updatedRows != 0 || expired) {
          include.add('i.kind IN (${feature.sqlKinds})');
        }
      }
      // A category only seeds after both choices and the wire format agree.
      for (final category in SyncCategory._fromMask(active)) {
        for (final kind in category.kinds) {
          final feature = _PeerFeature.forKind(kind);
          // A category can be re-enabled while its format is paused. Keep
          // that baseline queued until the peer advertises the format again.
          if (feature != null &&
              !supported.contains(feature) &&
              !paused.contains(kind)) {
            continue;
          }
          allowedKinds.add(kind);
          if (seed & category._bit != 0) include.add("i.kind='$kind'");
        }
      }
      if (seed != 0) {
        db.execute(
          'UPDATE sync_category_routes SET seed=0 WHERE scope=? AND peer=?',
          [scope, peer],
        );
      }
      if (include.isEmpty) continue;
      db.execute(
        '''INSERT OR IGNORE INTO sync_jobs(scope,peer,record_id)
          SELECT i.scope,?1,i.record_id FROM sync_items i WHERE i.scope=?2 AND
          (${include.join(' OR ')}) AND
          i.kind IN (${allowedKinds.map((kind) => "'$kind'").join(',')}) AND
          ${_canSeed('?1')}''',
        [peer, scope],
      );
      if (expired) {
        if (pending(peer) == 0 && choices['offered'] == null) {
          throw StateError('Missing sync baseline');
        }
        db.execute(
          'UPDATE sync_category_routes SET offered=NULL WHERE scope=? AND peer=?',
          [scope, peer],
        );
        _replacePackets(peer);
      }
    }
  }

  // A pause cancels only the active pass. The next one picks up unfinished
  // jobs without invalidating note previews or deleting any sealed packets.
  void pausePreparation() => _pauseEpoch++;

  Future<void> prepare() {
    if (!enabled) return Future.value();
    // A new consent or roster must not join a cancelled preparation.
    final generation = (_generation, _pauseEpoch);
    final current = _preparing;
    if (current != null && _preparingGeneration == generation) return current;
    _preparingGeneration = generation;
    bool active() => enabled && generation == (_generation, _pauseEpoch);
    late final Future<void> next;
    next = _prepare(active).whenComplete(() {
      if (identical(_preparing, next)) _preparing = null;
    });
    return _preparing = next;
  }

  // total_changes covers this connection, data_version covers other writers.
  // Compare again under BEGIN IMMEDIATE before trusting the read-only worker.
  (int, int) _version() => (
    db.select('SELECT total_changes()').single.values.single as int,
    db.select('PRAGMA data_version').single.values.single as int,
  );

  Future<void> _prepare(bool Function() active) async {
    _NoteDelta? delta;
    (int, int)? version;
    final directory = store.supportDirectory;
    if (_reopening &&
        directory != null &&
        owner._guarded(
          () => db.select(
            "SELECT 1 FROM sync_items WHERE scope=? AND kind='note' LIMIT 1 OFFSET 511",
            [scope],
          ).isNotEmpty,
        )) {
      version = owner._guarded(_version);
      delta = await _scanNoteArchive('${directory.path}/denoti.sqlite', scope);
      if (!active()) return;
    }
    var orderRecovered = false;
    final peers = owner._peers().toSet();
    owner._commit(() {
      if (version != null && version != _version()) delta = null;
      if (!_consented()) throw StateError('Sync disabled');
      // Reuse capabilities only within this synchronous transaction. Sealing
      // still checks the live peer, category and consent after each await.
      final features = <String, Set<_PeerFeature>>{};
      for (final peer in peers) {
        reconcileCategories(peer);
        pauseUnsupportedScreen(peer);
        final supported = features[peer] = <_PeerFeature>{};
        for (final feature in _PeerFeature.values) {
          if (feature.supported(owner, peer)) {
            supported.add(feature);
          } else {
            _pauseFeature(feature, peer);
          }
        }
      }
      final expired = queuedDelivery
          ? peers.where(_expired).toSet()
          : <String>{};
      // An incoming record can clear dirty during the scan. Other connections
      // do not share our TEMP triggers, so always finish the full comparison.
      _capture(all: version != null || expired.isNotEmpty, delta: delta);
      if (_reopening) orderRecovered = recoverAreaOrder();
      // Withdrawing a private goal can retire the last expired packet.
      // Keep its cancellation, without requiring a replacement baseline.
      expired.retainWhere(_expired);
      _seed(features, expired);
    });
    _reopening = false;
    if (orderRecovered) _notify();
    var queued = false;
    for (final peer in peers) {
      if (_contextFor(peer) != null && await offerCategories(peer, active)) {
        queued = true;
      }
      if (active() && await offerScreen(peer, active)) queued = true;
      if (!active() || !owner._peers().contains(peer)) return;
      final jobs = db.select(
        '''
        SELECT record_id,kind,payload FROM sync_ready_jobs
        WHERE scope=? AND peer=? AND (?=0 OR kind='attachment')
        ORDER BY priority,
          CASE WHEN kind='goalVersion' THEN local_id END DESC, record_id
      ''',
        [scope, peer, awaitingCategories(peer, _routeChoices(peer)) ? 1 : 0],
      );
      for (final job in jobs) {
        final kind = job['kind'] as String;
        final flag = SyncCategory._flag(kind);
        final feature = _PeerFeature.forKind(kind);
        if (feature != null && !feature.supported(owner, peer)) {
          owner._commit(() => _pauseFeature(feature, peer));
          break;
        }
        final id = job['record_id'] as String;
        final payload = job['payload'] as String;
        final media = feature == _PeerFeature.attachments;
        // Another save can run while the preceding job is being sealed.
        if (media && (_dirty & _bit('attachment')) != 0) {
          owner._commit(() => _capture());
          owner._revision.value++;
          return;
        }
        final bytes = media
            ? attachmentWireBytes(JournalRecord.decode(payload))
            : utf8.encode(payload);
        if (bytes == null ||
            (kind == 'plan' &&
                bytes.length > JournalRecord.maxBytes &&
                JournalRecord.decode(payload).conflicting('exceptions'))) {
          // Concurrent large attachments or day lists can exceed the wire envelope.
          // Resolution schedules a fresh job with just the chosen version.
          db.execute(
            'DELETE FROM sync_jobs WHERE scope=? AND peer=? AND record_id=?',
            [scope, peer, id],
          );
          continue;
        }
        if (bytes.length > JournalRecord.maxBytes) {
          throw StateError('Journal item too large');
        }
        final transfer = SyncChange.uuid();
        final total = (bytes.length + _chunkSize - 1) ~/ _chunkSize;
        final packets = <String, Uint8List>{};
        for (var i = 0; i < total; i++) {
          final raw = total == 1
              ? bytes
              : Uint8List.fromList([
                  ...utf8.encode('${media ? 'D3' : 'D2'}/$transfer/$i/$total/'),
                  ...Uint8List.sublistView(
                    bytes,
                    i * _chunkSize,
                    i + 1 == total ? bytes.length : (i + 1) * _chunkSize,
                  ),
                ]);
          final operation = SyncChange.uuid();
          packets[operation] = await owner._seal(peer, operation, raw);
          if (!active() || !owner._peers().contains(peer)) return;
          if (flag != 0 && !peerAllows(peer, SyncCategory._byKind[kind]!)) {
            owner._commit(() => reconcileCategories(peer));
            return;
          }
          if (feature != null && !feature.supported(owner, peer)) {
            owner._commit(() => _pauseFeature(feature, peer));
            return;
          }
        }
        var stale = false;
        owner._commit(() {
          if (!_consented()) throw StateError('Sync disabled');
          if (media && (_dirty & _bit('attachment')) != 0) _capture();
          db.execute(
            '''DELETE FROM sync_jobs WHERE scope=?1 AND peer=?2 AND record_id=?3
            AND EXISTS(SELECT 1 FROM sync_ready_jobs
              WHERE scope=?1 AND peer=?2 AND record_id=?3 AND payload=?4)''',
            [scope, peer, id, payload],
          );
          if (db.updatedRows == 0) {
            stale = true;
            return;
          }
          for (final p in packets.entries) {
            owner._outbox.enqueue(
              deviceId: peer,
              operationId: p.key,
              ciphertext: p.value,
            );
            final sequence = db.lastInsertRowId;
            if (media) {
              db.execute(
                'INSERT INTO sync_attachment_packets(sequence,record_id) VALUES(?,?)',
                [sequence, id],
              );
            } else {
              db.execute(
                'INSERT INTO sync_category_packets(sequence,flag) VALUES(?,?)',
                [sequence, flag],
              );
              db.execute(
                'INSERT INTO sync_category_records(sequence,record_id) VALUES(?,?)',
                [sequence, id],
              );
              if (feature != null) {
                db.execute(
                  'INSERT INTO ${feature.packets}(sequence) VALUES(?)',
                  [sequence],
                );
              }
            }
          }
          _remember(peer, id);
          queued = true;
        });
        if (stale) {
          // A changed parent must be queued before a dependent child.
          if (enabled) owner._revision.value++;
          return;
        }
      }
    }
    if (queued && enabled) owner._revision.value++;
  }

  Uint8List? _assemble(String peer, Uint8List bytes) {
    if (bytes.isEmpty || bytes.length > 65536) throw _badSnapshot;
    // Outbound fragments are committed and flushed consecutively. A new
    // record abandons any incomplete transfer cancelled by its sender.
    if (bytes.first != 0x44) {
      db.execute('DELETE FROM sync_parts WHERE scope=? AND peer=?', [
        scope,
        peer,
      ]);
      return bytes;
    }
    final prefix = ascii.decode(bytes.take(55).toList(), allowInvalid: true);
    final media = prefix.startsWith('D3/');
    if (media && !attachmentsAllowed) throw _badSnapshot;
    final match = RegExp(r'^D[23]/([0-9a-f-]{36})/(\d{1,3})/(\d{1,3})/')
        .firstMatch(prefix);
    if (match == null || !isJournalId(match[1]!)) throw _badSnapshot;
    final transfer = media ? 'D3/${match[1]}' : match[1]!;
    final index = int.parse(match[2]!);
    final total = int.parse(match[3]!);
    final data = Uint8List.sublistView(bytes, match.end);
    if (total < 2 ||
        total > (_chunkSize - 1 + JournalRecord.maxBytes) ~/ _chunkSize ||
        index >= total ||
        data.isEmpty ||
        data.length > _chunkSize ||
        index + 1 < total && data.length != _chunkSize) {
      throw _badSnapshot;
    }
    final args = [scope, peer, transfer];
    if (!media) checkFragment(peer, transfer, index, data);
    if (index == 0) {
      db.execute(
        'DELETE FROM sync_parts WHERE scope=? AND peer=? AND transfer<>?',
        args,
      );
    }
    final count = db.select(
      'SELECT count(*) AS n FROM sync_parts WHERE scope=? AND peer=? AND transfer=? AND total=?',
      [...args, total],
    ).single['n'];
    if (index != count) throw _badSnapshot;
    db.execute('INSERT INTO sync_parts VALUES(?,?,?,?,?,?)', [
      ...args,
      index,
      total,
      data,
    ]);
    if (index + 1 != total) return null;
    final assembled = BytesBuilder(copy: false);
    for (final row in db.select(
      'SELECT part FROM sync_parts WHERE scope=? AND peer=? AND transfer=? ORDER BY position',
      args,
    )) {
      assembled.add(row['part'] as Uint8List);
    }
    db.execute(
      'DELETE FROM sync_parts WHERE scope=? AND peer=? AND transfer=?',
      args,
    );
    if (assembled.length > JournalRecord.maxBytes) throw _badSnapshot;
    return assembled.takeBytes();
  }

  // Natural IDs, such as a calendar date, are not by themselves evidence
  // that two replicas have ever shared this record.
  bool _sharesHistory(JournalRecord prior, JournalRecord incoming) {
    final devices = prior.heads['deleted']!.expand((v) => v.clock.keys).toSet();
    return incoming.heads['deleted']!.any(
      (v) => v.clock.keys.any(devices.contains),
    );
  }

  bool _emptyLiveDay(JournalRecord record) =>
      record.kind == 'day' &&
      !record.deleted &&
      record.conflicts.isEmpty &&
      record.heads['mood']!.first.value == null &&
      record.heads['note']!.first.value?.trim().isEmpty == true;

  bool receive(String peer, String operation, Uint8List bytes) {
    if (!enabled ||
        !isJournalId(operation) ||
        bytes.isEmpty ||
        bytes.length > 65536) {
      return false;
    }
    final digest = journalDigest(bytes);
    var applied = false;
    var preference = false;
    var health = false;
    var reply = false;
    owner._commit(() {
      if (!_consented()) throw StateError('Sync disabled');
      final prior = db.select(
        'SELECT digest FROM sync_inbox WHERE scope=? AND peer=? AND operation=?',
        [scope, peer, operation],
      ).firstOrNull;
      if (prior != null) {
        if (prior['digest'] != digest) throw _badSnapshot;
        return;
      }
      final screen = bytes.first == 0x53;
      final control = bytes.first == 0x43 || screen;
      if (screen) {
        reply = receiveScreen(peer, bytes);
        if (reply) owner._outbox.recordExchange();
      } else if (control) {
        receiveCategories(peer, bytes);
        reply = true;
      }
      final payload = control ? null : _assemble(peer, bytes);
      if (payload != null) {
        final encoded = utf8.decode(payload);
        var incoming = JournalRecord.decode(encoded);
        if (!localAllows(incoming.kind) || _emptyLiveDay(incoming)) {
          throw _badSnapshot;
        }
        final attachment = incoming.kind == 'attachment';
        if (bytes.first == 0x44 && (bytes[1] == 0x33) != attachment) {
          throw _badSnapshot;
        }
        final files = <String, Uint8List>{};
        if (attachment) {
          if (!attachmentsAllowed) throw _badSnapshot;
          incoming = unpackAttachment(incoming, files);
        }
        _capture();
        if (incoming.kind == 'healthDay') {
          if (!_PeerFeature.health.supported(owner, peer)) throw _badSnapshot;
          validateHealthDay(incoming);
        } else if (incoming.kind == 'workoutDay') {
          if (!_PeerFeature.workouts.supported(owner, peer)) throw _badSnapshot;
          validateWorkoutDay(incoming);
        } else if (incoming.kind == 'areaEntry' ||
            incoming.kind == 'areaFields') {
          validateAreaChange(incoming);
        } else if (incoming.kind == 'areaOrder' ||
            incoming.kind == 'areaClosure') {
          validateAreaLayout(incoming);
        } else if (_PeerFeature.goals.kinds.contains(incoming.kind)) {
          validateGoalChange(incoming);
        } else if (_PeerFeature.reminders.kinds.contains(incoming.kind) ||
            incoming.kind == 'alarm') {
          validateReminderChange(incoming);
        } else if (SyncCategory.preferences.kinds.contains(incoming.kind)) {
          if (incoming.kind != 'preference' &&
              !_PeerFeature.forKind(incoming.kind)!.supported(owner, peer)) {
            throw _badSnapshot;
          }
          validatePreference(incoming);
        } else if (_PeerFeature.noteFolders.kinds.contains(incoming.kind)) {
          validateNoteFolder(incoming);
        } else if (incoming.kind == 'noteSort') {
          validateNoteSort(incoming);
        } else if (incoming.kind == 'noteFolderColor') {
          validateFolderColor(incoming);
        } else if (incoming.kind == 'counterSettings') {
          validateCounterChange(incoming);
        } else if (incoming.kind == 'counterValue') {
          validateCounterValue(incoming);
        } else if (incoming.kind == 'relationshipLink') {
          validateRelationshipLink(incoming);
        }
        _remember(peer, incoming.id);
        final old = _lookup(incoming.id);
        final merged =
            (old?.record ?? JournalRecord(incoming.id, incoming.kind, {}))
                .merge(incoming, deviceId);
        final result = merged.encode();
        // A newly verified device does not receive old tombstones at seed
        // time. Its stale live record can now be reconciled, even if this
        // device's own state did not change during the merge. A private
        // goal is locally withdrawn, but has no tombstone to send back.
        if (old != null &&
            (old.record.deleted || old.record.conflicting('deleted')) &&
            !incoming.deleted &&
            (attachment ||
                canQueueReply(peer, SyncCategory._byKind[incoming.kind]!)) &&
            result != (attachment ? incoming.encode() : encoded) &&
            _sharesHistory(old.record, incoming)) {
          final feature = _PeerFeature.forKind(incoming.kind);
          if (feature != null && !_hasTarget(feature, peer)) {
            // _remember made this deletion eligible for the first baseline.
            reply = feature.supported(owner, peer);
          } else if (!attachment ||
              _PeerFeature.attachments.supported(owner, peer)) {
            db.execute(
              'INSERT OR IGNORE INTO sync_jobs(scope,peer,record_id) VALUES(?,?,?)',
              [scope, peer, incoming.id],
            );
            reply = db.updatedRows != 0;
          }
        }
        if (old == null || old.record.encode() != result) {
          _apply(merged, old, except: peer, files: files);
          preference = SyncCategory.preferences.kinds.contains(incoming.kind);
          health = _healthRecord(incoming.kind);
          owner._outbox.recordExchange();
          applied = true;
        }
      }
      db.execute('INSERT INTO sync_inbox VALUES(?,?,?,?)', [
        scope,
        peer,
        operation,
        digest,
      ]);
    });
    if (applied) {
      if (preference) store._preferencesRevision.value++;
      if (health) store._healthRevision.value++;
      _notify();
    } else if (reply) {
      owner._revision.value++;
    }
    return true;
  }

  void _apply(
    JournalRecord state,
    _StoredItem? old, {
    String? except,
    Map<String, Uint8List> files = const {},
  }) {
    final kind = state.kind;
    final key = old?.local;
    // The last two clear choices can be made on different devices. Only
    // their combined result can become a tombstone, never an empty wire row.
    if (_emptyLiveDay(state)) {
      state = state.edit(deviceId, const {}, deleted: true);
      except = null;
    }
    if (kind == 'areaOrder' && state.conflicting('order')) {
      final merged = mergedAreaOrder(state);
      if (merged != null) {
        state = state.edit(deviceId, {'order': merged}, resolving: true);
        except = null;
      }
    }
    if (_PeerFeature.noteFolders.kinds.contains(kind) &&
        staleFolderRank(state)) {
      state = state.edit(deviceId, const {'position': null}, resolving: true);
      except = null;
    }
    if (kind == 'goalReward' && state.conflicting('award')) {
      // The first achievement is permanent. Tie-break on the shared goal ID.
      final first = state.heads['award']!
          .map((v) => v.value!)
          .reduce((a, b) => a.compareTo(b) <= 0 ? a : b);
      state = state.edit(deviceId, {'award': first}, resolving: true);
      except = null;
    }
    if (_healthRecord(kind) && state.conflicts.isNotEmpty) {
      // Multiple phones can observe the same day. A summary is a replacement,
      // never a delta. The latest timed revision wins on every replica.
      final latest = state.heads['summary']!.last.value;
      state = state.edit(
        deviceId,
        {'summary': latest},
        resolving: true,
        deleted: latest == null,
      );
      except = null;
    }
    final joinedPlan = kind == 'plan' ? mergedPlanDays(state) : null;
    if (joinedPlan != null) state = joinedPlan;
    if (kind == 'plan' && old != null) rememberPlanBase(old.record, state);
    final values = kind == 'timer'
        ? {'timer': state.heads['timer']!.reduce(timerWinner).value}
        : state.values(previous: old?.values);
    if (kind == 'alarm' && state.conflicting('ringOn')) {
      // Never keep different local winners for the same ringing device.
      values['ringOn'] = state.heads['ringOn']!.first.value;
    }
    if (kind == 'areaEntry' && !state.deleted) {
      keepAreaEntryContent(state, values);
    }
    final natural = switch (kind) {
      'areaFields' => areaFieldsKey(values),
      'areaOrder' => _areaOrderKey,
      'areaEntry' => areaEntryKey(values),
      'healthDay' => healthKey(values),
      'workoutDay' => workoutKey(values),
      'areaClosure' => areaClosureKey(values),
      'area' => values['builtin'],
      'timer' => timerKey(values),
      'journalReminder' => _journalReminderKey,
      'counterSettings' => _counterKey,
      'goalAlert' => '${values["goal"]}:${values["monday"]}',
      'planAlert' || 'relationshipLink' => _planAlertKey(values),
      'counterValue' => _counterValueKey(values),
      'day' => values['day'],
      'attachment' => attachmentKey(values),
      'preference' ||
      'holidayPreference' ||
      'statsPreference' => values['key']!,
      _ => null,
    };
    if (natural != null &&
        state.id != journalId(owner.profileId, kind, natural)) {
      throw _badSnapshot;
    }
    final legacyCleanup = old != null && isLegacyWorkCleanup(state, old);
    if (legacyCleanup) {
      state = state.edit(deviceId, const {}, resolving: true);
    }
    var removed = state.conflicting('deleted')
        ? (kind == 'timer' || old?.deleted == true)
        : state.deleted;
    if (!removed &&
        (kind == 'timer' && obsoleteTimer(natural!) ||
            kind == 'subtask' && obsoleteSubtask(values))) {
      state = state.edit(deviceId, const {}, deleted: true);
      removed = true;
      except = null;
    }
    final obsoleteSlot = switch (kind) {
      'planAlert' => !writePlanAlert(values, removed),
      'relationshipLink' => applyRelationshipLink(key, values, removed) == null,
      'noteFiling' => deletedFilingOwner(values['note']!),
      'noteSort' => deletedFolderOwner(_sortOwner(values['scope']!)),
      'noteFolderColor' => deletedFolderOwner(values['folder']),
      _ => false,
    };
    if (obsoleteSlot &&
        (!removed || _folderDependent(kind) && !state.deleted)) {
      // A delayed alert or link cannot revive a retired segment or a deleted note.
      state = state.edit(deviceId, const {}, deleted: true, resolving: true);
      removed = true;
      except = null;
    }
    final separateAlerts =
        except != null && _PeerFeature.reminders.supported(owner, except);
    final links = values['tasks'];
    final localId = switch (kind) {
      'area' => _applyArea(key, values, removed),
      'plan' => applyPlan(
        key,
        values,
        removed,
        separateAlerts: separateAlerts,
        separateRelationships:
            except != null &&
            _PeerFeature.relationships.supported(owner, except),
      ),
      'subtask' => applySubtask(key, values, removed),
      'note' => applyNote(state, old, values, removed),
      'noteFolder' => applyNoteFolder(state.id, values, removed),
      'noteFiling' => applyNoteFiling(values, removed),
      'noteSort' => applyNoteSort(values, removed),
      'noteFolderColor' => applyFolderColor(values, removed),
      'day' => applyDay(key, values, removed),
      'attachment' => applyAttachment(state, values, removed, files),
      'preference' ||
      'holidayPreference' ||
      'statsPreference' => applyPreference(values),
      'timer' => applyTimer(key, values, removed),
      'appRule' => applyAppRule(state, removed),
      'areaFields' => applyAreaFields(key, values, removed),
      'areaOrder' => applyAreaOrder(values),
      'areaEntry' => applyAreaEntry(key, values, removed),
      'healthDay' => applyHealthDay(values, removed),
      'workoutDay' => applyWorkoutDay(values, removed),
      'areaClosure' => applyAreaClosure(values, removed),
      'goal' => applyGoal(key, values),
      'goalVersion' => applyGoalVersion(
        key,
        values,
        separateAlerts: separateAlerts,
      ),
      'journalReminder' => applyJournalReminder(values),
      'reminder' => applyReminder(key, values, removed),
      'planAlert' || 'relationshipLink' => natural!,
      'counterValue' => applyCounterValue(values, old),
      'goalAlert' => applyGoalAlert(values),
      'alarm' => applyAlarm(key, values, removed),
      'counterSettings' => applyCounterSettings(values),
      'goalReward' => applyGoalReward(values),
      _ => throw _badSnapshot,
    };
    if (kind == 'note' && links != values['tasks']) {
      state = state.edit(deviceId, {'tasks': values['tasks']});
      except = null;
    }
    if (_goalRecord(kind) && privateGoal(kind, localId, values)) {
      removed = true;
    }
    _save(
      state,
      localId.isEmpty ? natural : localId,
      values,
      removed,
      // Keep the sender's alert/relationship capabilities while applying
      // the plan, but send the joined revision back to the sender too.
      except: joinedPlan == null ? except : null,
      // A legacy peer would just remove this work again until the task reopens.
      queue: !legacyCleanup,
      previous: old,
    );
    if (kind == 'note') {
      final restored =
          old != null &&
          (old.deleted || old.record.conflicting('deleted')) &&
          !removed &&
          !state.conflicting('deleted');
      if (state.deleted || old == null || restored) {
        reconcileFiling(state.id, removed: state.deleted, restored: restored);
      }
    }
    if (kind == 'noteFolder' &&
        (state.deleted || !removed && (old == null || old.deleted))) {
      reconcileFolderOptions(state.id, removed: state.deleted, except: except);
    }
    // Parent writes can invalidate local links and dependent timers that
    // the sender has never seen. Record those consequences before the ACK.
    final children = switch (kind) {
      'area' => const {'timer'},
      'plan' => const {
        'subtask',
        'note',
        'timer',
        'planAlert',
        'relationshipLink',
      },
      'subtask' => const {'timer'},
      _ => const <String>{},
    };
    if ((kind == 'areaEntry' || kind == 'goalVersion') &&
        (_dirty & _bit('goalReward')) != 0) {
      _capture(
        only: {
          'goalReward',
          if (kind == 'goalVersion' && !separateAlerts) 'goalAlert',
        },
      );
    } else if (kind == 'areaClosure' ||
        (kind == 'timer' && !removed && pauseIfClosed(natural!))) {
      _capture(
        only: const {'timer'},
        derivedTimerPause: kind == 'timer' && !natural!.startsWith('area:'),
      );
    } else if (old != null && children.isNotEmpty) {
      _capture(only: children, derivedTimerPause: kind == 'plan');
    } else {
      _clean();
    }
  }

  Future<void> resolve(SyncConflict conflict, String operationId) async {
    owner._commit(() {
      _capture();
      final old = _lookup(conflict.recordId)!;
      if (!localAllows(old.record.kind)) throw StateError('Category disabled');
      final field = conflict.field;
      final versions = old.record.heads[field]!;
      if (!old.record.conflicts.contains(field) ||
          !conflict._matches(versions)) {
        throw StateError('Conflict changed');
      }
      final winner =
          versions.where((v) => v.id == operationId).firstOrNull ??
          (throw StateError('Invalid version'));
      final joinedPlan = old.record.kind == 'plan' && field == 'exceptions'
          ? mergedPlanDays(old.record, winner: winner)
          : null;
      var next =
          joinedPlan ??
          old.record.edit(
            deviceId,
            old.record.kind == 'attachment'
                ? resolveAttachment(old.record, winner)
                : field == 'deleted'
                ? {}
                : {field: winner.value},
            resolving: true,
            deleted: field == 'deleted' && winner.value == '1',
          );
      if (next.kind == 'plan' &&
          field == 'exceptions' &&
          next.bytes().length > JournalRecord.maxBytes) {
        throw StateError('Journal item too large');
      }
      // Two explicit clear choices can leave no content. Represent that
      // decision as a deletion so the peer never sees an invalid empty row.
      if (next.kind == 'areaEntry' && !next.deleted && next.conflicts.isEmpty) {
        final values = next.values();
        if (_decodeEntry(localEntryArea(values['area']), values).isEmpty) {
          next = next.edit(deviceId, const {}, deleted: true);
        }
      }
      _apply(next, old);
    });
    if (SyncCategory.preferences.kinds.contains(conflict.kind)) {
      store._preferencesRevision.value++;
    }
    _notify();
    await prepare();
  }

  void _notify() {
    store._noteDaysRevision.value++;
    store._noteTasksRevision.value++;
    owner._notify();
    owner._incoming.value++;
  }
}
