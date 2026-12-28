import '../data/journal_store.dart';
import '../l10n/generated/strings.dart';

extension NoteSortLabel on NoteSort {
  String label(Strings s, {bool dates = false}) => switch (this) {
    NoteSort.name => s.notesSortName,
    NoteSort.reverseName => '${s.notesSortName}  ↓',
    NoteSort.oldest => s.notesSortOld,
    NoteSort.newest => dates ? s.notesSortNew : s.notesSortChanged,
    NoteSort.manual => s.notesSortManual,
  };
}
