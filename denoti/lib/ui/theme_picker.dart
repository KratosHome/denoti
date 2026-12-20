import 'package:material_ui/material_ui.dart';

import '../l10n/generated/strings.dart';
import 'app_theme.dart';

extension ThemeLabel on AppTheme {
  String label(Strings s) => switch (this) {
    AppTheme.moon => s.themeMoon,
    AppTheme.aurora => s.themeAurora,
    AppTheme.ember => s.themeEmber,
    AppTheme.coast => s.themeCoast,
    AppTheme.sakura => s.themeSakura,
    AppTheme.carpathians => s.themeCarpathians,
    AppTheme.newYear => s.themeNewYear,
  };
}

Future<void> showThemePicker(BuildContext context) async {
  final change = ThemeScope.of(context).onChange;
  final current = context.palette;
  final selected = await showModalBottomSheet<AppTheme>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: current.background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
    ),
    clipBehavior: Clip.antiAlias,
    constraints: const BoxConstraints(maxWidth: 540),
    builder: (_) => const _ThemePicker(),
  );
  if (!context.mounted || selected == null || selected == current) return;
  try {
    change(selected);
  } on Object {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(Strings.of(context).planError)));
  }
}

class _ThemePicker extends StatelessWidget {
  const _ThemePicker();

  static const _pairs = [
    [AppTheme.moon, AppTheme.aurora],
    [AppTheme.ember, AppTheme.coast],
    [AppTheme.sakura, AppTheme.carpathians],
  ];

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = Strings.of(context);
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        key: const ValueKey('theme-picker'),
        padding: const EdgeInsets.fromLTRB(20, 11, 20, 20),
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
                  spacing: 10,
                  children: [
                    Container(
                      width: 44,
                      height: 5,
                      decoration: BoxDecoration(
                        color: p.muted.withValues(alpha: .55),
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
                            minimumSize: const Size.square(44),
                          ),
                          icon: const Icon(Icons.close_rounded, size: 20),
                        ),
                      ],
                    ),
                  ],
                ),
                const _Preview(AppTheme.newYear),
                for (final pair in _pairs)
                  if (narrow)
                    for (final theme in pair) _Preview(theme)
                  else
                    IntrinsicHeight(
                      child: Row(
                        spacing: 14,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final theme in pair)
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

class _Preview extends StatelessWidget {
  const _Preview(this.theme);
  final AppTheme theme;

  @override
  Widget build(BuildContext context) {
    final current = context.palette;
    final selected = theme == current;
    final featured = theme == AppTheme.newYear;
    final name = theme.label(Strings.of(context));
    final radius = BorderRadius.circular(17);
    final badge = selected
        ? DecoratedBox(
            decoration: BoxDecoration(
              color: theme.accent,
              shape: BoxShape.circle,
            ),
            child: SizedBox.square(
              dimension: 27,
              child: Icon(Icons.check_rounded, size: 18, color: theme.onAccent),
            ),
          )
        : null;
    final caption = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: featured ? 10 : 6,
      children: [
        Text(
          name,
          style: TextStyle(
            color: theme.text,
            fontSize: featured ? 20 : 15,
            fontWeight: featured ? FontWeight.w700 : FontWeight.w800,
            fontFamily: featured ? 'Georgia' : null,
            fontFamilyFallback: featured ? const ['serif', 'Manrope'] : null,
            height: 1.45,
          ),
        ),
        Wrap(
          spacing: 6,
          runSpacing: 4,
          children: [
            for (final swatch in [
              theme.accent,
              featured ? const Color(0xffec8065) : theme.softAccent,
              theme.muted,
              theme.text,
            ])
              DecoratedBox(
                decoration: BoxDecoration(
                  color: swatch,
                  shape: BoxShape.circle,
                ),
                child: SizedBox.square(dimension: featured ? 12 : 11),
              ),
          ],
        ),
      ],
    );

    return Semantics(
      button: true,
      selected: selected,
      label: name,
      child: Material(
        color: featured ? theme.background : theme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: selected ? theme.accent : current.border,
            width: selected ? 3 : 1,
          ),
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
                        image: AssetImage(theme.image),
                        height: 72,
                        fit: BoxFit.cover,
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 7, 11, 12),
                        child: Row(
                          spacing: 5,
                          children: [
                            Expanded(child: caption),
                            ?badge,
                          ],
                        ),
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
    const theme = AppTheme.newYear;
    return Ink(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage(theme.image),
          alignment: AlignmentDirectional.centerEnd,
          matchTextDirection: true,
          fit: BoxFit.fitHeight,
        ),
      ),
      child: Ink(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: AlignmentDirectional.centerStart,
            end: AlignmentDirectional.centerEnd,
            colors: [
              theme.background,
              theme.background,
              theme.background.withValues(alpha: 0),
            ],
            stops: const [0, .31, .68],
          ),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 94),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: FractionallySizedBox(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: .56,
                    child: caption,
                  ),
                ),
                ?badge,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
