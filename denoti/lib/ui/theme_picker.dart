import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../data/holiday_calendar.dart';
import '../data/holiday_catalog.dart';
import '../l10n/generated/strings.dart';
import 'app_theme.dart';
import 'holiday_regions.dart';
import 'holiday_themes.dart';
import 'journal_clock.dart';

part 'holiday_picker.dart';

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
    constraints: const BoxConstraints(maxWidth: 540),
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Material(
        color: context.palette.background,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        clipBehavior: Clip.antiAlias,
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * .82,
          child: const _ThemePicker(),
        ),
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

enum _Page { standard, holidays, calendar, catalog }

class _ThemePicker extends StatefulWidget {
  const _ThemePicker();

  @override
  State<_ThemePicker> createState() => _ThemePickerState();
}

class _ThemePickerState extends State<_ThemePicker> {
  final _scroll = ScrollController();
  _Page _page = _Page.standard;
  LocalHistoryEntry? _entry;
  bool _failed = false;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _show(_Page page) {
    if (page == _page) return;
    _scroll.jumpTo(0);
    if (page == _Page.calendar || page == _Page.catalog) {
      final entry = LocalHistoryEntry(
        onRemove: () {
          _entry = null;
          if (mounted) {
            if (_scroll.hasClients) _scroll.jumpTo(0);
            setState(() => _page = _Page.holidays);
          }
        },
      );
      ModalRoute.of(context)!.addLocalHistoryEntry(entry);
      _entry = entry;
    }
    setState(() {
      _page = page;
      _failed = false;
    });
  }

  void _close([AppTheme? theme]) {
    _entry?.remove();
    Navigator.pop(context, theme);
  }

  bool _save(VoidCallback save) {
    try {
      save();
      if (_failed) setState(() => _failed = false);
      return true;
    } on Object {
      setState(() => _failed = true);
      return false;
    }
  }

  void _choose(AppTheme theme) {
    final scope = ThemeScope.of(context);
    if (scope.holidaySchedule?.active == null) {
      _close(theme);
    } else if (theme != scope.selected) {
      _save(() => scope.onChange(theme));
    }
  }

  void _preview(Holiday holiday) {
    HolidayControls.maybeOf(context)!.onPreview(holiday);
    _close();
  }

