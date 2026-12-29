import 'package:material_ui/material_ui.dart';

import '../l10n/generated/strings.dart';
import 'app_theme.dart';
import 'holiday_themes.dart';
import 'tabs.dart';

/// Reserve space above the tabs so the last list item stays reachable.
/// Keep the journal at the same element path when starting or ending a preview.
class HolidayPreviewFrame extends StatelessWidget {
  const HolidayPreviewFrame({
    super.key,
    required this.child,
    required this.keyboard,
  });
  final Widget child;
  final bool keyboard;

  @override
  Widget build(BuildContext context) {
    final controls = HolidayControls.maybeOf(context);
    final preview = controls?.preview;
    final s = Strings.of(context);
    final p = context.palette;
    return Column(
      children: [
        Expanded(child: child),
        if (preview != null && !keyboard)
          SafeArea(
            top: false,
            bottom: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                8,
                20,
                JournalTabs.bottomExtent(context) + 10,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: 526,
                  maxHeight: MediaQuery.sizeOf(context).height * .32,
                ),
                child: Material(
                  color: p.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                    side: BorderSide(color: p.border),
                  ),
                  child: SingleChildScrollView(
                    primary: false,
                    padding: const EdgeInsetsDirectional.fromSTEB(14, 8, 10, 8),
                    child: LayoutBuilder(
                      builder: (context, box) {
                        final label = Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.holidayPreview,
                              style: TextStyle(
                                color: p.muted,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              preview.label(s),
                              style: TextStyle(
                                color: p.text,
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        );
                        final button = FilledButton(
                          key: const ValueKey('holiday-end-preview'),
                          onPressed: () => controls!.onPreview(null),
                          style: FilledButton.styleFrom(
                            foregroundColor: p.onAccent,
                            backgroundColor: p.accent,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            minimumSize: const Size(0, 46),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            s.holidayEndPreview,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        );
                        if (box.maxWidth < 270 ||
                            MediaQuery.textScalerOf(context).scale(14) > 20) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: 6,
                            children: [label, button],
                          );
                        }
                        return Row(
                          spacing: 8,
                          children: [
                            Expanded(flex: 4, child: label),
                            Flexible(
                              flex: 6,
                              child: Align(
                                alignment: AlignmentDirectional.centerEnd,
                                heightFactor: 1,
                                child: button,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
