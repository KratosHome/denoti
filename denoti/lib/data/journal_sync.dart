part of 'journal_store.dart';

class SyncVariant {
  const SyncVariant({
    required this.deviceId,
    required this.operationId,
    required this.value,
  });
  final String deviceId;
  final String operationId;
  final String? value;
}

class SyncConflict {
  const SyncConflict({
    required this.recordId,
    required this.field,
    required this.title,
    required this.variants,
    this.kind = 'area',
    this.areaRef,
  });
  final String recordId;
  final String field;
  final String title;
  final List<SyncVariant> variants;
  final String kind;
  final String? areaRef;

  bool _matches(List<FieldRevision> current) =>
      current.length == variants.length &&
      current.every((v) => variants.any((c) => c.operationId == v.id));
}

typedef ChangeSealer = Future<Uint8List> Function(
  String peerId,
  String operationId,
  Uint8List plaintext,
);
typedef SyncDeliveryStats = ({
  DateTime? lastExchangeAt,
  int pending,
  int queued,
  DateTime? expiresAt,
  bool recovering,
});
typedef _Clock = Map<String, int>;
typedef _Record = ({String id, String local, int revision, _Clock clock});
typedef _Heads = Map<String, List<SyncVariant>>;

extension JournalExchange on JournalStore {
  bool get hasSyncEnabled =>
      _db
          .select("SELECT 1 FROM sqlite_schema WHERE name='sync_consent'")
          .isNotEmpty &&
      _db.select('SELECT 1 FROM sync_consent LIMIT 1').isNotEmpty;

  JournalSync openSync({
    required String profileId,
    required String deviceId,
    required List<String> Function() peers,
    required ChangeSealer seal,
    bool Function(String peer)? supportsAppRules,
    bool Function(String peer)? supportsAreaEntries,
    bool Function(String peer)? supportsGoals,
    bool Function(String peer)? supportsReminders,
    bool Function(String peer)? supportsAlarms,
    bool Function(String peer)? supportsCounter,
    bool Function(String peer)? supportsRelationships,
    bool Function(String peer)? supportsAttachments,
    bool Function(String peer)? supportsPreferences,
    bool Function(String peer)? supportsHolidayPreferences,
    bool Function(String peer)? supportsStatsPreferences,
    bool Function(String peer)? supportsScreenTime,
    bool Function(String peer)? supportsHealthDays,
    bool Function(String peer)? supportsWorkoutSessions,
    Uri? origin,
    bool Function(String peer)? supportsNoteFolders,
    bool Function(String peer)? supportsNoteSort,
    bool Function(String peer)? supportsNoteFolderColors,
    String? Function(String peer)? peerCategories,
  }) => JournalSync._(
    this,
    profileId,
    deviceId,
    peers,
    seal,
    supportsAppRules,
    supportsAreaEntries,
    supportsGoals,
    supportsReminders,
    supportsAlarms,
    supportsCounter,
    supportsRelationships,
    supportsAttachments,
    supportsPreferences,
    supportsHolidayPreferences,
    supportsStatsPreferences,
    supportsScreenTime,
    supportsHealthDays,
    supportsWorkoutSessions,
    origin == null ? profileId : '$origin/$profileId',
    supportsNoteFolders,
    supportsNoteSort,
    supportsNoteFolderColors,
    peerCategories,
  );
}

