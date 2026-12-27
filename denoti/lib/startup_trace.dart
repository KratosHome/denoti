import 'dart:async';
import 'dart:developer' as developer;
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

final startupTrace =
    const bool.fromEnvironment('DENOTI_STARTUP_TRACE') && Platform.isIOS
    ? StartupTrace()
    : null;

enum StartupEvent {
  dartMain,
  bindingReady,
  pathStart,
  pathEnd,
  dbStart,
  dbEnd,
  statusStart,
  statusEnd,
  firstFrame,
  welcomeFrame,
  coverFrame,
  startTap,
  dayFrame,
  lockFrame,
  startupError,
}

/// One foreground launch per process. Only fixed event names and times cross
/// the channel. The binding must exist before the first message is sent.
class StartupTrace {
  StartupTrace() {
    developer.Timeline.instantSync(StartupEvent.dartMain.name);
  }

  static const _channel = OptionalMethodChannel('app.denoti.journal/startup');
  final _mainUs = DateTime.now().microsecondsSinceEpoch;
  final _clock = Stopwatch()..start();
  final _sent = <StartupEvent>{};

  void attach() {
    if (!_sent.add(StartupEvent.dartMain)) return;
    final bindingUs = _clock.elapsedMicroseconds;
    unawaited(_send(StartupEvent.dartMain, _mainUs));
    mark(StartupEvent.bindingReady, bindingUs);
    unawaited(
      WidgetsBinding.instance.waitUntilFirstFrameRasterized.then(
        (_) => mark(StartupEvent.firstFrame),
      ),
    );
  }

  bool get _finished =>
      _sent.contains(StartupEvent.startupError) ||
      _sent.contains(StartupEvent.dayFrame) ||
      _sent.contains(StartupEvent.lockFrame);

  void afterFrame(BuildContext context, StartupEvent event) {
    if (_finished || _sent.contains(event)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) mark(event);
    });
  }

  void mark(StartupEvent event, [int? elapsedUs]) {
    if (_finished && event != StartupEvent.firstFrame) return;
    if (!_sent.add(event)) return;
    final us = elapsedUs ?? _clock.elapsedMicroseconds;
    developer.Timeline.instantSync(event.name);
    unawaited(_send(event, us));
  }

  Future<void> _send(StartupEvent event, int us) async {
    try {
      await _channel.invokeMethod<void>(event.name, us);
    } on PlatformException {
      // Diagnostics must never gate startup or retries.
    }
  }
}
