import 'dart:async';

import '../data/journal_store.dart';
import 'auth_client.dart';
import 'relay_client.dart';
import 'trusted_session.dart';

/// Explicit exchange for one account and one installation. Attaching the
/// journal neither scans existing entries nor opens a network connection.
final class JournalChannel {
  JournalChannel({
    required JournalStore store,
    required TrustedSession trust,
    required AuthClient auth,
  }) : _trust = trust,
       _auth = auth {
    final profile = trust.profileId;
    final device = trust.deviceId;
    if (auth.origin.origin != trust.origin.origin) throw AuthFailure.conflict;
    sync = store.openSync(
      profileId: profile,
      deviceId: device,
      peers: () {
        if (_closed || trust.profileId != profile || trust.deviceId != device) {
          throw AuthFailure.unauthorized;
        }
        return trust.verifiedPeerIds;
      },
      seal: trust.sealChange,
    );
  }

  final TrustedSession _trust;
  final AuthClient _auth;
  RelayClient? _relay;
  bool _connecting = false;
  late final JournalSync sync;
  bool _closed = false;

  Future<RelayClient> connect(String peerId) async {
    // The relay accepts one socket per local installation.
    if (_closed || _connecting) throw StateError('Channel unavailable');
    _connecting = true;
    try {
      final previous = _relay;
      _relay = null;
      await previous?.dispose();
      if (_closed) throw StateError('Channel closed');
      final relay = await _trust.connect(
        _auth,
        peerId,
        saveIncoming: (id, data) => sync.receive(peerId, id, data),
      );
      if (_closed ||
          !_trust.trusted ||
          _trust.profileId != sync.profileId ||
          _trust.deviceId != sync.deviceId) {
        await relay.dispose();
        throw AuthFailure.unauthorized;
      }
      return _relay = relay;
    } finally {
      _connecting = false;
    }
  }

  Future<int> flush(RelayClient relay) {
    if (_closed || !_trust.trusted || _relay != relay) {
      return Future.value(0);
    }
    return sync.flush(relay);
  }

  void close() {
    if (_closed) return;
    _closed = true;
    sync.close();
    unawaited(_relay?.dispose());
    _relay = null;
  }
}