  @override
  Widget build(BuildContext context) {
    final scope = ThemeScope.of(context);
    final controls = HolidayControls.maybeOf(context);
    final s = Strings.of(context);
    final p = context.palette;
    final subpage = _entry != null;
    final (title, hint) = switch (_page) {
      _Page.calendar => (s.holidayCalendar, s.holidayLanguageHint),
      _Page.catalog => (s.holidayCatalog, s.holidayPreviewHint),
      _ => (s.themeTitle, s.themeBase(scope.selected.label(s))),
    };
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        key: const ValueKey('theme-picker'),
        controller: _scroll,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        child: Column(
          key: ValueKey(_page),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: p.muted.withValues(alpha: .6),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              spacing: 8,
              children: [
                if (subpage)
                  _PanelButton(back: true, onPressed: () => _entry?.remove()),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          title,
                          style: TextStyle(
                            color: p.text,
                            fontWeight: FontWeight.w800,
                            fontSize: subpage ? 21 : 23,
                            height: 1.35,
                          ),
                        ),
                      ),
                      Text(
                        hint,
                        style: TextStyle(
                          color: p.muted,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                _PanelButton(onPressed: _close),
              ],
            ),
            const SizedBox(height: 12),
            if (_failed)
              Semantics(
                liveRegion: true,
                child: Text(s.saveError, style: TextStyle(color: p.danger)),
              ),
            if (!subpage && controls != null) ...[
              _ThemeTabs(selected: _page, onSelect: _show),
              const SizedBox(height: 10),
            ],
            switch (_page) {
              _Page.standard => _StandardThemes(
                onChoose: _choose,
                onDisable: () => _save(() => controls!.onEnabledChanged(false)),
              ),
              _Page.holidays => _Holidays(
                controls: controls!,
                onToggle: (v) => _save(() => controls.onEnabledChanged(v)),
                onShow: _show,
                onPreview: _preview,
              ),
              _Page.calendar => _CalendarPicker(
                controls: controls!,
                onSelect: (code) {
                  if (code == controls.themes.region ||
                      _save(() => controls.onRegionChanged(code))) {
                    _entry?.remove();
                  }
                },
              ),
              _Page.catalog => _Catalog(
                controls: controls!,
                onPreview: _preview,
              ),
            },
            if (!subpage && scope.onLocalThemeChanged != null) ...[
              const SizedBox(height: 12),
              Divider(height: 1, color: p.border),
              _SwitchRow(
                key: const ValueKey('theme-local-only'),
                title: s.themeLocalOnly,
                hint: scope.localThemeEnabled
                    ? s.holidayLocalHint
                    : s.holidaySharedHint,
                value: scope.localThemeEnabled,
                local: true,
                onChanged: (v) => _save(() => scope.onLocalThemeChanged!(v)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PanelButton extends StatelessWidget {
  const _PanelButton({this.back = false, required this.onPressed});
  final bool back;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final p = context.palette;
    return IconButton(
      key: ValueKey(back ? 'theme-back' : 'theme-close'),
      tooltip: back ? s.back : s.close,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: p.raised,
        foregroundColor: p.text,
        minimumSize: const Size.square(42),
        tapTargetSize: MaterialTapTargetSize.padded,
      ),
      icon: Icon(
        back ? Icons.arrow_back_ios_new_rounded : Icons.close_rounded,
        size: back ? 18 : 21,
      ),
    );
  }
}

class _ThemeTabs extends StatelessWidget {
  const _ThemeTabs({required this.selected, required this.onSelect});
  final _Page selected;
  final ValueChanged<_Page> onSelect;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = Strings.of(context);
    Widget tab(_Page page, String label) {
      final active = page == selected;
      return Expanded(
        child: Semantics(
          selected: active,
          button: true,
          child: Material(
            borderRadius: BorderRadius.circular(13),
            color: active ? p.surface : Colors.transparent,
            child: InkWell(
              key: ValueKey('theme-tab-${page.name}'),
              borderRadius: BorderRadius.circular(13),
              onTap: () => onSelect(page),
              child: Container(
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                constraints: const BoxConstraints(minHeight: 44),
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: active ? p.accent : p.muted,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.raised,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              tab(_Page.standard, s.themeStandard),
              tab(_Page.holidays, s.themeHoliday),
            ],
          ),
        ),
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    super.key,
    required this.title,
    required this.hint,
    required this.value,
    required this.onChanged,
    this.local = false,
  });
  final String title, hint;
  final bool value, local;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return MergeSemantics(
      child: InkWell(
        onTap: onChanged == null ? null : () => onChanged!(!value),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: local ? 9 : 5),
          child: Row(
            spacing: 8,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: onChanged == null ? p.muted : p.text,
                        fontSize: local ? 14.5 : 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      hint,
                      style: TextStyle(
                        color: p.muted,
                        fontSize: local ? 12.5 : 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Switch.adaptive(
                value: value,
                onChanged: onChanged,
                activeTrackColor: p.accent,
                activeThumbColor: p.onAccent,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StandardThemes extends StatelessWidget {
  const _StandardThemes({required this.onChoose, required this.onDisable});
  final ValueChanged<AppTheme> onChoose;
  final VoidCallback onDisable;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final scope = ThemeScope.of(context);
    final schedule = scope.holidaySchedule;
    final p = context.palette;
    Widget tile(AppTheme theme) =>
        _Preview(theme, onTap: () => onChoose(theme));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        if (schedule?.active != null &&
            HolidayControls.maybeOf(context) != null)
          Material(
            color: p.surface,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(14, 9, 10, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _nextChange(s, scope, schedule!),
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: p.text,
                    ),
                  ),
                  InkWell(
                    key: const ValueKey('holiday-disable'),
                    onTap: onDisable,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 46),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              s.holidayDisable,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                                color: p.accent,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            color: p.accent,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        tile(AppTheme.shchedryk),
        _ThemeGrid(
          children: [
            for (final theme in AppTheme.values)
              if (theme != AppTheme.shchedryk) tile(theme),
          ],
        ),
      ],
    );
  }
}

class _ThemeGrid extends StatelessWidget {
  const _ThemeGrid({required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final narrow =
          box.maxWidth < 272 || MediaQuery.textScalerOf(context).scale(15) > 21;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          if (narrow)
            ...children
          else
            for (var i = 0; i < children.length; i += 2)
              IntrinsicHeight(
                child: Row(
                  spacing: 12,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: children[i]),
                    Expanded(
                      child: i + 1 < children.length
                          ? children[i + 1]
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
        ],
      );
    },
  );
}

class _Preview extends StatelessWidget {
  const _Preview(this.theme, {required this.onTap});
  final VoidCallback onTap;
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
          onTap: onTap,
          child: ExcludeSemantics(
            child: featured
                ? _ShchedrykBanner(caption: caption, badge: badge)
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Ink.image(
                        image: AssetImage(theme.headerAsset),
                        onImageError: (_, _) {},
                        height:
                            ThemeScope.of(context).holidaySchedule?.active ==
                                null
                            ? 73
                            : 56,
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

class _ShchedrykBanner extends StatelessWidget {
  const _ShchedrykBanner({required this.caption, required this.badge});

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
              constraints: BoxConstraints(
                minHeight:
                    ThemeScope.of(context).holidaySchedule?.active == null
                    ? 130
                    : 94,
              ),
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
