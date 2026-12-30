part of 'settings_page.dart';

// These are setup instructions. Only HealthKit samples identify actual sources.
enum _HealthGuide {
  garmin('Garmin Connect'),
  strava('Strava'),
  polar('Polar Flow'),
  oura('Oura');

  const _HealthGuide(this.name);
  final String name;

  String instructions(Strings s) => switch (this) {
    garmin => s.healthGarminGuide,
    strava => s.healthStravaGuide,
    polar => s.healthPolarGuide,
    oura => s.healthOuraGuide,
  };

  String categories(Strings s) => switch (this) {
    strava => s.healthWorkouts,
    oura => '${s.sleep} (${s.healthSleepStages}) · ${s.healthWorkouts}',
    garmin || polar => '${s.sleep} · ${s.healthWorkouts}',
  };
}

class _HealthSetup extends StatefulWidget {
  const _HealthSetup({required this.hint});
  final TextStyle hint;

  @override
  State<_HealthSetup> createState() => _HealthSetupState();
}

class _HealthSetupState extends State<_HealthSetup> {
  _HealthGuide _guide = _HealthGuide.garmin;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final p = context.palette;
    return Material(
      color: p.surface,
      borderRadius: BorderRadius.circular(p.radius),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        key: const ValueKey('health-source-setup'),
        title: Text(s.healthSourceSetup, style: _rowTitle(context)),
        expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          Wrap(
            spacing: 8,
            children: [
              for (final guide in _HealthGuide.values)
                _healthOption(
                  context,
                  label: guide.name,
                  semanticsLabel: guide == _HealthGuide.garmin
                      ? s.healthGarminTitle
                      : '${guide.name} → ${s.healthTitle}',
                  selected: guide == _guide,
                  onSelect: () => setState(() => _guide = guide),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(_guide.categories(s), style: _rowTitle(context)),
          const SizedBox(height: 4),
          Text(_guide.instructions(s), style: widget.hint),
          const SizedBox(height: 10),
          Text(s.healthSourceReview, style: widget.hint),
        ],
      ),
    );
  }
}

Widget _healthOption(
  BuildContext context, {
  required String label,
  String? semanticsLabel,
  required bool selected,
  required VoidCallback? onSelect,
}) {
  final p = context.palette;
  return ChoiceChip(
    label: Text(label, semanticsLabel: semanticsLabel),
    labelStyle: TextStyle(color: selected ? p.onAccent : p.text),
    selectedColor: p.accent,
    backgroundColor: p.field,
    side: BorderSide(color: selected ? p.accent : p.border),
    materialTapTargetSize: MaterialTapTargetSize.padded,
    showCheckmark: false,
    selected: selected,
    onSelected: onSelect == null ? null : (_) => onSelect(),
  );
}

// Keep the options inside the protected view so they disappear on lock.
Widget _sourceFilter(
  BuildContext context, {
  required Map<String, String> names,
  required String? selected,
  required ValueChanged<String?>? onSelect,
}) {
  final s = Strings.of(context);
  final sources = names.entries.toList()
    ..sort((a, b) => a.value.compareTo(b.value));
  return Semantics(
    container: true,
    explicitChildNodes: true,
    label: s.healthSources,
    child: Wrap(
      spacing: 8,
      children: [
        for (final (id, label) in [
          (null, s.healthAllSources),
          for (final source in sources) (source.key, source.value),
        ])
          _healthOption(
            context,
            label: label,
            selected: id == selected,
            onSelect: onSelect == null ? null : () => onSelect(id),
          ),
      ],
    ),
  );
}
