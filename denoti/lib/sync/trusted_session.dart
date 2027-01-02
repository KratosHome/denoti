import 'dart:convert';
import 'dart:typed_data';

import 'auth_client.dart';
import 'relay_client.dart';
import 'sync_api.dart' show SyncHandshake;
import 'trust_client.dart';

export 'trust_client.dart' show VaultFailure;

typedef _HealthFormat = ({int until, bool sessions});

/// A local sealing capability contains no access token or refresh token.
typedef _QueueTrust = ({
  String profileId,
  String deviceId,
  DeviceKeys keys,
  Map<String, TrustDevice> approved,
  Map<String, String> categories,
  Map<String, _HealthFormat> health,
});

typedef _Saved = ({
  Map<String, dynamic> data,
  DeviceKeys? keys,
  Map<String, String> pins,
  _QueueTrust? queue,
});

/// A peer must be active in this profile and match a locally persisted key.
/// New account clients pin on first discovery. Previously pinned pairs survive
/// upgrades, including a relay restart before both devices are online again.
class TrustedSession {
  TrustedSession({
    required this.api,
    required this.origin,
    this.vault = const DeviceVault(),
  });

  final TrustClient api;
  final Uri origin;
  final DeviceVault vault;
  AuthResult? _grant;
  DateTime? _deliveryRenewalAt;
  String? _refresh;
  DeviceKeys? _keys;
  Map<String, String> _pins = {};
  List<TrustDevice> _devices = [];
  _QueueTrust? _queue;
  bool _allowLocalRestore = true;
  Future<AuthResult?>? _restoring;
  Future<void>? _enrolling;
  Future<void>? _listing;
  Future<void> _vaultWrites = Future<void>.value();
  bool _needsSave = false;
  bool _needsUnlock = false;
  bool get needsUnlock => _needsUnlock;
  int _generation = 0;
  int _revocationRevision = 0;
  bool _attachmentsEnabled = false;
  int _attachmentRevision = 0;
  int? _listedAttachmentRevision;
  String _categories = 'v1';

  AuthResult get _active => _grant ?? (throw AuthFailure.unauthorized);
  String get _token => _active.token!;
  bool get hasProfile => _queue != null || _grant != null;
  bool usesToken(String token) => _grant?.token == token;
  String get profileId => _queue?.profileId ?? _active.profileId!;
  String get deviceId => _queue?.deviceId ?? _active.deviceId!;
  _QueueTrust? get _readyQueue => _needsSave ? null : _queue;
  List<String> get verifiedPeerIds =>
      List.unmodifiable(_readyQueue?.approved.keys ?? const <String>[]);
  bool supportsAppRules(String peer) =>
      _readyQueue?.approved[peer]?.appRules == true;

  _HealthFormat? _rememberedHealth(String peer) {
    final format = _readyQueue?.health[peer];
    return format != null &&
            format.until > DateTime.now().millisecondsSinceEpoch
        ? format
        : null;
  }

  bool supportsAreaEntries(String peer) =>
      _readyQueue?.approved[peer]?.areaEntries == true ||
      _rememberedHealth(peer) != null;
  bool supportsGoals(String peer) =>
      supportsAreaEntries(peer) && _readyQueue?.approved[peer]?.goals == true;
  bool supportsReminders(String peer) =>
      supportsGoals(peer) && _readyQueue?.approved[peer]?.reminders == true;
  bool supportsAlarms(String peer) =>
      supportsReminders(peer) && _readyQueue?.approved[peer]?.alarms == true;
  bool supportsCounter(String peer) =>
      supportsReminders(peer) && _readyQueue?.approved[peer]?.counter == true;
  bool supportsRelationships(String peer) =>
      supportsCounter(peer) &&
      _readyQueue?.approved[peer]?.relationships == true;
  bool supportsNoteFolders(String peer) =>
      _readyQueue?.approved[peer]?.noteFolders == true;
  bool supportsNoteSort(String peer) =>
      supportsNoteFolders(peer) &&
      _readyQueue?.approved[peer]?.noteSort == true;
  bool supportsNoteFolderColors(String peer) =>
      supportsNoteFolders(peer) &&
      _readyQueue?.approved[peer]?.noteFolderColors == true;
  bool supportsPreferences(String peer) =>
      _readyQueue?.approved[peer]?.preferences == true;
  bool supportsHolidayPreferences(String peer) =>
      supportsPreferences(peer) &&
      _readyQueue?.approved[peer]?.holidayPreferences == true;
  bool supportsStatsPreferences(String peer) =>
      supportsPreferences(peer) &&
      _readyQueue?.approved[peer]?.statsPreferences == true;
  bool supportsScreenTime(String peer) =>
      _readyQueue?.approved[peer]?.screenTime == true;
  bool supportsHealthDays(String peer) =>
      (supportsAreaEntries(peer) &&
          _readyQueue?.approved[peer]?.healthDays == true) ||
      _rememberedHealth(peer) != null;
  bool supportsWorkoutSessions(String peer) =>
      (supportsHealthDays(peer) &&
          _readyQueue?.approved[peer]?.workoutSessions == true) ||
      _rememberedHealth(peer)?.sessions == true;
  String? categoriesFor(String peer) => _readyQueue?.categories[peer];