/// One journal connection, with separate delivery state for every local
/// identity. No change to the v16 journal format is required in local mode.
class JournalSync {
  JournalSync._(
    this._store,
    this.profileId,
    this.deviceId,
    this._peers,
    this._seal,
    this._appRuleSupport,
    this._areaSupport,
    this._goalSupport,
    this._reminderSupport,
    this._alarmSupport,
    this._counterSupport,
    this._relationshipSupport,
    this._attachmentSupport,
    this._preferenceSupport,
    this._holidayPreferenceSupport,
    this._statsPreferenceSupport,
    this._screenTimeSupport,
    this._healthSupport,
    this._workoutSupport,
    this._healthProfile,
    this._noteFolderSupport,
    this._noteSortSupport,
    this._noteFolderColorSupport,
    this._peerCategories,
  ) {
    _store._transaction(() {
      _outbox = SyncOutbox.attached(
        _db,
        profileId: profileId,
        localDeviceId: deviceId,
      );
      _db.execute('''
        CREATE TABLE IF NOT EXISTS sync_schema(version INTEGER PRIMARY KEY);
        INSERT OR IGNORE INTO sync_schema SELECT 1 WHERE NOT EXISTS (SELECT 1 FROM sync_schema);
      ''');
      if (_db.select('SELECT version FROM sync_schema').single['version'] !=
          1) {
        throw StateError('Unsupported sync schema');
      }
      _db.execute('''
        CREATE TABLE IF NOT EXISTS sync_records(
          scope TEXT NOT NULL, record_id TEXT NOT NULL, area_id TEXT NOT NULL,
          clock TEXT NOT NULL, revision INTEGER NOT NULL,
          PRIMARY KEY(scope, record_id), UNIQUE(scope, area_id)
        ) WITHOUT ROWID;
        CREATE TABLE IF NOT EXISTS sync_seen(
          scope TEXT NOT NULL, operation_id TEXT NOT NULL, digest TEXT NOT NULL,
          record_id TEXT NOT NULL, device_id TEXT NOT NULL, counter INTEGER NOT NULL,
          PRIMARY KEY(scope, operation_id), UNIQUE(scope, record_id, device_id, counter),
          FOREIGN KEY(scope, record_id) REFERENCES sync_records(scope, record_id)
        ) WITHOUT ROWID;
        CREATE TABLE IF NOT EXISTS sync_heads(
          scope TEXT NOT NULL, record_id TEXT NOT NULL, field TEXT NOT NULL,
          operation_id TEXT NOT NULL, device_id TEXT NOT NULL, clock TEXT NOT NULL, value TEXT,
          PRIMARY KEY(scope, record_id, field, operation_id),
          FOREIGN KEY(scope, operation_id) REFERENCES sync_seen(scope, operation_id)
        ) WITHOUT ROWID;
      ''');
    });
  }

  late final _exchange = _ExchangeData(this);
  final _incoming = ValueNotifier<int>(0);
  ValueListenable<int> get incomingRevision => _incoming;
  bool get enabled => !_closed && _exchange.enabled;
  bool get queuedDelivery => enabled && _exchange.queuedDelivery;
  bool get attachmentsEnabled => enabled && _exchange.attachmentsAllowed;
  void setAttachmentsEnabled(bool value) =>
      _exchange.setAttachmentsEnabled(value);
  int get oversizedAttachmentCount => _exchange.oversizedAttachmentCount;

  bool get hasAppRulePeers =>
      enabled &&
      _peers().any(
        (peer) =>
            _supportsAppRules(peer) &&
            _exchange.peerAllows(peer, SyncCategory.rules),
      );

  /// A first device can wait for a pair without capturing any records.
  Future<void> enable({bool waitForPeer = false}) async {
    _exchange.activate(waitForPeer: waitForPeer);
    if (_peers().isNotEmpty) await prepare();
  }

  Future<void> disable() async => _exchange.deactivate();
  Future<void> prepare() => _exchange.prepare();

  /// Cancel in-progress sealing without changing consent or saved edits.
  void pausePreparation() => _exchange.pausePreparation();

  String? referenceTitle(String kind, String id) =>
      _exchange.referenceTitle(kind, id);

  final JournalStore _store;
  final String profileId;
  final String deviceId;
  final List<String> Function() _peers;
  final ChangeSealer _seal;
  final bool Function(String peer)? _appRuleSupport;
  final bool Function(String peer)? _areaSupport;
  final bool Function(String peer)? _goalSupport;
  final bool Function(String peer)? _reminderSupport;
  final bool Function(String peer)? _alarmSupport;
  final bool Function(String peer)? _counterSupport;
  final bool Function(String peer)? _relationshipSupport;
  final bool Function(String peer)? _attachmentSupport;
  final bool Function(String peer)? _preferenceSupport;
  final bool Function(String peer)? _holidayPreferenceSupport;
  final bool Function(String peer)? _statsPreferenceSupport;
  final bool Function(String peer)? _screenTimeSupport;
  final bool Function(String peer)? _healthSupport;
  final bool Function(String peer)? _workoutSupport;
  final String _healthProfile;
  final bool Function(String peer)? _noteFolderSupport;
  final bool Function(String peer)? _noteSortSupport;
  final bool Function(String peer)? _noteFolderColorSupport;
  final String? Function(String peer)? _peerCategories;
  bool _supportsAppRules(String peer) => _appRuleSupport?.call(peer) ?? false;
  late final SyncOutbox _outbox;
  final _revision = ValueNotifier<int>(0);
  bool _closed = false;
  String get _scope => '$profileId/$deviceId';
  ValueListenable<int> get revision => _revision;
  Database get _db {
    if (_closed) throw StateError('Sync closed');
    return _store._db;
  }

