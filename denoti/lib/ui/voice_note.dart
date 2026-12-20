import 'dart:async';

import 'package:flutter/services.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../l10n/generated/strings.dart';
import 'app_theme.dart';
import 'protection.dart';

part 'voice_controls.dart';

const voiceChannel = MethodChannel('app.denoti.journal/voice');
typedef VoiceClip = ({Uint8List bytes, int durationMs});

Future<VoiceClip?> showVoiceNote(
  BuildContext context,
  DateTime day, {
  Uint8List? initial,
  int durationMs = 0,
  bool readOnly = false,
}) {
  FocusManager.instance.primaryFocus?.unfocus();
  return showModalBottomSheet<VoiceClip>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    enableDrag: false,
    constraints: const BoxConstraints(maxWidth: 540),
    backgroundColor: context.palette.background,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(context.palette.radius),
      ),
    ),
    builder: (_) => _VoiceNote(day, initial, durationMs, readOnly),
  );
}

class _VoiceNote extends StatefulWidget {
  const _VoiceNote(this.day, this.initial, this.durationMs, this.readOnly);

  final DateTime day;
  final Uint8List? initial;
  final int durationMs;
  final bool readOnly;

  @override
  State<_VoiceNote> createState() => _VoiceNoteState();
}

enum _Mode { idle, recording, paused, playing, playbackPaused }

class _VoiceNoteState extends State<_VoiceNote> {
  _Mode _mode = _Mode.idle;
  final _levels = <double>[];
  bool _take = false, _busy = false, _closed = false;
  bool _attaching = false;
  bool _startingPlayback = false;
  ProtectionController? _access;
  String? _error;
  Timer? _meter;
  int _revision = 0, _position = 0;
  late int _duration = widget.durationMs;

  bool get _playing => _mode == _Mode.playing;
  bool get _recording => _mode == _Mode.recording;
  bool get _preview => _playing || _mode == _Mode.playbackPaused;

  @override
  void initState() {
    super.initState();
    voiceChannel.setMethodCallHandler(_event);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final access = context
        .dependOnInheritedWidgetOfExactType<ProtectionScope>()
        ?.notifier;
    if (access == _access) return;
    _access?.removeListener(_protectPlayback);
    _access = access;
    // A hidden app may not paint another frame until it becomes visible.
    access?.addListener(_protectPlayback);
    _protectPlayback();
  }

  void _protectPlayback() {
    if (_closed ||
        _access?.blocked != true ||
        (!_playing && !_startingPlayback)) {
      return;
    }
    _meter?.cancel();
    _revision++;
    _startingPlayback = false;
    _mode = _Mode.playbackPaused;
    unawaited(_pauseForPrivacy());
  }

  Future<void> _pauseForPrivacy() async {
    try {
      await voiceChannel.invokeMethod<void>('pausePlayback');
    } on Object {
      // Stopping the player preserves an unsaved recording.
      if (_closed) return;
      try {
        await voiceChannel.invokeMethod<void>('stopPlayback');
      } on Object {
        if (!_take && !_closed) await _cancelSession();
      }
      if (!_closed) {
        setState(() => _mode = _take ? _Mode.paused : _Mode.idle);
      }
    }
  }

  @override
  void dispose() {
    _release();
    super.dispose();
  }

  void _release() {
    if (_closed) return;
    _closed = true;
    _access?.removeListener(_protectPlayback);
    _meter?.cancel();
    voiceChannel.setMethodCallHandler(null);
    unawaited(_cancelSession());
  }

  Future<void> _cancelSession() async {
    try {
      await voiceChannel.invokeMethod<void>('cancel');
    } on Object {
      // Cleanup is best effort when a platform channel has been detached.
    }
  }

  Future<void> _event(MethodCall event) async {
    if (_closed) return;
    switch (event.method) {
      case 'playbackEnded':
        _mode = _take ? _Mode.paused : _Mode.idle;
        _position = 0;
      case 'interrupted':
        if (_preview) {
          _mode = _Mode.playbackPaused;
        } else if (_take) {
          _mode = _Mode.paused;
          _error = 'interrupted';
        }
      case 'error':
        _error = (event.arguments as Map?)?['code'] as String? ?? 'failed';
        _mode = _take ? _Mode.paused : _Mode.idle;
      default:
        return;
    }
    _meter?.cancel();
    setState(() {});
    if (!_busy) await _refresh(++_revision);
  }

