import 'dart:convert';
import 'dart:typed_data';

import 'auth_client.dart';
import 'relay_client.dart';
import 'sync_exchange.dart';
import 'trust_client.dart';

enum VaultFailure implements Exception { inaccessible }

/// A provider session alone is insufficient to create a journal relay. A peer
/// must be live, trusted, and match the public key compared on this device.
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
  String? _refresh;
  DeviceKeys? _keys;
  BackupDecision _backup = BackupDecision.pending;
  Map<String, String> _pins = {};
  List<TrustDevice> _devices = [];
  Future<AuthResult?>? _restoring;
  bool _rotationNeedsSave = false;
  int _generation = 0;

  AuthResult get _active => _grant ?? (throw AuthFailure.unauthorized);
  String get _token => _active.token!;
  String get deviceId => _active.deviceId!;
  TrustDevice? get current =>
      _devices.where((d) => d.id == deviceId).firstOrNull;
  bool get enrolled => _keys != null;
  bool get trusted => current?.trusted == true && _refresh != null;
  bool get canLink => trusted || !_devices.any((d) => d.trusted);
  List<TrustDevice> get peers =>
      _devices.where((d) => d.id != deviceId).toList(growable: false);
  bool verified(TrustDevice peer) => _pins[peer.id] == peer.publicKey;

  void begin(AuthResult grant) {
    _generation++;
    _rotationNeedsSave = false;
    _grant = grant;
    _refresh = null;
    _keys = null;
    _backup = BackupDecision.pending;
    _pins = {};
    _devices = [];
  }

  Future<T> _secure<T>(Future<T> Function() operation) async {
    try {
      return await operation();
    } on Object {
      throw VaultFailure.inaccessible;
    }
  }

  Future<void> _persist() async {
    if (_keys == null) return;
    await _secure(
      () => vault.write(
        jsonEncode({
          'v': 1,
          'origin': origin.origin,
          'profileId': _active.profileId,
          'deviceId': deviceId,
          'seed': _keys!.seed,
          'pins': _pins,
          'backup': _backup.name,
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

  /// Coalesce simultaneous page opens. Reusing a refresh token is a replay.
  Future<AuthResult?> restore() =>
      _restoring ??= _restore().whenComplete(() => _restoring = null);

  Future<AuthResult?> _restore() async {
    final generation = _generation;
    if (_rotationNeedsSave) {
      // Never submit the old refresh token after a successful rotation.
      await _persist();
      if (generation != _generation) return null;
      _rotationNeedsSave = false;
      if (_active.expiresAt!.isAfter(DateTime.now())) return _active;
    }
    final encoded = await _secure(vault.read);
    if (encoded == null || generation != _generation) return null;
    final saved = await _secure(() async {
      final data = jsonDecode(encoded) as Map<String, dynamic>;
      if (data['v'] != 1 || data['origin'] != origin.origin) {
        throw const FormatException();
      }
      final keys = await DeviceKeys.restore(data['seed'] as String);
      final decision = BackupDecision.values.byName(data['backup'] as String);
      final pins = Map<String, String>.from(data['pins'] as Map);
      if (!decision.allowsConnection ||
          data['profileId'] is! String ||
          data['deviceId'] is! String) {
        throw const FormatException();
      }
      return (data: data, keys: keys, backup: decision, pins: pins);
    });
    if (generation != _generation) return null;
    final data = saved.data;
    final refresh = data['refreshToken'];
    late final AuthResult grant;
    String? fresh;
    if (refresh is String) {
      final next = await api.rotate(refresh);
      if (generation != _generation) return null;
      if (next.grant.profileId != data['profileId'] ||
          next.grant.deviceId != data['deviceId']) {
        throw AuthFailure.unauthorized;
      }
      grant = next.grant;
      fresh = next.refreshToken;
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
      if (!grant.expiresAt!.isAfter(DateTime.now())) {
        throw AuthFailure.unauthorized;
      }
    }
    if (generation != _generation) return null;
    begin(grant);
    _keys = saved.keys;
    _backup = saved.backup;
    _pins = saved.pins;
    _refresh = fresh;
    if (fresh != null) {
      _rotationNeedsSave = true;
      await _persist();
      if (!identical(_grant, grant)) return null;
      _rotationNeedsSave = false;
    }
    return grant;
  }

  Future<void> enroll(BackupDecision decision) async {
    if (!decision.allowsConnection) {
      throw StateError('Backup decision required');
    }
    final previous = (keys: _keys, backup: _backup);
    _backup = decision;
    _keys ??= await DeviceKeys.generate();
    // Fail before publishing the key if this device cannot keep it securely.
    try {
      await _persist();
    } on VaultFailure {
      _keys = previous.keys;
      _backup = previous.backup;
      rethrow;
    }
    await api.enroll(_token, _keys!.publicKey);
    await refreshDevices();
  }

  Future<void> refreshDevices() async {
    late final List<TrustDevice> devices;
    try {
      devices = await api.devices(_token);
    } on AuthFailure catch (error) {
      if (error == AuthFailure.unauthorized) _devices = [];
      rethrow;
    }
    final here = devices.where((d) => d.id == deviceId).firstOrNull;
    _devices = [];
    if (here != null && here.publicKey != _keys?.publicKey) {
      throw AuthFailure.conflict;
    }
    if (_refresh != null && here?.trusted != true) {
      throw AuthFailure.unauthorized;
    }
    final count = _pins.length;
    _pins.removeWhere(
      (id, key) => !devices.any((d) => d.id == id && d.publicKey == key),
    );
    if (here?.trusted == true && _refresh == null) {
      _refresh = await api.issueRefresh(_token);
      _rotationNeedsSave = true;
    }
    if (_rotationNeedsSave || count != _pins.length) {
      await _persist();
      _rotationNeedsSave = false;
    }
    _devices = List.unmodifiable(devices);
  }

  void _checkPeer(TrustDevice peer) {
    if (!_backup.allowsConnection ||
        _keys == null ||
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
    await refreshDevices();
    final live = peers
        .where((p) => p.id == peer.id && p.publicKey == peer.publicKey)
        .firstOrNull;
    if (live == null || await comparison(live) != displayedCode) {
      throw AuthFailure.conflict;
    }
    final previous = _pins;
    _pins = {...previous, live.id: live.publicKey};
    try {
      await _persist();
    } on VaultFailure {
      _pins = previous;
      rethrow;
    }
    if (trusted) await api.approve(_token, live);
    await refreshDevices();
  }

  Future<void> revoke(TrustDevice peer) async {
    if (!trusted || peer.id == deviceId) throw AuthFailure.conflict;
    await api.revoke(_token, peer.id);
    _pins.remove(peer.id);
    _devices = _devices.where((d) => d.id != peer.id).toList(growable: false);
    await _persist();
  }

  Future<void> deleteProfile() async {
    if (!trusted) throw AuthFailure.conflict;
    await api.deleteProfile(_token);
    await forget();
  }

  Future<void> forget() async {
    _generation++;
    _rotationNeedsSave = false;
    _grant = null;
    _refresh = null;
    _keys = null;
    _pins.clear();
    _devices = [];
    _backup = BackupDecision.pending;
    await _secure(vault.clear);
  }

  /// No journal rows are selected here. The caller owns the relay lifetime.
  Future<RelayClient> connect(
    AuthClient auth,
    String peerId, {
    required Future<bool> Function(String operationId, Uint8List bytes)
    saveIncoming,
  }) async {
    await refreshDevices();
    final peer = peers.where((d) => d.id == peerId).firstOrNull;
    if (!trusted ||
        peer == null ||
        !peer.trusted ||
        !verified(peer) ||
        auth.origin.origin != origin.origin) {
      throw AuthFailure.conflict;
    }
    _checkPeer(peer);
    final proof = await _keys!.pair(_active.profileId!, deviceId, peer);
    try {
      final relay = RelayClient(
        localDeviceId: deviceId,
        peerDeviceId: peer.id,
        pairKey: proof.pairKey,
        saveIncoming: saveIncoming,
      );
      await auth.session(_token).connect(relay, backup: _backup);
      return relay;
    } finally {
      proof.pairKey.fillRange(0, proof.pairKey.length, 0);
    }
  }
}