  void setCategories(String token) {
    if (!TrustDevice.validCategoryToken(token)) throw AuthFailure.invalid;
    _categories = token;
  }

  // Consent comes from this journal, never from the saved device roster.
  // An older GET must not re-enable a peer after a quick off/on transition.
  void setAttachmentsEnabled(bool value) {
    if (_attachmentsEnabled == value) return;
    _attachmentsEnabled = value;
    _attachmentRevision++;
  }

  bool get awaitingAttachmentRoster =>
      _attachmentsEnabled && _listedAttachmentRevision != _attachmentRevision;

  bool supportsAttachments(String peer) =>
      _attachmentsEnabled &&
      !awaitingAttachmentRoster &&
      _readyQueue?.approved[peer]?.attachments == true;

  TrustDevice? get current =>
      _devices.where((d) => d.id == deviceId).firstOrNull;
  bool get enrolled => _keys != null;
  // A persisted refresh grant distinguishes an existing device (possibly
  // switched off by its owner) from a new login still awaiting approval.
  bool get awaitingApproval => _grant != null && _refresh == null;
  bool get trusted => current?.trusted == true && _refresh != null;
  bool get canLink =>
      _grant != null && (trusted || !_devices.any((d) => d.trusted));
  List<TrustDevice> get peers =>
      _devices.where((d) => d.id != deviceId).toList(growable: false);
  bool verified(TrustDevice peer) =>
      !_needsSave &&
      _pins[peer.id] == peer.publicKey &&
      _devices.any((d) => d.id == peer.id && d.publicKey == peer.publicKey);

  void begin(AuthResult grant) {
    if ((_queue?.profileId ?? _grant?.profileId) != grant.profileId ||
        (_queue?.deviceId ?? _grant?.deviceId) != grant.deviceId) {
      setAttachmentsEnabled(false);
      _categories = 'v1';
    }
    _listedAttachmentRevision = null;
    _generation++;
    _queue = null;
    _allowLocalRestore = false;
    _needsSave = false;
    _grant = grant;
    _deliveryRenewalAt = grant.expiresAt?.subtract(const Duration(minutes: 1));
    _refresh = null;
    _keys = null;
    _enrolling = null;
    _listing = null;
    _pins = {};
    _devices = [];
  }

  /// Persist the original server expiry before starting device registration.
  Future<void> rememberLogin(AuthResult grant) async {
    begin(grant);
    final generation = _generation;
    final previous = await _readVault();
    if (generation != _generation || enrolled) return;
    // A new provider login must never evict a pending or trusted device key.
    if (previous?.keys != null) throw VaultFailure.inaccessible;
    await _secure(
      () => _writeVault(
        jsonEncode({
          'v': 2,
          'kind': 'session',
          'origin': origin.origin,
          'profileId': grant.profileId!,
          'deviceId': grant.deviceId!,
          'token': grant.token!,
          'sessionId': grant.sessionId!,
          'expiresAt': grant.expiresAt!.toUtc().toIso8601String(),
        }),
      ),
    );
  }

  Future<T> _secure<T>(Future<T> Function() operation) async {
    try {
      return await operation();
    } on VaultFailure catch (error) {
      if (error == VaultFailure.interactionRequired) _needsUnlock = true;
      rethrow;
    } on Object {
      throw VaultFailure.inaccessible;
    }
  }

  // A late credential write must never restore a revoked login after clear.
  // The initiating caller handles failures. They must not block later edits.
  Future<void> _writeVault(String? value) {
    final edit = _vaultWrites.then(
      (_) => value == null ? vault.clear() : vault.write(value),
    );
    _vaultWrites = edit.catchError((Object _) {});
    return edit;
  }

