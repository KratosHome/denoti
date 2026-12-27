import 'package:material_ui/material_ui.dart';

import '../l10n/generated/strings.dart';
import 'app_theme.dart';

extension ThemeLabel on AppTheme {
  String label(Strings s) => switch (this) {
    AppTheme.orbit => s.themeOrbit,
    AppTheme.porcelain => s.themePorcelain,
    AppTheme.shchedryk => s.themeShchedryk,
    AppTheme.afterglow => s.themeAfterglow,
    AppTheme.matcha => s.themeMatcha,
  };
}

Future<void> showThemePicker(BuildContext context) async {
  final selected = await showModalBottomSheet<AppTheme>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
    ),
    clipBehavior: Clip.antiAlias,
    constraints: const BoxConstraints(maxWidth: 540),
    builder: (context) => Material(
      color: context.palette.background,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * .82,
        ),
        child: const _ThemePicker(),
      ),
    ),
  );
  if (!context.mounted || selected == null) return;
  final scope = ThemeScope.of(context);
  if (selected == scope.selected) return;
  try {
    scope.onChange(selected);
  } on Object {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(Strings.of(context).planError)));
  }
}

class _ThemePicker extends StatelessWidget {
  const _ThemePicker();

  static const _rows = [
    [AppTheme.shchedryk],
    [AppTheme.orbit, AppTheme.porcelain],
    [AppTheme.afterglow, AppTheme.matcha],
  ];

