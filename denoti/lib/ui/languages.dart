import 'package:material_ui/material_ui.dart';

import '../l10n/generated/strings.dart';

const languageNames = {
  'uk': 'Українська',
  'en': 'English',
  'ar': 'العربية',
  'bn': 'বাংলা',
  'zh': '简体中文',
  'nl': 'Nederlands',
  'fr': 'Français',
  'de': 'Deutsch',
  'hi': 'हिन्दी',
  'id': 'Bahasa Indonesia',
  'it': 'Italiano',
  'ja': '日本語',
  'ko': '한국어',
  'pl': 'Polski',
  'pt': 'Português',
  'ru': 'Русский',
  'es': 'Español',
  'th': 'ไทย',
  'tr': 'Türkçe',
  'vi': 'Tiếng Việt',
};

class LanguageScope extends InheritedWidget {
  const LanguageScope({
    super.key,
    required this.selected,
    required this.onChange,
    required super.child,
  });
  final String? selected;
  final ValueChanged<String?> onChange;

  static LanguageScope of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LanguageScope>()!;
  @override
  bool updateShouldNotify(LanguageScope oldWidget) =>
      oldWidget.selected != selected;
}

Future<void> chooseLanguage(BuildContext context) async {
  final selection = await showModalBottomSheet<String>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    constraints: const BoxConstraints(maxWidth: 480),
    showDragHandle: true,
    backgroundColor: const Color(0xff171c31),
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
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final current = LanguageScope.of(context).selected ?? '';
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
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: (MediaQuery.sizeOf(context).height * .74).clamp(260, 650),
          child: Column(
            children: [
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
                    IconButton(
                      tooltip: s.close,
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 10),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: s.searchLanguage,
                    prefixIcon: const Icon(Icons.search_rounded),
                    filled: true,
                    fillColor: const Color(0xff242941),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: (v) =>
                      setState(() => query = v.trim().toLowerCase()),
                ),
              ),
              Expanded(
                child: options.isEmpty
                    ? Center(child: Text(s.noResults))
                    : ListView.builder(
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        itemCount: options.length,
                        itemBuilder: (context, i) {
                          final item = options[i];
                          return ListTile(
                            key: ValueKey('language-${item.key}'),
                            selected: current == item.key,
                            title: Text(item.value),
                            leading: SizedBox(
                              width: 32,
                              child: item.key.isEmpty
                                  ? const Icon(Icons.language)
                                  : Text(
                                      item.key.toUpperCase(),
                                      style: const TextStyle(
                                        color: Color(0xffa6acca),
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
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