  int get queuedCount => _outbox.queuedCount;
  int get settlementCount => _outbox.settlementCount;
  bool get needsRecovery => _exchange.needsRecovery;
  DateTime? get nextRecoveryAt => _guarded(() => _exchange.nextRecoveryAt);
  bool needsSettlement(String peerId) =>
      queuedDelivery &&
      (_outbox.nextReplacement(peerId) != null ||
          _outbox.nextSettlement(peerId) != null);
  int get pendingCount => _outbox.pendingCount + _exchange.pending();
  int pendingFor(String peerId) =>
      _outbox.pendingFor(peerId) + _exchange.pending(peerId);

  /// Per-device totals for the opt-in debug console. Never select payloads,
  /// titles, local identifiers or account credentials.
  ({Map<String, int> live, int conflicts, int received}) get diagnosticCounts {
    final live = {for (final kind in journalFields.keys) kind: 0};
    var conflicts = 0;
    var received = 0;
    if (enabled) {
      for (final row in _db.select(
        '''
        SELECT kind, count(*) FILTER (WHERE removed = 0) AS live,
               sum(conflicted) AS conflicts
        FROM sync_items WHERE scope = ? GROUP BY kind
      ''',
        [_scope],
      )) {
        final kind = row['kind'] as String;
        if (live.containsKey(kind)) live[kind] = row['live'] as int;
        conflicts += row['conflicts'] as int;
      }
      received =
          _db.select(
                'SELECT count(*) AS total FROM sync_inbox WHERE scope = ?',
                [_scope],
              ).single['total']
              as int;
    }
    return (live: live, conflicts: conflicts, received: received);
  }

  /// Only a server-confirmed lease has a user-visible expiry. A local retry
  /// deadline can still trigger recovery after a lost queue response.
  SyncDeliveryStats get deliveryStats => _guarded(() {
    final jobs = _exchange.pending();
    final row = _db
        .select(
          '''
      SELECT count(*) AS pending,
        count(*) FILTER (WHERE queued_until > ?3) AS queued,
        min(queued_until) FILTER (WHERE queued_until > ?3) AS expires_at,
        min(COALESCE(queued_until,attempt_until)) <= ?3 AS expired,
        EXISTS(SELECT 1 FROM sync_replacements
          WHERE profile_id=?1 AND local_device_id=?2) AS replacing,
        (SELECT last_exchange_at FROM sync_delivery_status
          WHERE profile_id=?1 AND local_device_id=?2) AS last_exchange_at
      FROM sync_pending WHERE profile_id=?1 AND local_device_id=?2
    ''',
          [profileId, deviceId, DateTime.now().millisecondsSinceEpoch],
        )
        .single;
    DateTime? utc(String column) {
      final value = row[column] as int?;
      return value == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(value, isUtc: true);
    }

    return (
      lastExchangeAt: utc('last_exchange_at'),
      pending: (row['pending'] as int) + jobs,
      queued: row['queued'] as int,
      expiresAt: utc('expires_at'),
      recovering: row['expired'] == 1 || row['replacing'] == 1,
    );
  });

  static _Clock _clock(Row row) =>
      Map<String, int>.from(jsonDecode(row['clock'] as String) as Map);

  _Record? _record(String id) {
    final row = _db.select(
      'SELECT * FROM sync_records WHERE scope = ? AND record_id = ?',
      [_scope, id],
    ).firstOrNull;
    return row == null
        ? null
        : (
            id: id,
            local: row['area_id'] as String,
            revision: row['revision'] as int,
            clock: _clock(row),
          );
  }

