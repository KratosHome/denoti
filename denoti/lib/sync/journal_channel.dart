import 'dart:async';
import 'dart:io' show IOException;
import 'dart:math' as math;

import 'package:listen/listen.dart' show ValueListenable, ValueNotifier;

import '../data/journal_store.dart';
import 'auth_client.dart';
import 'relay_client.dart';
import 'sync_analytics.dart';
import 'sync_api.dart';
import 'sync_traffic.dart';
import 'trusted_session.dart';

enum DeliveryState { off, waiting, sending, online, retrying, unauthorized }

// Do not expose raw transport or database exceptions to the settings UI.
enum DeliveryIssue { connection, trust, storage, local, session }

typedef DeliveryStatus = ({
  DeliveryIssue? issue,
  bool paused,
  bool retrying,
  bool busy,
  bool hasPeers,
});

/// Bound to one profile and installation. Only verified peers receive records.
final class JournalChannel {
  JournalChannel({
    required JournalStore store,
    required TrustedSession trust,
    required AuthClient auth,
    this.onSession,
  }) : _trust = trust,
       _analytics = SyncAnalytics(auth, store.analyticsRecipient),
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
      supportsAppRules: trust.supportsAppRules,
      supportsAreaEntries: trust.supportsAreaEntries,
      supportsGoals: trust.supportsGoals,
      supportsReminders: trust.supportsReminders,
      supportsAlarms: trust.supportsAlarms,
      supportsCounter: trust.supportsCounter,
      supportsRelationships: trust.supportsRelationships,
      supportsPreferences: trust.supportsPreferences,
      supportsHolidayPreferences: trust.supportsHolidayPreferences,
      supportsStatsPreferences: trust.supportsStatsPreferences,
      supportsScreenTime: trust.supportsScreenTime,
      supportsHealthDays: trust.supportsHealthDays,
      supportsWorkoutSessions: trust.supportsWorkoutSessions,
      origin: auth.origin,
      supportsNoteFolders: trust.supportsNoteFolders,
      supportsNoteSort: trust.supportsNoteSort,
      supportsNoteFolderColors: trust.supportsNoteFolderColors,
      supportsAttachments: trust.supportsAttachments,
      peerCategories: trust.categoriesFor,
      seal: trust.sealChange,
    );
    _trust.setCategories(sync.categoryToken);
    _trust.setAttachmentsEnabled(sync.attachmentsEnabled);
    sync.revision.addListener(_changed);
    _status = ValueNotifier(_currentStatus);
    if (sync.enabled) resume();
  }

  final TrustedSession _trust;
  final AuthClient _auth;
  final SyncAnalytics _analytics;
  final void Function(AuthResult grant)? onSession;
  AuthResult? _renewed;
  late final JournalSync sync;
  final _delivery = ValueNotifier(DeliveryState.off);
  ValueListenable<DeliveryState> get delivery => _delivery;
  late final ValueNotifier<DeliveryStatus> _status;
  ValueListenable<DeliveryStatus> get status => _status;
  DeliveryIssue? _issue;
  bool _manual = false;

  DeliveryStatus get _currentStatus => (
    issue: _issue,
    paused: !_running && sync.enabled && _issue != DeliveryIssue.session,
    retrying: _manual,
    busy: _busy,
    hasPeers: _trust.verifiedPeerIds.isNotEmpty,
  );

  void _publish() {
    if (!_closed) _status.value = _currentStatus;
  }

  RelayConnection? _connection;
  List<RelayClient> get _routes => _connection?.routes ?? const [];
  bool get _eventDriven =>
      _connection?.rosterEvents == true && _connection!.connected;
  bool _rosterHint = false;
  SyncHandshake? _handshake;
  Timer? _timer;
  DateTime? _due;
  int _epoch = 0;
  int _failures = 0;
  int _discoveryAttempts = 0;
  bool _closed = false;
  bool _running = false;
  bool _connecting = false;
  bool _busy = false;
  bool _reconnectedDuringRun = false;
  bool _wake = false;
  bool _dirty = false;
  bool _refresh = false;
  DateTime? _legacyRefreshAt;
  DateTime? _retryAt;

  bool get _enabled => !_closed && _running && sync.enabled;
  bool _active(int epoch) => _epoch == epoch && _enabled;

  void _checkIdentity() {
    if (_closed ||
        _trust.profileId != sync.profileId ||
        _trust.deviceId != sync.deviceId) {
      throw AuthFailure.unauthorized;
    }
  }

  Future<void> enable() async {
    _checkIdentity();
    if (!_trust.trusted || _connecting) {
      throw AuthFailure.conflict;
    }
    if (sync.enabled && !sync.queuedDelivery) pause();
    _trust.setCategories(sync.categoryToken);
    final epoch = _epoch;
    try {
      await sync.enable(waitForPeer: true);
    } on AuthFailure catch (error) {
      if (!sync.enabled || error != AuthFailure.unavailable) rethrow;
    } finally {
      // Activation and sealing are separate. If the first seal failed after
      // consent committed, leave the durable jobs eligible for automatic retry.
      if (!_closed && epoch == _epoch && sync.enabled) resume();
    }
  }

  Future<void> setCategories(Set<SyncCategory> categories) async {
    _checkIdentity();
    final current = sync.categories;
    if (current.length == categories.length &&
        current.containsAll(categories)) {
      return;
    }
    final restart = _running;
    pause();
    try {
      sync.setCategories(categories);
      _trust.setCategories(sync.categoryToken);
    } finally {
      if (restart) resume();
    }
  }

  Future<void> setAttachmentsEnabled(bool value) async {
    _checkIdentity();
    if (value == sync.attachmentsEnabled) return;
    if (!sync.enabled) throw StateError('Enable journal sync first');
    final restart = _running;
    // Invalidate the old socket before a staged upload can finish.
    pause();
    try {
      sync.setAttachmentsEnabled(value);
      _trust.setAttachmentsEnabled(value);
    } finally {
      if (restart) resume();
    }
  }

  Future<void> disable() async {
    if (_closed) return;
    final withdraw = sync.attachmentsEnabled;
    pause();
    await sync.disable();
    if (!_closed) {
      _trust.setAttachmentsEnabled(false);
      if (withdraw && _trust.trusted) unawaited(_withdrawAttachments());
      _issue = null;
      _delivery.value = DeliveryState.off;
      _publish();
    }
  }

  Future<void> _withdrawAttachments() async {
    try {
      await _trust.refreshDevices();
    } on AuthFailure {
      // Local consent is already off. The next roster GET also withdraws it.
    } on VaultFailure {
      // Do not prompt for credentials to disable sync.
    }
  }

  /// A temporary suspension invalidates the socket, not the durable queue.
  void pause() {
    if (_closed) return;
    _epoch++;
    _running = _wake = _manual = false;
    _reconnectedDuringRun = false;
    _timer?.cancel();
    sync.pausePreparation();
    unawaited(_disconnect());
    _delivery.value = sync.enabled ? DeliveryState.waiting : DeliveryState.off;
    _publish();
  }

  void resume() {
    if (_closed) return;
    if (!sync.enabled || _trust.needsUnlock) {
      _publish();
      return;
    }
    if (!_running) _discoveryAttempts = 0;
    _running = _dirty = _refresh = true;
    _retryAt = null;
    if (_delivery.value == DeliveryState.off) {
      _delivery.value = DeliveryState.waiting;
    }
    _publish();
    _schedule(Duration.zero);
  }

  bool get _waitingForNetwork =>
      _issue == DeliveryIssue.connection && _retryAt != null;

  /// A usable route is a hint to retry, not confirmation of a live relay.
  void networkRestored() {
    if (!_enabled || _trust.needsUnlock) return;
    if (_busy) {
      _reconnectedDuringRun = true;
    } else if (_waitingForNetwork) {
      _failures = 0;
      _retryAt = null;
      _schedule(Duration.zero);
    }
  }

  /// Bypass the retry delay, never the lifecycle, consent or trust checks.
  bool retryNow() {
    if (!_enabled ||
        _trust.needsUnlock ||
        _busy ||
        _manual ||
        _issue == DeliveryIssue.session) {
      return false;
    }
    _manual = _dirty = _refresh = true;
    _retryAt = null;
    _publish();
    _schedule(Duration.zero);
    return true;
  }

  Future<void> _disconnect() async {
    _handshake?.cancel();
    _handshake = null;
    final previous = _connection;
    _connection = null;
    await previous?.dispose();
  }

  void _changed() {
    if (!_enabled) return;
    _dirty = true;
    _schedule();
  }

  void _schedule([Duration delay = const Duration(milliseconds: 180)]) {
    if (!_enabled) return;
    if (_busy) {
      _wake = true;
      return;
    }
    // A steady stream of edits must not postpone an already scheduled flush.
    final due = DateTime.now().add(delay);
    if (_timer?.isActive == true && !due.isBefore(_due!)) return;
    _timer?.cancel();
    _due = due;
    _timer = Timer(delay, () => unawaited(_run()));
  }

  Future<void> _run() async {
    if (!_enabled || _trust.needsUnlock || _busy) return;
    final epoch = _epoch;
    _busy = true;
    _reconnectedDuringRun = false;
    _wake = false;
    _publish();
    var reportExchange = false;
    DateTime? deadline;
    try {
      if (_manual) {
        // Re-open the relay so previously uploaded packets are checked for
        // receipts even when a live socket's cursor has passed them.
        await _disconnect();
        if (!_active(epoch)) return;
      }
      // Edits still reach the sealed outbox while a disconnected socket
      // backs off, including an offline restart with a cached approval.
      // Even on a healthy long-lived socket, a previously submitted packet
      // can expire behind the send cursor without any new journal edits.
      // Unknown consent after restart must not cancel already queued files.
      // The journal keeps edits until the first fresh roster and prepare().
      if (!_trust.awaitingAttachmentRoster &&
          _trust.verifiedPeerIds.isNotEmpty &&
          (_dirty || sync.needsRecovery)) {
        _dirty = false;
        await sync.prepare();
      }
      if (!_active(epoch)) return;
      if (_retryAt?.isAfter(DateTime.now()) == true) return;
      _retryAt = null;
      reportExchange = _analytics.enabled;
      await _exchange(epoch, reportExchange);
      if (_active(epoch)) {
        // Read lease deadlines inside the retry boundary. An offline peer
        // can leave packets in the outbox for days without requiring a poll.
        if (!_wake && _eventDriven) deadline = _nextDeadline();
        _failures = 0;
        _issue = null;
      }
    } on Object catch (error) {
      if (!_active(epoch)) return;
      _dirty = _refresh = true;
      _issue = switch (error) {
        AuthFailure.unauthorized ||
        SyncFailure.unauthorized => DeliveryIssue.session,
        AuthFailure.conflict => DeliveryIssue.trust,
        VaultFailure() => DeliveryIssue.storage,
        AuthFailure.unavailable ||
        AuthFailure.invalid ||
        SyncFailure() ||
        IOException() ||
        TimeoutException() => DeliveryIssue.connection,
        _ => DeliveryIssue.local,
      };
      if (_issue == DeliveryIssue.session) {
        if (reportExchange) {
          unawaited(_analytics.report(SyncResult.unauthorized));
        }
        _running = false;
        _delivery.value = DeliveryState.unauthorized;
      } else {
        if (reportExchange) {
          unawaited(_analytics.report(SyncResult.unavailable));
        }
        _failures = math.min(7, _failures + 1);
        _retryAt = DateTime.now().add(
          Duration(seconds: math.min(60, 1 << (_failures - 1))),
        );
        _delivery.value = DeliveryState.retrying;
      }
      await _disconnect();
    } finally {
      _busy = _manual = false;
      _publish();
      if (_enabled && !_trust.needsUnlock) {
        if (_reconnectedDuringRun && _waitingForNetwork) {
          networkRestored();
        } else if (_wake) {
          _schedule();
        } else if ((_retryAt ?? deadline) case final at?) {
          _schedule(at.difference(DateTime.now()));
        } else if (!_eventDriven) {
          // Only older relays require polling. Negotiate again on reconnect.
          final discovering =
              _trust.verifiedPeerIds.isEmpty && _discoveryAttempts < 12;
          _schedule(Duration(seconds: discovering ? 5 : 20));
        }
      }
    }
  }

  DateTime? _nextDeadline() {
    final renewal = _trust.deliveryRenewalAt;
    final recovery = _trust.awaitingAttachmentRoster
        ? null
        : sync.nextRecoveryAt;
    if (recovery != null && (renewal == null || recovery.isBefore(renewal))) {
      return recovery;
    }
    return renewal;
  }

  Future<void> _exchange(int epoch, bool reportExchange) async {
    _checkIdentity();
    SyncTraffic.exchanges.record();
    final renewed = await _trust.renewForDelivery();
    if (renewed != null && !_closed) _renewed = renewed;
    if (!_active(epoch)) return;
    _checkIdentity();
    final disconnected =
        _connection?.connected == false ||
        (_connection == null && _trust.verifiedPeerIds.isNotEmpty);
    if (_refresh ||
        renewed != null ||
        disconnected ||
        (!_eventDriven && _legacyRefreshAt?.isAfter(DateTime.now()) != true)) {
      _refresh = false;
      if (_rosterHint) {
        _rosterHint = false;
        await _trust.refreshAfterEvent(() => _active(epoch));
      } else {
        await _trust.refreshDevices();
      }
      if (!_active(epoch)) return;
      _checkIdentity();
      if (!_trust.trusted) throw AuthFailure.unauthorized;
      // Only an authoritative refresh can cancel deliveries to removed peers.
      sync.pruneRevokedPeers();
      if (!_eventDriven) {
        final waiting = _trust.verifiedPeerIds.isEmpty;
        final delay = waiting
            ? Duration(seconds: ++_discoveryAttempts < 12 ? 5 : 20)
            : const Duration(minutes: 2);
        _legacyRefreshAt = DateTime.now().add(delay);
      }
      final grant = _renewed;
      _renewed = null;
      if (grant != null) onSession?.call(grant);
      if (!_active(epoch)) return;
    }
    final peers = _trust.verifiedPeerIds;
    if (peers.isEmpty && !sync.queuedDelivery) {
      await _disconnect();
      if (_active(epoch)) _delivery.value = DeliveryState.waiting;
      return;
    }
    if (_connection?.connected != true ||
        _routes.length != peers.length ||
        _routes.any((route) => !peers.contains(route.deviceId))) {
      await _disconnect();
      if (!_active(epoch)) return;
      // Roster changes invalidate the old routes, including when a verified
      // peer upgrades and needs its first batch of newly supported records.
      if (peers.isNotEmpty) await sync.prepare();
      if (!_active(epoch)) return;
      final online = <String>{};
      final handshake = _handshake = SyncHandshake();
      void rosterChanged() {
        if (!_active(epoch)) return;
        _rosterHint = _refresh = true;
        _schedule();
      }

      final connection = await _trust.connectApproved(
        _auth,
        queuedDelivery: sync.queuedDelivery,
        handshake: handshake,
        active: () => _active(epoch),
        onRoster: rosterChanged,
        onPresence: () {
          // Intentional teardown detaches the connection before closing it.
          if (!_active(epoch) || _connection == null) return;
          for (final route in _routes) {
            if (route.isOnline) {
              if (online.add(route.deviceId) &&
                  _connection?.rosterEvents != true) {
                _refresh = true;
              }
            } else {
              online.remove(route.deviceId);
            }
          }
          _schedule();
        },
        saveIncoming: (peer, id, bytes) async {
          if (!_active(epoch)) return false;
          return sync.receive(peer, id, bytes);
        },
      );
      if (!_active(epoch)) {
        await connection.dispose();
        return;
      }
      _handshake = null;
      _connection = connection;
      online.addAll(_routes.where((r) => r.isOnline).map((r) => r.deviceId));
      if (connection.rosterEvents) {
        _legacyRefreshAt = null;
        _discoveryAttempts = 0;
        // An event may have happened between the GET and subscription. Do
        // not upload until a snapshot taken after ready has been checked.
        rosterChanged();
      } else if (online.isNotEmpty) {
        // Even a fully compatible peer may have changed its selection between
        // the roster GET and the ready frame. Recheck once before uploading.
        _refresh = true;
        _schedule();
      }
    }
    var stalled = false;
    var delivered = false;
    for (final route in _routes) {
      if (!_active(epoch) || _refresh) return;
      if (!route.canDeliver) continue;
      if (sync.pendingFor(route.deviceId) == 0 &&
          !sync.needsSettlement(route.deviceId)) {
        continue;
      }
      _delivery.value = DeliveryState.sending;
      final count = await sync.flush(
        route,
        onDelivered: () {
          if (_active(epoch) && _analytics.enabled) {
            unawaited(_analytics.report(SyncResult.success));
          }
        },
      );
      if (!_active(epoch)) return;
      if (route.queuedDelivery) {
        if (route.stalled) stalled = true;
      } else {
        if (count == 0 && route.isOnline) stalled = true;
        if (count > 0) delivered = true;
      }
    }
    if (!_active(epoch)) return;
    if (stalled || _connection?.connected != true) {
      throw SyncFailure.unavailable;
    }
    if (delivered && reportExchange) {
      unawaited(_analytics.report(SyncResult.success));
    }
    _delivery.value = _routes.any((route) => route.isOnline)
        ? DeliveryState.online
        : DeliveryState.waiting;
  }

  /// A single explicitly selected pair, used independently of the worker.
  Future<RelayClient> connect(String peerId) async {
    if (_closed || _connecting || sync.enabled) {
      throw StateError('Channel unavailable');
    }
    _connecting = true;
    final epoch = _epoch;
    try {
      await _disconnect();
      if (_closed || epoch != _epoch) throw StateError('Channel closed');
      final handshake = _handshake = SyncHandshake();
      final relay = await _trust.connect(
        _auth,
        peerId,
        handshake: handshake,
        saveIncoming: (id, data) async {
          if (_closed || epoch != _epoch || sync.enabled) return false;
          return sync.receive(peerId, id, data);
        },
      );
      if (_closed ||
          epoch != _epoch ||
          !_trust.trusted ||
          _trust.profileId != sync.profileId ||
          _trust.deviceId != sync.deviceId) {
        await relay.dispose();
        throw AuthFailure.unauthorized;
      }
      _connection = relay.connection;
      return relay;
    } finally {
      _handshake = null;
      _connecting = false;
    }
  }

  Future<int> flush(RelayClient relay) {
    if (_closed || !_trust.trusted || !_routes.contains(relay)) {
      return Future.value(0);
    }
    return sync.flush(relay);
  }

  void close() {
    if (_closed) return;
    _closed = true;
    _renewed = null;
    _timer?.cancel();
    sync.revision.removeListener(_changed);
    sync.close();
    _delivery.dispose();
    _status.dispose();
    unawaited(_disconnect());
  }
}
