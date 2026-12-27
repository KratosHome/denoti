import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';
import 'journal_loading_art.dart';

/// Only mounted while the app is waiting for storage or the initial lock check.
class JournalLoading extends StatefulWidget {
  const JournalLoading({super.key});

  @override
  State<JournalLoading> createState() => _JournalLoadingState();
}

class _JournalLoadingState extends State<JournalLoading>
    with SingleTickerProviderStateMixin {
  late final _progress = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1070),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.reduceMotionOf(context)) {
      _progress.value = 1;
    } else if (_progress.isDismissed && !_progress.isAnimating) {
      _progress.forward();
    }
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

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
                painter: JournalLoadingArt(theme: theme, progress: _progress),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