  String? areaId(String recordId) => _record(recordId)?.local;

  String? recordId(String areaId) =>
      _db.select(
            'SELECT record_id FROM sync_records WHERE scope = ? AND area_id = ?',
            [_scope, areaId],
          ).firstOrNull?['record_id']
          as String?;

  ({Area area, bool removed})? _local(String id) {
    final row = _db.select('SELECT * FROM areas WHERE id = ?', [
      id,
    ]).firstOrNull;
    return row == null
        ? null
        : (area: JournalStore._area(row), removed: row['removed'] == 1);
  }

  _Heads _heads(String id) {
    final result = <String, List<SyncVariant>>{};
    for (final row in _db.select(
      '''
      SELECT field,operation_id,device_id,value FROM sync_heads
      WHERE scope = ? AND record_id = ? ORDER BY field,operation_id
    ''',
      [_scope, id],
    )) {
      (result[row['field'] as String] ??= []).add(
        SyncVariant(
          deviceId: row['device_id'] as String,
          operationId: row['operation_id'] as String,
          value: row['value'] as String?,
        ),
      );
    }
    return result;
  }

  static bool _different(List<SyncVariant> variants) =>
      variants.any((v) => v.value != variants.first.value);

  bool isDeleted(String recordId) {
    final flags = _heads(recordId)['deleted'];
    return flags != null && !_different(flags) && flags.first.value == '1';
  }

  List<SyncConflict> get conflicts {
    final result = <SyncConflict>[..._exchange.conflicts()];
    final records = _db.select(
      '''
      SELECT DISTINCT record_id FROM (
        SELECT record_id, field FROM sync_heads WHERE scope = ?
        GROUP BY record_id, field HAVING count(*) > 1
      ) ORDER BY record_id
    ''',
      [_scope],
    );
    for (final row in records) {
      final id = row['record_id'] as String;
      final heads = _heads(id);
      final flags = heads['deleted']!;
      final uncertain = _different(flags);
      if (!uncertain && flags.first.value == '1') continue;
      for (final field in heads.entries) {
        if ((uncertain && field.key != 'deleted') || !_different(field.value)) {
          continue;
        }
        result.add(
          SyncConflict(
            recordId: id,
            field: field.key,
            title: _local(areaId(id)!)?.area.name ?? '',
            variants: List.unmodifiable(field.value),
          ),
        );
      }
    }
    return List.unmodifiable(result);
  }

  static Map<String, String?> _metadata(Area area) => {
    'name': area.name,
    'icon': area.icon.isEmpty ? null : area.icon,
    'question': area.question.isEmpty ? null : area.question,
  };

  /// Only explicitly selected, custom area definitions are supported so far.
  /// Ratings, entries, tracker data and draft values never enter the payload.
  Future<String> saveArea(Area area, {Area? original}) async {
    if (area.id == 'cycle' ||
        JournalStore._defaults.any((item) => item.id == area.id) ||
        area.id.trim().isEmpty ||
        area.name.trim().isEmpty) {
      throw ArgumentError('Expected a named custom area');
    }
    final id = recordId(area.id) ?? SyncChange.uuid();
    final record = _record(id);
    final current = _local(area.id);
    if (original != null && original != current?.area) {
      throw StateError('Area changed since the editor opened');
    }
    final fields = _metadata(area);
    if (current?.removed == true || isDeleted(id)) {
      throw StateError('Area is archived');
    }
    if (record != null && current != null) {
      final old = _metadata(current.area);
      fields.removeWhere((key, value) => old[key] == value);
      if (fields.isEmpty) {
        if (current.area != area) _store.putArea(area);
        return id;
      }
    }
    _checkEdit(id, fields.keys);
    await _write(
      record ?? (id: id, local: area.id, revision: 0, clock: <String, int>{}),
      fields,
      area: area,
    );
    return id;
  }

  void _checkEdit(String id, Iterable<String> fields) {
    final heads = _heads(id);
    for (final field in ['deleted', ...fields]) {
      if (_different(heads[field] ?? const [])) {
        throw StateError('Resolve conflicts first');
      }
    }
  }

