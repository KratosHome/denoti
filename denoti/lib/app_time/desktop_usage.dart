import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' show max, min;

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/services.dart';
import 'package:sqlite3/sqlite3.dart';

import '../data/journal_store.dart';
import '../l10n/generated/strings.dart';
import 'app_time_access.dart';
import 'usage_limit.dart';

part 'desktop_usage_store.dart';

typedef _App = ({String id, String name});
typedef _Alert = ({String name, int lead});

/// One sampler per journal window, independent of tab and window focus.
final class DesktopUsage {
  DesktopUsage(this._journal, {DateTime Function()? now})
    : _now = now ?? DateTime.now {
    _ready = _initialize();
  }

  static bool get supported =>
      defaultTargetPlatform == TargetPlatform.windows ||
      defaultTargetPlatform == TargetPlatform.linux;
  static const _period = Duration(seconds: 3);

  final JournalStore _journal;
  final DateTime Function() _now;
  Strings? strings;
  late final Future<void> _ready;
  String _status = 'unavailable';
  _UsageStore? _store;
  Timer? _timer;
  bool _disposed = false;
  bool _busy = false;
  bool _failed = false;
  bool _disablePending = false;
  _App? _active;
  int _since = 0;
  List<PlanTimerInterval> _timers = const [];

  static Future<T?> _call<T>(String method, [Object? arguments]) async {
    try {
      return await AppTimeAccess.channel
          .invokeMethod<T>(method, arguments)
          .timeout(_period, onTimeout: () => null);
    } on PlatformException {
      return null;
    }
  }

  static Future<bool> alertsAvailable() async =>
      await _call<bool>('desktopAlertsAvailable') == true;

  Future<void> _checkStatus() async {
    _status = await _call<String>('desktopUsageStatus') ?? 'unavailable';
  }

  Future<void> _initialize() async {
    try {
      final directory = _journal.supportDirectory;
      if (directory == null || !_UsageStore.file(directory).existsSync()) {
        return;
      }
      _store = _UsageStore.open(directory);
      if (!_store!.enabled) return;
      await _checkStatus();
      if (!_disposed && _status == 'available') _start();
    } on Exception {
      _failed = true;
    }
  }

  void _start() {
    if (_timer != null) return;
    _timers = _journal.runningPlanTimers(_now());
    _journal.workRevision.addListener(_updateTimers);
    _timer = Timer.periodic(_period, _sample);
    unawaited(_sample(_timer!));
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
    _journal.workRevision.removeListener(_updateTimers);
    _active = null;
    _busy = false;
    _timers = const [];
  }

  void dispose() {
    _disposed = true;
    _stop();
    _store?.close();
    _store = null;
  }

  Future<void> _sample(Timer session) async {
    if (_busy) return;
    _busy = true;
    try {
      if (!_store!.enabled) {
        _stop();
        unawaited(_call<bool>('desktopClear'));
        return;
      }
      final value = await _call<Object>('desktopUsageSample');
      if (!session.isActive) return;
      final now = _now().millisecondsSinceEpoch;
      if (value case {'id': String id, 'name': String name, 'idleMs': int idle}
          when id.isNotEmpty && name.isNotEmpty && idle >= 0 && idle < 300000) {
        _flush(now);
        _active = (id: id, name: name);
        _since = now;
      } else {
        // No extrapolation across lock, idle, or an inaccessible window.
        _active = null;
      }
    } on Exception {
      _active = null;
      _failed = true;
    } finally {
      if (session.isActive) _busy = false;
    }
  }

  void _updateTimers() {
    final now = _now();
    try {
      final next = _journal.runningPlanTimers(now);
      _flush(now.millisecondsSinceEpoch, starting: next);
      _timers = next;
    } on Exception {
      _active = null;
      _timers = const [];
      _failed = true;
    }
  }

  void _flush(int end, {List<PlanTimerInterval> starting = const []}) {
    final app = _active;
    final start = _since;
    _since = end;
    if (app == null || end == start) return;
    if (end < start || end - start > 2 * _period.inMilliseconds) {
      // Timer and limit edits can arrive before the first sample after sleep.
      _active = null;
      return;
    }
    final alert = _store!.record(app, start, end, [..._timers, ...starting]);
    _failed = false;
    final s = strings;
    if (alert != null && s != null) {
      unawaited(
        _call<bool>('desktopNotify', {
          'title': '${s.appLimit} · ${alert.name}',
          'body': alert.lead == 0
              ? s.appLimitReached
              : s.appLimitWarning(alert.lead),
        }),
      );
    }
  }

  Future<Map<String, Object>> report(
    DateTime from,
    DateTime to, {
    bool? enabled,
  }) async {
    await _ready;
    if (!_disposed && _status == 'unavailable') await _checkStatus();
    if (_disposed || _status != 'available') {
      return {'status': _status, 'enabled': false, 'apps': const []};
    }
    try {
      if (enabled == false) {
        _disablePending = true;
        _stop();
        unawaited(_call<bool>('desktopClear'));
      }
      final store = _store ??= _UsageStore.open(_journal.supportDirectory);
      if (_disablePending || enabled != null) {
        store.setEnabled(enabled ?? false, _now());
        _disablePending = false;
      }
      if (store.enabled) {
        _start();
      } else if (_timer != null) {
        _stop();
      }
      final result = {
        'enabled': _timer != null,
        'failed': _failed,
        ...store.summary(from, to, _now()),
      };
      _failed = false;
      return result;
    } on Exception {
      throw PlatformException(code: 'storage', details: _timer != null);
    }
  }

  bool setLink(String id, {String? areaId, int? planId}) {
    try {
      _flush(_now().millisecondsSinceEpoch);
      return _store?.setLink(id, areaId, planId) ?? false;
    } on Exception {
      return false;
    }
  }

  bool setLimit(Map<String, Object> settings) {
    try {
      _flush(_now().millisecondsSinceEpoch);
      return _store?.setLimit(settings) ?? false;
    } on Exception {
      return false;
    }
  }
}
