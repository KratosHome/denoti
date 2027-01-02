import 'dart:async';

import 'package:flutter/foundation.dart'
    show debugPrint, kDebugMode, setEquals, visibleForTesting;
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/journal_store.dart';
import '../l10n/generated/strings.dart';
import '../sync/auth_client.dart';
import '../sync/journal_channel.dart';
import '../sync/sync_api.dart';
import '../sync/sync_traffic.dart';
import '../sync/trust_client.dart';
import '../sync/trusted_session.dart';
import 'app_theme.dart';
import 'native_services.dart';
import 'protection.dart';
import 'sync_conflicts.dart';

part 'trusted_devices.dart';
part 'sync_categories.dart';

const _names = {'apple': 'Apple', 'google': 'Google', 'microsoft': 'Microsoft'};
const _traceSync = SyncTraffic.enabled;

/// Owned by the journal shell. The journal database never receives credentials.
class AccountSession extends ChangeNotifier {
  AccountSession(this.client, {this.trust, this.network});

  factory AccountSession.configured() {
    final client = AuthClient.configured();
    if (_traceSync) debugPrint('[DenotiSync] configured=${client != null}');
    return AccountSession(
      client,
      network: hasAppleServices ? networkAvailability : null,
      trust: client == null
          ? null
          : TrustedSession(
              api: TrustClient(origin: client.origin),
              origin: client.origin,
            ),
    );
  }
  final TrustedSession? trust;
  final AuthClient? client;
  final Stream<bool>? network;
  String? _token;
  Timer? _expiry;
  JournalChannel? _channel;
  JournalStore? _store;
  final _activeSync = ValueNotifier<JournalSync?>(null);
  final _restoreIssue = ValueNotifier<DeliveryIssue?>(null);
  final _booting = ValueNotifier(false);
  late final Listenable syncChanges = Listenable.merge([
    this,
    _activeSync,
    _restoreIssue,
    _booting,
  ]);
  JournalChannel? get syncChannel => _channel;
  DeliveryIssue? get restoreIssue => _restoreIssue.value;
  SyncConflictSection conflictSection(
    JournalSync sync,
    VoidCallback onChanged,
  ) => SyncConflictSection(
    sync: sync,
    activeSync: _activeSync,
    onChanged: onChanged,
    deviceNames: {
      for (final peer in trust?.peers ?? const <TrustDevice>[])
        peer.id: _deviceName(peer),
    },
  );

  Map<String, String> get alarmPeers {
    final session = trust;
    if (session == null || _channel?.sync.enabled != true) return const {};
    return {
      for (final peer in session.peers)
        if (session.supportsAlarms(peer.id)) peer.id: _deviceName(peer),
    };
  }

  bool get restoring => _booting.value;
  bool get connected => _token != null;

  // Delivery publishes a rotated grant only after verifying the new roster.
  // Until then the UI may still have an older credential for this device.
  bool get _awaitingGrant =>
      connected && trust?.hasProfile == true && !trust!.usesToken(_token!);

  VoidCallback? onIncoming;
  bool _paused = false, _disposed = false;
  @visibleForTesting
  bool get deliveryPaused => _paused;
  bool _autoStartSync = false;
  int _generation = 0;
  Timer? _restoreRetry;
  StreamSubscription<bool>? _networkSubscription;
  bool _reconnectedDuringRestore = false;
  int _recoveryAttempts = 0;
  bool _hasPeers = false;
  bool _needsUnlock = false;
  Future<void>? _registration;
  Timer? _traceTimer;
  String? _lastTrace;

  void _scheduleTrace() {
    if (!_traceSync || _traceTimer != null || _disposed) return;
    // Coalesce the initial transfer, including bursts of multipart packets.
    _traceTimer = Timer(const Duration(seconds: 1), () {
      _traceTimer = null;
      final channel = _channel;
      if (channel == null || _disposed) return;
      try {
        final sync = channel.sync;
        final status = channel.status.value;
        final stats = sync.deliveryStats;
        final counts = sync.diagnosticCounts;
        final line =
            'state=${channel.delivery.value.name} '
            'paused=${status.paused} issue=${status.issue?.name ?? 'none'} '
            'peers=${trust?.verifiedPeerIds.length ?? 0} '
            'pending=${stats.pending} onServer=${stats.queued} '
            'receivedPackets=${counts.received} conflicts=${counts.conflicts} '
            'live=${counts.live} ${SyncTraffic.summary}';
        if (_lastTrace != line) debugPrint('[DenotiSync] $line');
        _lastTrace = line;
      } on Object {
        debugPrint('[DenotiSync] counters unavailable');
      }
    });
  }

