part of 'journal_store.dart';

// S1 is a pairwise, replace-only summary. It never enters journal records,
// conflict resolution, rule delivery, AI reports or a third device's outbox.
const _screenSchema = '''
  CREATE TABLE IF NOT EXISTS sync_screen_local(
    scope TEXT PRIMARY KEY REFERENCES sync_consent(scope) ON DELETE CASCADE,
    revision INTEGER NOT NULL, token TEXT, source TEXT, since_day INTEGER,
    days TEXT NOT NULL
  ) WITHOUT ROWID;
  CREATE TABLE IF NOT EXISTS sync_screen_routes(
    scope TEXT NOT NULL REFERENCES sync_consent(scope) ON DELETE CASCADE,
    peer TEXT NOT NULL, offered TEXT, revision INTEGER, token TEXT,
    source TEXT, days TEXT,
    PRIMARY KEY(scope,peer)
  ) WITHOUT ROWID;
  CREATE TABLE IF NOT EXISTS sync_screen_packets(
    sequence INTEGER PRIMARY KEY REFERENCES sync_pending(sequence) ON DELETE CASCADE
  );
''';

enum UsageSource {
  iPhone('iPhone', true),
  android('Android', true),
  mac('Mac', false),
  windows('Windows', false),
  linux('Linux', false);

  const UsageSource(this.label, this.phone);
  final String label;
  final bool phone;
  bool get manual => this == iPhone;
}

int _usageDate(DateTime d) => d.year * 10000 + d.month * 100 + d.day;

class UsageSummary {
  const UsageSummary(
    this.source,
    this.updated,
    this.days, {
    this.local = false,
  });

  final UsageSource source;
  final DateTime updated;
  final Map<int, int> days;
  final bool local;

  // Use the source's civil date, not a UTC instant that can drift a day.
  int? total(DateTime from, DateTime to) {
    final first = _usageDate(from), end = _usageDate(to);
    int? ms;
    for (final entry in days.entries) {
      if (entry.key >= first && entry.key < end) {
        ms = (ms ?? 0) + entry.value;
      }
    }
    return ms;
  }

  static UsageSummary _read(Row row, {bool local = false}) => UsageSummary(
    UsageSource.values.byName(row['source'] as String),
    DateTime.fromMicrosecondsSinceEpoch(row['revision'] as int),
    Map.unmodifiable(
      (jsonDecode(row['days'] as String) as Map<String, dynamic>).map(
        (key, value) => MapEntry(int.parse(key), value as int),
      ),
    ),
    local: local,
  );
}

// One year of civil days fits in one envelope, without splitting or merging
// individual apps. A day can be longer than 24 h when clocks move back.
const _screenDays = 366;
bool _validUsageDay(int day, int ms, UsageSource source) {
  if (day < 19000101 ||
      day > 99991231 ||
      ms < 0 ||
      ms > Duration(hours: source.manual ? 24 : 26).inMilliseconds) {
    return false;
  }
  final date = DateTime.utc(day ~/ 10000, day ~/ 100 % 100, day % 100);
  return _usageDate(date) == day;
}

extension ScreenTimeSync on JournalSync {
  Row? get _screenLocal => enabled
      ? _db.select('SELECT * FROM sync_screen_local WHERE scope=?', [
          _scope,
        ]).firstOrNull
      : null;
  String? get screenConsent => enabled
      ? (_db.select('SELECT token FROM sync_screen_local WHERE scope=?', [
              _scope,
            ]).firstOrNull?['token']
            as String?)
      : null;
  UsageSummary? get localScreenSummary {
    final row = _screenLocal;
    return row == null || row['token'] == null
        ? null
        : UsageSummary._read(row, local: true);
  }

  bool get sharingScreenTime => screenConsent != null;
  int? get screenStartDay => _screenLocal?['since_day'] as int?;
  bool get hasScreenTimePeers => enabled && _peers().any(_supportsScreen);
  bool _supportsScreen(String peer) => _screenTimeSupport?.call(peer) == true;

  List<UsageSummary> get screenSummaries {
    final local = _screenLocal;
    if (local == null || local['token'] == null) return const [];
    final peers = _peers().toSet();
    return [
      UsageSummary._read(local, local: true),
      for (final row in _db.select(
        'SELECT * FROM sync_screen_routes WHERE scope=? AND source IS NOT NULL ORDER BY source,peer',
        [_scope],
      ))
        if (peers.contains(row['peer'])) UsageSummary._read(row),
    ];
  }

