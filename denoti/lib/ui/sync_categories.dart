part of 'account_page.dart';

String _categoryName(Strings s, SyncCategory category) => switch (category) {
  SyncCategory.day => s.syncCatDay,
  SyncCategory.areas => s.syncCatAreas,
  SyncCategory.entries => s.syncCatEntries,
  SyncCategory.plans => s.syncCatPlans,
  SyncCategory.notes => s.syncCatNotes,
  SyncCategory.timers => s.syncCatTimers,
  SyncCategory.goals => s.syncCatGoals,
  SyncCategory.reminders => s.syncCatReminders,
  SyncCategory.alarms => s.syncCatAlarms,
  SyncCategory.counter => s.syncCatCounter,
  SyncCategory.relationships => s.syncCatRelationships,
  SyncCategory.rules => s.syncCatRules,
  SyncCategory.preferences => s.syncCatPreferences,
};

class _SyncCategories extends StatefulWidget {
  const _SyncCategories({required this.initial});

  final Set<SyncCategory> initial;

  @override
  State<_SyncCategories> createState() => _SyncCategoriesState();
}

class _SyncCategoriesState extends State<_SyncCategories> {
  late Set<SyncCategory> _selected = {...widget.initial};
  SyncCategory? _source;
  Set<SyncCategory> _removed = {};

  void _change(SyncCategory category, bool enabled) {
    final next = {..._selected};
    if (enabled) {
      next.add(category);
    } else {
      next.remove(category);
    }
    setState(() {
      _selected = SyncCategory.allowed(next);
      _source = category;
      _removed = next.difference(_selected);
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final palette = context.palette;
    String labels(Iterable<SyncCategory> values) =>
        values.map((item) => _categoryName(s, item)).join(' · ');
    Widget option(SyncCategory category) {
      final missing = category.requires.difference(_selected);
      return SwitchListTile.adaptive(
        key: ValueKey('sync-category-${category.name}'),
        contentPadding: EdgeInsets.zero,
        title: Text(
          _categoryName(s, category),
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: missing.isEmpty
            ? null
            : Text(
                s.syncRequires(labels(missing)),
                style: TextStyle(color: palette.muted),
              ),
        value: _selected.contains(category),
        onChanged: missing.isEmpty ? (value) => _change(category, value) : null,
      );
    }

    return SafeArea(
      top: false,
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * .86,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        s.syncCategories,
                        style: Theme.of(context).textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      s.syncCategoriesHint,
                      style: TextStyle(color: palette.muted, height: 1.4),
                    ),
                    const SizedBox(height: 10),
                    for (final category in SyncCategory.values) ...[
                      option(category),
                      if (_source == category && _removed.isNotEmpty)
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            '${s.settingsOff} · ${labels(_removed)}',
                            style: TextStyle(color: palette.muted),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: OverflowBar(
                alignment: MainAxisAlignment.end,
                spacing: 12,
                children: [
                  TextButton(
                    key: const ValueKey('sync-categories-cancel'),
                    onPressed: () => Navigator.pop(context),
                    child: Text(s.cancel),
                  ),
                  FilledButton(
                    key: const ValueKey('sync-categories-apply'),
                    onPressed: () => Navigator.pop(context, _selected),
                    child: Text(s.save),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
