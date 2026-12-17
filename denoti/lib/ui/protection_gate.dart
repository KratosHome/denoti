import 'package:material_ui/material_ui.dart';

import '../l10n/generated/strings.dart';
import 'protection.dart';
import 'protection_page.dart';

/// The journal navigator (including any modal and unsaved draft) stays mounted
/// after first unlock. The login navigator never shares an overlay with it.
class ProtectionGate extends StatelessWidget {
  const ProtectionGate({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final access = ProtectionScope.of(context);
    final s = Strings.of(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        if (access.hasOpened)
          Offstage(
            offstage: access.blocked,
            child: ExcludeFocus(
              excluding: access.blocked,
              child: TickerMode(enabled: !access.blocked, child: child),
            ),
          ),
        if (access.loading)
          const ColoredBox(
            color: Color(0xff0c1020),
            child: Center(child: CircularProgressIndicator()),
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
        if (access.locked && !access.failed && !access.loading)
          HeroControllerScope.none(
            child: Navigator(
              key: ValueKey(access.generation),
              onGenerateRoute: (_) =>
                  MaterialPageRoute<void>(builder: (_) => const LockScreen()),
            ),
          ),
        if (access.obscured)
          const BlockSemantics(
            child: ColoredBox(
              color: Color(0xff0c1020),
              child: Center(
                child: Icon(
                  Icons.lock_outline_rounded,
                  size: 44,
                  color: Color(0xffc2b0ff),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