  Future<void> _persist() async {
    if (_keys == null) return;
    if (_needsUnlock) throw VaultFailure.interactionRequired;
    await _secure(
      () => _writeVault(
        jsonEncode({
          'v': 1,
          'origin': origin.origin,
          'profileId': _active.profileId,
          'deviceId': deviceId,
          'seed': _keys!.seed,
          'pins': _pins,
          // A code may have been compared before the other side was approved.
          // Do not infer server approval from the pin alone, even in old vaults.
          'approved': [
            for (final peer in _queue?.approved.values ?? const <TrustDevice>[])
              {
                'id': peer.id,
                'publicKey': peer.publicKey,
                'platform': peer.platform,
                if (peer.appRules) 'appRules': true,
                if (peer.areaEntries) 'areaEntries': true,
                if (peer.goals) 'goals': true,
                if (peer.reminders) 'reminders': true,
                if (peer.alarms) 'alarms': true,
                if (peer.counter) 'counter': true,
                if (peer.relationships) 'relationships': true,
                if (peer.preferences) 'preferences': true,
                if (peer.holidayPreferences) 'holidayPreferences': true,
                if (peer.statsPreferences) 'statsPreferences': true,
                if (peer.screenTime) 'screenTime': true,
                if (peer.healthDays) 'healthDays': true,
                if (peer.workoutSessions) 'workoutSessions': true,
                if (_queue?.health[peer.id] case final format?)
                  'healthFormat': [format.until, format.sessions],
                if (peer.noteFolders) 'noteFolders': true,
                if (peer.noteSort) 'noteSort': true,
                if (peer.noteFolderColors) 'noteFolderColors': true,
                'categories': ?_queue?.categories[peer.id],
              },
          ],
          if (_refresh != null)
            'refreshToken': _refresh
          else ...{
            // A pending enrollment has a short-lived access token only.
            'token': _token,
            'sessionId': _active.sessionId,
            'expiry': _active.expiresAt!.toIso8601String(),
          },
        }),
      ),
    );
  }

  Future<_Saved?> _readVault({bool interactive = false}) async {
    await _vaultWrites;
    if (_needsUnlock && !interactive) throw VaultFailure.interactionRequired;
    // Bound the read itself. A late native reply must never rotate a grant.
    final encoded = await _secure(
      () => (interactive ? vault.readInteractive() : vault.read()).timeout(
        Duration(seconds: interactive ? 45 : 6),
      ),
    );
    if (encoded == null) return null;
    return _secure(() async {
      final data = jsonDecode(encoded) as Map<String, dynamic>;
      if (data['origin'] != origin.origin) {
        throw const FormatException();
      }
      if (data['v'] == 2 && data['kind'] == 'session') {
        return (
          data: data
            ..remove('v')
            ..remove('kind')
            ..remove('origin'),
          keys: null,
          pins: <String, String>{},
          queue: null,
        );
      }
      if (data['v'] != 1) throw const FormatException();
      final keys = await DeviceKeys.restore(data['seed'] as String);
      // An older v1 record may be written back after a failed renewal.
      data.remove('backup');
      final pins = Map<String, String>.from(data['pins'] as Map);
      if (data['profileId'] is! String || data['deviceId'] is! String) {
        throw const FormatException();
      }
      final approved = <String, TrustDevice>{};
      final categories = <String, String>{};
      final health = <String, _HealthFormat>{};
      if (data['refreshToken'] is String) {
        for (final entry in (data['approved'] as List?) ?? const []) {
          final id = entry['id'] as String;
          final key = entry['publicKey'] as String;
          if (id == data['deviceId'] ||
              key == keys.publicKey ||
              pins[id] != key ||
              approved.containsKey(id)) {
            throw const FormatException();
          }
          if (entry.containsKey('categories')) {
            final token = entry['categories'];
            if (!TrustDevice.validCategoryToken(token)) {
              throw const FormatException();
            }
            categories[id] = token as String;
          }
          if (entry['healthFormat'] case [int until, bool sessions]) {
            if (_validHealthCache(until)) {
              health[id] = (until: until, sessions: sessions);
            }
          }
          approved[id] = TrustDevice(
            id: id,
            publicKey: key,
            platform: entry['platform'] as String,
            trusted: true,
            appRules: entry['appRules'] as bool? ?? false,
            areaEntries: entry['areaEntries'] as bool? ?? false,
            goals: entry['goals'] as bool? ?? false,
            reminders: entry['reminders'] as bool? ?? false,
            alarms: entry['alarms'] as bool? ?? false,
            counter: entry['counter'] as bool? ?? false,
            relationships: entry['relationships'] as bool? ?? false,
            preferences: entry['preferences'] as bool? ?? false,
            holidayPreferences: entry['holidayPreferences'] as bool? ?? false,
            statsPreferences: entry['statsPreferences'] as bool? ?? false,
            screenTime: entry['screenTime'] as bool? ?? false,
            healthDays: entry['healthDays'] as bool? ?? false,
            workoutSessions: entry['workoutSessions'] as bool? ?? false,
            noteFolders: entry['noteFolders'] as bool? ?? false,
            noteSort: entry['noteSort'] as bool? ?? false,
            noteFolderColors: entry['noteFolderColors'] as bool? ?? false,
          );
        }
      }
      final _QueueTrust? queue = approved.isEmpty
          ? null
          : (
              profileId: data['profileId'] as String,
              deviceId: data['deviceId'] as String,
              keys: keys,
              approved: approved,
              categories: categories,
              health: health,
            );
      return (data: data, keys: keys, pins: pins, queue: queue);
    });
  }

