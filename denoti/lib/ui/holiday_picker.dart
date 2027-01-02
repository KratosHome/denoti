part of 'theme_picker.dart';

class _HolidayDates extends StatelessWidget {
  const _HolidayDates({
    required this.calendar,
    required this.schedule,
    required this.palette,
  });

  final HolidayCalendar calendar;
  final HolidaySchedule schedule;
  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final date = DateFormat.MMMMd(s.localeName);
    final change = schedule.nextChange;
    final back = calendar.baseReturnDate(schedule);
    final next = schedule.next;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 3,
      children: [
        if (change != null)
          Text(
            next == null
                ? s.themeUntil(
                    date.format(change.subtract(const Duration(days: 1))),
                  )
                : s.holidayFrom(date.format(change), next.label(s)),
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: palette.text,
            ),
          ),
        Text(
          back == null
              ? s.holidayNoUpcoming
              : s.themeReturn(
                  date.format(back),
                  context.selectedTheme.label(s),
                ),
          key: const ValueKey('theme-return'),
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: palette.text,
          ),
        ),
      ],
    );
  }
}

String _region(Strings s, String? code) =>
    code == null || !holidayRegionCodes.contains(code)
    ? s.holidayInternational
    : holidayRegionName(code, s.localeName);

HolidayCalendar _calendar(HolidayControls controls) => HolidayCalendar(
  available: controls.themes.palettes.keys.toSet(),
  region: controls.region,
  birthday: controls.themes.birthday,
);

class _Holidays extends StatelessWidget {
  const _Holidays({
    required this.controls,
    required this.onToggle,
    required this.onShow,
    required this.onPreview,
  });
  final HolidayControls controls;
  final ValueChanged<bool> onToggle;
  final ValueChanged<_Page> onShow;
  final ValueChanged<Holiday> onPreview;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final p = context.palette;
    final themes = controls.themes;
    final available = themes.palettes.keys;
    final birthday = themes.birthday;
    final empty = available.isEmpty;
    final scope = ThemeScope.of(context);
    final today = JournalClock.now();
    final calendar = _calendar(controls);
    final schedule = scope.holidaySchedule ?? calendar.resolve(today);
    final featured = schedule.active ?? schedule.next;
    final date = DateFormat.MMMMd(s.localeName);
    String upcomingDetail() {
      if (!themes.enabled) return s.holidayPreviewAction;
      final start = schedule.nextChange!;
      final after = calendar.resolve(start).nextChange;
      if (after == null) return date.format(start);
      final end = after.subtract(const Duration(days: 1));
      return start == end
          ? date.format(start)
          : '${date.format(start)} – ${date.format(end)}';
    }

    final upcoming = available.where(
      (h) => calendar.celebration(h, today) != null,
    );
    final others = {...upcoming, ...available}..remove(featured);
    final region = _region(s, controls.region);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SwitchRow(
          key: const ValueKey('holiday-enabled'),
          title: s.holidayEnabled,
          hint: s.holidayHint,
          value: !empty && themes.enabled,
          onChanged: empty ? null : onToggle,
        ),
        Divider(height: 1, color: p.border),
        if (empty) ...[
          const SizedBox(height: 26),
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: p.headerImage(height: 136),
          ),
          const SizedBox(height: 22),
          Text(
            s.holidayEmpty,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: p.text,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            s.holidayEmptyHint,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: p.muted,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () => onShow(_Page.standard),
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: Text(
              s.holidayBackToStandard,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ] else ...[
          _ActionRow(
            key: const ValueKey('holiday-calendar'),
            title: s.holidayCalendar,
            value: themes.region == null
                ? '${s.holidayAutomatic} · $region'
                : region,
            onTap: () => onShow(_Page.calendar),
            icon: Icons.calendar_month_outlined,
          ),
          if (available.contains(Holiday.birthday))
            _ActionRow(
              key: const ValueKey('holiday-birthday'),
              title: s.holidayBirthday,
              value: birthday == null
                  ? s.holidayBirthdaySet
                  : date.format(
                      DateTime.utc(2000, birthday.month, birthday.day),
                    ),
              icon: Icons.cake_outlined,
              onTap: () => onShow(_Page.birthday),
            ),
          const SizedBox(height: 8),
          if (featured != null)
            _Feature(
              holiday: featured,
              palette: themes.palettes[featured]!,
              tag: !themes.enabled
                  ? date.format(calendar.celebration(featured, today)!)
                  : schedule.active == null
                  ? s.holidayUpNext
                  : s.holidayNow,
              detail: themes.enabled && schedule.active != null
                  ? _HolidayDates(
                      calendar: calendar,
                      schedule: schedule,
                      palette: themes.palettes[featured]!,
                    )
                  : Text(
                      upcomingDetail(),
                      style: TextStyle(
                        color: themes.palettes[featured]!.text,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
              onTap: () => onPreview(featured),
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: Text(
                s.holidayNoUpcoming,
                style: TextStyle(color: p.muted),
              ),
            ),
          const SizedBox(height: 6),
          _ActionRow(
            key: const ValueKey('holiday-browse'),
            title: s.holidayPreviewTitle,
            value: s.holidayBrowse,
            onTap: () => onShow(_Page.catalog),
          ),
          _Cards(
            controls: controls,
            holidays: others.take(2),
            onPreview: onPreview,
          ),
        ],
      ],
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    super.key,
    required this.title,
    required this.value,
    required this.onTap,
    this.icon,
  });
  final String title, value;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final compact = icon != null;
    final color = compact ? p.muted : p.accent;
    final label = _HolidayTitle(
      title,
      style: TextStyle(
        fontSize: compact ? 15 : 17,
        fontWeight: FontWeight.w800,
        color: p.text,
      ),
    );
    final selection = Text(
      value,
      style: TextStyle(
        fontSize: compact ? 13 : 14,
        fontWeight: compact ? FontWeight.w600 : FontWeight.w800,
        color: color,
      ),
    );
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          spacing: 6,
          children: [
            if (icon != null) Icon(icon, color: p.accent, size: 22),
            Expanded(
              child: OverflowBar(
                alignment: MainAxisAlignment.spaceBetween,
                spacing: 6,
                children: [label, selection],
              ),
            ),
            Icon(Icons.chevron_right_rounded, size: 20, color: color),
          ],
        ),
      ),
    );
  }
}