  void _detach() {
    _registration = null;
    _restoreRetry?.cancel();
    _generation++;
    _activeSync.value = null;
    final channel = _channel;
    if (_traceSync) {
      SyncTraffic.revision.removeListener(_scheduleTrace);
      channel?.sync.revision.removeListener(_scheduleTrace);
      channel?.status.removeListener(_scheduleTrace);
      channel?.delivery.removeListener(_scheduleTrace);
      _traceTimer?.cancel();
      _traceTimer = null;
      _lastTrace = null;
    }
    _channel = null;
    _store = null;
    channel?.sync.incomingRevision.removeListener(_received);
    channel?.delivery.removeListener(_deliveryChanged);
    channel?.status.removeListener(_statusChanged);
    channel?.close();
  }

  void _received() => onIncoming?.call();

  // A second device can join while this account page is already open.
  void _statusChanged() {
    final ready = _channel?.status.value.hasPeers == true;
    final locked = trust?.needsUnlock == true;
    if (_hasPeers == ready && _needsUnlock == locked) return;
    _hasPeers = ready;
    _needsUnlock = locked;
    if (!_disposed && (connected || locked)) notifyListeners();
  }

  void _deliveryChanged() {
    final channel = _channel;
    if (channel?.delivery.value != DeliveryState.unauthorized) return;
    // Wait for the delivery notifier to finish dispatching before disposing it.
    scheduleMicrotask(() {
      if (!_disposed &&
          identical(channel, _channel) &&
          channel?.delivery.value == DeliveryState.unauthorized) {
        _set(null, expired: true);
      }
    });
  }

  void _attach(JournalStore? store, {bool offline = false}) {
    final trusted = trust;
    if (_disposed || trusted == null || client == null || store == null) return;
    if (!offline && (!connected || !trusted.trusted)) {
      if (connected) _detach();
      return;
    }
    final sync = _activeSync.value;
    if (identical(store, _store) &&
        sync?.profileId == trusted.profileId &&
        sync?.deviceId == trusted.deviceId) {
      if (!_paused) _channel?.resume();
      return;
    }
    _detach();
    final generation = _generation;
    final JournalChannel channel;
    try {
      channel = JournalChannel(
        store: store,
        trust: trusted,
        auth: client!,
        onSession: (grant) {
          if (_disposed ||
              generation != _generation ||
              _channel == null ||
              grant.profileId != _channel!.sync.profileId ||
              grant.deviceId != _channel!.sync.deviceId) {
            return;
          }
          _set(grant, renewing: true);
        },
      );
    } catch (error) {
      // Opening the outbox needs a short write transaction, even on restart.
      if (!JournalStore.isBusy(error)) rethrow;
      _scheduleRecovery(store, issue: DeliveryIssue.local);
      return;
    }
    _recoveryAttempts = 0;
    if (offline && !channel.sync.enabled) {
      channel.close();
      return;
    }
    _channel = channel;
    _store = store;
    _restoreIssue.value = null;
    channel.sync.incomingRevision.addListener(_received);
    channel.delivery.addListener(_deliveryChanged);
    _hasPeers = channel.status.value.hasPeers;
    _needsUnlock = trusted.needsUnlock;
    channel.status.addListener(_statusChanged);
    if (_traceSync) {
      SyncTraffic.revision.addListener(_scheduleTrace);
      channel.sync.revision.addListener(_scheduleTrace);
      channel.status.addListener(_scheduleTrace);
      channel.delivery.addListener(_scheduleTrace);
      _scheduleTrace();
    }
    _activeSync.value = channel.sync;
    if (_paused) channel.pause();
  }

  // Opening the account page and resuming the app can happen together.
  Future<void> _registerDevice([JournalStore? store]) {
    final journal = store ?? _store;
    if (journal != null) trust!.setCategories(journal.syncCategoryToken);
    final generation = _generation;
    return _registration ??= trust!.registerForAccount().whenComplete(() {
      if (generation == _generation) _registration = null;
    });
  }

  Future<void> _syncDevice(JournalStore? store) async {
    if (_disposed ||
        !connected ||
        store == null ||
        trust == null ||
        trust!.needsUnlock) {
      return;
    }
    if (_awaitingGrant) return;
    if (!trust!.trusted) {
      if (_channel != null) _detach();
      _store = store;
      return;
    }
    _attach(store);
    final channel = _channel;
    if (!_autoStartSync || channel == null) return;
    // Activate only the initial enrollment. Restarts must respect a manual
    // stop and must not upgrade a previously selected live-only connection.
    _autoStartSync = false;
    if (channel.sync.enabled || store.requiresSyncOptIn) return;
    try {
      await channel.enable();
    } finally {
      if (_paused && identical(channel, _channel)) channel.pause();
    }
  }

