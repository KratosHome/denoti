import 'package:material_ui/material_ui.dart';

import '../data/journal_store.dart';
import '../l10n/generated/strings.dart';
import 'app_theme.dart';

// The index is shared across devices. Each theme supplies its own shades.
enum FolderColor {
  accent,
  gold,
  mint,
  pink;

  Color tint(AppPalette theme) => switch (this) {
    accent => theme.accent,
    gold => theme.gold,
    mint => theme.mint,
    pink => theme.pink,
  };

  String label(Strings s) => switch (this) {
    accent => s.colorAccent,
    gold => s.colorGold,
    mint => s.colorMint,
    pink => s.colorPink,
  };
}

extension NoteFolderTint on NoteFolder {
  Color tint(AppPalette theme) {
    final index = color ?? id.codeUnitAt(0) % FolderColor.values.length;
    return FolderColor.values[index].tint(theme);
  }
}
