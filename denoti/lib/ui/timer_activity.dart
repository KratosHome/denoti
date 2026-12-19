import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/journal_store.dart';
import '../l10n/generated/strings.dart';
import 'alerts.dart';
import 'native_services.dart';
import 'timer_commands.dart';

const _channel = MethodChannel('app.denoti.journal/timer-activity');
final _sessions = Expando<TimerActivitySession>();
TimerActivitySession timerActivityFor(JournalStore store) =>
    _sessions[store] ??= TimerActivitySession(store);

class TimerActivitySession extends ChangeNotifier {
  TimerActivitySession(this.store);
  final JournalStore store;
  bool available = false;
  bool notifications = true;
  bool lockScreen = false;
  bool busy = false;
  bool _requested = false;
  bool _alertsRequested = true;
  bool _attached = false;
  bool _executing = false;
  String? _pausedKey;
  Strings? _strings;
  Future<void>? _initializing;
  Timer? _deadline;
  int _generation = 0;
  void Function(String)? onError;

  Future<void> initialize() => _initializing ??= _read();

  Future<void> _read() async {
    if (!hasAppleServices || defaultTargetPlatform != TargetPlatform.iOS) {
      return;
    }
    try {
      final settings = await _channel.invokeMapMethod<String, dynamic>(
        'settings',
      );
      if (settings != null && !busy) _apply(settings);
    } on MissingPluginException {
      // Older systems keep standard timer alerts.
    } on PlatformException {
      // ActivityKit is optional. Never block starting a timer.
    }
  }

  void _apply(Map<String, dynamic> settings) {
    available = true;
    _alertsRequested = settings['notifications'] == true;
    notifications =
        _alertsRequested && settings['notificationsAllowed'] != false;
    _requested = settings['lockScreen'] == true;
    lockScreen = _requested && settings['allowed'] == true;
    _pausedKey = settings['pausedKey'] as String?;
    alertsFor(store).timerNotifications = notifications;
    notifyListeners();
  }

  void attach(void Function(String) showError) {
    if (!hasAppleServices || defaultTargetPlatform != TargetPlatform.iOS) {
      return;
    }
    _attached = true;
    onError = showError;
    store.workRevision.addListener(_changed);
    _channel.setMethodCallHandler(_handle);
    alertsFor(store).timerSettingsReady = initialize();
  }

  void detach() {
    if (!_attached) return;
    _attached = false;
    _generation++;
    onError = null;
    _deadline?.cancel();
    store.workRevision.removeListener(_changed);
    _channel.setMethodCallHandler(null);
  }

  void update(Strings strings) {
    if (!_attached) return;
    _strings = strings;
    _changed();
  }

  Future<void> resume() async {
    if (!_attached) return;
    await initialize();
    if (available && !busy) await _read();
    _changed();
  }

  Future<void> setNotifications(BuildContext context, bool enabled) =>
      _configure(context, alerts: enabled);

  Future<void> setLockScreen(BuildContext context, bool enabled) =>
      _configure(context, display: enabled);

  Future<void> _configure(
    BuildContext context, {
    bool? alerts,
    bool? display,
  }) async {
    if (busy || !available) return;
    final s = Strings.of(context);
    busy = true;
    notifyListeners();
    try {
      final settings = await _channel.invokeMapMethod<String, dynamic>(
        'configure',
        {
          'notifications': alerts ?? _alertsRequested,
          'lockScreen': display ?? _requested,
        },
      );
      if (settings == null) throw StateError('Timer settings unavailable');
      _apply(settings);
      if (display != null) {
        if (display && !lockScreen) onError?.call(s.timerLockDenied);
        _changed();
      }
      if (alerts != null) {
        final session = alertsFor(store);
        await session.refresh(ask: alerts);
        if (alerts && session.state.value.status != 'ok') {
          await _readPermission();
          onError?.call(
            session.state.value.status == 'denied'
                ? s.alertDenied
                : s.alertFailed,
          );
        } else if (session.state.value.status == 'error') {
          onError?.call(s.alertFailed);
        }
      }
    } on Object {
      onError?.call(s.saveError);
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> _readPermission() async {
    final settings = await _channel.invokeMapMethod<String, dynamic>(
      'settings',
    );
    if (settings != null) _apply(settings);
  }

  Future<Object?> _handle(MethodCall call) async {
    if (call.method != 'command' || !_attached) throw MissingPluginException();
    _executing = true;
    try {
      final result = runTimerCommand(store, call.arguments as String);
      final response = jsonDecode(result) as Map;
      final snapshot = response['snapshot'] as Map?;
      _pausedKey = snapshot != null && snapshot['startedUs'] == null
          ? (snapshot['key'] as String?)
          : null;
      if (response['applied'] == true) unawaited(alertsFor(store).refresh());
      _schedule(snapshot?['endsUs'] as int?);
      return result;
    } finally {
      _executing = false;
    }
  }

  void _schedule(int? endsUs) {
    _deadline?.cancel();
    if (endsUs != null && _attached) {
      _deadline = Timer(
        DateTime.fromMicrosecondsSinceEpoch(endsUs).difference(DateTime.now()),
        _changed,
      );
    }
  }

  void _changed() {
    if (!_attached || _executing) return;
    unawaited(_publish(++_generation));
  }

  Future<void> _publish(int generation) async {
    await initialize();
    final s = _strings;
    if (s == null || !_attached || !available || generation != _generation) {
      return;
    }
    try {
      final snapshot = lockScreen
          ? timerSnapshot(
              store,
              DateTime.now(),
              timerLabels(s),
              pausedKey: _pausedKey,
            )
          : null;
      if (snapshot?['startedUs'] != null || snapshot == null) _pausedKey = null;
      _schedule(snapshot?['endsUs'] as int?);
      final status = await _channel.invokeMethod<String>(
        'sync',
        snapshot == null ? null : jsonEncode(snapshot),
      );
      if (snapshot != null && generation == _generation && status == 'denied') {
        await _read();
        onError?.call(s.timerLockDenied);
      }
    } on MissingPluginException {
      // A build without the extension still tracks time locally.
    } on Object {
      if (generation == _generation) onError?.call(s.timerLockFailed);
    }
  }
}
