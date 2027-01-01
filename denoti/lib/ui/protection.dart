import 'dart:async';

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../data/journal_store.dart';
import '../startup_trace.dart';
import 'native_services.dart';

const protectionChannel = MethodChannel('app.denoti.journal/protection');
const _privacy = OptionalMethodChannel('app.denoti.journal/privacy');

void _readyAfterFrame(bool Function() canReveal, {int? epoch}) {
  final binding = WidgetsBinding.instance;
  binding.addPostFrameCallback((_) async {
    if (!canReveal()) return;
    try {
      await _privacy.invokeMethod<void>('ready', epoch);
    } on PlatformException {
      // The native cover stays up until the next successful foreground frame.
    }
  });
  binding.ensureVisualUpdate();
}

// If opening the store fails, there is no controller to dismiss the iOS cover.
AppLifecycleListener? watchStartupError(bool Function() isCurrent) {
  if (!hasAppleServices || defaultTargetPlatform != TargetPlatform.iOS) {
    return null;
  }
  bool canReveal() =>
      WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed &&
      isCurrent();
  void reveal() {
    if (canReveal()) _readyAfterFrame(canReveal);
  }

  reveal();
  return AppLifecycleListener(onResume: reveal);
}

/// An iOS status read can overlap opening SQLite. Only the controller may
/// interpret the reply, after it can also check the journal's protection flag.
class StartupStatus with WidgetsBindingObserver {
  StartupStatus(this._channel) {
    final binding = WidgetsBinding.instance;
    binding.addObserver(this);
    final state = binding.lifecycleState;
    _active = state == AppLifecycleState.resumed;
    _suspended =
        state == AppLifecycleState.paused || state == AppLifecycleState.hidden;
    if (!_suspended) _read();
  }

  final MethodChannel _channel;
  var _reply = Completer<Map<String, dynamic>?>();
  bool _disposed = false;
  late bool _suspended;
  late bool _active;

  Future<void> _read() async {
    final reply = _reply;
    // A channel error may arrive before the store has a consumer, or the
    // database itself may fail. A later await still receives the error.
    reply.future.ignore();
    startupTrace?.mark(StartupEvent.statusStart);
    try {
      final data = await _channel.invokeMapMethod<String, dynamic>(
        'status',
        const {},
      );
      if (reply == _reply && !_disposed) reply.complete(data);
    } on Object catch (error, stack) {
      if (reply == _reply && !_disposed) reply.completeError(error, stack);
    } finally {
      if (reply == _reply && !_disposed) {
        startupTrace?.mark(StartupEvent.statusEnd);
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _active = true;
      if (_suspended) {
        _suspended = false;
        _read();
      }
    } else if (!_suspended &&
        (_active || state != AppLifecycleState.inactive)) {
      // A normal cold start may pass through inactive before the first resume.
      _suspended = true;
      final old = _reply;
      _reply = Completer<Map<String, dynamic>?>();
      if (!old.isCompleted) old.complete(null);
    }
  }

  Future<Map<String, dynamic>?> take() async {
    try {
      while (!_disposed) {
        final reply = _reply;
        final data = await reply.future;
        if (reply == _reply) return data;
      }
      return null;
    } finally {
      dispose();
    }
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    WidgetsBinding.instance.removeObserver(this);
    if (!_reply.isCompleted) _reply.complete(null);
  }
}

class ProtectionScope extends InheritedNotifier<ProtectionController> {
  const ProtectionScope({
    super.key,
    required super.notifier,
    required super.child,
  });

  static ProtectionController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ProtectionScope>()!.notifier!;
}

/// The native vault alone decides whether a credential is valid. Never keep a
/// password in app state or release a locked session on a status/read failure.
class ProtectionController extends ChangeNotifier with WidgetsBindingObserver {
  ProtectionController(this._store, this._channel);
  final JournalStore _store;
  final MethodChannel _channel;

  bool loading = true, failed = false, busy = false;
  bool enabled = false, biometric = false, locked = true, obscured = false;
  bool missing = false, hasOpened = false;
  String kind = 'none';
  int delay = 0, retryAfter = 0;
  bool get blocked => loading || failed || locked || obscured;
  String? get method => switch (kind) {
    'touch' => 'Touch ID',
    'face' => 'Face ID',
    _ => null,
  };