  Future<void> delete(String recordId) => _setDeleted(recordId, true);
  Future<void> restore(String recordId) => _setDeleted(recordId, false);

  Future<void> _setDeleted(String id, bool deleted) async {
    final record = _record(id) ?? (throw StateError('Unknown record'));
    _checkEdit(id, const []);
    if (deleted == isDeleted(id)) return;
    await _write(record, const {}, deleted: deleted);
  }

  SyncVariant previewPlanChoice(SyncConflict conflict, SyncVariant choice) {
    if (!enabled || conflict.kind != 'plan' || conflict.field != 'exceptions') {
      return choice;
    }
    return _guarded(() => _exchange.previewPlanChoice(conflict, choice));
  }

  Future<void> resolve(SyncConflict conflict, String operationId) async {
    if (enabled && _exchange.contains(conflict.recordId)) {
      await _exchange.resolve(conflict, operationId);
      return;
    }
    final current = conflicts
        .where(
          (c) => c.recordId == conflict.recordId && c.field == conflict.field,
        )
        .firstOrNull;
    if (current == null ||
        current.variants.length != conflict.variants.length ||
        !current.variants.every(
          (v) =>
              conflict.variants.any((old) => old.operationId == v.operationId),
        )) {
      throw StateError('Conflict changed');
    }
    final selected = current.variants
        .where((v) => v.operationId == operationId)
        .firstOrNull;
    if (selected == null) throw StateError('Unknown version');
    final flag = current.field == 'deleted';
    await _write(
      _record(current.recordId)!,
      flag ? const {} : {current.field: selected.value},
      deleted: flag && selected.value == '1',
    );
  }

  SyncNotePreview? previewNote(SyncConflict conflict) =>
      enabled ? _guarded(() => _exchange.previewNote(conflict)) : null;

  Future<void> mergeNote(SyncNotePreview preview, String text) =>
      _exchange.resolveNote(preview, text: text);

  Future<void> keepBothNotes(SyncNotePreview preview) =>
      _exchange.resolveNote(preview);

  static Future<String> _digest(Uint8List bytes) async =>
      base64Encode((await Sha256().hash(bytes)).bytes);

  // The record clock can include a packet seen only indirectly, or a gap
  // in delivery. A field can supersede only versions of *that field* seen
  // here. Every operation also writes the deletion flag, so its context
  // is always the full record clock.
  Map<String, _Clock> _fieldVersions(
    String id,
    Iterable<String> fields,
    _Clock version,
  ) {
    final result = <String, _Clock>{};
    for (final field in fields) {
      final observed = {deviceId: version[deviceId]!};
      for (final row in _db.select(
        'SELECT clock FROM sync_heads WHERE scope=? AND record_id=? AND field=?',
        [_scope, id, field],
      )) {
        _join(observed, _clock(row));
      }
      if (SyncChange.dominates(version, observed)) result[field] = observed;
    }
    return result;
  }

  static void _join(_Clock clock, _Clock version) {
    version.forEach((device, counter) {
      if ((clock[device] ?? 0) < counter) clock[device] = counter;
    });
  }

  Future<void> _write(
    _Record record,
    Map<String, String?> fields, {
    bool deleted = false,
    Area? area,
  }) async {
    final before = _local(record.local);
    final recipients = _peers().toSet();
    if (recipients.isEmpty || recipients.contains(deviceId)) {
      throw StateError('No verified route');
    }
    final version = {
      ...record.clock,
      deviceId: (record.clock[deviceId] ?? 0) + 1,
    };
    final change = SyncChange(
      id: SyncChange.uuid(),
      recordId: record.id,
      deviceId: deviceId,
      version: version,
      fieldVersions: _fieldVersions(record.id, fields.keys, version),
      fields: fields,
      deleted: deleted,
    );
    final digest = await _digest(change.encode());
    final packets = <String, Uint8List>{};
    // Do not hold a SQLite lock across key derivation or any asynchronous work.
    for (final peer in recipients) {
      packets[peer] = await _seal(peer, change.id, change.encode());
    }
    final now = _peers().toSet();
    if (_closed ||
        now.length != recipients.length ||
        !now.containsAll(recipients)) {
      throw StateError('Recipients changed');
    }
    _commit(() {
      if ((_record(record.id)?.revision ?? 0) != record.revision ||
          _local(record.local) != before ||
          (record.revision == 0 && recordId(record.local) != null)) {
        throw StateError('Record changed during encryption');
      }
      _apply(record, change, digest, area: area);
      for (final packet in packets.entries) {
        _outbox.enqueue(
          deviceId: packet.key,
          operationId: change.id,
          ciphertext: packet.value,
        );
      }
    });
    _notify();
  }