  // Before a channel exists there is no delivery loop to retry transient
  // failures. Never retry an interactive Keychain request here.
  void _scheduleRecovery(
    JournalStore? store, {
    DeliveryIssue issue = DeliveryIssue.connection,
  }) {
    if (_disposed || _channel != null) return;
    _restoreIssue.value = issue;
    if (_paused ||
        store == null ||
        trust == null ||
        trust!.needsUnlock ||
        _restoreRetry?.isActive == true) {
      return;
    }
    final delay = _recoveryAttempts < 6 ? 1 << _recoveryAttempts++ : 60;
    _restoreRetry = Timer(Duration(seconds: delay), () => _startRestore(store));
  }

  void _startRestore(JournalStore store, {int attempt = 0}) {
    if (_disposed ||
        _paused ||
        trust?.needsUnlock == true ||
        _channel != null ||
        restoring ||
        _restoreRetry?.isActive == true) {
      return;
    }
    _reconnectedDuringRestore = false;
    _booting.value = true;
    unawaited(
      (connected ? _resumeDevice(store) : _restoreSession(store, attempt))
          .whenComplete(() {
            if (_disposed) return;
            _booting.value = false;
            if (_reconnectedDuringRestore && _channel == null) {
              _networkRestored(store);
            }
          }),
    );
  }

  Future<void> _restoreSession(JournalStore store, int attempt) async {
    final generation = _generation;
    bool active() =>
        !_disposed &&
        !_paused &&
        generation == _generation &&
        _channel == null &&
        !connected;
    if (!active() || client == null || trust == null) return;
    try {
      final deliveryEnabled = store.hasSyncEnabled;
      if (deliveryEnabled) {
        final ready = await trust!.restoreForQueue();
        if (!active()) return;
        if (ready) {
          _attach(store, offline: true);
          return;
        }
      }
      // Sign-in is independent of delivery, including consent from an old device.
      final grant = await trust!.restore();
      if (!active()) return;
      if (grant == null) {
        _restoreIssue.value = deliveryEnabled ? DeliveryIssue.session : null;
        return;
      }
      _set(grant);
      await _resumeDevice(store);
    } on AuthFailure catch (failure) {
      if (!active()) return;
      if (failure == AuthFailure.unauthorized) {
        _set(null, expired: true);
        try {
          await trust!.forget();
        } on VaultFailure {
          if (!_disposed) _restoreIssue.value = DeliveryIssue.storage;
        }
      } else if (failure == AuthFailure.unavailable) {
        _scheduleRecovery(store);
      } else {
        _restoreIssue.value = DeliveryIssue.connection;
      }
    } on VaultFailure {
      // The device vault can briefly remain locked during a cold start.
      if (!active()) return;
      _restoreIssue.value = DeliveryIssue.storage;
      if (trust!.needsUnlock || attempt >= 3) return;
      _restoreRetry = Timer(
        Duration(seconds: 1 << attempt),
        () => _startRestore(store, attempt: attempt + 1),
      );
    } on Object {
      // A missing vault or an unverified account cannot opt a local journal in.
      if (active()) _restoreIssue.value = DeliveryIssue.local;
    }
  }

  Future<void> _resumeDevice(JournalStore store) async {
    if (trust == null) return;
    _store = store;
    final generation = _generation;
    bool current() => !_disposed && connected && generation == _generation;
    try {
      await _registerDevice(store);
      if (!current() || _paused) return;
      _restoreIssue.value = null;
      await _syncDevice(store);
      if (!_disposed && connected) notifyListeners();
    } on AuthFailure catch (error) {
      if (!current()) return;
      if (error == AuthFailure.unauthorized) {
        _set(null, expired: true);
        try {
          await trust!.forget();
        } on VaultFailure {
          if (!_disposed) _restoreIssue.value = DeliveryIssue.storage;
        }
      } else if (error == AuthFailure.unavailable) {
        _scheduleRecovery(store);
      } else {
        _restoreIssue.value = error == AuthFailure.conflict
            ? DeliveryIssue.trust
            : DeliveryIssue.connection;
      }
    } on VaultFailure {
      if (current()) _restoreIssue.value = DeliveryIssue.storage;
    } on Object {
      if (current()) _restoreIssue.value = DeliveryIssue.local;
    }
  }

  void retrySync(JournalStore store) {
    if (_disposed || _paused || client == null) return;
    final channel = _channel;
    if (channel != null) {
      if (identical(_store, store)) channel.retryNow();
      return;
    }
    if (restoring ||
        restoreIssue == null ||
        restoreIssue == DeliveryIssue.session) {
      return;
    }
    _restoreRetry?.cancel();
    _recoveryAttempts = 0;
    _startRestore(store);
  }

  void _networkRestored(JournalStore store) {
    if (_disposed || _paused || trust?.needsUnlock == true) return;
    final channel = _channel;
    if (channel != null) {
      if (identical(store, _store)) channel.networkRestored();
    } else if (restoring) {
      _reconnectedDuringRestore = true;
    } else if (restoreIssue == DeliveryIssue.connection &&
        _restoreRetry?.isActive == true) {
      retrySync(store);
    }
  }