class _HolidayTitle extends StatelessWidget {
  const _HolidayTitle(this.label, {required this.style});

  final String label;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: _fit);

  Widget _fit(BuildContext context, BoxConstraints constraints) {
    final sizeLimit = style.fontSize!;
    final scaler = MediaQuery.textScalerOf(context);
    final locale = Localizations.localeOf(context);
    // Include the letter spacing that Text inherits from the surrounding card.
    final painter = TextPainter(
      text: TextSpan(
        text: label,
        style: DefaultTextStyle.of(context).style.merge(style),
      ),
      textDirection: Directionality.of(context),
      textScaler: scaler,
      locale: locale,
    )..layout();
    // Korean and Japanese can wrap within a word, leaving a single glyph
    // on the second line. Fit short titles as a unit for these scripts.
    final width = switch (locale.languageCode) {
      'ja' || 'ko' => painter.maxIntrinsicWidth,
      _ => painter.minIntrinsicWidth,
    };
    painter.dispose();
    if (width <= constraints.maxWidth) return Text(label, style: style);
    // Reserve a little space for rounding. Even long compounds grow from
    // 14 logical pixels at 100% to at least 20 at 200%.
    final minimum = (6 + 8 / scaler.scale(1)).clamp(10.0, 14.0);
    final size = (sizeLimit * (constraints.maxWidth - 2) / width)
        .floorToDouble()
        .clamp(minimum, sizeLimit);
    return Text(label, style: style.copyWith(fontSize: size));
  }
}