  void setScreenSharing(bool share, UsageSource source, DateTime today) {
    if (!enabled) throw StateError('Sync disabled');
    if (sharingScreenTime == share) return;
    _commit(() {
      final rev = _nextScreenRevision(_screenLocal);
      _db.execute(
        'INSERT OR REPLACE INTO sync_screen_local VALUES(?,?,?,?,?,?)',
        [
          _scope,
          rev,
          share ? SyncChange.uuid() : null,
          share ? source.name : null,
          share ? _usageDate(today) : null,
          '{}',
        ],
      );
      _db.execute(
        'UPDATE sync_screen_routes SET source=NULL,days=NULL WHERE scope=?',
        [_scope],
      );
      for (final row in _db.select(
        'SELECT peer FROM sync_screen_routes WHERE scope=?',
        [_scope],
      )) {
        _exchange.withdrawScreen(row['peer'] as String);
      }
    });
    _revision.value++;
  }

  int _nextScreenRevision(Row? previous) {
    final old = previous?['revision'] as int? ?? 0;
    final now = DateTime.now().microsecondsSinceEpoch;
    return now > old ? now : old + 1;
  }

  void setPhoneTime(DateTime day, int? minutes, {required DateTime today}) {
    if (_usageDate(day) > _usageDate(today) ||
        minutes != null && (minutes < 0 || minutes > 1440)) {
      throw ArgumentError('Invalid day or duration');
    }
    _updateScreen(UsageSource.iPhone, {
      _usageDate(day): minutes == null
          ? null
          : Duration(minutes: minutes).inMilliseconds,
    });
  }

  void updateTrackedTime(
    UsageSource source,
    Map<int, int> days, {
    required String consent,
  }) {
    if (source.manual || screenConsent != consent) return;
    final since = screenStartDay!;
    _updateScreen(source, {
      for (final e in days.entries)
        if (e.key >= since) e.key: e.value,
    });
  }

  void clearTrackedTime(String consent) {
    final data = _screenLocal;
    if (data == null ||
        data['token'] != consent ||
        data['source'] != UsageSource.android.name) {
      return;
    }
    _updateScreen(UsageSource.android, {
      for (final day in UsageSummary._read(data).days.keys) day: null,
    });
  }

  void _updateScreen(UsageSource source, Map<int, int?> changes) {
    final row = _screenLocal;
    if (row == null || row['source'] != source.name || row['token'] == null) {
      return;
    }
    final days = SplayTreeMap<int, int>.of(UsageSummary._read(row).days);
    for (final e in changes.entries) {
      if (e.value == null) {
        days.remove(e.key);
      } else if (_validUsageDay(e.key, e.value!, source)) {
        days[e.key] = e.value!;
      } else {
        throw ArgumentError('Invalid usage summary');
      }
    }
    while (days.length > _screenDays) {
      days.remove(days.firstKey());
    }
    final data = jsonEncode({
      for (final e in days.entries) e.key.toString(): e.value,
    });
    if (data == row['days']) return;
    _commit(() {
      _db.execute(
        'UPDATE sync_screen_local SET revision=?,days=? WHERE scope=? AND token=?',
        [_nextScreenRevision(row), data, _scope, row['token']],
      );
    });
    _revision.value++;
  }
}

extension _ScreenExchange on _ExchangeData {
  Row? _screenRoute(String peer) => db.select(
    'SELECT * FROM sync_screen_routes WHERE scope=? AND peer=?',
    [scope, peer],
  ).firstOrNull;

  void resetScreenOffer(String peer) => db.execute(
    'UPDATE sync_screen_routes SET offered=NULL WHERE scope=? AND peer=? AND offered IS NOT NULL',
    [scope, peer],
  );

  void withdrawScreen(String peer) => _withdraw(
    peer,
    'sequence IN (SELECT sequence FROM sync_screen_packets)',
    [],
  );

  void pauseUnsupportedScreen(String peer) {
    if (owner._supportsScreen(peer) || _screenRoute(peer)?['offered'] == null) {
      return;
    }
    withdrawScreen(peer);
    resetScreenOffer(peer);
  }

