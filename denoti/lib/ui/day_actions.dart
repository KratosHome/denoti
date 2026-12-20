import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../l10n/generated/strings.dart';
import 'app_theme.dart';

enum DayAction { discard, delete, olderDrafts }

Future<DayAction?> chooseDayAction(
  BuildContext context, {
  required DateTime date,
  required bool hasDraft,
  required bool hasEntry,
  required bool hasOlderDrafts,
}) {
  final s = Strings.of(context);
  return showModalBottomSheet<DayAction>(
    context: context,
    backgroundColor: context.palette.background,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    constraints: const BoxConstraints(maxWidth: 520),
    builder: (sheet) => SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(
                DateFormat.yMMMMd(s.localeName).format(date),
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
              trailing: IconButton(
                tooltip: s.close,
                onPressed: () => Navigator.pop(sheet),
                icon: const Icon(Icons.close_rounded),
              ),
            ),
            if (hasDraft)
              ListTile(
                key: const ValueKey('discard-draft'),
                leading: Icon(Icons.undo_rounded, color: sheet.palette.gold),
                title: Text(s.dayDiscard),
                onTap: () => Navigator.pop(sheet, DayAction.discard),
              ),
            if (hasOlderDrafts)
              ListTile(
                key: const ValueKey('older-drafts'),
                leading: Icon(
                  Icons.history_rounded,
                  color: sheet.palette.accent,
                ),
                title: Text(s.dayOlderDrafts),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.pop(sheet, DayAction.olderDrafts),
              ),
            if (hasEntry)
              ListTile(
                key: const ValueKey('delete-day'),
                leading: const Icon(Icons.delete_outline_rounded),
                textColor: sheet.palette.danger,
                iconColor: sheet.palette.danger,
                title: Text(s.dayDelete),
                onTap: () => Navigator.pop(sheet, DayAction.delete),
              ),
          ],
        ),
      ),
    ),
  );
}

Future<bool> confirmDayAction(
  BuildContext context,
  DateTime date,
  DayAction action,
) async {
  assert(action != DayAction.olderDrafts);
  final s = Strings.of(context);
  final deleting = action == DayAction.delete;
  return await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          backgroundColor: dialog.palette.surface,
          scrollable: true,
          title: Text(
            deleting
                ? s.dayDeleteTitle(DateFormat.yMMMMd(s.localeName).format(date))
                : s.dayDiscardTitle,
          ),
          content: Text(deleting ? s.dayDeleteHint : s.dayDiscardHint),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: Text(s.cancel),
            ),
            TextButton(
              key: ValueKey(
                deleting ? 'confirm-delete-day' : 'confirm-discard-draft',
              ),
              style: TextButton.styleFrom(
                foregroundColor: dialog.palette.danger,
              ),
              onPressed: () => Navigator.pop(dialog, true),
              child: Text(deleting ? s.dayDelete : s.dayDiscard),
            ),
          ],
        ),
      ) ??
      false;
}
