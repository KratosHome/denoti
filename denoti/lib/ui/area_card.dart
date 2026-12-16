import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../data/journal_store.dart';
import '../l10n/generated/strings.dart';
import 'area_style.dart';
import 'journal_integer.dart';

const _ink = Color(0xff211a3f);
const _accent = Color(0xffc2b0ff);
const _muted = Color(0xffbdc4dd);
const _pink = Color(0xffff93b2);
const _well = Color(0xff11162b);
const _edge = Color(0xff333b57);
const _title = TextStyle(
  color: Color(0xfff6f6ff),
  fontWeight: FontWeight.w700,
  fontSize: 17,
);

class JournalCard extends StatelessWidget {
  const JournalCard({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
      side: const BorderSide(color: Color(0xff2b314a)),
    ),
    color: const Color(0xff181d32),
    child: Padding(padding: const EdgeInsets.all(16), child: child),
  );
}

class RatingRow extends StatelessWidget {
  const RatingRow({
    super.key,
    required this.scale,
    required this.rating,
    required this.onChanged,
    this.area,
  });
  final AreaScale scale;
  final int? rating;
  final ValueChanged<int?> onChanged;
  final Area? area;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final hearts = scale == AreaScale.hearts;
    final count = scale.maxRating;
    final numbers = NumberFormat.decimalPattern(s.localeName);
    final big = area == null;
    final title = big ? s.mood : areaTitle(s, area!);
    final options = <Widget>[];
    for (int i = 1; i <= count; i++) {
      final value = i;
      final selected = value == rating;
      final text = ratingLabel(s, scale, value);
      final label = big ? text : '$title · $text';
      final fg = selected
          ? (hearts ? _pink : _ink)
          : (scale == AreaScale.points ? const Color(0xfff3f5ff) : _muted);
      final fill = selected
          ? (hearts ? const Color(0xff3a263d) : _accent)
          : const Color(0xff222941);
      final shape = hearts
          ? BorderRadius.circular(14)
          : BorderRadius.circular(32);
      final option = Semantics(
        selected: selected,
        button: true,
        label: label,
        child: Tooltip(
          message: label,
          excludeFromSemantics: true,
          child: InkWell(
            key: ValueKey(big ? 'mood-$value' : 'area-${area!.id}-rate-$value'),
            borderRadius: shape,
            onTap: () => onChanged(selected ? null : value),
            child: ExcludeSemantics(
              child: AnimatedContainer(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 145),
                decoration: BoxDecoration(
                  borderRadius: shape,
                  border: Border.all(
                    width: 1.2,
                    color: selected
                        ? (hearts ? _pink : const Color(0xffded5ff))
                        : _edge,
                  ),
                  color: fill,
                ),
                alignment: Alignment.center,
                padding: hearts
                    ? const EdgeInsets.symmetric(horizontal: 8, vertical: 9)
                    : null,
                constraints: hearts
                    ? const BoxConstraints(minHeight: 44)
                    : null,
                child: switch (scale) {
                  AreaScale.faces => FaceIcon(
                    value,
                    color: fg,
                    size: big ? 29 : 26,
                  ),
                  AreaScale.points => FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      numbers.format(value),
                      style: _title.copyWith(color: fg),
                    ),
                  ),
                  AreaScale.hearts => Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        value == 1
                            ? Icons.heart_broken_outlined
                            : (selected
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded),
                        size: 20,
                        color: fg,
                      ),
                      const SizedBox(width: 7),
                      Flexible(
                        child: Text(
                          text,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: fg,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                },
              ),
            ),
          ),
        ),
      );
      if (hearts) {
        if (i > 1) options.add(const SizedBox(width: 10));
        options.add(Expanded(child: option));
      } else {
        options.add(SizedBox.square(dimension: big ? 48 : 44, child: option));
      }
    }
    if (hearts) return Row(children: options);
    return LayoutBuilder(
      builder: (_, bounds) {
        final size = big ? 48.0 : 44.0;
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: bounds.maxWidth >= size * count
              ? options
              : [
                  for (final w in options)
                    Expanded(
                      child: FittedBox(fit: BoxFit.scaleDown, child: w),
                    ),
                ],
        );
      },
    );
  }
}

class AreaCard extends StatelessWidget {
  const AreaCard({
    super.key,
    required this.area,
    required this.entry,
    required this.onChanged,
    required this.onEdit,
    this.counter,
  });

  final Area area;
  final AreaEntry entry;
  final ValueChanged<AreaEntry> onChanged;
  final VoidCallback onEdit;
  final Widget? counter;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final id = area.id;
    final title = areaTitle(s, area);
    final noteLabel = '${s.areaNote} · $title';
    final color = areaColor(id);
    final scale = entry.rating == null ? area.scale : entry.scale;
    final hasMetric = entry.metric != null;
    final field = hasMetric ? entry.field : area.field;
    final unit = hasMetric ? entry.unit : area.unit;
    final isSport = id == 'sport';