  void _commit(void Function() action) =>
      _guarded(() => _store._transaction(action));

  T _guarded<T>(T Function() action) {
    try {
      return action();
    } on SqliteException catch (error) {
      // The underlying exception includes SQL parameters with private text.
      throw SqliteException(
        extendedResultCode: error.extendedResultCode,
        message: 'Journal exchange failed',
      );
    }
  }

  /// A true result authorizes the relay to return an authenticated receipt.
  Future<bool> receive(
    String peerId,
    String operationId,
    Uint8List bytes,
  ) async {
    try {
      if (_closed || peerId == deviceId || !_peers().contains(peerId)) {
        return false;
      }
      if (enabled) return _exchange.receive(peerId, operationId, bytes);
      final change = SyncChange.decode(bytes);
      if (change.id != operationId ||
          change.deviceId != peerId ||
          (change.fields.containsKey('name') &&
              (change.fields['name'] ?? '').trim().isEmpty)) {
        return false;
      }
      final digest = await _digest(change.encode());
      if (_closed || !_peers().contains(peerId)) return false;
      var applied = false;
      _commit(() {
        final seen = _db.select(
          'SELECT digest FROM sync_seen WHERE scope = ? AND operation_id = ?',
          [_scope, operationId],
        ).firstOrNull;
        if (seen != null) {
          if (seen['digest'] != digest) throw StateError('Operation mismatch');
          return;
        }
        final record =
            _record(change.recordId) ??
            (
              id: change.recordId,
              local: 'synced-${SyncChange.uuid()}',
              revision: 0,
              clock: <String, int>{},
            );
        if ((change.version[deviceId] ?? 0) > (record.clock[deviceId] ?? 0)) {
          throw StateError('Unknown local revision');
        }
        _apply(record, change, digest);
        _outbox.recordExchange();
        applied = true;
      });
      if (applied) _notify();
      return true;
    } on Object {
      return false;
    }
  }

  void _apply(_Record record, SyncChange change, String digest, {Area? area}) {
    if (record.revision > 0) _checkLocalProjection(record);
    final clock = {...record.clock};
    _join(clock, change.version);
    if (clock.length > 64) throw StateError('Too many devices');
    _db.execute(
      '''
      INSERT INTO sync_records(scope,record_id,area_id,clock,revision) VALUES(?,?,?,?,?)
      ON CONFLICT(scope,record_id) DO UPDATE SET clock=excluded.clock,revision=excluded.revision
    ''',
      [_scope, record.id, record.local, jsonEncode(clock), record.revision + 1],
    );
    _db.execute(
      '''
      INSERT INTO sync_seen(scope,operation_id,digest,record_id,device_id,counter) VALUES(?,?,?,?,?,?)
    ''',
      [
        _scope,
        change.id,
        digest,
        record.id,
        change.deviceId,
        change.version[change.deviceId],
      ],
    );
    final values = {...change.fields, 'deleted': change.deleted ? '1' : '0'};
    for (final field in values.entries) {
      _merge(change, field.key, field.value);
    }
    _materialize(record, area);
  }

