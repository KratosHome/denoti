import 'package:material_ui/material_ui.dart';

import '../data/preference_values.dart' show languageNames;
import '../l10n/generated/strings.dart';
import 'app_theme.dart';

export '../data/preference_values.dart' show languageNames;

class LanguageScope extends InheritedWidget {
  const LanguageScope({
    super.key,
    required this.selected,
    required this.onChange,
    this.syncEnabled = false,
    required super.child,
  });
  final String? selected;
  final ValueChanged<String?> onChange;
  final bool syncEnabled;

  static LanguageScope of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LanguageScope>()!;
  @override
  bool updateShouldNotify(LanguageScope oldWidget) =>
      oldWidget.selected != selected || oldWidget.syncEnabled != syncEnabled;
}

Future<void> chooseLanguage(BuildContext context) async {
  final selection = await showModalBottomSheet<String>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    constraints: const BoxConstraints(maxWidth: 480),
    showDragHandle: true,
    backgroundColor: context.palette.raised,
    builder: (_) => const _LanguagePicker(),
  );
  if (!context.mounted || selection == null) return;
  try {
    LanguageScope.of(context).onChange(selection.isEmpty ? null : selection);
  } on Object {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(Strings.of(context).saveError)));
  }
}

class _LanguagePicker extends StatefulWidget {
  const _LanguagePicker();
  @override
  State<_LanguagePicker> createState() => _LanguagePickerState();
}

class _LanguagePickerState extends State<_LanguagePicker> {
  String query = '';

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: SafeArea(
      top: false,
      child: SizedBox(
        height: (MediaQuery.sizeOf(context).height * .74).clamp(260, 650),
        child: LayoutBuilder(builder: _content),
      ),
    ),
  );

  Widget _content(BuildContext context, BoxConstraints box) {
    final s = Strings.of(context);
    final scope = LanguageScope.of(context);
    final current = scope.selected ?? '';
    final code = Localizations.localeOf(context).languageCode;
    final options =
        {'': s.systemLanguage, code: languageNames[code]!, ...languageNames}
            .entries
            .where(
              (item) =>
                  item.value.toLowerCase().contains(query) ||
                  item.key.startsWith(query),
            )
            .toList();
    final close = IconButton(
      tooltip: s.close,
      onPressed: () => Navigator.pop(context),
      icon: const Icon(Icons.close_rounded),
    );
    // Keep the same focused field when the keyboard leaves only one row.
    final short = box.maxHeight < 200;
    final showSyncHint = scope.syncEnabled && !short && query.isEmpty;
    final search = TextField(
      decoration: InputDecoration(
        hintText: s.searchLanguage,
        prefixIcon: short ? null : const Icon(Icons.search_rounded),
        filled: true,
        fillColor: context.palette.field,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
      onChanged: (v) => setState(() => query = v.trim().toLowerCase()),
    );

    Widget option(BuildContext context, int i) {
      final item = options[i];
      return ListTile(
        key: ValueKey('language-${item.key}'),
        selected: current == item.key,
        title: Text(item.value),
        leading: short
            ? null
            : SizedBox(
                width: 32,
                child: item.key.isEmpty
                    ? const Icon(Icons.language)
                    : Text(
                        item.key.toUpperCase(),
                        style: TextStyle(
                          color: context.palette.muted,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
        trailing: current == item.key
            ? const Icon(Icons.check_circle_rounded)
            : null,
        onTap: () => Navigator.pop(context, item.key),
      );
    }

    return Flex(
      direction: short ? Axis.horizontal : Axis.vertical,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!short)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 22, end: 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    s.language,
                    style: const TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                close,
              ],
            ),
          ),
        SizedBox(
          key: const ValueKey('language-search'),
          width: short ? box.maxWidth * .46 : null,
          child: Center(
            heightFactor: 1,
            child: Padding(
              padding: short
                  ? EdgeInsets.zero
                  : const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              child: Row(
                children: [
                  if (short) close,
                  Expanded(child: search),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: options.isEmpty
              ? Center(child: Text(s.noResults))
              : ListView.builder(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  itemCount: options.length + (showSyncHint ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (!showSyncHint) return option(context, index);
                    if (index != 0) return option(context, index - 1);
                    return Padding(
                      key: const ValueKey('language-sync-hint'),
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                      child: Text(
                        s.languageSyncHint,
                        style: TextStyle(color: context.palette.muted),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
