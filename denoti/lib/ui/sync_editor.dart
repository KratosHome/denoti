import 'package:flutter/foundation.dart' show ValueNotifier;

import '../data/journal_store.dart';

// Route editors keep a snapshot of the source record. Resume incoming delivery
// only after the outermost editor has saved or discarded that snapshot.
final _editors = Expando<ValueNotifier<int>>();
ValueNotifier<int> syncEditors(JournalStore store) =>
    _editors[store] ??= ValueNotifier(0);

// Detail routes sit above JournalShell and need the same batched updates.
final _updates = Expando<ValueNotifier<int>>();
ValueNotifier<int> syncUpdates(JournalStore store) =>
    _updates[store] ??= ValueNotifier(0);

Future<T> withSyncEditor<T>(
  JournalStore store,
  Future<T> Function() open,
) async {
  final editors = syncEditors(store);
  editors.value++;
  try {
    return await open();
  } finally {
    editors.value--;
  }
}