  // A cancelled prompt can be retried after the vault has changed. Validate
  // its owner before rotating a credential or committing a pending write.
  void _acceptVault(_Saved? saved) {
    if (saved != null && hasProfile) {
      final keys = _queue?.keys ?? _keys;
      if (saved.data['profileId'] != profileId ||
          saved.data['deviceId'] != deviceId ||
          (keys != null && saved.keys?.publicKey != keys.publicKey)) {
        _needsUnlock = true;
        throw AuthFailure.conflict;
      }
    }
    _needsUnlock = false;
  }

  /// Offline restart: restore encryption only. No relay, approval or management
  /// request is possible until normal authentication and a fresh device list.
  Future<bool> restoreForQueue() async {
    if (!_allowLocalRestore || _queue != null) return _readyQueue != null;
    final generation = _generation;
    final saved = await _readVault();
    if (generation == _generation && _allowLocalRestore) {
      _queue ??= saved?.queue;
    }
    return _readyQueue != null;
  }

  /// Coalesce simultaneous page opens. Reusing a refresh token is a replay.
  Future<AuthResult?> restore({bool interactive = false}) =>
      _restoring ??= _restore(interactive)
          .whenComplete(() => _restoring = null);

  Future<AuthResult?> _restore(bool interactive) async {
    final generation = _generation;
    final revocations = _revocationRevision;
    if (_needsSave) {
      // Never submit the old refresh token after a successful rotation.
      if (interactive) {
        await unlockCurrent();
        interactive = false;
      } else {
        await _persist();
      }
      if (generation != _generation) return null;
      _needsSave = false;
      if (_active.expiresAt!.isAfter(DateTime.now())) return _active;
    }
    final saved = await _readVault(interactive: interactive);
    if (generation != _generation) return null;
    _acceptVault(saved);
    if (saved == null) return null;
    final data = saved.data;
    final refresh = data['refreshToken'];
    late final AuthResult grant;
    String? fresh;
    if (saved.keys == null) {
      grant = await _secure(() async => AuthClient.parseSession(data));
    } else if (refresh is String) {
      try {
        final next = await api.rotate(refresh);
        if (generation != _generation) return null;
        if (next.grant.profileId != data['profileId'] ||
            next.grant.deviceId != data['deviceId']) {
          throw AuthFailure.unauthorized;
        }
        grant = next.grant;
        fresh = next.refreshToken;
      } on AuthFailure catch (failure) {
        if (generation != _generation) rethrow;
        if (failure == AuthFailure.unavailable) {
          // An explicit unlock can succeed while the network is still down.
          if (_allowLocalRestore) _queue ??= saved.queue;
        } else {
          _allowLocalRestore = false;
          _queue = null;
          _devices = [];
          if (saved.queue != null) {
            // A refused renewal also invalidates the next offline start.
            data.remove('approved');
            await _secure(() => _writeVault(jsonEncode(data)));
          }
        }
        rethrow;
      }
    } else {
      grant = await _secure(
        () async => AuthResult(
          profileId: data['profileId'] as String,
          deviceId: data['deviceId'] as String,
          token: data['token'] as String,
          sessionId: data['sessionId'] as String,
          expiresAt: DateTime.parse(data['expiry'] as String),
        ),
      );
    }
    if (generation != _generation) return null;
    if (!grant.expiresAt!.isAfter(DateTime.now())) {
      throw AuthFailure.unauthorized;
    }
    // A revoke can complete after this rotation read the vault. Preserve
    // the newer approvals while committing the new credential.
    final revoked = revocations != _revocationRevision;
    final pins = revoked ? _pins : saved.pins;
    final queue = revoked ? _queue : saved.queue;
    begin(grant);
    _keys = saved.keys;
    _pins = pins;
    _queue = queue;
    _refresh = fresh;
    if (fresh != null) {
      // An existing grant inside the safety window is renewed immediately.
      // If the server itself issues a short grant, avoid rotating on each ready.
      final now = DateTime.now();
      if (!_deliveryRenewalAt!.isAfter(now)) {
        _deliveryRenewalAt = now.add(grant.expiresAt!.difference(now) ~/ 2);
      }
      _needsSave = true;
      await _persist();
      if (!identical(_grant, grant)) return null;
      _needsSave = false;
    }
    return grant;
  }