  void pause() {
    _paused = true;
    _networkSubscription?.cancel();
    _networkSubscription = null;
    _reconnectedDuringRestore = false;
    _restoreRetry?.cancel();
    _recoveryAttempts = 0;
    _channel?.pause();
  }

  void resume(JournalStore store) {
    if (_disposed) return;
    _paused = false;
    if (client == null) return;
    // The first path is a snapshot. Only an offline-to-online transition
    // can shorten a retry, and the timer still covers an unreachable API.
    _networkSubscription ??= network?.distinct().skip(1).listen((online) {
      if (online) _networkRestored(store);
    }, onError: (Object _) {});
    if (_channel != null) {
      _channel!.resume();
      return;
    }
    if (connected && restoreIssue == DeliveryIssue.storage) return;
    _startRestore(store);
  }

  void _set(AuthResult? result, {bool renewing = false, bool expired = false}) {
    if (_disposed) return;
    if (_token != result?.token && !renewing || result == null) _detach();
    _expiry?.cancel();
    _token = result?.token;
    if (!renewing) {
      _recoveryAttempts = 0;
      _autoStartSync = result != null && trust?.awaitingApproval == true;
    }
    _restoreIssue.value = expired ? DeliveryIssue.session : null;
    if (result != null) {
      _expiry = Timer(result.expiresAt!.difference(DateTime.now()), () {
        final restart = trust?.awaitingApproval == false ? _store : null;
        _set(null);
        if (restart != null && !_paused) resume(restart);
      });
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _networkSubscription?.cancel();
    _expiry?.cancel();
    _token = null;
    onIncoming = null;
    _detach();
    _activeSync.dispose();
    _restoreIssue.dispose();
    _booting.dispose();
    super.dispose();
  }
}

Future<bool> _openBrowser(Uri url) =>
    launchUrl(url, mode: LaunchMode.externalApplication);

class AccountPage extends StatefulWidget {
  const AccountPage({
    super.key,
    required this.session,
    this.store,
    this.onAreasChanged,
    this.openBrowser = _openBrowser,
  });
  final AccountSession session;
  final JournalStore? store;
  final VoidCallback? onAreasChanged;
  final Future<bool> Function(Uri url) openBrowser;

  @override
  State<AccountPage> createState() => _AccountPageState();
}

enum _GoogleStep { start, browser, finish, profile, devices }

class _AccountPageState extends State<AccountPage> {
  final _code = TextEditingController();
  AccountSession get _session => widget.session;
  TrustedSession? get _trust => _session.trust;
  AuthClient get _client => _session.client!;
  Set<String>? _available;
  Set<String> _linked = {};
  AuthFlow? _flow;
  AuthFlow? _webSession;
  _GoogleStep? _googleStep;
  String? _confirmation;
  bool _busy = false;
  bool _pasteFailed = false;
  String Function(Strings)? _message;

  @override
  void initState() {
    super.initState();
    _session.addListener(_sessionChanged);
    if (_session.client != null) _load();
  }

  @override
  void dispose() {
    _session.removeListener(_sessionChanged);
    _cancelWeb();
    _code.dispose();
    super.dispose();
  }

  void _cancelWeb() {
    final pending = _webSession;
    _webSession = null;
    if (pending != null) unawaited(_client.cancelWeb(pending));
  }

  void _reset() {
    _cancelWeb();
    _flow = null;
    _confirmation = null;
    _pasteFailed = false;
    _code.clear();
    _message = null;
  }

  void _sessionChanged() {
    if (_trust?.needsUnlock == true) {
      if (!_busy) setState(() => _message = null);
      return;
    }
    if (_session.connected) {
      if (_busy) return;
      if (_available == null &&
          _trust?.trusted == true &&
          _session.restoreIssue == null) {
        unawaited(_load());
      } else {
        setState(() {});
      }
      return;
    }
    setState(() {
      _reset();
      _linked = {};
      if (_trust?.enrolled == true) _available = null;
      _message = (s) => s.authSessionEnded;
    });
  }

