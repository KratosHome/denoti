part of 'journal_store.dart';

/// Stable bit assignments for the encrypted category selection. Files have
/// their own bilateral consent and are never enabled by a category selection.
enum SyncCategory {
  day(1, {'day'}),
  areas(2, {'area', 'areaFields', 'areaOrder'}),
  entries(4, {'areaEntry', 'areaClosure', 'healthDay', 'workoutDay'}, {areas}),
  plans(8, {'plan', 'subtask'}, {areas}),
  notes(
    16,
    {'note', 'noteFolder', 'noteFiling', 'noteSort', 'noteFolderColor'},
    {plans},
  ),
  timers(32, {'timer'}, {plans}),
  goals(64, {'goal', 'goalVersion', 'goalReward'}, {areas}),
  reminders(
    128,
    {'journalReminder', 'reminder', 'planAlert', 'goalAlert'},
    {plans, goals},
  ),
  alarms(256, {'alarm'}),
  counter(512, {'counterSettings', 'counterValue'}),
  relationships(1024, {'relationshipLink'}, {plans}),
  rules(2048, {'appRule'}, {plans}),
  preferences(4096, {'preference', 'holidayPreference', 'statsPreference'});

  const SyncCategory(this._bit, this.kinds, [this.requires = const {}]);
  final int _bit;
  final Set<String> kinds;
  final Set<SyncCategory> requires;

  static Set<SyncCategory> allowed(Iterable<SyncCategory> choices) {
    final result = <SyncCategory>{};
    for (final category in values) {
      if (choices.contains(category) && result.containsAll(category.requires)) {
        result.add(category);
      }
    }
    return result;
  }

  static final _byKind = {
    for (final c in values)
      for (final kind in c.kinds) kind: c,
  };
  static int _mask(Iterable<SyncCategory> choices) =>
      allowed(choices).fold(0, (bits, c) => bits | c._bit);
  static Set<SyncCategory> _fromMask(int mask) => {
    for (final c in values)
      if (c._bit & mask != 0) c,
  };
  static int _flag(String kind) =>
      kind == 'attachment' ? 0 : _byKind[kind]!._bit;
}

const _allCategories = 8191;
const _categorySettings = '''
  CREATE TABLE IF NOT EXISTS sync_category_settings(
    id INTEGER PRIMARY KEY CHECK(id=1),
    mask INTEGER NOT NULL,
    token TEXT NOT NULL
  )
''';
const _categorySchema = '''
  CREATE TABLE IF NOT EXISTS sync_category_routes(
    scope TEXT NOT NULL REFERENCES sync_consent(scope) ON DELETE CASCADE,
    peer TEXT NOT NULL, active INTEGER NOT NULL, seed INTEGER NOT NULL DEFAULT 0,
    offered TEXT, received TEXT, mask INTEGER,
    PRIMARY KEY(scope,peer)
  ) WITHOUT ROWID;
  CREATE TABLE IF NOT EXISTS sync_category_packets(
    sequence INTEGER PRIMARY KEY REFERENCES sync_pending(sequence) ON DELETE CASCADE,
    flag INTEGER NOT NULL
  );
  -- Older builds insert two positional values into sync_category_packets.
  CREATE TABLE IF NOT EXISTS sync_category_records(
    sequence INTEGER PRIMARY KEY REFERENCES sync_category_packets(sequence) ON DELETE CASCADE,
    record_id TEXT NOT NULL
  );
''';

typedef _CategorySelection = ({int mask, String token});

extension CategorySettings on JournalStore {
  _CategorySelection get _selection {
    if (_db
        .select(
          "SELECT 1 FROM sqlite_schema WHERE name='sync_category_settings'",
        )
        .isNotEmpty) {
      final row = _db
          .select('SELECT mask,token FROM sync_category_settings WHERE id=1')
          .firstOrNull;
      if (row != null) {
        return (mask: row['mask'] as int, token: row['token'] as String);
      }
    }
    return (mask: _allCategories, token: 'v1');
  }

  String get syncCategoryToken => _selection.token;
  Set<SyncCategory> get syncCategories =>
      SyncCategory._fromMask(_selection.mask);