  /// The current grant may already have rotated before its write was blocked.
  Future<AuthResult> unlockCurrent() async {
    final grant = _active;
    final saved = await _readVault(interactive: true);
    if (!identical(grant, _grant)) throw AuthFailure.conflict;
    _acceptVault(saved);
    if (_needsSave) {
      await _persist();
      if (!identical(grant, _grant)) throw AuthFailure.conflict;
      _needsSave = false;
    }
    return grant;
  }

  /// A refresh grant means we already have a registered device. An older
  /// pending installation keeps its original ID and key during the upgrade.
  Future<void> registerForAccount() => _register(account: true);

  Future<void> enroll() => _register(account: false);

  Future<void> _register({required bool account}) {
    final generation = _generation;
    return _enrolling ??= _enroll(account).whenComplete(() {
      if (generation == _generation) _enrolling = null;
    });
  }

  Future<void> _enroll(bool account) async {
    final grant = _active;
    final previous = _keys;
    if (account && previous != null) {
      await refreshDevices();
      if (!identical(_grant, grant)) throw AuthFailure.unauthorized;
      if (trusted) return;
    }
    if (previous == null) {
      // A failed provider login must not replace a different device's key.
      final saved = await _readVault();
      if (saved != null &&
          (saved.keys != null || saved.data['sessionId'] != grant.sessionId)) {
        throw VaultFailure.inaccessible;
      }
      final keys = await DeviceKeys.generate();
      if (!identical(_grant, grant)) throw AuthFailure.unauthorized;
      _keys = keys;
    }
    // Fail before publishing the key if this device cannot keep it securely.
    try {
      await _persist();
    } on VaultFailure {
      if (identical(_grant, grant)) _keys = previous;
      rethrow;
    }
    if (!identical(_grant, grant)) throw AuthFailure.unauthorized;
    if (account) {
      await api.enrollAccount(_token, _keys!.publicKey);
    } else {
      await api.enroll(_token, _keys!.publicKey);
    }
    if (!identical(_grant, grant)) throw AuthFailure.unauthorized;
    await refreshDevices();
    if (account && (!trusted || current?.accountSync != true)) {
      throw AuthFailure.conflict;
    }
  }

  // The account screen and background delivery can request the same roster.
  // Only one request may issue the initial refresh credential.
  Future<void> refreshDevices() {
    final generation = _generation;
    return _listing ??= _refreshForCurrentConsent().whenComplete(() {
      if (generation == _generation) _listing = null;
    });
  }

  // An account-screen GET may have captured a snapshot before the event.
  // Only a GET started after the hint can close that window.
  Future<void> refreshAfterEvent(bool Function() active) async {
    final pending = _listing;
    if (pending != null) await pending;
    if (active()) await refreshDevices();
  }

  Future<void> _refreshForCurrentConsent() async {
    final generation = _generation;
    while (true) {
      final revision = _attachmentRevision;
      final categories = _categories;
      final revoked = _revocationRevision;
      await _refreshDevices(revoked);
      if (generation != _generation) throw AuthFailure.unauthorized;
      if (revoked != _revocationRevision) {
        // revoke() already removed the recipient. Don't start another GET
        // from an obsolete request after the channel may have paused.
        if (!trusted || _needsSave) throw AuthFailure.conflict;
      } else {
        _listedAttachmentRevision = revision;
      }
      if (revision == _attachmentRevision && categories == _categories) return;
    }
  }

