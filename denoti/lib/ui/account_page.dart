import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/journal_store.dart';
import '../l10n/generated/strings.dart';
import '../sync/auth_client.dart';
import '../sync/journal_channel.dart';
import '../sync/sync_api.dart';
import '../sync/sync_exchange.dart';
import '../sync/trust_client.dart';
import '../sync/trusted_session.dart';
import 'app_theme.dart';
import 'native_services.dart';
import 'protection.dart';
import 'protection_page.dart';
import 'sync_conflicts.dart';

part 'trusted_devices.dart';

const _names = {'apple': 'Apple', 'google': 'Google', 'microsoft': 'Microsoft'};

/// Owned by the journal shell. The journal database never receives credentials.
class AccountSession extends ChangeNotifier {
  AccountSession(this.client, {this.trust});

  factory AccountSession.configured() {
    final client = AuthClient.configured();
    return AccountSession(
      client,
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
  bool get restoring => _booting.value;
  bool get connected => _token != null;

  VoidCallback? onIncoming;
  bool _paused = false, _disposed = false;
  int _generation = 0;
  Timer? _vaultRetry;

  void _detach() {
    _vaultRetry?.cancel();
    _generation++;
    _activeSync.value = null;
    final channel = _channel;
    _channel = null;
    _store = null;
    channel?.sync.incomingRevision.removeListener(_received);
    channel?.delivery.removeListener(_deliveryChanged);
    channel?.close();
  }

  void _received() => onIncoming?.call();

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
    final channel = JournalChannel(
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
    if (offline && !channel.sync.enabled) {
      channel.close();
      return;
    }
    _channel = channel;
    _store = store;
    _restoreIssue.value = null;
    channel.sync.incomingRevision.addListener(_received);
    channel.delivery.addListener(_deliveryChanged);
    _activeSync.value = channel.sync;
    if (_paused) channel.pause();
  }

  void _startRestore(JournalStore store, {int attempt = 0}) {
    if (_disposed || restoring || _vaultRetry?.isActive == true) return;
    _booting.value = true;
    unawaited(
      _restoreDelivery(store, attempt).whenComplete(() {
        if (!_disposed) _booting.value = false;
      }),
    );
  }

  Future<void> _restoreDelivery(JournalStore store, int attempt) async {
    final generation = _generation;
    bool active() =>
        !_disposed &&
        !_paused &&
        generation == _generation &&
        _channel == null &&
        !connected;
    if (!active() || client == null || trust == null) return;
    try {
      if (!store.hasSyncEnabled) {
        _restoreIssue.value = null;
        return;
      }
      final restored = await trust!.restoreForQueue();
      if (!active()) return;
      if (restored) {
        _attach(store, offline: true);
      } else {
        _restoreIssue.value = DeliveryIssue.session;
      }
    } on VaultFailure {
      // The device vault can briefly remain locked during a cold start.
      if (!active()) return;
      _restoreIssue.value = DeliveryIssue.storage;
      if (attempt >= 3) return;
      _vaultRetry = Timer(
        Duration(seconds: 1 << attempt),
        () => _startRestore(store, attempt: attempt + 1),
      );
    } on Object {
      // A missing vault or an unverified account cannot opt a local journal in.
      if (active()) _restoreIssue.value = DeliveryIssue.local;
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
        connected ||
        restoreIssue == null ||
        restoreIssue == DeliveryIssue.session) {
      return;
    }
    _vaultRetry?.cancel();
    _startRestore(store);
  }

  void pause() {
    _paused = true;
    _vaultRetry?.cancel();
    _channel?.pause();
  }

  void resume(JournalStore store) {
    if (_disposed || client == null) return;
    _paused = false;
    if (_channel != null) {
      _channel!.resume();
      return;
    }
    _startRestore(store);
  }

  void _set(AuthResult? result, {bool renewing = false, bool expired = false}) {
    if (_disposed) return;
    if (_token != result?.token && !renewing || result == null) _detach();
    _expiry?.cancel();
    _token = result?.token;
    _restoreIssue.value = expired ? DeliveryIssue.session : null;
    if (result != null) {
      _expiry = Timer(result.expiresAt!.difference(DateTime.now()), () {
        final restart = _channel?.sync.enabled == true ? _store : null;
        _set(null);
        if (restart != null && !_paused) resume(restart);
      });
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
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

class _AccountPageState extends State<AccountPage> {
  final _code = TextEditingController();
  AccountSession get _session => widget.session;
  TrustedSession? get _trust => _session.trust;
  AuthClient get _client => _session.client!;
  Set<String>? _available;
  Set<String> _linked = {};
  AuthFlow? _flow;
  String? _confirmation;
  bool _busy = false;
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
    _code.dispose();
    super.dispose();
  }

  void _reset() {
    _flow = null;
    _confirmation = null;
    _code.clear();
    _message = null;
  }

  void _sessionChanged() {
    if (_session.connected) {
      if (!_busy) setState(() {});
      return;
    }
    setState(() {
      _reset();
      _linked = {};
      if (_trust?.enrolled == true) _available = null;
      _message = (s) => s.authSessionEnded;
    });
  }

  Future<void> _run(
    Future<void> Function() action, {
    bool signingOut = false,
    bool managing = false,
  }) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await action();
    } catch (error) {
      if (!mounted) return;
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
        _message = (s) => s.trustVaultError;
      } else if (managing) {
        _message = (s) => s.trustError;
      } else if (error == AuthFailure.conflict) {
        _message = (s) => s.authConflict;
      } else if (error != AuthFailure.cancelled) {
        _message = signingOut ? (s) => s.authSignOutError : (s) => s.authError;
      }
    } finally {
      if (mounted) {
        try {
          _session._attach(widget.store);
        } on Object {
          _message ??= (s) => s.saveError;
        }
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _load() => _run(() async {
    _available = null;
    final providers = await _client.providers();
    if (!mounted) return;
    if (!_session.connected && _trust != null) {
      final restored = await _trust!.restore();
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
    final token = _session._token;
    if (token != null) await _refresh(token);
    _available = providers;
  });

  Future<void> _refresh(String token) async {
    final methods = await _client.linkedProviders(token);
    if (!mounted || token != _session._token) return;
    await _trust?.refreshDevices();
    if (mounted && token == _session._token) _linked = methods;
  }

  Future<void> _start(String provider) => _run(() async {
    final token = _session._token;
    final flow = await _client.start(provider, token: token);
    if (!mounted || token != _session._token) return;
    _flow = flow;
    if (flow.url != null) {
      if (!await widget.openBrowser(flow.url!)) throw AuthFailure.unavailable;
    } else {
      final credential = await _client.googleCredential(flow);
      if (mounted && _flow == flow) await _finish(flow, idToken: credential);
    }
  });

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
    _trust?.begin(result);
    _session._set(result);
    _linked = {flow.provider};
    final available = _available;
    _available = null;
    await _refresh(result.token!);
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
    await _client.signOut(token);
    if (token == account._token) {
      try {
        await account._channel?.disable();
      } finally {
        try {
          await account.trust?.forget();
        } finally {
          account._set(null);
        }
      }
    }
    if (mounted) _reset();
  }, signingOut: true);

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final connected = _session.connected;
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
                                  connected ? s.authConnected : s.authLocal,
                                  style: heading,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            sync != null && sync.enabled
                                ? _syncTerms(s, sync)
                                : s.authLocalInfo,
                            style: TextStyle(
                              color: context.palette.muted,
                              height: 1.45,
                            ),
                          ),
                          if (connected && _trust?.trusted != true)
                            Text(
                              s.authSessionHint,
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
                  // A restored journal can queue edits before sign-in refreshes.
                  // Let the owner revoke consent even when providers are offline.
                  if (!_busy &&
                      channel != null &&
                      channel.sync.enabled &&
                      (_available == null ||
                          !connected ||
                          _trust?.trusted != true))
                    _syncPanel(s, channel, _trust!),
                  if (_busy)
                    const LinearProgressIndicator()
                  else if (!connected &&
                      (_session.client == null ||
                          (_available?.isEmpty ?? false))) ...[
                    Text(s.trustTitle, style: heading),
                    Text(
                      s.trustIntro,
                      style: TextStyle(color: context.palette.muted),
                    ),
                    Text(
                      s.authUnavailable,
                      style: TextStyle(color: context.palette.muted),
                    ),
                  ] else if (_available == null)
                    OutlinedButton(onPressed: _load, child: Text(s.retry))
                  else if (flow != null) ...[
                    Text(_names[flow.provider]!, style: heading),
                    if (_confirmation == null) ...[
                      Text(
                        s.authCodeHint,
                        style: TextStyle(color: context.palette.muted),
                      ),
                      TextField(
                        key: const ValueKey('auth-code'),
                        controller: _code,
                        textDirection: TextDirection.ltr,
                        enableSuggestions: false,
                        autocorrect: false,
                        enableIMEPersonalizedLearning: false,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp('[a-fA-F0-9]'),
                          ),
                          LengthLimitingTextInputFormatter(12),
                        ],
                        decoration: InputDecoration(
                          labelText: s.authCode,
                          border: const OutlineInputBorder(),
                        ),
                        obscureText: true,
                        onChanged: (_) => setState(() {}),
                        onSubmitted: (value) {
                          if (value.length == 12) {
                            _run(() => _finish(flow, code: value));
                          }
                        },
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
                      onPressed: _confirmation != null
                          ? _link
                          : _code.text.length == 12
                          ? () => _run(() => _finish(flow, code: _code.text))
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
                    if (connected && _trust?.trusted == true && sync != null)
                      SyncConflictSection(
                        sync: sync,
                        activeSync: _session._activeSync,
                        onChanged: () => widget.onAreasChanged?.call(),
                      ),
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
                      Text(
                        connected ? s.authLink : s.authSignIn,
                        style: heading,
                      ),
                      for (final provider in remaining)
                        OutlinedButton.icon(
                          key: ValueKey('auth-$provider'),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 50),
                          ),
                          onPressed: () => _start(provider),
                          icon: Icon(
                            connected ? Icons.add_rounded : Icons.login_rounded,
                          ),
                          label: Text(_names[provider]!),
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
