import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../data/journal_store.dart';

const protectionChannel = MethodChannel('app.denoti.journal/protection');
const _privacy = OptionalMethodChannel('app.denoti.journal/privacy');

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

  void start() {
    WidgetsBinding.instance.addObserver(this);
    _privacy.setMethodCallHandler((call) async {
      if (call.method == 'inactive') _conceal(background: !_prompt);
      if (call.method == 'resumed') _resume();
    });
    unawaited(load());
    _ready();
  }

  void _ready() {
    final frame = _visibility;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (_disposed || obscured || frame != _visibility) return;
      try {
        await _privacy.invokeMethod<void>('ready');
      } on PlatformException {
        // The native cover stays up until the next successful foreground frame.
      }
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  Future<void> load() async {
    if (_disposed || busy) return;
    failed = false;
    loading = true;
    await _request('status', const {});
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

  Future<String?> _request(String action, Map<String, Object> args) async {
    final ticket = _generation;
    busy = true;
    _creating = action == 'create';
    _prompt =
        action == 'biometric' ||
        action == 'recover' ||
        (action == 'setBiometric' && args['value'] == true) ||
        (const {'disable', 'change', 'setBiometric'}.contains(action) &&
            args['current'] == null);
    notifyListeners();
    try {
      final data = await _channel.invokeMapMethod<String, dynamic>(
        action,
        args,
      );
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
    } on Object {
      if (!_disposed) {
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
        _conceal(background: false);
      case AppLifecycleState.hidden ||
          AppLifecycleState.paused ||
          AppLifecycleState.detached:
        _conceal(background: true);
    }
  }

  void _conceal({required bool background}) {
    if (!obscured) {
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
    _ready();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _privacy.setMethodCallHandler(null);
    super.dispose();
  }
}