    return JournalCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AreaBadge(id),
              const SizedBox(width: 10),
              Expanded(child: Text(title, style: _title)),
              IconButton(
                key: ValueKey('area-$id-edit'),
                onPressed: onEdit,
                tooltip: '${s.editArea} · $title',
                visualDensity: VisualDensity.compact,
                color: _muted,
                icon: const Icon(Icons.tune_rounded, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 9),
          RatingRow(
            area: area,
            scale: scale,
            rating: entry.rating,
            onChanged: (v) => onChanged(
              entry.copyWith(scale: v == null ? area.scale : scale, rating: v),
            ),
          ),
          if (scale != area.scale)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                s.scaleHint,
                style: const TextStyle(fontSize: 12, color: _muted),
              ),
            ),
          ?counter,
          const SizedBox(height: 12),
          Semantics(
            label: noteLabel,
            child: TextFormField(
              key: ValueKey('area-$id-note'),
              initialValue: entry.note,
              minLines: 3,
              maxLines: 9,
              textAlignVertical: TextAlignVertical.top,
              textCapitalization: TextCapitalization.sentences,
              cursorColor: color,
              style: const TextStyle(
                fontSize: 15,
                color: Color(0xfff6f6ff),
                height: 1.45,
              ),
              onChanged: (note) => onChanged(entry.copyWith(note: note)),
              decoration: _input(color).copyWith(
                hint: ExcludeSemantics(
                  child: Text(
                    noteLabel,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xff9ca6c3),
                      fontSize: 15,
                      height: 1.45,
                    ),
                  ),
                ),
                floatingLabelBehavior: FloatingLabelBehavior.always,
                prefix: Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: Icon(Icons.edit_outlined, size: 18, color: color),
                ),
                contentPadding: const EdgeInsets.all(12),
              ),
            ),
          ),
          if (isSport || id == 'sleep')
            _Measure(
              key: ValueKey('area-$id-duration'),
              title: s.duration,
              icon: Icons.timer_outlined,
              unit: isSport ? s.minutes : s.hours,
              max: AreaEntry.maxDuration(id),
              color: color,
              value: entry.duration,
              onChange: (v) => onChanged(entry.copyWith(duration: v)),
            ),
          if (isSport)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: FilterChip(
                key: const ValueKey('area-sport-walk'),
                selected: entry.walk,
                onSelected: (v) => onChanged(entry.copyWith(walk: v)),
                visualDensity: VisualDensity.compact,
                backgroundColor: _well,
                selectedColor: color.withValues(alpha: .15),
                checkmarkColor: color,
                avatar: entry.walk
                    ? null
                    : Icon(
                        Icons.directions_walk_rounded,
                        size: 18,
                        color: color,
                      ),
                label: Text(s.walk),
                labelStyle: TextStyle(
                  color: entry.walk ? color : _muted,
                  fontWeight: FontWeight.w600,
                ),
                side: BorderSide(color: entry.walk ? color : _edge),
              ),
            ),
          if (field.isNotEmpty)
            _Measure(
              key: ValueKey('area-$id-metric'),
              title: field,
              icon: Icons.straighten_rounded,
              unit: unit,
              max: AreaEntry.maxMetric,
              color: color,
              value: entry.metric,
              onChange: (v) => onChanged(
                entry.copyWith(
                  metric: v,
                  field: v == null ? '' : field,
                  unit: v == null ? '' : unit,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

InputDecoration _input(Color color) {
  OutlineInputBorder outline(Color c) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(13),
    borderSide: BorderSide(color: c),
  );
  return InputDecoration(
    filled: true,
    fillColor: _well,
    isDense: true,
    hintStyle: const TextStyle(color: Color(0xff9ca6c3)),
    enabledBorder: outline(_edge),
    focusedBorder: outline(color),
    border: outline(_edge),
  );
}

class _Measure extends StatelessWidget {
  const _Measure({
    super.key,
    required this.title,
    required this.icon,
    required this.unit,
    required this.max,
    required this.color,
    required this.value,
    required this.onChange,
  });
  final String title, unit;
  final IconData icon;
  final int max;
  final Color color;
  final int? value;
  final ValueChanged<int?> onChange;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final number = NumberFormat('0', s.localeName);
    final range = '${number.format(0)}–${number.format(max)}';
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: _muted),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: _muted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 146),
                  child: TextFormField(
                    initialValue: value == null ? '' : number.format(value),
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    textAlign: TextAlign.end,
                    inputFormatters: [JournalIntegerFormatter()],
                    style: TextStyle(
                      color: color,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                    onChanged: (text) =>
                        onChange(int.tryParse(asciiDigits(text))),
                    decoration: _input(color).copyWith(
                      floatingLabelBehavior: FloatingLabelBehavior.always,
                      hintText: '—',
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 11,
                        horizontal: 10,
                      ),
                      suffixText: unit.isEmpty ? null : ' $unit',
                      suffixStyle: TextStyle(
                        color: color,
                        fontWeight: FontWeight.w600,
                      ),
                      constraints: const BoxConstraints(minHeight: 44),
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (value != null && value! > max)
            Text(
              '${s.invalidNumber} ($range)',
              style: const TextStyle(color: _pink),
            ),
        ],
      ),
    );
  }
}