  @override
  Widget build(BuildContext context) {
    final scope = ThemeScope.of(context);
    final p = scope.activePalette;
    final s = Strings.of(context);
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        key: const ValueKey('theme-picker'),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 47),
        child: LayoutBuilder(
          builder: (context, box) {
            final narrow =
                box.maxWidth < 272 ||
                MediaQuery.textScalerOf(context).scale(15) > 21;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 14,
              children: [
                Column(
                  spacing: 17,
                  children: [
                    Container(
                      width: 44,
                      height: 5,
                      decoration: BoxDecoration(
                        color: p.muted.withValues(alpha: .6),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    Row(
                      spacing: 10,
                      children: [
                        Expanded(
                          child: Semantics(
                            header: true,
                            child: Text(
                              s.themeTitle,
                              style: TextStyle(
                                color: p.text,
                                fontWeight: FontWeight.w800,
                                fontSize: 23,
                              ),
                            ),
                          ),
                        ),
                        IconButton(
                          key: const ValueKey('theme-close'),
                          tooltip: s.close,
                          onPressed: () => Navigator.pop(context),
                          style: IconButton.styleFrom(
                            backgroundColor: p.raised,
                            foregroundColor: p.text,
                            minimumSize: const Size.square(48),
                          ),
                          icon: const Icon(Icons.close_rounded, size: 21),
                        ),
                      ],
                    ),
                  ],
                ),
                if (scope.onLocalThemeChanged case final change?)
                  _LocalThemeSwitch(
                    value: scope.localThemeEnabled,
                    onChanged: change,
                  ),
                for (final row in _rows)
                  if (narrow || row.length == 1)
                    for (final theme in row) _Preview(theme)
                  else
                    IntrinsicHeight(
                      child: Row(
                        spacing: 14,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final theme in row)
                            Expanded(child: _Preview(theme)),
                        ],
                      ),
                    ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _LocalThemeSwitch extends StatefulWidget {
  const _LocalThemeSwitch({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  State<_LocalThemeSwitch> createState() => _LocalThemeSwitchState();
}

class _LocalThemeSwitchState extends State<_LocalThemeSwitch> {
  bool _failed = false;

  void _change(bool value) {
    try {
      widget.onChanged(value);
      if (_failed) setState(() => _failed = false);
    } on Object {
      setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final p = context.palette;
    return SwitchListTile.adaptive(
      key: const ValueKey('theme-local-only'),
      contentPadding: EdgeInsets.zero,
      value: widget.value,
      onChanged: _change,
      title: Text(
        s.themeLocalOnly,
        style: TextStyle(color: p.text, fontWeight: FontWeight.w700),
      ),
      subtitle: Semantics(
        liveRegion: _failed,
        child: Text(
          _failed
              ? s.saveError
              : widget.value
              ? s.themeLocalHint
              : s.themeSharedHint,
          style: TextStyle(color: _failed ? p.danger : p.muted),
        ),
      ),
    );
  }
}

class _Preview extends StatelessWidget {
  const _Preview(this.theme);
  final AppTheme theme;

  @override
  Widget build(BuildContext context) {
    final selected = theme == context.selectedTheme;
    final featured = theme == AppTheme.shchedryk;
    final name = theme.label(Strings.of(context));
    final badge = selected
        ? DecoratedBox(
            decoration: BoxDecoration(
              color: theme.accent,
              shape: BoxShape.circle,
            ),
            child: SizedBox.square(
              dimension: 26,
              child: Icon(Icons.check_rounded, size: 18, color: theme.onAccent),
            ),
          )
        : null;
    final swatches = Wrap(
      spacing: 7,
      runSpacing: 4,
      children: [
        for (final color in [
          theme.accent,
          featured ? theme.pink : theme.softAccent,
          theme.muted,
          theme.text,
        ])
          DecoratedBox(
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: const SizedBox.square(dimension: 12),
          ),
      ],
    );
    final caption = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: featured ? 13 : 3,
      children: [
        Text(
          name,
          style: featured
              ? theme.pageTitle(22, height: 32 / 22)
              : TextStyle(
                  color: theme.text,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  height: 24 / 15,
                ),
        ),
        if (featured)
          swatches
        else
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 26),
            child: Row(
              spacing: 4,
              children: [
                Expanded(child: swatches),
                ?badge,
              ],
            ),
          ),
      ],
    );

    return Semantics(
      button: true,
      selected: selected,
      label: name,
      child: Material(
        color: theme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: selected
              ? BorderSide(color: theme.accent, width: 3)
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: ValueKey('theme-${theme.name}'),
          onTap: () => Navigator.pop(context, theme),
          child: ExcludeSemantics(
            child: featured
                ? _HolidayBanner(caption: caption, badge: badge)
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Ink.image(
                        image: AssetImage(theme.headerAsset),
                        onImageError: (_, _) {},
                        height: 73,
                        fit: BoxFit.cover,
                      ),
                      Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          12,
                          9,
                          10,
                          10,
                        ),
                        child: caption,
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _HolidayBanner extends StatelessWidget {
  const _HolidayBanner({required this.caption, required this.badge});

  final Widget caption;
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    const theme = AppTheme.shchedryk;
    final sky = theme.sky;
    final largeText = MediaQuery.textScalerOf(context).scale(22) > 30;
    return Ink(
      decoration: BoxDecoration(
        image: theme.headerDecoration(
          alignment: AlignmentDirectional.centerEnd,
          matchTextDirection: true,
        ),
      ),
      child: Ink(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: AlignmentDirectional.centerStart,
            end: AlignmentDirectional.centerEnd,
            colors: [
              sky,
              sky.withValues(alpha: .96),
              sky.withValues(alpha: largeText ? .75 : 0),
            ],
            stops: largeText ? const [0, .27, 1] : const [0, .27, .59],
          ),
        ),
        child: Stack(
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 138),
              child: Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  16,
                  16,
                  largeText ? 46 : 16,
                  16,
                ),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  heightFactor: 1,
                  child: FractionallySizedBox(
                    widthFactor: largeText ? 1 : .48,
                    alignment: AlignmentDirectional.centerStart,
                    child: caption,
                  ),
                ),
              ),
            ),
            if (badge != null)
              PositionedDirectional(top: 9, end: 10, child: badge!),
          ],
        ),
      ),
    );
  }
}