  Future<void> _refreshDevices(int revoked) async {
    final grant = _active;
    late final List<TrustDevice> devices;
    try {
      devices = await api.devices(
        _token,
        attachments: _attachmentsEnabled,
        categories: _categories,
      );
    } on AuthFailure catch (error) {
      if (identical(_grant, grant) && error != AuthFailure.unavailable) {
        _devices = [];
        if (_queue != null) {
          _queue = null;
          await _persist();
        }
      }
      rethrow;
    }
    if (!identical(_grant, grant)) throw AuthFailure.unauthorized;
    final here = devices.where((d) => d.id == deviceId).firstOrNull;
    final changed = here != null && here.publicKey != _keys?.publicKey;
    if (changed || (_refresh != null && here?.trusted != true)) {
      _devices = [];
      if (_queue != null) {
        _queue = null;
        _pins.clear();
        await _persist();
      }
      throw changed ? AuthFailure.conflict : AuthFailure.unauthorized;
    }
    // Even a superseded response can invalidate our own credentials, but
    // it can never restore a revoked peer or its offline approval.
    if (revoked != _revocationRevision) return;
    _devices = [];
    if (here?.trusted == true && _refresh == null) {
      final refresh = await api.issueRefresh(_token);
      if (!identical(_grant, grant)) throw AuthFailure.unauthorized;
      _refresh = refresh;
      _needsSave = true;
    }
    final oldPins = _pins;
    final nextPins = <String, String>{};
    var keyConflict = false;
    for (final peer in devices) {
      if (peer.id == deviceId) continue;
      final pinned = oldPins[peer.id];
      if (pinned != null && pinned != peer.publicKey) {
        // Never accept a replacement key on a later automatic refresh.
        nextPins[peer.id] = pinned;
        keyConflict = true;
        continue;
      }
      if (pinned != null &&
          (peer.trusted || _queue?.approved.containsKey(peer.id) != true)) {
        nextPins[peer.id] = pinned;
      } else if (here?.trusted == true &&
          here?.accountSync == true &&
          peer.trusted &&
          peer.accountSync) {
        nextPins[peer.id] = peer.publicKey;
      }
    }
    _pins = nextPins;
    final approvalsChanged = _updateQueue(devices);
    if (_needsSave || oldPins.length != _pins.length || approvalsChanged) {
      _needsSave = true;
      await _persist();
      if (!identical(_grant, grant)) throw AuthFailure.unauthorized;
      if (revoked != _revocationRevision) return;
      _needsSave = false;
    }
    _devices = List.unmodifiable(devices);
    if (keyConflict) throw AuthFailure.conflict;
  }

  static bool _validHealthCache(int until) {
    final now = DateTime.now().millisecondsSinceEpoch;
    return TrustDevice.validHealthDeadline(until) &&
        until > now &&
        until <= now + const Duration(days: 30).inMilliseconds;
  }

  bool _updateQueue(List<TrustDevice> devices, {bool localRemoval = false}) {
    final approved = <String, TrustDevice>{
      if (_refresh != null)
        for (final d in devices)
          if (d.id != deviceId && d.trusted && _pins[d.id] == d.publicKey)
            d.id: d,
    };
    final previous = _queue?.approved ?? const <String, TrustDevice>{};
    final categories = <String, String>{};
    final health = <String, _HealthFormat>{};
    for (final peer in approved.values) {
      final sameKey = previous[peer.id]?.publicKey == peer.publicKey;
      // A server restart can erase discovery while the peer is offline.
      // Never infer support from trust alone or extend the original expiry.
      final until = peer.healthSupportUntil;
      if (until != null &&
          peer.areaEntries &&
          peer.healthDays &&
          _validHealthCache(until)) {
        health[peer.id] = (until: until, sessions: peer.workoutSessions);
      } else if (sameKey && (until == 0 || localRemoval)) {
        final saved = _queue?.health[peer.id];
        if (saved != null && _validHealthCache(saved.until)) {
          health[peer.id] = saved;
        }
      }
      // An expired discovery entry cannot undo a custom choice. Retain it
      // only for the same pinned key until an explicit token replaces it.
      final saved = sameKey ? _queue?.categories[peer.id] : null;
      final token = peer.categories ?? (saved == 'v1' ? null : saved);
      if (token != null) categories[peer.id] = token;
    }
    final sameApproval =
        previous.length == approved.length &&
        approved.values.every(
          (d) =>
              previous[d.id]?.publicKey == d.publicKey &&
              previous[d.id]?.appRules == d.appRules &&
              previous[d.id]?.areaEntries == d.areaEntries &&
              previous[d.id]?.goals == d.goals &&
              previous[d.id]?.reminders == d.reminders &&
              previous[d.id]?.alarms == d.alarms &&
              previous[d.id]?.counter == d.counter &&
              previous[d.id]?.relationships == d.relationships &&
              previous[d.id]?.preferences == d.preferences &&
              previous[d.id]?.holidayPreferences == d.holidayPreferences &&
              previous[d.id]?.statsPreferences == d.statsPreferences &&
              previous[d.id]?.screenTime == d.screenTime &&
              previous[d.id]?.healthDays == d.healthDays &&
              previous[d.id]?.workoutSessions == d.workoutSessions &&
              _queue?.health[d.id] == health[d.id] &&
              previous[d.id]?.noteFolders == d.noteFolders &&
              previous[d.id]?.noteSort == d.noteSort &&
              previous[d.id]?.noteFolderColors == d.noteFolderColors &&
              _queue?.categories[d.id] == categories[d.id],
        );
    if (sameApproval &&
        approved.values.every(
          (d) => previous[d.id]?.attachments == d.attachments,
        )) {
      return false;
    }
    _queue = approved.isEmpty
        ? null
        : (
            profileId: _active.profileId!,
            deviceId: _active.deviceId!,
            keys: _keys!,
            approved: approved,
            categories: categories,
            health: health,
          );
    // A consent change invalidates old routes, but is never written to disk.
    return !sameApproval;
  }

