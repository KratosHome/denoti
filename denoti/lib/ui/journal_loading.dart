import 'package:flutter/scheduler.dart' show Ticker, TickerCallback;
import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';
import 'journal_loading_art.dart';

/// The same stroke continues from startup into the protected navigator.
class JournalTransition extends StatefulWidget {
  const JournalTransition({
    super.key,
    this.waiting = true,
    this.obscured = false,
  });

  final bool waiting;
  final bool obscured;

  @override
  State<JournalTransition> createState() => _JournalTransitionState();
}

class _JournalTransitionState extends State<JournalTransition>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  static const _launch = Duration(milliseconds: 560);
  static const _resume = Duration(milliseconds: 220);
  static const _maxStep = Duration(milliseconds: 50);
  late final _progress = AnimationController(vsync: this, duration: _launch);
  // Finish the stroke before fading the last frame out.
  late final _stroke = _progress.drive(
    CurveTween(curve: const Interval(0, .8)),
  );
  bool _backgrounded = false;
  bool _reduceMotion = false;
  Duration? _lastTick;
  Duration _played = Duration.zero;

  // The warm-up timestamp can predate the first vsync by the entire
  // animation. Start on that tick and limit jumps after a slow frame.
  @override
  Ticker createTicker(TickerCallback onTick) => super.createTicker((elapsed) {
    final delta = elapsed - (_lastTick ?? elapsed);
    _lastTick = elapsed;
    _played += delta > _maxStep ? _maxStep : delta;
    onTick(_played);
  });

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion =
        MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.reduceMotionOf(context);
    if (_reduceMotion) {
      _progress.value = 1;
    } else if (Theme.of(context).platform != TargetPlatform.iOS ||
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
      _play();
    }
  }

  @override
  void didUpdateWidget(JournalTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.waiting && !oldWidget.waiting && !_reduceMotion) {
      _progress.duration = _launch;
      _progress.reset();
      _play();
    }
  }

  void _play() {
    if (_reduceMotion || _progress.isAnimating || _progress.isCompleted) return;
    _lastTick = null;
    _played = Duration.zero;
    _progress.forward().then((_) {
      if (mounted && !widget.waiting) setState(() {});
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _backgrounded = true;
    } else if (state == AppLifecycleState.resumed) {
      // An inactive-only interruption (e.g. Face ID) isn't a new launch.
      if (_backgrounded && !_reduceMotion && !_progress.isDismissed) {
        _progress.duration = _resume;
        setState(_progress.reset);
      }
      _backgrounded = false;
      _play();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.obscured) {
      return const BlockSemantics(
        child: JournalLoading(progress: AlwaysStoppedAnimation(0)),
      );
    }
    if (widget.waiting) return JournalLoading(progress: _stroke);
    if (_progress.isCompleted) return const SizedBox.shrink();

    // A ready screen receives the very first tap, even mid-transition.
    final fadeStart = _progress.duration == _resume ? .60 : .76;
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => setState(() => _progress.value = 1),
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: FadeTransition(
            opacity: ReverseAnimation(
              _progress.drive(CurveTween(curve: Interval(fadeStart, 1))),
            ),
            child: JournalLoading(progress: _stroke),
          ),
        ),
      ),
    );
  }
}

class JournalLoading extends StatelessWidget {
  const JournalLoading({super.key, required this.progress});

  final Animation<double> progress;

  @override
  Widget build(BuildContext context) {
    final theme = context.palette;
    return ColoredBox(
      color: theme.background,
      child: Center(
        child: Semantics(
          label: 'Denoti',
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: RepaintBoundary(
              child: CustomPaint(
                size: JournalLoadingArt.size,
                painter: JournalLoadingArt(theme: theme, progress: progress),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