  void _writeCategories(int mask) {
    _db.execute(_categorySettings);
    _db.execute('INSERT OR REPLACE INTO sync_category_settings VALUES(1,?,?)', [
      mask,
      "v1.${SyncChange.uuid().replaceAll('-', '')}",
    ]);
  }

  /// Also available before first sign-in, before a channel can be created.
  void setSyncCategories(Set<SyncCategory> choices) {
    final mask = SyncCategory._mask(choices);
    if (mask == _selection.mask) return;
    _transaction(() => _writeCategories(mask));
    _preferencesRevision.value++;
  }
}

extension JournalCategories on JournalSync {
  String get categoryToken => _store.syncCategoryToken;
  Set<SyncCategory> get categories => _store.syncCategories;

  void setCategories(Set<SyncCategory> choices) {
    if (_closed) throw StateError('Sync closed');
    if (!enabled) return _store.setSyncCategories(choices);
    final mask = SyncCategory._mask(choices);
    if (mask == _store._selection.mask) return;
    _commit(() {
      _store._writeCategories(mask);
      for (final row in _db.select(
        'SELECT peer FROM sync_targets WHERE scope=?',
        [_scope],
      )) {
        _exchange.reconcileCategories(row['peer'] as String);
      }
    });
    _exchange._generation++;
    _store._preferencesRevision.value++;
    _revision.value++;
  }
}

final _categoryFrame = RegExp(
  r'^C1/(v1(?:\.[0-9a-f]{32})?)/([0-9a-f]{1,4})/([01])$',
);
final _recordHeader = RegExp(
  r'^\{"v":2,"record":"[a-f0-9-]{36}","kind":"(\w+)"',
);

String _categoryKinds(int mask) => [
  for (final category in SyncCategory._fromMask(mask))
    for (final kind in category.kinds) "'$kind'",
].join(',');

// Pre-78 envelopes have no category index, but optional record families
// already have a packet index. An untagged envelope can only be a base kind.
int _kindMask(Iterable<String> kinds) =>
    kinds.fold(0, (mask, kind) => mask | SyncCategory._flag(kind));

final _legacyFlags =
    '''
  CASE
    ${_PeerFeature.values.where((f) => f != _PeerFeature.attachments).map((f) => 'WHEN sequence IN (SELECT sequence FROM ${f.packets}) THEN ${_kindMask(f.kinds)}').join('\n')}
    ELSE ${_kindMask(journalFields.keys.where((k) => _PeerFeature.forKind(k) == null))}
  END
''';

extension _CategoryExchange on _ExchangeData {
  Row? _routeChoices(String peer) => db.select(
    'SELECT * FROM sync_category_routes WHERE scope=? AND peer=?',
    [scope, peer],
  ).firstOrNull;

  bool localAllows(String kind) => kind == 'attachment'
      ? attachmentsAllowed
      : store._selection.mask & SyncCategory._flag(kind) != 0;

  // Large v2 records are canonical JSON. Reject a disabled kind before
  // persisting its first fragment, including a suffix after a restart.
  void checkFragment(String peer, String transfer, int index, Uint8List data) {
    final mask = store._selection.mask;
    if (mask == _allCategories) return;
    final first = index == 0
        ? data
        : db.select(
                'SELECT substr(part,1,128) AS prefix FROM sync_parts WHERE scope=? AND peer=? AND transfer=? AND position=0',
                [scope, peer, transfer],
              ).firstOrNull?['prefix']
              as Uint8List?;
    if (first == null) throw _badSnapshot;
    final kind = _recordHeader.firstMatch(
      ascii.decode(first.take(128).toList(), allowInvalid: true),
    )?[1];
    if (kind == null ||
        !SyncCategory._byKind.containsKey(kind) ||
        mask & SyncCategory._flag(kind) == 0) {
      throw _badSnapshot;
    }
  }

  int _effectiveMask(String peer, Row? row) {
    final remote = owner._peerCategories?.call(peer);
    final local = store._selection.mask;
    // Keep a previously authenticated restriction even if the server loses
    // its transient capabilities or a control arrives ahead of the roster.
    if (remote == null || remote == 'v1') {
      return local & (row?['mask'] as int? ?? _allCategories);
    }
    return row?['received'] == remote ? local & (row!['mask'] as int) : 0;
  }

