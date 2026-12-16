import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'data/journal_store.dart';
import 'l10n/generated/strings.dart';

class DayPage extends StatefulWidget {
  const DayPage({
    super.key,
    required this.store,
    required this.today,
    required this.selected,
    required this.onSelect,
    required this.onSave,
  });
  final JournalStore store;
  final DateTime today, selected;
  final ValueChanged<DateTime> onSelect;
  final VoidCallback onSave;

  @override
  State<DayPage> createState() => _DayPageState();
}

class _DayPageState extends State<DayPage> {
  static const _bg = Color(0xFF0C1020);
  static const _accent = Color(0xFFC2B0FF);
  static const _ink = Color(0xFF211A3F);
  static const _sub = Color(0xFFBDC4DD);
  static const _white = Color(0xFFF6F6FF);
  static const _empty = (mood: null, note: '');
  final _note = TextEditingController();
  final _drafts = <DateTime, Entry>{};
  Map<DateTime, Entry> _saved = {};
  late List<DateTime> _dates;
  bool _error = false;
  Strings get s => Strings.of(context);
  DateTime get _day => widget.selected;
  Entry get _entry => _drafts[_day] ?? _saved[_day] ?? _empty;
  List<(IconData, String)> get _moods => [
    (Icons.sentiment_very_dissatisfied_outlined, s.mood1),
    (Icons.sentiment_dissatisfied_outlined, s.mood2),
    (Icons.sentiment_neutral_outlined, s.mood3),
    (Icons.sentiment_satisfied_alt_outlined, s.mood4),
    (Icons.sentiment_very_satisfied_outlined, s.mood5),
  ];
  String _label(DateTime d) => DateFormat.MMMMd(s.localeName).format(d);

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant DayPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.today != oldWidget.today || widget.store != oldWidget.store) {
      _load();
    } else if (oldWidget.selected != _day) {
      _note.text = _entry.note;
    }
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _load() {
    final now = widget.today;
    _dates = List.generate(
      6,
      (i) => DateTime(now.year, now.month, now.day - 5 + i),
    );
    try {
      _saved = widget.store.readBetween(_dates.first, now);
      _note.text = _entry.note;
      _error = false;
    } on Object {
      _error = true;
    }
  }

  void _select(DateTime value) {
    FocusScope.of(context).unfocus();
    widget.onSelect(value);
  }

  void _save() {
    FocusScope.of(context).unfocus();
    final entry = _entry;
    try {
      widget.store.save(_day, entry);
    } on Object {
      _notify(s.saveError);
      return;
    }
    setState(() {
      _saved[_day] = entry;
      _drafts.remove(_day);
    });
    widget.onSave();
    _notify(s.saved);
  }

  void _notify(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(text), duration: const Duration(seconds: 2)),
      );
  }

  Widget _dateTile(DateTime date) {
    final active = date == _day;
    final color = active ? _ink : _white;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Semantics(
          selected: active,
          label: _label(date),
          child: Material(
            color: active ? _accent : const Color(0xFF141B34),
            borderRadius: BorderRadius.circular(14),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => _select(date),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Column(
                  children: [
                    Text(
                      DateFormat.E(s.localeName).format(date),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: active ? _ink : _sub,
                      ),
                    ),
                    Text(
                      DateFormat.d(s.localeName).format(date),
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: color,
                      ),
                    ),
                    const SizedBox(height: 3),
                    CircleAvatar(
                      radius: 2.5,
                      backgroundColor: !_saved.containsKey(date)
                          ? Colors.transparent
                          : active
                          ? _ink
                          : _accent,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _card(String title, Widget child) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: const Color(0xFF181D32),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: const Color(0xFF2B314A)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: _white,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        child,
      ],
    ),
  );

  Widget _moodButton(int value) {
    final (icon, label) = _moods[value - 1];
    final active = _entry.mood == value;
    return Semantics(
      selected: active,
      child: IconButton(
        tooltip: label,
        icon: Icon(icon, size: 30),
        style: IconButton.styleFrom(
          backgroundColor: active ? _accent : const Color(0xFF222941),
          foregroundColor: active ? _ink : _sub,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          minimumSize: const Size(46, 46),
        ),
        onPressed: () => setState(() {
          _drafts[_day] = (mood: active ? null : value, note: _note.text);
        }),
      ),
    );
  }

  Widget _editor() {
    final canSave =
        _entry != (_saved[_day] ?? _empty) &&
        (_entry.mood != null || _entry.note.trim().isNotEmpty);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(children: _dates.map(_dateTile).toList()),
        const SizedBox(height: 20),
        _card(
          s.moodTitle,
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            runSpacing: 6,
            children: [for (int i = 1; i <= 5; i++) _moodButton(i)],
          ),
        ),
        const SizedBox(height: 12),
        _card(
          s.note,
          TextField(
            controller: _note,
            minLines: 4,
            maxLines: 9,
            textCapitalization: TextCapitalization.sentences,
            cursorColor: _accent,
            style: const TextStyle(color: _white, fontSize: 16, height: 1.5),
            decoration: InputDecoration(
              border: InputBorder.none,
              hintText: s.noteHint,
              hintStyle: TextStyle(color: Color(0xFF969FBD)),
              isCollapsed: true,
            ),
            onChanged: (text) => setState(() {
              _drafts[_day] = (mood: _entry.mood, note: text);
            }),
          ),
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: canSave ? _save : null,
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            backgroundColor: _accent,
            foregroundColor: _ink,
            disabledBackgroundColor: const Color(0xFF383652),
            disabledForegroundColor: const Color(0xFFAAA6C5),
            textStyle: const TextStyle(
              fontFamily: 'Manrope',
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          child: Text(s.save),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final prefix = _day == _dates.last
        ? '${s.today} · '
        : _day == _dates[4]
        ? '${s.yesterday} · '
        : '';
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      child: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 200,
            child: Image.asset('assets/landscape.png', fit: BoxFit.cover),
          ),
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 201,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x550C1020), Color(0x330C1020), _bg],
                  stops: [0, .5, 1],
                ),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    20,
                    12,
                    20,
                    MediaQuery.viewInsetsOf(context).bottom > 0 ? 24 : 108,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.myDay,
                                  style: TextStyle(
                                    fontSize: 29,
                                    fontWeight: FontWeight.w800,
                                    color: _white,
                                  ),
                                ),
                                Text(
                                  '$prefix${_label(_day)}',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: _white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (_error) ...[
                        Text(s.readError),
                        TextButton(
                          onPressed: () => setState(_load),
                          child: Text(s.retry),
                        ),
                      ] else
                        _editor(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