  int _generation = 0, _visibility = 0;
  int get generation => _generation;
  bool _disposed = false, _prompt = false, _creating = false;
  Timer? _timer;
  final _away = Stopwatch();
  DateTime? _left;
  final bool _mac =
      hasAppleServices && defaultTargetPlatform == TargetPlatform.macOS;
  final bool _ios =
      hasAppleServices && defaultTargetPlatform == TargetPlatform.iOS;
  int _windowEpoch = 0;
  int _passwordFields = 0;

  // A Mac window can be read alongside another app. Only an authenticated
  // session can opt out of the native cover. -1 means no password is set.
  int get _windowDelay {
    if (loading || busy || failed || missing || locked) return 0;
    return enabled ? delay : -1;
  }

  // A lock delay grants time to return, never access to a protected snapshot.
  bool get allowsSwitcherPreview =>
      _ios && !_disposed && _windowDelay == -1 && _passwordFields == 0;

  // UIKit can capture a revealed password before Flutter masks it on inactive.
  VoidCallback protectPasswordField() {
    if (!_ios) return () {};
    if (++_passwordFields == 1) unawaited(_updateWindow());
    return () {
      if (--_passwordFields == 0 && !_disposed) unawaited(_updateWindow());
    };
  }

  Future<void> _updateWindow() async {
    try {
      if (_mac) {
        await _privacy.invokeMethod<void>('inactiveDelay', _windowDelay);
      } else if (_ios) {
        await _privacy.invokeMethod<void>(
          'setSwitcherPreview',
          allowsSwitcherPreview,
        );
      }
    } on PlatformException {
      // Flutter still enforces the lock if the window is shutting down.
    }
  }

  StartupStatus? _initial;

  void start({StartupStatus? initial}) {
    _initial = initial;
    WidgetsBinding.instance.addObserver(this);
    _privacy.setMethodCallHandler((call) async {
      if (_mac &&
          call.arguments is int &&
          (call.method == 'inactive' || call.method == 'resumed')) {
        _windowEpoch = call.arguments as int;
      }
      switch (call.method) {
        case 'inactive':
          _conceal(background: !_prompt);
        case 'resumed':
          _resume();
        case 'close':
          if (_mac) lock();
      }
    });
    unawaited(load());
    _ready();
  }

  void _ready() {
    if (!hasAppleServices) return;
    final frame = _visibility;
    _readyAfterFrame(
      () => !_disposed && !obscured && frame == _visibility,
      epoch: _mac ? _windowEpoch : null,
    );
  }

  Future<void> load() async {
    if (_disposed || busy) return;
    failed = false;
    loading = true;
    final initial = _initial;
    if (initial == null) startupTrace?.mark(StartupEvent.statusStart);
    await _request('status', const {}, initial: initial);
    _initial = null;
    if (initial == null) startupTrace?.mark(StartupEvent.statusEnd);
    if (failed) startupTrace?.mark(StartupEvent.startupError);
  }

  // A restored protected journal cannot be opened without its original vault.
  // An unreadable marker is never evidence that protection is disabled.
  bool get _canOpenWithoutVault {
    if (hasAppleServices || enabled) return false;
    try {
      return !_store.requiresProtection;
    } on Object {
      return false;
    }
  }

  Future<String?> run(
    String action, [
    Map<String, Object> args = const {},
  ]) async {
    if (_disposed || busy || loading || failed || obscured) return 'cancelled';
    if (locked && !const {'unlock', 'biometric', 'recover'}.contains(action)) {
      return 'denied';
    }
    if (missing && action != 'recover') return 'denied';
    return _request(action, args);
  }