  bool peerAllows(String peer, SyncCategory category) =>
      _effectiveMask(peer, _routeChoices(peer)) & category._bit != 0;

  bool awaitingCategories(String peer, Row? row) {
    final remote = owner._peerCategories?.call(peer);
    return remote != null && remote != 'v1' && row?['received'] != remote;
  }

  // Keep work for previously shared categories while a new C1 is in flight.
  // This mask can queue a reply, but only peerAllows can release it.
  int _jobMask(String peer, Row? row) => awaitingCategories(peer, row)
      ? (row?['active'] as int? ?? _allCategories) & store._selection.mask
      : _effectiveMask(peer, row);

  bool canQueueReply(String peer, SyncCategory category) =>
      _jobMask(peer, _routeChoices(peer)) & category._bit != 0;

  int _withdrawCategories(String peer, int blocked, int active) {
    // Index ambiguous legacy packets once. If a family spans two categories,
    // only the still-allowed part of that family needs a replacement.
    db.execute('''
      INSERT INTO sync_category_packets(sequence,flag)
      SELECT sequence,$_legacyFlags FROM sync_pending
      WHERE ${_ExchangeData._automatic}
        AND sequence NOT IN (SELECT sequence FROM sync_category_packets)
        AND sequence NOT IN (SELECT sequence FROM sync_attachment_packets)
        AND sequence NOT IN (SELECT sequence FROM sync_screen_packets)
    ''', _route(peer));
    // Only legacy or expired packets need a full category baseline.
    final seeds = db.select(
      '''
      SELECT DISTINCT CASE WHEN r.sequence IS NULL OR COALESCE(queued_until,attempt_until)<=?
        THEN flag ELSE 0 END AS seed
      FROM sync_pending JOIN sync_category_packets USING(sequence)
      LEFT JOIN sync_category_records r USING(sequence)
      WHERE ${_ExchangeData._automatic} AND flag & ? <> 0
    ''',
      [DateTime.now().millisecondsSinceEpoch, ..._route(peer), blocked],
    );
    if (seeds.isEmpty) return 0;
    final seed = seeds.fold<int>(0, (bits, row) => bits | (row['seed'] as int));
    final retry = blocked & active & ~seed;
    if (retry != 0) {
      // Preserve the job before withdrawal cascades to its packet index.
      // Multiple fragments and revisions collapse to the latest local record.
      db.execute(
        '''
        INSERT OR IGNORE INTO sync_jobs(scope,peer,record_id)
        SELECT i.scope,device_id,i.record_id FROM sync_pending
        JOIN sync_category_packets USING(sequence)
        JOIN sync_category_records r USING(sequence)
        JOIN sync_items i ON i.scope=? AND i.record_id=r.record_id
        WHERE ${_ExchangeData._automatic} AND flag & ? <> 0
          AND ${_ExchangeData._canSeed('sync_pending.device_id')}
      ''',
        [scope, ..._route(peer), retry],
      );
    }
    _withdraw(
      peer,
      'sequence IN (SELECT sequence FROM sync_category_packets WHERE flag & ? <> 0)',
      [blocked],
    );
    return seed & active;
  }

  void _withdraw(String peer, String where, List<Object?> args) {
    final condition = '${_ExchangeData._automatic} AND ($where)';
    final values = [..._route(peer), ...args];
    if (queuedDelivery) {
      db.execute('''
        INSERT OR IGNORE INTO sync_replacements(profile_id,local_device_id,device_id,operation_id)
        SELECT profile_id,local_device_id,device_id,operation_id FROM sync_pending
        WHERE $condition AND COALESCE(queued_until,attempt_until) IS NOT NULL
      ''', values);
    }
    db.execute('DELETE FROM sync_pending WHERE $condition', values);
  }