  // A new recipient consent requires a fresh snapshot, even when the totals
  // are unchanged. Before both opted in only an opaque invitation is sent.
  String? _offerKey(String peer, Row? local, Row? route) {
    if (local == null || !owner._supportsScreen(peer)) return null;
    final off = local['token'] == null;
    if (off && route == null) return null;
    // A waiting peer needs one invitation, not activity-dependent updates.
    if (!off && route?['token'] == null) return 'invite/${local['token']}';
    return "${local['revision']}/${off ? '-' : route?['token'] ?? '-'}";
  }

  Future<bool> offerScreen(String peer, bool Function() active) async {
    if (!owner._supportsScreen(peer) || !owner._peers().contains(peer)) {
      return false;
    }
    final local = owner._screenLocal;
    final route = _screenRoute(peer);
    final key = _offerKey(peer, local, route);
    if (key == null || key == route?['offered']) return false;
    final target = local!['token'] == null ? null : route?['token'];
    final frame = jsonEncode([
      local['revision'],
      local['token'],
      target,
      if (target != null) ...[
        local['source'],
        jsonDecode(local['days'] as String),
      ],
    ]);
    final op = SyncChange.uuid();
    final sealed = await owner._seal(peer, op, utf8.encode('S1/$frame'));
    if (!active() ||
        !owner._peers().contains(peer) ||
        _offerKey(peer, owner._screenLocal, _screenRoute(peer)) != key) {
      return false;
    }
    owner._commit(() {
      if (!_consented()) throw StateError('Sync disabled');
      withdrawScreen(peer);
      owner._outbox.enqueue(
        deviceId: peer,
        operationId: op,
        ciphertext: sealed,
      );
      db.execute('INSERT INTO sync_screen_packets VALUES(last_insert_rowid())');
      db.execute(
        '''INSERT INTO sync_screen_routes(scope,peer,offered) VALUES(?,?,?)
        ON CONFLICT(scope,peer) DO UPDATE SET offered=excluded.offered''',
        [scope, peer, key],
      );
    });
    return true;
  }

  bool receiveScreen(String peer, Uint8List bytes) {
    // Trust advertisements can expire before a queued revocation arrives.
    // JournalSync.receive already authenticated this peer.
    if (bytes.length > 12000) throw _badSnapshot;
    final raw = utf8.decode(bytes);
    if (!raw.startsWith('S1/')) throw _badSnapshot;
    final packet = jsonDecode(raw.substring(3));
    if (packet is! List ||
        (packet.length != 3 && packet.length != 5) ||
        raw != 'S1/${jsonEncode(packet)}') {
      throw _badSnapshot;
    }
    final rev = packet[0], token = packet[1], target = packet[2];
    if (rev is! int ||
        rev < 1 ||
        rev > 9007199254740991 ||
        token != null && (token is! String || !isJournalId(token)) ||
        target != null &&
            (target is! String || !isJournalId(target) || token == null) ||
        (target == null) != (packet.length == 3)) {
      throw _badSnapshot;
    }
    final route = _screenRoute(peer);
    final old = route?['revision'] as int? ?? 0;
    if (rev < old) return false;
    if (rev == old && route?['token'] != token) throw _badSnapshot;
    final allowed = target != null && target == owner.screenConsent;
    if (rev == old && (!allowed || route?['source'] != null)) return false;
    String? days, source;
    if (allowed) {
      final kind = UsageSource.values.byName(packet[3] as String);
      final data = packet[4] as Map<String, dynamic>;
      if (data.length > _screenDays) throw _badSnapshot;
      for (final e in data.entries) {
        final day = int.tryParse(e.key);
        if (day == null ||
            day.toString() != e.key ||
            !_validUsageDay(day, e.value as int, kind)) {
          throw _badSnapshot;
        }
      }
      days = jsonEncode(data);
      source = kind.name;
    }
    if (route?['token'] != token) {
      withdrawScreen(peer);
      // Even a pending opt-out may have been withdrawn with the old route.
      // Offer it again so a delayed snapshot cannot outlive the revocation.
      resetScreenOffer(peer);
    }
    db.execute(
      '''INSERT INTO sync_screen_routes(scope,peer,revision,token,source,days)
      VALUES(?,?,?,?,?,?) ON CONFLICT(scope,peer) DO UPDATE SET
      revision=excluded.revision,token=excluded.token,source=excluded.source,days=excluded.days''',
      [scope, peer, rev, token, source, days],
    );
    return true;
  }
}
