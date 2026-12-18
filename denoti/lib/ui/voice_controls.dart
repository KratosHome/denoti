part of 'voice_note.dart';

const _ink = Color(0xff211a3f);
const _accent = Color(0xffc2b0ff);
const _rose = Color(0xffffa1c2);
const _muted = Color(0xffbdc4dd);
const _tile = Color(0xff1a2036);
const _barCount = 53;
const _label = TextStyle(fontSize: 15, fontWeight: FontWeight.w700);
const _caption = TextStyle(fontSize: 14, color: _muted, height: 1.45);

String _time(int millis) {
  final seconds = millis ~/ 1000;
  return '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';
}

String _problem(Strings s, String? code) => switch (code) {
  'denied' => s.voicePermission,
  'interrupted' => s.voiceInterrupted,
  'limit' => s.voiceLimit,
  'tooShort' => s.voiceTooShort,
  'noSpace' => s.mediaNoSpace,
  'unavailable' => s.voiceUnavailable,
  _ => s.voiceError,
};

extension on _VoiceNoteState {
  Widget _sheet(Strings s) => LayoutBuilder(
    builder: (context, bounds) {
      final compact = bounds.maxHeight < 720;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                20,
                compact ? 8 : 14,
                20,
                widget.readOnly ? 20 : 8,
              ),
              child: _controls(s, compact: compact),
            ),
          ),
          if (_error != null)
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: bounds.maxHeight * .3),
              child: SingleChildScrollView(
                primary: false,
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    _problem(s, _error),
                    key: const ValueKey('voice-error'),
                    style: _caption.copyWith(color: _rose),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          if (!widget.readOnly)
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: bounds.maxHeight * .45),
              child: SingleChildScrollView(
                primary: false,
                padding: EdgeInsets.fromLTRB(20, 8, 20, compact ? 10 : 20),
                child: _button(
                  'attach',
                  _attaching ? s.notesSaving : s.mediaAttach,
                  Icons.attach_file_rounded,
                  _take ? _attach : null,
                  primary: true,
                ),
              ),
            ),
        ],
      );
    },
  );

  Widget _controls(Strings s, {required bool compact}) {
    final saved = !_take && widget.initial != null;
    final playable = saved || _take;
    final limit = _duration >= 600000 || _error == 'limit';
    final playLabel = _playing ? s.voicePausePlay : s.voicePlay;
    final playIcon = _playing ? Icons.pause_rounded : Icons.play_arrow_rounded;
    final (id, action, icon, perform) = switch ((_recording, _take, saved)) {
      (true, _, _) => (
        'pause',
        s.voicePause,
        Icons.pause_rounded,
        _toggleRecording,
      ),
      (_, true, _) when !limit => (
        'resume',
        s.voiceResume,
        Icons.mic_rounded,
        _toggleRecording,
      ),
      (_, true, _) || (_, _, true) => (
        _playing ? 'pause-play' : 'play',
        playLabel,
        playIcon,
        _play,
      ),
      _ => ('start', s.voiceStart, Icons.mic_rounded, _start),
    };
    final status = switch (_mode) {
      _Mode.recording => s.voiceRecording,
      _Mode.paused => s.voicePaused,
      _Mode.playing => s.voicePlaying,
      _Mode.playbackPaused => s.paused,
      _Mode.idle => action,
    };
    final tint = _recording ? _rose : _accent;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            IconButton.filledTonal(
              key: const ValueKey('voice-close'),
              tooltip: s.close,
              style: IconButton.styleFrom(
                foregroundColor: _muted,
                backgroundColor: _tile,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: _busy ? null : _close,
              icon: const Icon(Icons.close_rounded),
            ),
            Expanded(
              child: Text(
                s.voiceTitle,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(
              width: 44,
              child: Icon(Icons.mic_none_rounded, color: _accent),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          '${DateFormat.MMMMd(s.localeName).format(widget.day)}  ·  ${s.myDay}',
          textAlign: TextAlign.center,
          style: _caption,
        ),
        SizedBox(height: compact ? 14 : 30),
        Center(
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: tint.withValues(alpha: .06),
            ),
            child: Padding(
              padding: EdgeInsets.all(compact ? 9 : 18),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: tint.withValues(alpha: .14),
                ),
                child: Padding(
                  padding: EdgeInsets.all(compact ? 8 : 14),
                  child: IconButton.filled(
                    key: ValueKey('voice-$id'),
                    tooltip: action,
                    onPressed: _busy || (!playable && widget.readOnly)
                        ? null
                        : perform,
                    style: IconButton.styleFrom(
                      foregroundColor: _ink,
                      backgroundColor: tint,
                      fixedSize: const Size.square(70),
                    ),
                    icon: Icon(icon, size: 36),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            _preview
                ? '${_time(_position)} / ${_time(_duration)}'
                : _time(_duration),
            key: const ValueKey('voice-timer'),
            textDirection: TextDirection.ltr,
            style: TextStyle(
              fontSize: _preview ? 32 : 45,
              height: 1.3,
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          status,
          style: _label.copyWith(color: tint),
          textAlign: TextAlign.center,
        ),
        Padding(
          padding: EdgeInsets.symmetric(
            vertical: compact ? 14 : 22,
            horizontal: 14,
          ),
          child: CustomPaint(
            key: const ValueKey('voice-levels'),
            size: Size.fromHeight(compact ? 40 : 66),
            painter: _Waveform(
              List.of(_levels),
              _preview && _duration > 0 ? _position / _duration : null,
              tint,
            ),
          ),
        ),
        if (_take && !limit) ...[
          if (!_recording)
            _button(
              _playing ? 'pause-play' : 'play',
              playLabel,
              playIcon,
              _play,
            ),
          TextButton(
            key: ValueKey(
              _recording ? 'voice-pause-label' : 'voice-resume-label',
            ),
            onPressed: _busy ? null : _toggleRecording,
            child: Text(action, textAlign: TextAlign.center),
          ),
        ],
        if (playable && !_recording && !widget.readOnly)
          TextButton.icon(
            key: const ValueKey('voice-redo'),
            onPressed: _busy ? null : _start,
            icon: const Icon(Icons.replay_rounded, size: 19),
            label: Text(s.voiceRedo, textAlign: TextAlign.center),
          ),
        if (!widget.readOnly) ...[
          const SizedBox(height: 8),
          Text(s.voiceHint, style: _caption, textAlign: TextAlign.center),
        ],
      ],
    );
  }

  Widget _button(
    String id,
    String text,
    IconData icon,
    VoidCallback? onPressed, {
    bool primary = false,
  }) {
    final saving = primary && _attaching;
    return FilledButton.icon(
      key: ValueKey('voice-$id'),
      onPressed: _busy ? null : onPressed,
      icon: saving
          ? const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(
                key: ValueKey('voice-attaching'),
                color: _ink,
                strokeWidth: 2,
              ),
            )
          : Icon(icon, size: 20),
      label: Semantics(
        liveRegion: saving,
        child: Text(text, textAlign: TextAlign.center),
      ),
      style: FilledButton.styleFrom(
        backgroundColor: primary ? _accent : const Color(0xff2c294a),
        foregroundColor: primary ? _ink : _accent,
        disabledBackgroundColor: saving ? _accent : null,
        disabledForegroundColor: saving ? _ink : null,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: _label.copyWith(fontFamily: 'Manrope'),
      ),
    );
  }
}

class _Waveform extends CustomPainter {
  const _Waveform(this.samples, this.progress, this.tint);

  final List<double> samples;
  final double? progress;
  final Color tint;

  @override
  void paint(Canvas canvas, Size size) {
    final step = size.width / _barCount;
    final paint = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = step * .59;
    final center = size.height / 2;
    for (var i = 0; i < _barCount; i++) {
      final j = i - (_barCount - samples.length);
      final level = j < 0 ? 0.0 : samples[j];
      final half = 1 + (center - 4) * level;
      final x = (i + .5) * step;
      paint.color = progress != null && i / _barCount < progress!
          ? _rose
          : tint.withValues(alpha: j < 0 ? .35 : .95);
      canvas.drawLine(
        Offset(x, center - half),
        Offset(x, center + half),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_Waveform oldDelegate) =>
      oldDelegate.samples != samples ||
      oldDelegate.progress != progress ||
      oldDelegate.tint != tint;
}