  // Compare per field. An older patch for an unrelated field may arrive late.
  void _merge(SyncChange change, String field, String? value) {
    final version = change.fieldVersions[field] ?? change.version;
    final args = [_scope, change.recordId, field];
    final heads = _db.select(
      'SELECT operation_id,device_id,clock FROM sync_heads WHERE scope=? AND record_id=? AND field=?',
      args,
    );
    final retired = <String>[];
    for (final head in heads) {
      final existing = _clock(head);
      if (SyncChange.dominates(existing, version)) return;
      if (SyncChange.dominates(version, existing)) {
        retired.add(head['operation_id'] as String);
      } else if (head['device_id'] == change.deviceId ||
          existing.length == version.length &&
              existing.entries.every((e) => version[e.key] == e.value)) {
        throw StateError('Ambiguous version');
      }
    }
    for (final operation in retired) {
      _db.execute(
        'DELETE FROM sync_heads WHERE scope=? AND record_id=? AND field=? AND operation_id=?',
        [...args, operation],
      );
    }
    _db.execute(
      '''
      INSERT INTO sync_heads(scope,record_id,field,operation_id,device_id,clock,value)
      VALUES(?,?,?,?,?,?,?)
    ''',
      [...args, change.id, change.deviceId, jsonEncode(version), value],
    );
  }

  // Until every editor writes through this adapter, never overwrite an
  // independent local edit or archive with a stale synchronized projection.
  void _checkLocalProjection(_Record record) {
    final current = _local(record.local);
    if (current == null) return;
    final values = {
      ..._metadata(current.area),
      'deleted': current.removed ? '1' : '0',
    };
    for (final field in _heads(record.id).entries) {
      if (_different(field.value)) continue;
      final expected = field.value.first.value ?? '';
      if ((values[field.key] ?? '') != expected) {
        throw StateError('Local area changed outside the exchange');
      }
    }
  }

  void _materialize(_Record record, Area? edited) {
    final heads = _heads(record.id);
    final current = _local(record.local);
    final flags = heads['deleted']!;
    final removed = _different(flags)
        ? current?.removed == true
        : flags.first.value == '1';
    final base =
        edited ??
        current?.area ??
        Area(id: record.local, scale: AreaScale.points);
    String field(String key, String fallback) {
      final variants = heads[key];
      if (variants == null || _different(variants)) return fallback;
      return variants.first.value ?? '';
    }

    final next = base.copyWith(
      name: field('name', base.name),
      icon: field('icon', base.icon),
      question: field('question', base.question),
    );
    // A tombstone or partial patch may precede creation.
    if (next.name.isEmpty || (current == null && removed)) return;
    if (current?.removed == removed && current?.area == next) return;
    if (current?.removed == true) _store._markRemoved(record.local, false);
    _store._putArea(next);
    if (removed) _store._markRemoved(record.local, true);
    if (removed || !next.visible) {
      _store._pauseAreaTimers(record.local, DateTime.now());
    }
    _store._reconcileStoredDrafts();
  }

  /// An explicit revocation cancels delivery only for that destination.
  /// Expiry and transient failures detach without removing anything.
  void pruneRevokedPeers() {
    if (!enabled) return;
    final verified = _peers().toSet();
    var changed = false;
    _commit(() {
      for (final row in _db.select(
        'SELECT peer FROM sync_targets WHERE scope=?',
        [_scope],
      )) {
        final peer = row['peer'] as String;
        if (!verified.contains(peer)) {
          _exchange.cancel(peer);
          _outbox.discardPeer(peer);
          changed = true;
        }
      }
    });
    if (changed) _revision.value++;
  }

  void cancelDelivery({String? revokedPeer}) {
    _exchange.cancel(revokedPeer);
    if (revokedPeer == null) {
      _outbox.clear();
    } else {
      _outbox.discardPeer(revokedPeer);
    }
    _revision.value++;
  }

  Future<int> flush(RelayClient relay, {void Function()? onDelivered}) async {
    if (_closed ||
        (relay.queuedDelivery && !queuedDelivery) ||
        relay.localDeviceId != deviceId ||
        !_peers().contains(relay.deviceId)) {
      return 0;
    }
    if (enabled) _exchange.retireUnsupported(relay.deviceId);
    final queued = relay.queuedDelivery;
    final saved = await relay.flush(
      _outbox,
      onDelivered: () {
        if (_closed) return;
        _revision.value++;
        onDelivered?.call();
      },
    );
    if (!_closed && saved > 0 && !queued) _revision.value++;
    return saved;
  }

  void _notify() {
    _store._workRevision.value++;
    _store._noteAreasRevision.value++;
    _revision.value++;
  }

  void close() {
    if (_closed) return;
    _exchange.close();
    _closed = true;
    _incoming.dispose();
    _outbox.close();
    _revision.dispose();
  }
}