  Future<String?> _request(
    String action,
    Map<String, Object> args, {
    StartupStatus? initial,
  }) async {
    final ticket = _generation;
    busy = true;
    _creating = action == 'create';
    _prompt =
        action == 'biometric' ||
        action == 'recover' ||
        (action == 'setBiometric' && args['value'] == true) ||
        (const {'disable', 'change', 'setBiometric'}.contains(action) &&
            args['current'] == null);
    unawaited(_updateWindow());
    notifyListeners();
    try {
      final data =
          await (initial?.take() ??
              _channel.invokeMapMethod<String, dynamic>(action, args));
      if (_disposed) return 'cancelled';
      final interrupted = ticket != _generation;
      if (data == null ||
          data['accepted'] is! bool ||
          data['enabled'] is! bool ||
          data['biometric'] is! bool ||
          !const {'face', 'touch', 'none'}.contains(data['kind']) ||
          data['delay'] is! int ||
          !const {0, 60, 300}.contains(data['delay']) ||
          data['retryAfter'] is! int ||
          (data['retryAfter'] as int) < 0) {
        throw const FormatException('Invalid protection state');
      }
      final accepted = data['accepted'] as bool;
      final active = data['enabled'] as bool;
      if (action == 'status' && !accepted ||
          accepted && action != 'status' && active != (action != 'disable')) {
        throw const FormatException('Inconsistent protection state');
      }
      // A Keychain write may have committed just before suspension. Mirror its
      // persistent state even when its authorization can no longer be used.
      if (active && !_store.requiresProtection) {
        _store.setProtectionRequired(true);
      }
      if (action == 'disable' && accepted) _store.setProtectionRequired(false);
      missing = !active && _store.requiresProtection;
      enabled = active || missing;
      kind = data['kind'] as String;
      biometric = active && data['biometric'] == true && method != null;
      delay = data['delay'] as int;
      retryAfter = data['retryAfter'] as int;
      if (interrupted || action == 'status') {
        locked = enabled;
        if (interrupted && _creating && active) unawaited(_invalidate());
      } else if (missing) {
        locked = true;
      } else if (accepted) {
        locked = false;
      }
      if (!locked) hasOpened = true;
      if (interrupted) return 'cancelled';
      return accepted ? null : (data['error'] as String? ?? 'denied');
    } on Object catch (error) {
      if (!_disposed) {
        if (action == 'status' &&
            error is MissingPluginException &&
            _canOpenWithoutVault) {
          locked = false;
          hasOpened = true;
          return null;
        }
        failed = true;
        locked = true;
        _generation++;
        unawaited(_invalidate());
      }
      return 'error';
    } finally {
      if (!_disposed) {
        _prompt = false;
        _creating = false;
        busy = false;
        loading = false;
        if (_mac && obscured && _windowDelay == -1) {
          // Status may have arrived after the window lost focus.
          obscured = false;
          _ready();
        }
        unawaited(_updateWindow());
        notifyListeners();
      }
    }
  }

  void lock() {
    if (_disposed || (!enabled && !_creating)) return;
    _timer?.cancel();
    _generation++;
    locked = true;
    // Let creation complete so that an installed password and its local
    // protection marker agree. Keep the journal hidden until the reply.
    if (_creating) loading = true;
    FocusManager.instance.primaryFocus?.unfocus();
    unawaited(_updateWindow());
    notifyListeners();
    if (!_creating) unawaited(_invalidate());
  }

  Future<void> _invalidate() async {
    try {
      await _channel.invokeMethod<Object?>('lock');
    } on Object {
      // Losing Keychain access while the device is asleep must not unlock it.
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _resume();
      case AppLifecycleState.inactive:
        // The system biometric dialog itself makes iOS temporarily inactive.
        _conceal(background: _mac && !_prompt);
      case AppLifecycleState.detached:
        if (_mac) {
          lock();
        } else {
          _conceal(background: true);
        }
      case AppLifecycleState.hidden || AppLifecycleState.paused:
        _conceal(background: true);
    }
  }

  void _conceal({required bool background}) {
    if (!obscured && (!_mac || _windowDelay == 0)) {
      _visibility++;
      obscured = true;
      notifyListeners();
    }
    if (!background || _away.isRunning) return;
    _away.start();
    _left = DateTime.now();
    if (!enabled && !_creating) return;
    // Replace the lock navigator even if already locked so that a typed
    // password cannot be submitted by someone returning to the app.
    if (locked || delay == 0 || busy) {
      lock();
    } else {
      _timer = Timer(Duration(seconds: delay), lock);
    }
  }

  void _resume() {
    if (!hasAppleServices && !locked && !enabled && !_canOpenWithoutVault) {
      locked = true;
      failed = true;
      notifyListeners();
    }
    if (_away.isRunning) {
      final limit = Duration(seconds: delay);
      // Dart timers can be suspended while iOS freezes a background process.
      if (enabled &&
          !locked &&
          (_away.elapsed >= limit ||
              DateTime.now().difference(_left!) >= limit)) {
        lock();
      }
      _timer?.cancel();
      _away
        ..stop()
        ..reset();
      _left = null;
    }
    if (obscured) {
      obscured = false;
      notifyListeners();
    }
    // A reconnected iOS scene starts with previews disabled.
    if (_ios) unawaited(_updateWindow());
    _ready();
  }

  @override
  void dispose() {
    _disposed = true;
    if (_ios) unawaited(_updateWindow());
    _initial?.dispose();
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _privacy.setMethodCallHandler(null);
    super.dispose();
  }
}