  void _checkPeer(TrustDevice peer) {
    if (_keys == null ||
        current == null ||
        (!trusted && !peer.trusted) ||
        !peers.any(
          (d) =>
              d.id == peer.id &&
              d.publicKey == peer.publicKey &&
              d.trusted == peer.trusted,
        )) {
      throw AuthFailure.conflict;
    }
  }

  Future<String> comparison(TrustDevice peer) async {
    _checkPeer(peer);
    final result = await _keys!.pair(_active.profileId!, deviceId, peer);
    result.pairKey.fillRange(0, result.pairKey.length, 0);
    return result.code;
  }

  /// Called only after a human comparison. An approval always binds the
  /// displayed key, even if the list changed during the confirmation dialog.
  Future<void> confirm(TrustDevice peer, String displayedCode) async {
    final grant = _active;
    await refreshDevices();
    final live = peers
        .where((p) => p.id == peer.id && p.publicKey == peer.publicKey)
        .firstOrNull;
    if (live == null ||
        await comparison(live) != displayedCode ||
        !identical(_grant, grant)) {
      throw AuthFailure.conflict;
    }
    _checkPeer(live);
    final previous = _pins;
    _pins = {...previous, live.id: live.publicKey};
    try {
      await _persist();
    } on VaultFailure {
      if (identical(_grant, grant)) _pins = previous;
      rethrow;
    }
    if (!identical(_grant, grant)) throw AuthFailure.conflict;
    if (trusted) await api.approve(_token, live);
    if (!identical(_grant, grant)) throw AuthFailure.conflict;
    await refreshDevices();
  }

  Future<void> revoke(TrustDevice peer) async {
    if (!trusted || peer.id == deviceId) throw AuthFailure.conflict;
    final grant = _active;
    await api.revoke(_token, peer.id);
    final active = _grant;
    if (active == null ||
        active.profileId != grant.profileId ||
        active.deviceId != grant.deviceId) {
      return;
    }
    _revocationRevision++;
    _pins.remove(peer.id);
    _devices = _devices.where((d) => d.id != peer.id).toList(growable: false);
    // A concurrent renewal may have cleared the roster but retained other
    // approved recipients for offline delivery.
    final queue = _queue;
    if (queue != null) {
      _updateQueue(
        queue.approved.values.where((d) => d.id != peer.id).toList(),
        localRemoval: true,
      );
    }
    _needsSave = true;
    await _persist();
    if (identical(_grant, active)) _needsSave = false;
  }

  Future<void> deleteProfile() async {
    if (!trusted) throw AuthFailure.conflict;
    final grant = _active;
    await api.deleteProfile(_token);
    // Profile deletion covers all its credentials, including a fresh one.
    if (_grant?.profileId == grant.profileId) await forget();
  }

  Future<void> forget() async {
    setAttachmentsEnabled(false);
    _categories = 'v1';
    _listedAttachmentRevision = null;
    _generation++;
    _queue = null;
    _allowLocalRestore = false;
    _needsSave = false;
    _grant = null;
    _deliveryRenewalAt = null;
    _refresh = null;
    _keys = null;
    _pins.clear();
    _devices = [];
    _enrolling = null;
    _listing = null;
    await _secure(() => _writeVault(null));
  }

