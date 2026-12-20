import 'package:material_ui/material_ui.dart';

import '../data/journal_store.dart';
import '../l10n/generated/strings.dart';
import 'app_theme.dart';

Future<void> showAnalyticsSettings(
  BuildContext context,
  JournalStore store,
  Uri? origin,
) => showModalBottomSheet<void>(
  context: context,
  useSafeArea: true,
  isScrollControlled: true,
  constraints: const BoxConstraints(maxWidth: 540),
  backgroundColor: context.palette.raised,
  builder: (_) => _AnalyticsSettings(store, origin),
);

class _AnalyticsSettings extends StatefulWidget {
  const _AnalyticsSettings(this.store, this.origin);
  final JournalStore store;
  final Uri? origin;

  @override
  State<_AnalyticsSettings> createState() => _AnalyticsSettingsState();
}

class _AnalyticsSettingsState extends State<_AnalyticsSettings> {
  bool? _retry;
  // A local-only build can still withdraw consent given in an earlier build.
  late final Uri? _recipient =
      widget.origin ??
      (widget.store.analyticsRecipient.value == null
          ? null
          : Uri.parse(widget.store.analyticsRecipient.value!));

  void _change(bool enabled) {
    final origin = _recipient;
    if (origin == null || (enabled && widget.origin == null)) return;
    try {
      widget.store.setAnalyticsEnabled(origin, enabled);
      setState(() => _retry = null);
    } on Object {
      setState(() => _retry = enabled);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final origin = _recipient;
    final enabled = origin != null && widget.store.analyticsEnabled(origin);
    final body = TextStyle(
      color: context.palette.muted,
      fontSize: 15,
      height: 1.45,
    );
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      s.analyticsTitle,
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: s.close,
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            Text(
              s.analyticsLocal,
              style: body.copyWith(color: context.palette.mint),
            ),
            Text(s.analyticsReport, style: body),
            if (origin != null && (widget.origin != null || enabled))
              Text(
                origin.origin,
                textDirection: TextDirection.ltr,
                textAlign: Directionality.of(context) == TextDirection.rtl
                    ? TextAlign.right
                    : TextAlign.left,
                style: body.copyWith(color: context.palette.accent),
              ),
            Text(s.analyticsRetention, style: body),
            if (widget.origin == null)
              Text(s.analyticsUnavailable, style: body),
            if (widget.origin != null || enabled)
              Text(s.analyticsChoice, style: body),
            if (_retry case final enabled?)
              Semantics(
                liveRegion: true,
                child: Column(
                  children: [
                    Text(
                      s.planError,
                      style: body.copyWith(color: context.palette.danger),
                    ),
                    TextButton(
                      onPressed: () => _change(enabled),
                      child: Text(s.retry),
                    ),
                  ],
                ),
              ),
            Material(
              color: context.palette.surface,
              borderRadius: BorderRadius.circular(16),
              clipBehavior: Clip.antiAlias,
              child: SwitchListTile.adaptive(
                key: const ValueKey('analytics-enabled'),
                title: Text(
                  s.analyticsToggle,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                minVerticalPadding: 12,
                activeTrackColor: context.palette.accent,
                value: enabled,
                onChanged: _retry == null && (widget.origin != null || enabled)
                    ? _change
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