  // Choices are independent on each installation. Only the intersection
  // enters the outbox. Retiring work never changes journal data or clocks.
  void reconcileCategories(String peer) {
    final row = _routeChoices(peer);
    final waiting = awaitingCategories(peer, row);
    final old = row?['active'] as int? ?? _allCategories;
    final active = _jobMask(peer, row);
    var seed = active & ~old;
    if (row == null ||
        active != old ||
        waiting && row['offered'] != _contextFor(peer)) {
      final disabled = _allCategories & ~active;
      if (waiting || disabled != 0) {
        seed |= _withdrawCategories(
          peer,
          waiting ? _allCategories : disabled,
          active,
        );
      }
      if (disabled != 0) {
        db.execute(
          '''
          DELETE FROM sync_jobs WHERE scope=?1 AND peer=?2 AND record_id IN
          (SELECT record_id FROM sync_items WHERE scope=?1 AND kind IN (${_categoryKinds(disabled)}))
        ''',
          [scope, peer],
        );
      }
      db.execute(
        '''
        INSERT INTO sync_category_routes(scope,peer,active,seed) VALUES(?,?,?,?)
        ON CONFLICT(scope,peer) DO UPDATE SET active=excluded.active,
        seed=(seed|excluded.seed) & excluded.active
      ''',
        [scope, peer, active, seed],
      );
    }
    final offered = row?['offered'] as String?;
    if (offered != null && offered != _contextFor(peer)) {
      _withdraw(
        peer,
        'sequence IN (SELECT sequence FROM sync_category_packets WHERE flag=0)',
        [],
      );
      db.execute(
        'UPDATE sync_category_routes SET offered=NULL WHERE scope=? AND peer=?',
        [scope, peer],
      );
    }
  }

  String? _contextFor(String peer) {
    final remote = owner._peerCategories?.call(peer);
    if (remote == null) return null;
    final local = owner.categoryToken;
    return local == 'v1' && remote == 'v1' ? null : '$local/$remote';
  }

  // C1 is inside the existing authenticated pair envelope. The trust roster
  // advertises only a random version, never the mask or the selected names.
  Future<bool> offerCategories(String peer, bool Function() active) async {
    final context = _contextFor(peer);
    if (context == null) return false;
    final row = _routeChoices(peer)!;
    if (row['offered'] == context) return false;
    final token = owner._peerCategories!(peer)!;
    final request = token != 'v1' && row['received'] != token;
    final choice = store._selection;
    final op = SyncChange.uuid();
    final frame =
        'C1/${choice.token}/${choice.mask.toRadixString(16)}/${request ? 1 : 0}';
    final sealed = await owner._seal(peer, op, utf8.encode(frame));
    if (!active() ||
        !owner._peers().contains(peer) ||
        context != _contextFor(peer)) {
      return false;
    }
    owner._commit(() {
      if (!_consented()) throw StateError('Sync disabled');
      owner._outbox.enqueue(
        deviceId: peer,
        operationId: op,
        ciphertext: sealed,
      );
      db.execute(
        'INSERT INTO sync_category_packets VALUES(last_insert_rowid(),0)',
      );
      db.execute(
        'UPDATE sync_category_routes SET offered=? WHERE scope=? AND peer=?',
        [context, scope, peer],
      );
    });
    return true;
  }

  void receiveCategories(String peer, Uint8List bytes) {
    if (bytes.length > 48) throw _badSnapshot;
    final match = _categoryFrame.firstMatch(ascii.decode(bytes));
    if (match == null) throw _badSnapshot;
    final token = match[1]!, mask = int.parse(match[2]!, radix: 16);
    if (token == 'v1' && mask != _allCategories ||
        mask.toRadixString(16) != match[2] ||
        SyncCategory._mask(SyncCategory._fromMask(mask)) != mask) {
      throw _badSnapshot;
    }
    final row = _routeChoices(peer);
    if (row?['received'] == token && row?['mask'] != mask) throw _badSnapshot;
    final current = owner._peerCategories?.call(peer);
    // A delayed response must not replace the current authenticated choice.
    // A new token in the next roster will trigger a fresh request.
    if (current != null &&
        current != 'v1' &&
        row?['received'] == current &&
        token != current) {
      return;
    }
    db.execute(
      '''
        INSERT INTO sync_category_routes(scope,peer,active,received,mask) VALUES(?,?,?,?,?)
        ON CONFLICT(scope,peer) DO UPDATE SET received=excluded.received,mask=excluded.mask
    ''',
      [scope, peer, _allCategories, token, mask],
    );
    if (match[3] == '1') {
      db.execute(
        'UPDATE sync_category_routes SET offered=NULL WHERE scope=? AND peer=?',
        [scope, peer],
      );
    }
    reconcileCategories(peer);
  }
}