  /// Seal for a locally pinned and approved recipient without refreshing
  /// credentials, opening a socket or writing to the queue.
  Future<Uint8List> sealChange(
    String peerId,
    String operationId,
    Uint8List plaintext,
  ) async {
    final queue = _readyQueue;
    final peer = queue?.approved[peerId];
    if (queue == null || peer == null) throw AuthFailure.conflict;
    final relay = await _relay(queue, peer, (_, _) async => false);
    try {
      final bytes = await relay.sealChange(operationId, plaintext);
      if (queue != _readyQueue) throw AuthFailure.conflict;
      return bytes;
    } finally {
      await relay.dispose();
    }
  }

  Future<RelayClient> _relay(
    _QueueTrust queue,
    TrustDevice peer,
    Future<bool> Function(String operationId, Uint8List bytes) saveIncoming,
  ) async {
    final proof = await queue.keys.pair(queue.profileId, queue.deviceId, peer);
    try {
      if (queue != _readyQueue) throw AuthFailure.conflict;
      return RelayClient(
        localDeviceId: queue.deviceId,
        peerDeviceId: peer.id,
        pairKey: proof.pairKey,
        saveIncoming: saveIncoming,
      );
    } finally {
      proof.pairKey.fillRange(0, proof.pairKey.length, 0);
    }
  }

  /// Wake before the account's hard expiry even if the journal is idle.
  DateTime? get deliveryRenewalAt => _deliveryRenewalAt;

  /// Coalesce expiry renewal with an account page opening concurrently. A
  /// restored offline key alone never authorizes a connection.
  Future<AuthResult?> renewForDelivery() async {
    if (!_needsSave && deliveryRenewalAt?.isAfter(DateTime.now()) == true) {
      return null;
    }
    if (_refresh == null && _queue == null) throw AuthFailure.unauthorized;
    return await restore() ?? (throw AuthFailure.unauthorized);
  }

  /// One WebSocket serves every currently verified pair. The caller first
  /// refreshes the roster and commits initial packets for that exact roster.
  Future<RelayConnection> connectApproved(
    AuthClient auth, {
    required bool queuedDelivery,
    required Future<bool> Function(
      String peerId,
      String operationId,
      Uint8List bytes,
    )
    saveIncoming,
    required bool Function() active,
    required void Function() onPresence,
    required void Function() onRoster,
    SyncHandshake? handshake,
  }) async {
    final queue = _readyQueue;
    final grant = _grant;
    bool valid() =>
        active() &&
        grant != null &&
        identical(_grant, grant) &&
        !_needsSave &&
        trusted &&
        _readyQueue == queue &&
        grant.expiresAt!.isAfter(DateTime.now());
    if ((queue == null && !queuedDelivery) ||
        !valid() ||
        auth.origin.origin != origin.origin) {
      throw AuthFailure.conflict;
    }
    final routes = <RelayClient>[];
    try {
      if (queue != null) {
        for (final peer in queue.approved.values) {
          if (!valid() || !peer.trusted || !verified(peer)) {
            throw AuthFailure.conflict;
          }
          _checkPeer(peer);
          routes.add(
            await _relay(
              queue,
              peer,
              (id, bytes) => saveIncoming(peer.id, id, bytes),
            ),
          );
        }
      }
      if (!valid()) throw AuthFailure.conflict;
      final connection = RelayConnection(
        localDeviceId: deviceId,
        routes: routes,
      );
      await auth
          .session(_token)
          .connectRoutes(
            connection,
            onRoster: queuedDelivery ? onRoster : null,
            queuedDelivery: queuedDelivery,
            active: valid,
            onPresence: onPresence,
            handshake: handshake,
          );
      if (!valid()) {
        await connection.close();
        throw AuthFailure.conflict;
      }
      return connection;
    } on Object {
      await Future.wait(routes.map((relay) => relay.dispose()));
      rethrow;
    }
  }

  /// No journal rows are selected here. The caller owns the relay lifetime.
  Future<RelayClient> connect(
    AuthClient auth,
    String peerId, {
    required Future<bool> Function(String operationId, Uint8List bytes)
    saveIncoming,
    SyncHandshake? handshake,
  }) async {
    await refreshDevices();
    final queue = _readyQueue;
    final peer = queue?.approved[peerId];
    if (!trusted ||
        queue == null ||
        peer == null ||
        !peer.trusted ||
        !verified(peer) ||
        auth.origin.origin != origin.origin) {
      throw AuthFailure.conflict;
    }
    _checkPeer(peer);
    final relay = await _relay(queue, peer, saveIncoming);
    try {
      await auth.session(_token).connect(relay, handshake: handshake);
      if (queue != _readyQueue) throw AuthFailure.conflict;
      return relay;
    } on Object {
      await relay.dispose();
      rethrow;
    }
  }
}
