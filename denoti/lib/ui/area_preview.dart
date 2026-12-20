part of 'area_settings.dart';

Future<String?> _pickIcon(BuildContext context, Area area) {
  final current = area.icon.isEmpty ? defaultAreaIcon(area.id) : area.icon;
  final color = areaColor(area.id, context.palette);
  return _sheet<String>(
    context,
    Strings.of(context).areaIconTitle,
    Builder(
      builder: (sheet) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Wrap(
          alignment: WrapAlignment.center,
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final item in areaIcons.entries)
              Semantics(
                selected: item.key == current,
                child: IconButton.filledTonal(
                  key: ValueKey('area-icon-${item.key}'),
                  style: IconButton.styleFrom(
                    foregroundColor: item.key == current
                        ? color
                        : sheet.palette.muted,
                    backgroundColor: item.key == current
                        ? color.withValues(alpha: .15)
                        : sheet.palette.surface,
                    minimumSize: const Size.square(50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                      side: BorderSide(
                        color: item.key == current
                            ? color
                            : sheet.palette.border,
                      ),
                    ),
                  ),
                  icon: Icon(item.value.$1, semanticLabel: item.value.$2),
                  onPressed: () => Navigator.pop(sheet, item.key),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class _DurationLabel extends StatelessWidget {
  const _DurationLabel({required this.s, required this.id});
  final Strings s;
  final String id;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(4, 0, 4, 12),
    child: Row(
      children: [
        Icon(
          Icons.timer_outlined,
          color: areaColor(id, context.palette),
          size: 20,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            [
              s.duration,
              id == 'sport' ? s.minutes : s.hours,
              if (id == 'sport') s.walk,
            ].join(' · '),
            style: _caption(context),
          ),
        ),
      ],
    ),
  );
}

class _AreaPreview extends StatefulWidget {
  const _AreaPreview({super.key, required this.area});
  final Area area;

  @override
  State<_AreaPreview> createState() => _AreaPreviewState();
}

class _AreaPreviewState extends State<_AreaPreview> {
  int? _rating;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final area = widget.area;
    final name = areaTitle(s, area);
    final color = areaColor(area.id, context.palette);
    return Column(
      key: const ValueKey('area-preview'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          s.areaPreviewTitle,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        JournalCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  AreaBadge(area.id, icon: area.icon),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      name.isEmpty ? s.customArea : name,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              RatingRow(
                keyPrefix: 'preview',
                area: area,
                scale: area.scale,
                rating: _rating,
                onChanged: (value) => setState(() => _rating = value),
              ),
              const SizedBox(height: 12),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: context.palette.field,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: context.palette.border),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.edit_outlined, size: 18, color: color),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          areaQuestion(s, area),
                          style: _caption(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (area.id == 'sport' || area.id == 'sleep') ...[
                const SizedBox(height: 12),
                _DurationLabel(s: s, id: area.id),
              ],
              for (final field in area.allFields)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 12,
                    runSpacing: 4,
                    children: [
                      Text(fieldTitle(s, field), style: _caption(context)),
                      Text(switch (field.kind) {
                        AreaFieldKind.number => [
                          '—',
                          fieldUnit(s, field),
                        ].where((e) => e.isNotEmpty).join(' '),
                        AreaFieldKind.text => s.areaAnswerHint,
                        AreaFieldKind.yesNo => '${s.areaYes}  /  ${s.areaNo}',
                      }, style: _caption(context).copyWith(color: color)),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class AreaCreatedNotice extends StatelessWidget {
  const AreaCreatedNotice({
    super.key,
    required this.area,
    required this.onDismiss,
  });
  final Area area;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final color = context.palette.mint;
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Material(
          color: color.withValues(alpha: .12),
          borderRadius: BorderRadius.circular(15),
          child: Row(
            children: [
              const SizedBox(width: 12),
              Icon(Icons.check_circle_outline_rounded, color: color, size: 21),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${s.areaCreated} · ${areaTitle(s, area)}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: color, fontWeight: FontWeight.w700),
                ),
              ),
              IconButton(
                tooltip: s.close,
                onPressed: onDismiss,
                icon: Icon(Icons.close_rounded, color: color, size: 20),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