  // Poll native time only while running. A late meter sample must never
  // restore the previous state after a pause, interruption or stop.
  Future<void> _refresh(int revision) async {
    if (_closed || revision != _revision) return;
    try {
      final status = await voiceChannel
          .invokeMapMethod<String, dynamic>('status')
          .timeout(const Duration(seconds: 3));
      if (_closed || revision != _revision || status == null) return;
      final mode = _Mode.values.byName(status['state'] as String);
      final elapsed = status['positionMs'] as int;
      final duration = status['durationMs'] as int;
      final level = (status['level'] as num?)?.toDouble() ?? 0;
      setState(() {
        _mode = mode;
        if (_recording || mode == _Mode.paused) _take = true;
        if (mode == _Mode.idle) _take = false;
        _position = elapsed;
        _duration = _take ? duration : widget.durationMs;
        if (_recording || (_playing && !_take)) {
          _levels.add(level.clamp(0.0, 1.0));
          if (_levels.length > _barCount) _levels.removeAt(0);
        }
      });
      if (_playing || _recording) {
        _meter = Timer(
          const Duration(milliseconds: 140),
          () => _refresh(revision),
        );
      }
    } on Object {
      if (_closed || revision != _revision) return;
      setState(() => _error ??= 'failed');
    }
  }

  Future<void> _run(
    Future<void> Function() command, {
    bool attaching = false,
  }) async {
    if (_busy || _closed) return;
    _meter?.cancel();
    final revision = ++_revision;
    setState(() {
      _busy = true;
      _attaching = attaching;
      if (attaching) _mode = _Mode.paused;
      _error = null;
    });
    try {
      await command();
    } on PlatformException catch (e) {
      _error = e.code;
    } on MissingPluginException {
      _error = 'unavailable';
    } on Object {
      _error = 'failed';
    } finally {
      if (!_closed) {
        // finish pauses capture before encoding. Keep the take available
        // for another attempt even if the platform cannot report status.
        if (!attaching) {
          if (_error != null) setState(() {});
          await _refresh(revision);
        }
        _startingPlayback = false;
        if (!_closed) {
          setState(() {
            _busy = false;
            _attaching = false;
          });
        }
      }
    }
  }

  Future<bool> _canDiscard() async {
    if (_playing) await voiceChannel.invokeMethod<void>('pausePlayback');
    if (!_take) return true;
    if (_recording) await voiceChannel.invokeMethod<void>('pause');
    if (!mounted || _closed) return false;
    final s = Strings.of(context);
    return await showDialog<bool>(
          context: context,
          builder: (dialog) => AlertDialog(
            backgroundColor: dialog.palette.surface,
            scrollable: true,
            title: Text(s.mediaDiscardTitle),
            content: Text(s.mediaDiscardHint),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialog, false),
                child: Text(s.cancel),
              ),
              TextButton(
                key: const ValueKey('voice-discard'),
                onPressed: () => Navigator.pop(dialog, true),
                child: Text(
                  s.mediaDiscard,
                  style: TextStyle(color: dialog.palette.pink),
                ),
              ),
            ],
          ),
        ) ??
        false;
  }

  void _close() {
    if (_busy || _closed) return;
    if (!_take) {
      Navigator.pop(context);
      return;
    }
    _run(() async {
      if (await _canDiscard() && mounted && !_closed) Navigator.pop(context);
    });
  }

  void _start() => _run(() async {
    if (!await _canDiscard() || _closed) return;
    if (_take || _preview) await voiceChannel.invokeMethod<void>('cancel');
    if (_closed) return;
    _levels.clear();
    await voiceChannel.invokeMethod<void>('start');
    _take = true;
    _mode = _Mode.recording;
  });

  void _play() {
    if (_access?.blocked == true) return;
    _run(() async {
      if (_playing) {
        await voiceChannel.invokeMethod<void>('pausePlayback');
      } else {
        _startingPlayback = true;
        await voiceChannel.invokeMethod<void>('play', {
          if (!_take && !_preview) 'bytes': widget.initial,
          'positionMs': _preview ? _position : 0,
        });
        // A pending player may finish loading after the lock and unlock.
        if (!_closed && !_startingPlayback) await _pauseForPrivacy();
      }
    });
  }

  void _toggleRecording() => _run(() async {
    if (_preview) await voiceChannel.invokeMethod<void>('stopPlayback');
    if (!_closed) {
      await voiceChannel.invokeMethod<void>(_recording ? 'pause' : 'resume');
    }
  });

  void _attach() => _run(() async {
    final clip = await voiceChannel
        .invokeMapMethod<String, dynamic>('finish')
        .timeout(const Duration(minutes: 1));
    final bytes = clip?['bytes'];
    final duration = clip?['durationMs'];
    if (bytes is! Uint8List ||
        bytes.isEmpty ||
        duration is! int ||
        duration <= 0) {
      throw const FormatException('Invalid recording');
    }
    if (mounted && !_closed) {
      Navigator.pop<VoiceClip>(context, (bytes: bytes, durationMs: duration));
    }
  }, attaching: true);

  @override
  Widget build(BuildContext context) => PopScope<VoiceClip>(
    canPop: !_busy && !_take,
    onPopInvokedWithResult: (popped, _) {
      if (popped) {
        _release();
      } else {
        _close();
      }
    },
    child: SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: _sheet(Strings.of(context)),
      ),
    ),
  );
}