class _Feature extends StatelessWidget {
  const _Feature({
    required this.holiday,
    required this.palette,
    required this.tag,
    required this.detail,
    required this.onTap,
  });
  final Holiday holiday;
  final AppPalette palette;
  final String tag;
  final Widget detail;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final large = MediaQuery.textScalerOf(context).scale(15) > 20;
    final sky = p.sky;
    return Material(
      color: sky,
      clipBehavior: Clip.antiAlias,
      borderRadius: BorderRadius.circular(18),
      child: p.directionalHeader(
        context,
        alignment: AlignmentDirectional.centerEnd,
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: AlignmentDirectional.centerStart,
              end: AlignmentDirectional.centerEnd,
              colors: [
                sky,
                sky.withValues(alpha: .96),
                sky.withValues(alpha: .87),
                sky.withValues(alpha: large ? .86 : 0),
              ],
              stops: const [0, .30, .62, .82],
            ),
          ),
          child: InkWell(
            key: ValueKey('holiday-feature-${holiday.name}'),
            onTap: onTap,
            child: Container(
              alignment: AlignmentDirectional.centerStart,
              constraints: const BoxConstraints(minHeight: 116),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: FractionallySizedBox(
                widthFactor: large ? 1 : .68,
                alignment: AlignmentDirectional.centerStart,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text(
                      tag,
                      style: TextStyle(
                        color: p.accent,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    _HolidayTitle(
                      holiday.label(Strings.of(context)),
                      style: palette.pageTitle(25, height: 1.35),
                    ),
                    detail,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Cards extends StatelessWidget {
  const _Cards({
    required this.controls,
    required this.holidays,
    required this.onPreview,
  });
  final HolidayControls controls;
  final Iterable<Holiday> holidays;
  final ValueChanged<Holiday> onPreview;

  @override
  Widget build(BuildContext context) {
    final calendar = _calendar(controls);
    final today = JournalClock.now();
    final s = Strings.of(context);
    final format = DateFormat.MMMMd(s.localeName);
    Widget card(Holiday h) {
      final p = controls.themes.palettes[h]!;
      final date = calendar.celebration(h, today);
      final label = h.label(s);
      final detail = switch (date) {
        final DateTime d => format.format(d),
        null when h == Holiday.birthday => s.holidayPreviewAction,
        null => _region(
          s,
          holidayCatalog.firstWhere((rule) => rule.holiday == h).region,
        ),
      };
      return Material(
        color: p.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: p.border),
        ),
        child: InkWell(
          key: ValueKey('holiday-preview-${h.name}'),
          onTap: () => onPreview(h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 78,
                child: LayoutBuilder(
                  builder: (context, bounds) {
                    // Cover the 78px strip and reuse cache keys on window resize.
                    final width = bounds.maxWidth.clamp(204.0, 512.0);
                    final pixels =
                        width * MediaQuery.devicePixelRatioOf(context);
                    return Ink.image(
                      image: ResizeImage(
                        AssetImage(p.headerAsset),
                        width: ((pixels / 64).ceil() * 64).clamp(256, 768),
                      ),
                      onImageError: (_, _) {},
                      fit: BoxFit.cover,
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 9),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        color: p.text,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Row(
                      spacing: 4,
                      children: [
                        Expanded(
                          child: Text(
                            detail,
                            style: TextStyle(
                              color: p.muted,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.visibility_outlined,
                          size: 17,
                          color: p.muted,
                          semanticLabel: s.holidayPreviewAction,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return _ThemeGrid(
      children: [for (final holiday in holidays) card(holiday)],
    );
  }
}

class _BirthdayPicker extends StatefulWidget {
  const _BirthdayPicker({required this.value, required this.onSelect});

  final HolidayBirthday? value;
  final ValueChanged<HolidayBirthday?> onSelect;

  @override
  State<_BirthdayPicker> createState() => _BirthdayPickerState();
}

class _BirthdayPickerState extends State<_BirthdayPicker> {
  late int? _month = widget.value?.month;
  late int? _day = widget.value?.day;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final p = context.palette;
    final art = HolidayControls.maybeOf(context)!
        .themes
        .palettes[Holiday.birthday]!;
    final monthFormat = DateFormat.LLLL(s.localeName);
    final numbers = MaterialLocalizations.of(context);
    final days = birthdayMonthLength(_month ?? 1);
    final dayField = DropdownButtonFormField<int>(
      key: ValueKey('birthday-day-$days'),
      initialValue: _day,
      decoration: InputDecoration(
        labelText: s.day,
        border: const OutlineInputBorder(),
      ),
      isExpanded: true,
      dropdownColor: p.surface,
      items: [
        for (var day = 1; day <= days; day++)
          DropdownMenuItem(value: day, child: Text(numbers.formatDecimal(day))),
      ],
      onChanged: (day) => setState(() => _day = day),
    );
    final monthField = DropdownButtonFormField<int>(
      key: const ValueKey('birthday-month'),
      initialValue: _month,
      decoration: InputDecoration(
        labelText: s.month,
        border: const OutlineInputBorder(),
      ),
      isExpanded: true,
      dropdownColor: p.surface,
      items: [
        for (var month = 1; month <= 12; month++)
          DropdownMenuItem(
            value: month,
            child: Text(monthFormat.format(DateTime.utc(2000, month))),
          ),
      ],
      onChanged: (month) => setState(() {
        _month = month;
        if (month != null && (_day ?? 0) > birthdayMonthLength(month)) {
          _day = null;
        }
      }),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: ColoredBox(
            color: art.sky,
            // The left 40% of the header is reserved for the day title.
            child: FractionallySizedBox(
              widthFactor: .6,
              child: AspectRatio(
                aspectRatio: 786 / 514,
                child: art.headerImage(alignment: Alignment.centerRight),
              ),
            ),
          ),
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth <
                310 * MediaQuery.textScalerOf(context).scale(16) / 16) {
              return Column(spacing: 12, children: [dayField, monthField]);
            }
            return Row(
              spacing: 12,
              children: [
                Expanded(child: dayField),
                Expanded(flex: 2, child: monthField),
              ],
            );
          },
        ),
        FilledButton(
          key: const ValueKey('birthday-save'),
          style: FilledButton.styleFrom(minimumSize: const Size(0, 50)),
          onPressed: _day == null || _month == null
              ? null
              : () => widget.onSelect((month: _month!, day: _day!)),
          child: Text(s.save),
        ),
        if (widget.value != null)
          TextButton(
            key: const ValueKey('birthday-remove'),
            onPressed: () => widget.onSelect(null),
            child: Text(
              s.holidayBirthdayRemove,
              style: TextStyle(color: p.danger),
            ),
          ),
      ],
    );
  }
}

class _CalendarPicker extends StatelessWidget {
  const _CalendarPicker({required this.controls, required this.onSelect});
  final HolidayControls controls;
  final ValueChanged<String?> onSelect;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final p = context.palette;
    String name(String code) => holidayRegionName(code, s.localeName);
    Widget row(String? code) {
      final selected = controls.themes.region == code;
      final parent = code != null && code.contains('-')
          ? name(code.split('-').first)
          : null;
      return Semantics(
        selected: selected,
        button: true,
        child: InkWell(
          key: ValueKey('holiday-region-${code ?? 'auto'}'),
          onTap: () => onSelect(code),
          child: Container(
            constraints: BoxConstraints(minHeight: code == null ? 70 : 51),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              spacing: 10,
              children: [
                if (code == null)
                  Icon(Icons.language_rounded, size: 23, color: p.accent),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        code == null ? s.holidayAutomatic : name(code),
                        style: TextStyle(
                          color: p.text,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (code == null)
                        Text(
                          s.holidayDeviceRegion(
                            _region(s, controls.automaticRegion),
                          ),
                          style: TextStyle(
                            color: p.muted,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                ),
                if (parent != null)
                  Flexible(
                    child: Text(
                      parent,
                      textAlign: TextAlign.end,
                      style: TextStyle(
                        color: p.muted,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                if (selected)
                  Icon(Icons.check_rounded, color: p.accent, size: 22),
              ],
            ),
          ),
        ),
      );
    }

    Widget group(List<Widget> rows) => Material(
      color: p.surface,
      borderRadius: BorderRadius.circular(17),
      clipBehavior: Clip.antiAlias,
      child: Column(children: rows),
    );
    return _Search(
      region: true,
      builder: (query) {
        final results = holidayRegionCodes.where((code) {
          final parent = code.split('-').first;
          return '$code ${name(code)} ${name(parent)}'.toLowerCase().contains(
            query,
          );
        }).toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (query.isEmpty) group([row(null)]),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Text(
                s.holidayRegions,
                style: TextStyle(
                  color: p.text,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (results.isEmpty)
              Text(s.holidayNoResults, style: TextStyle(color: p.muted))
            else
              group([
                for (final code in results) ...[
                  if (code != results.first)
                    Divider(
                      height: 1,
                      indent: 16,
                      endIndent: 16,
                      color: p.border,
                    ),
                  row(code),
                ],
              ]),
          ],
        );
      },
    );
  }
}

class _Catalog extends StatelessWidget {
  const _Catalog({required this.controls, required this.onPreview});
  final HolidayControls controls;
  final ValueChanged<Holiday> onPreview;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    return _Search(
      region: false,
      builder: (query) {
        final results = controls.themes.palettes.keys.where(
          (h) => h.label(s).toLowerCase().contains(query),
        );
        if (results.isEmpty) {
          return Text(
            s.holidayNoResults,
            style: TextStyle(color: context.palette.muted),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Text(
              s.holidayBrowse,
              style: TextStyle(
                color: context.palette.text,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            _Cards(controls: controls, holidays: results, onPreview: onPreview),
          ],
        );
      },
    );
  }
}

class _Search extends StatefulWidget {
  const _Search({required this.region, required this.builder});
  final bool region;
  final Widget Function(String query) builder;
  @override
  State<_Search> createState() => _SearchState();
}

class _SearchState extends State<_Search> {
  String _query = '';
  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final p = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        TextField(
          key: ValueKey(
            widget.region ? 'holiday-region-search' : 'holiday-search',
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: p.raised,
            hintText: widget.region ? s.holidayRegionSearch : s.holidaySearch,
            hintMaxLines: 2,
            prefixIcon: Icon(Icons.search_rounded, color: p.muted),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(
              vertical: 12,
              horizontal: 12,
            ),
          ),
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: p.text,
          ),
          textInputAction: TextInputAction.search,
          onChanged: (text) =>
              setState(() => _query = text.trim().toLowerCase()),
        ),
        widget.builder(_query),
      ],
    );
  }
}