  Future<void> _chooseCategories(JournalStore store) async {
    final session = _session;
    final channel = session.syncChannel;
    final generation = session._generation;
    ProtectionController? protection() =>
        context.getInheritedWidgetOfExactType<ProtectionScope>()?.notifier;
    final access = protection();
    final unlock = access?.generation;
    if (_busy || access?.blocked == true) return;
    final initial = Set<SyncCategory>.of(
      channel?.sync.categories ?? store.syncCategories,
    );
    final selected = await showModalBottomSheet<Set<SyncCategory>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: 560),
      backgroundColor: context.palette.surface,
      builder: (_) => _SyncCategories(initial: initial),
    );
    if (!mounted || selected == null || setEquals(initial, selected)) return;
    if (_busy ||
        !identical(store, widget.store) ||
        !identical(session, _session) ||
        generation != session._generation ||
        !identical(channel, session.syncChannel) ||
        !identical(access, protection()) ||
        access?.blocked == true ||
        unlock != access?.generation) {
      return;
    }
    await _run(() async {
      final current = channel?.sync.categories ?? store.syncCategories;
      if (!setEquals(initial, current)) {
        _message = (s) => s.syncStale;
        return;
      }
      if (channel == null) {
        store.setSyncCategories(selected);
      } else {
        await channel.setCategories(selected);
      }
    }, managing: true);
  }

  Future<void> _run(
    Future<void> Function() action, {
    bool signingOut = false,
    bool managing = false,
  }) async {
    if (_busy) return;
    final session = _session;
    final token = session._token;
    final store = widget.store;
    var offline = false;
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await action();
    } catch (error) {
      if (!mounted || !identical(session, _session)) return;
      // A delayed management response belongs to the session that sent it.
      // Loading the page itself can legitimately renew the access token.
      if ((signingOut || managing) &&
          token != session._token &&
          (session.connected || error is! VaultFailure)) {
        return;
      }
      if (session._awaitingGrant &&
          (error == AuthFailure.unauthorized ||
              error == SyncFailure.unauthorized)) {
        return;
      }
      offline =
          error == AuthFailure.unavailable || error == SyncFailure.unavailable;
      if (session.connected &&
          session.syncChannel == null &&
          error == AuthFailure.conflict) {
        session._restoreIssue.value = DeliveryIssue.trust;
      }
      final submittedCode = _flow?.url != null && _code.text.length == 12;
      _reset();
      if (error == AuthFailure.unauthorized ||
          error == SyncFailure.unauthorized) {
        final account = _session;
        account._set(null, expired: true);
        try {
          await account.trust?.forget();
        } on VaultFailure {
          _message = (s) => s.trustVaultError;
        }
      } else if (error is VaultFailure) {
        _session._restoreIssue.value = DeliveryIssue.storage;
        if (_trust?.needsUnlock != true) _message = (s) => s.trustVaultError;
      } else if (offline &&
          store != null &&
          !signingOut &&
          !managing &&
          (session.connected || session.syncChannel != null)) {
        _message = (s) => s.syncConnectionError;
      } else if (managing || _googleStep == _GoogleStep.devices) {
        _message = (s) => s.trustError;
      } else if (error == AuthFailure.conflict) {
        _message = (s) => s.authConflict;
      } else if (submittedCode && error == AuthFailure.invalid) {
        _message = (s) => s.authCodeInvalid;
      } else if (error != AuthFailure.cancelled) {
        _message = signingOut ? (s) => s.authSignOutError : (s) => s.authError;
      }
      final step = _googleStep;
      final message = _message;
      if (kDebugMode &&
          step != null &&
          message != null &&
          error != AuthFailure.cancelled) {
        final issue = switch (error) {
          WebAuthIssue issue => issue.name,
          AuthFailure failure => failure.name,
          SyncFailure failure => failure.name,
          _ => 'unexpected',
        };
        _message = (s) => '${message(s)} [Google/${step.name}/$issue]';
      }
    } finally {
      _googleStep = null;
      if (mounted) {
        try {
          await session._syncDevice(store);
        } on Object {
          _message ??= (s) => s.saveError;
        }
        // A renewed grant can detach the old channel while the next roster
        // request is offline. Check for a retry only after that handoff.
        if (offline && session.connected) session._scheduleRecovery(store);
        if (mounted) {
          setState(() => _busy = false);
        }
      } else if (store != null && session.connected && session._autoStartSync) {
        // Finish a successful sign-in even if the user left settings while
        // device registration was in flight. Resume coalesces duplicate work.
        session._startRestore(store);
      }
    }
  }

  Future<void> _load({bool unlock = false}) => _run(() async {
    _available = null;
    if (_trust?.needsUnlock == true && !unlock) return;
    if (unlock && _session.connected) {
      final grant = await _trust!.unlockCurrent();
      if (!mounted || !_session.connected) return;
      if (_session._token != grant.token) _session._set(grant, renewing: true);
    }
    if (!_session.connected && _trust != null) {
      final session = _session;
      final store = widget.store;
      final AuthResult? restored;
      try {
        restored = await _trust!.restore(interactive: unlock);
      } on AuthFailure catch (error) {
        if (error == AuthFailure.unavailable &&
            !session._disposed &&
            !session.connected &&
            session.syncChannel == null) {
          if (store != null &&
              store.hasSyncEnabled &&
              session.trust!.verifiedPeerIds.isNotEmpty) {
            session._attach(store, offline: true);
          }
          session._scheduleRecovery(store);
        }
        rethrow;
      }
      if (!mounted) return;
      if (restored != null && !_session.connected) {
        final channel = _session._channel;
        _session._set(
          restored,
          renewing:
              channel != null &&
              channel.sync.profileId == restored.profileId &&
              channel.sync.deviceId == restored.deviceId,
        );
      }
    }
    if (_session.restoreIssue == DeliveryIssue.storage) {
      _session._restoreIssue.value = null;
    }
    final providers = await _client.providers();
    if (!mounted) return;
    await _refresh();
    _available = providers;
  });

  Future<void> _refresh() async {
    final session = _session;
    // A background renewal can replace the credential while the profile or
    // roster is in flight. Retry with the new one, including after an old 401.
    while (mounted && identical(session, _session) && session.connected) {
      final token = session._token!;
      try {
        final methods = await _client.linkedProviders(token);
        if (!mounted || !identical(session, _session)) return;
        if (token != session._token) continue;
        if (_googleStep != null) _googleStep = _GoogleStep.devices;
        if (session.trust != null) await session._registerDevice(widget.store);
        if (token != session._token) continue;
        _linked = methods;
        return;
      } catch (error) {
        if (token == session._token ||
            (error is! SyncFailure && error is! AuthFailure)) {
          rethrow;
        }
      }
    }
  }

  Future<void> _start(String provider) => _run(() async {
    final token = _session._token;
    if (kDebugMode &&
        provider == 'google' &&
        const {'macos', 'ios'}.contains(_client.platform)) {
      _googleStep = _GoogleStep.start;
    }
    final flow = await _client.start(provider, token: token);
    if (!mounted || token != _session._token) return;
    if (kDebugMode) {
      _googleStep = flow.returnsToApp ? _GoogleStep.browser : null;
    }
    _flow = flow;
    if (flow.returnsToApp) {
      _webSession = flow;
      final String code;
      try {
        code = await _client.authenticateWeb(flow);
      } finally {
        _webSession = null;
      }
      if (!mounted || _flow != flow) return;
      if (_session._token != token) throw AuthFailure.cancelled;
      if (kDebugMode) _googleStep = _GoogleStep.finish;
      await _finish(flow, code: code);
    } else if (flow.url != null) {
      if (!await widget.openBrowser(flow.url!)) throw AuthFailure.unavailable;
    } else {
      final credential = await _client.googleCredential(flow);
      if (mounted && _flow == flow) await _finish(flow, idToken: credential);
    }
  });

  Future<void> _pasteCode(AuthFlow flow) async {
    String? value;
    try {
      final data = await Clipboard.getData(Clipboard.kTextPlain);
      value = data?.text?.replaceAll(RegExp(r'[\s-]'), '').toUpperCase();
    } on PlatformException {
      // Pasting may be denied. Manual entry is still available.
    }
    if (!mounted || _busy || _flow != flow || _confirmation != null) return;
    setState(() {
      _pasteFailed = !RegExp(r'^[A-F0-9]{12}$').hasMatch(value ?? '');
      _code.text = _pasteFailed ? '' : value!;
    });
  }

  void _submitCode(AuthFlow flow) {
    if (_flow != flow || _confirmation != null || _code.text.length != 12) {
      return;
    }
    _run(() => _finish(flow, code: _code.text));
  }

  Future<void> _finish(AuthFlow flow, {String? idToken, String? code}) async {
    final token = _session._token;
    final result = await _client.finish(
      flow,
      token: token,
      idToken: idToken,
      code: code,
    );
    if (!mounted || _flow != flow) return;
    _code.clear();
    if (token != null) {
      _confirmation = result.confirmation!;
      return;
    }
    _reset();
    final account = _session;
    try {
      await account.trust?.rememberLogin(result);
    } on VaultFailure {
      // Keep the signed-in account and offer a retry without replacing a key.
      account._set(result);
      account._restoreIssue.value = DeliveryIssue.storage;
      if (!mounted) return;
      _linked = {flow.provider};
      _message = (s) => s.trustVaultError;
      return;
    }
    account._set(result);
    if (!mounted) return;
    _linked = {flow.provider};
    final available = _available;
    _available = null;
    if (_googleStep != null) _googleStep = _GoogleStep.profile;
    await _refresh();
    _available = available;
  }

  Future<void> _link() => _run(() async {
    final flow = _flow!;
    await _client.confirmLink(_confirmation!, token: _session._token!);
    if (!mounted || flow != _flow) return;
    _linked = {..._linked, flow.provider};
    _reset();
  });

  Future<void> _signOut({bool changeKey = false}) => _run(() async {
    final account = _session;
    final s = Strings.of(context);
    if (account.trust?.enrolled == true &&
        !await _confirm(
          title: changeKey ? s.trustReset : s.authSignOut,
          details: changeKey ? s.trustResetHint : s.trustSignOutHint,
        )) {
      return;
    }
    if (!mounted || !account.connected) return;
    final token = account._token!;
    final trust = account.trust;
    final store = widget.store;
    final profile = trust?.hasProfile == true ? trust!.profileId : null;
    final device = trust?.hasProfile == true ? trust!.deviceId : null;
    // A successful logout revokes this installation, including any grant
    // rotated while awaiting the server. A fresh login has a new device ID.
    bool sameLogin() => profile == null
        ? token == account._token
        : trust!.hasProfile &&
              trust.profileId == profile &&
              trust.deviceId == device;
    await _client.signOut(token);
    if (!sameLogin()) return;
    try {
      final channel = account._channel;
      if (channel != null) {
        await channel.disable();
      } else if (!account._disposed &&
          store != null &&
          profile != null &&
          device != null &&
          store.hasSyncEnabled) {
        // Expiry can detach the channel before the rotation response arrives.
        final sync = store.openSync(
          profileId: profile,
          deviceId: device,
          peers: () => const [],
          seal: trust!.sealChange,
        );
        try {
          await sync.disable();
        } finally {
          sync.close();
        }
      }
    } finally {
      if (sameLogin()) {
        final clearing = trust?.forget();
        account._set(null);
        await clearing;
      }
    }
    if (mounted) _reset();
  }, signingOut: true);

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final connected = _session.connected;
    final needsUnlock = _trust?.needsUnlock == true;
    final sync = _session._activeSync.value;
    final channel = _session._channel;
    final remaining = _available?.difference(_linked);
    final flow = _flow;
    final heading = Theme.of(context).textTheme.titleMedium
        ?.copyWith(fontWeight: FontWeight.w800, color: context.palette.text);
    return Scaffold(
      backgroundColor: context.palette.background,
      appBar: AppBar(
        backgroundColor: context.palette.background,
        foregroundColor: context.palette.text,
        leading: IconButton(
          tooltip: s.close,
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(s.authTitle),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  if (flow == null)
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: context.palette.surface,
                        borderRadius: BorderRadius.circular(
                          context.palette.radius,
                        ),
                        border: Border.all(color: context.palette.border),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 8,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  connected
                                      ? Icons.verified_user_outlined
                                      : Icons.devices_rounded,
                                  color: context.palette.mint,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    connected
                                        ? s.authConnected
                                        : needsUnlock
                                        ? s.authTitle
                                        : s.authLocal,
                                    style: heading,
                                  ),
                                ),
                              ],
                            ),
                            if (needsUnlock)
                              Text(s.trustUnlockHint)
                            else if (connected &&
                                sync?.enabled == true &&
                                _trust!.verifiedPeerIds.isEmpty)
                              Text(
                                _trust!.peers.any((peer) => !peer.accountSync)
                                    ? s.syncNeedsPeer
                                    : s.syncAwaitingPair,
                                key: const ValueKey('sync-awaiting-pair'),
                                style: TextStyle(
                                  color: context.palette.gold,
                                  height: 1.45,
                                ),
                              )
                            else if (!connected || sync?.enabled == true)
                              Text(
                                sync != null && sync.enabled
                                    ? _syncTerms(s, sync)
                                    : s.authLocalInfo,
                                style: TextStyle(
                                  color: context.palette.muted,
                                  height: 1.45,
                                ),
                              ),
                            if (connected &&
                                !needsUnlock &&
                                _trust?.trusted != true)
                              Text(
                                s.syncWaiting,
                                style: TextStyle(color: context.palette.muted),
                              ),
                          ],
                        ),
                      ),
                    ),
                  if (_message != null)
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        _message!(s),
                        style: TextStyle(color: context.palette.danger),
                      ),
                    ),
                  if (!_busy && flow == null && widget.store != null)
                    _categoryRow(s, widget.store!, channel),
                  // A restored journal can queue edits before sign-in refreshes.
                  // Let the owner revoke consent even when providers are offline.
                  if (!_busy &&
                      channel != null &&
                      channel.sync.enabled &&
                      (_available == null ||
                          !connected ||
                          _trust?.trusted != true))
                    _syncPanel(s, channel, _trust!),
                  if (!_busy &&
                      flow == null &&
                      !needsUnlock &&
                      sync != null &&
                      (connected ? _trust?.trusted == true : sync.enabled))
                    _session.conflictSection(
                      sync,
                      () => widget.onAreasChanged?.call(),
                    ),
                  if (_busy)
                    const LinearProgressIndicator()
                  else if (needsUnlock)
                    FilledButton.icon(
                      key: const ValueKey('auth-unlock-vault'),
                      onPressed: () => _load(unlock: true),
                      icon: const Icon(Icons.key_rounded),
                      label: Text(s.trustUnlock, textAlign: TextAlign.center),
                    )
                  else if (!connected &&
                      (_session.client == null ||
                          (_available?.isEmpty ?? false))) ...[
                    Text(
                      s.authUnavailable,
                      style: TextStyle(color: context.palette.muted),
                    ),
                  ] else if (_available == null)
                    OutlinedButton(onPressed: _load, child: Text(s.retry))
                  else if (flow != null) ...[
                    Text(
                      connected
                          ? _names[flow.provider]!
                          : s.authContinueWith(_names[flow.provider]!),
                      style: heading,
                    ),
                    if (_confirmation == null) ...[
                      TextField(
                        key: const ValueKey('auth-code'),
                        controller: _code,
                        autofocus: true,
                        textDirection: TextDirection.ltr,
                        textCapitalization: TextCapitalization.characters,
                        textInputAction: TextInputAction.done,
                        enableSuggestions: false,
                        autocorrect: false,
                        enableIMEPersonalizedLearning: false,
                        maxLength: 12,
                        inputFormatters: [
                          FilteringTextInputFormatter.deny(RegExp(r'[\s-]')),
                          TextInputFormatter.withFunction(
                            (old, next) =>
                                RegExp(r'^[a-fA-F0-9]{0,12}$')
                                    .hasMatch(next.text)
                                ? next
                                : old,
                          ),
                        ],
                        decoration: InputDecoration(
                          labelText: s.authCode,
                          filled: true,
                          fillColor: context.palette.field,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          suffixIcon: IconButton(
                            key: const ValueKey('auth-paste'),
                            tooltip: MaterialLocalizations.of(context)
                                .pasteButtonLabel,
                            onPressed: () => _pasteCode(flow),
                            icon: const Icon(Icons.content_paste_rounded),
                          ),
                        ),
                        obscureText: true,
                        onChanged: (_) => setState(() => _pasteFailed = false),
                        onSubmitted: (_) => _submitCode(flow),
                      ),
                      Semantics(
                        liveRegion: _pasteFailed,
                        child: Text(
                          s.authCodeHint,
                          style: TextStyle(
                            color: _pasteFailed
                                ? context.palette.danger
                                : context.palette.muted,
                            height: 1.45,
                          ),
                        ),
                      ),
                    ] else
                      Text(
                        s.authConfirmLink,
                        style: TextStyle(
                          color: context.palette.muted,
                          height: 1.45,
                        ),
                      ),
                    FilledButton(
                      key: ValueKey(
                        _confirmation == null
                            ? 'auth-finish'
                            : 'auth-confirm-link',
                      ),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 50),
                      ),
                      onPressed: _confirmation != null
                          ? _link
                          : _code.text.length == 12
                          ? () => _submitCode(flow)
                          : null,
                      child: Text(s.confirm),
                    ),
                    TextButton(
                      onPressed: () => setState(_reset),
                      child: Text(s.cancel),
                    ),
                  ] else ...[
                    if (connected && _trust != null)
                      ..._devicePanel(s, _trust!, heading),
                    if (connected && _trust?.trusted == true && channel != null)
                      _syncPanel(s, channel, _trust!),
                    if (connected && _linked.isNotEmpty) ...[
                      Text(s.authMethods, style: heading),
                      for (final id in _linked)
                        Row(
                          children: [
                            Icon(
                              Icons.check_circle_outline,
                              color: context.palette.mint,
                            ),
                            const SizedBox(width: 10),
                            Text(_names[id]!),
                          ],
                        ),
                    ],
                    if (remaining!.isNotEmpty &&
                        (!connected || (_trust?.canLink ?? true))) ...[
                      if (connected || remaining.length > 1)
                        Text(
                          connected ? s.authLink : s.authMethods,
                          style: heading,
                        ),
                      for (final provider in remaining)
                        FilledButton.icon(
                          key: ValueKey('auth-$provider'),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 50),
                            backgroundColor: connected
                                ? context.palette.raised
                                : context.palette.accent,
                            foregroundColor: connected
                                ? context.palette.text
                                : context.palette.onAccent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          onPressed: () => _start(provider),
                          icon: Icon(
                            connected ? Icons.add_rounded : Icons.login_rounded,
                          ),
                          label: Text(
                            connected
                                ? _names[provider]!
                                : s.authContinueWith(_names[provider]!),
                            textAlign: TextAlign.center,
                          ),
                        ),
                    ],
                  ],
                  if (connected && flow == null && !_busy) ...[
                    const Divider(),
                    if (_trust?.trusted == true)
                      TextButton.icon(
                        key: const ValueKey('trust-reset'),
                        onPressed: () => _signOut(changeKey: true),
                        icon: const Icon(Icons.key_rounded),
                        label: Text(s.trustReset),
                      ),
                    TextButton(onPressed: _signOut, child: Text(s.authSignOut)),
                    if (_trust?.trusted == true)
                      TextButton(
                        key: const ValueKey('trust-delete'),
                        onPressed: _deleteProfile,
                        child: Text(
                          s.trustDelete,
                          style: TextStyle(color: context.palette.danger),
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
