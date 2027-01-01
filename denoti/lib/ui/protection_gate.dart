import 'package:material_ui/material_ui.dart';

import '../l10n/generated/strings.dart';
import '../startup_trace.dart';
import 'journal_loading.dart';
import 'protection.dart';
import 'protection_page.dart';

/// The journal navigator (including any modal and unsaved draft) stays mounted
/// after first unlock. The login navigator never shares an overlay with it.
class ProtectionGate extends StatelessWidget {
  const ProtectionGate({
    super.key,
    required this.loadingKey,
    required this.child,
  });
  final Key loadingKey;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final access = ProtectionScope.of(context);
    final s = Strings.of(context);
    // A visible iOS snapshot must not resume background work or accept input.
    final preview = access.obscured && access.allowsSwitcherPreview;
    final showLock = access.locked && !access.failed && !access.loading;
    if (showLock && !access.obscured && !access.hasOpened) {
      startupTrace?.afterFrame(context, StartupEvent.lockFrame);
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        if (access.hasOpened)
          Offstage(
            offstage: access.blocked && !preview,
            child: IgnorePointer(
              ignoring: preview,
              child: ExcludeFocus(
                excluding: access.blocked,
                child: TickerMode(enabled: !access.blocked, child: child),
              ),
            ),
          ),
        if (access.failed)
          Scaffold(
            body: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.lock_outline_rounded, size: 42),
                      const SizedBox(height: 16),
                      Text(s.protectError, textAlign: TextAlign.center),
                      const SizedBox(height: 20),
                      FilledButton(
                        onPressed: access.load,
                        child: Text(s.retry),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        if (showLock)
          HeroControllerScope.none(
            child: Navigator(
              key: ValueKey(access.generation),
              onGenerateRoute: (_) =>
                  MaterialPageRoute<void>(builder: (_) => const LockScreen()),
            ),
          ),
        Offstage(
          offstage: preview,
          child: JournalTransition(
            key: loadingKey,
            waiting: access.loading,
            obscured: access.obscured,
          ),
        ),
      ],
    );
  }
}
