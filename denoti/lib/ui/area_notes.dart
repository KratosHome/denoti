part of 'notes_page.dart';

bool _isActiveArea(Area area) => area.visible && area.id != 'cycle';

class AreaNotesButton extends StatelessWidget {
  const AreaNotesButton({
    super.key,
    required this.store,
    required this.area,
    required this.day,
    required this.count,
  });

  final JournalStore store;
  final Area area;
  final DateTime day;
  final int count;

  @override
  Widget build(BuildContext context) {
    if (area.id == 'cycle') return const SizedBox.shrink();
    final s = Strings.of(context);
    final color = areaColor(area.id, context.palette);
    return Material(
      color: color.withValues(alpha: .07),
      borderRadius: BorderRadius.circular(13),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: ValueKey('area-notes-${area.id}'),
        onTap: () => _showNotes(context, store, _NoteScope(day, area: area)),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(12, 9, 7, 9),
          child: Row(
            children: [
              Icon(Icons.note_alt_outlined, color: color, size: 20),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  s.notesForArea,
                  semanticsLabel: '${s.notesForArea} · ${areaTitle(s, area)}',
                  style: context.palette.label.copyWith(fontSize: 15),
                ),
              ),
              const SizedBox(width: 8),
              _AreaCount(id: area.id, count: count, color: color),
              Icon(Icons.chevron_right_rounded, color: context.palette.faint),
            ],
          ),
        ),
      ),
    );
  }
}

class _AreaCount extends StatelessWidget {
  const _AreaCount({
    required this.id,
    required this.count,
    required this.color,
  });
  final String id;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    key: ValueKey('area-notes-count-$id'),
    constraints: const BoxConstraints(minWidth: 26, minHeight: 26),
    padding: const EdgeInsets.symmetric(horizontal: 7),
    decoration: BoxDecoration(
      color: color.withValues(alpha: .1),
      borderRadius: BorderRadius.circular(9),
    ),
    child: Center(
      widthFactor: 1,
      heightFactor: 1,
      child: Text(
        MaterialLocalizations.of(context).formatDecimal(count),
        style: context.palette.label.copyWith(color: color, fontSize: 14),
      ),
    ),
  );
}

class _AreaChooser extends StatefulWidget {
  const _AreaChooser({required this.areas, required this.counts});
  final List<Area> areas;
  final Map<String, int> counts;

  @override
  State<_AreaChooser> createState() => _AreaChooserState();
}

class _AreaChooserState extends State<_AreaChooser> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final s = Strings.of(context);
    final query = _search.text.toLowerCase().trim();
    final areas = widget.areas.where(
      (a) => areaTitle(s, a).toLowerCase().contains(query),
    );
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 20),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    s.noteLinkArea,
                    style: palette.heading.copyWith(fontSize: 22),
                  ),
                ),
                IconButton(
                  tooltip: s.close,
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            if (widget.areas.isNotEmpty) ...[
              const SizedBox(height: 10),
              TextField(
                key: const ValueKey('notes-areas-search'),
                controller: _search,
                onChanged: (_) => setState(() {}),
                textInputAction: TextInputAction.search,
                decoration: _searchDecoration(
                  context,
                  MaterialLocalizations.of(context).searchFieldLabel,
                  query.isEmpty ? null : () => setState(_search.clear),
                ),
              ),
              const SizedBox(height: 12),
            ],
            if (areas.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Text(
                  widget.areas.isEmpty
                      ? s.notesNoActiveAreas
                      : s.noteLinkNoResults,
                  textAlign: TextAlign.center,
                  style: palette.label,
                ),
              ),
            for (final area in areas)
              ListTile(
                key: ValueKey('notes-area-${area.id}'),
                contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                leading: AreaBadge(area.id, icon: area.icon),
                title: Text(areaTitle(s, area), style: palette.label),
                trailing: _AreaCount(
                  id: area.id,
                  count: widget.counts[area.id] ?? 0,
                  color: areaColor(area.id, palette),
                ),
                onTap: () => Navigator.pop(context, area),
              ),
          ],
        ),
      ),
    );
  }
}

class _AreaHeader extends StatelessWidget {
  const _AreaHeader({
    required this.area,
    required this.onPickArea,
    required this.onPickDay,
    required this.scope,
    required this.choosing,
    required this.active,
  });

  final Area area;
  final _NoteScope scope;
  final bool choosing, active;
  final VoidCallback onPickArea, onPickDay;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final s = Strings.of(context);
    final date = DateFormat.yMMMMd(s.localeName).format(scope.day);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: InkWell(
                key: const ValueKey('area-notes-change'),
                borderRadius: BorderRadius.circular(12),
                onTap: choosing ? null : onPickArea,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    children: [
                      AreaBadge(area.id, icon: area.icon),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          areaTitle(s, area),
                          style: palette.label.copyWith(
                            color: areaColor(area.id, palette),
                            fontSize: 18,
                          ),
                        ),
                      ),
                      if (!choosing)
                        Icon(
                          Icons.expand_more_rounded,
                          color: palette.faint,
                          size: 20,
                        ),
                    ],
                  ),
                ),
              ),
            ),
            if (!choosing)
              IconButton(
                key: const ValueKey('area-notes-date'),
                tooltip: '${s.noteLinkDay} · $date',
                onPressed: onPickDay,
                icon: Icon(Icons.calendar_month_outlined, color: palette.blue),
              ),
          ],
        ),
        if (choosing && !scope.allDates) ...[
          const SizedBox(height: 8),
          Text(date, style: palette.label.copyWith(color: palette.blue)),
          const SizedBox(height: 6),
          Text(s.notesLinkAreaDay, style: palette.meta),
        ],
        if (!active) ...[
          const SizedBox(height: 8),
          Text(s.notesInactiveArea, style: palette.meta),
        ],
        const SizedBox(height: 8),
      ],
    );
  }
}
