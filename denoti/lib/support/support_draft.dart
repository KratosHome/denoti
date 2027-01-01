import 'dart:convert';
import 'dart:io';

import '../data/journal_store.dart';
import '../sync/change.dart';
import '../sync/journal_record.dart' show journalId;

enum SupportTopic { bug, idea, question }

final class SupportDraft {
  const SupportDraft({
    required this.id,
    required this.topic,
    required this.message,
    required this.contact,
    required this.includeDevice,
    this.pending = false,
  });

  final String id;
  final SupportTopic topic;
  final String message, contact;
  final bool includeDevice;
  final bool pending;

  static const maxMessage = 2000;
  static const maxContact = 160;
  static final _id = RegExp(
    r'^[a-f0-9]{8}-[a-f0-9]{4}-4[a-f0-9]{3}-[89ab][a-f0-9]{3}-[a-f0-9]{12}$',
  );
  static final _invalid = RegExp(
    r'[\x00-\x08\x0B\x0C\x0E-\x1F\x7F\uD800-\uDFFF]',
    unicode: true,
  );
  static final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
  static final _telegram = RegExp(r'^@[a-zA-Z][a-zA-Z0-9_]{3,30}[a-zA-Z0-9]$');

  static String newId() => SyncChange.uuid();
  static bool validId(String id) => _id.hasMatch(id);

  bool get validContact {
    final text = contact.trim();
    return text.isEmpty ||
        (text.length <= maxContact &&
            !_invalid.hasMatch(text) &&
            (_email.hasMatch(text) || _telegram.hasMatch(text)));
  }

  bool get validMessage {
    final text = message.trim();
    return text.isNotEmpty &&
        text.length <= maxMessage &&
        !_invalid.hasMatch(text);
  }

  bool get valid => validId(id) && validContact && validMessage;

  // Keep unfinished text outside the journal, its exports and its sync queues.
  // A restored journal and a different account each get a separate namespace.
  static final _memory = Expando<Map<String, SupportDraft>>();
  static const _maxBytes = 32 * 1024;

  static String? _key(
    JournalStore store,
    String profile, {
    bool create = false,
  }) {
    final generation = store.withoutBusyWait(
      () =>
          store.localJournalGeneration() ??
          (create ? store.localJournalGeneration(create: true) : null),
    );
    return generation == null
        ? null
        : journalId(generation, 'support-draft-v1', profile);
  }

  static File? _file(JournalStore store, String key) {
    final directory = store.supportDirectory;
    return directory == null
        ? null
        : File('${directory.path}/support-drafts/$key.json');
  }

  static SupportDraft? load(JournalStore store, {String profile = 'local'}) {
    final key = _key(store, profile);
    if (key == null) return null;
    final file = _file(store, key);
    if (file == null) return _memory[store]?[key];
    try {
      if (file.lengthSync() > _maxBytes) return null;
      final data = jsonDecode(file.readAsStringSync());
      if (data case {
        'id': String id,
        'topic': String name,
        'message': String message,
        'contact': String contact,
        'includeDevice': bool includeDevice,
      }) {
        final topic = SupportTopic.values.asNameMap()[name];
        final pending = data['pending'] ?? false;
        if (topic != null && validId(id) && pending is bool) {
          return SupportDraft(
            id: id,
            topic: topic,
            message: message,
            contact: contact,
            includeDevice: includeDevice,
            pending: pending,
          );
        }
      }
    } on PathNotFoundException {
      return null;
    } on FormatException {
      // A damaged draft may contain private data in the parser's error.
      return null;
    }
    return null;
  }

  void save(JournalStore store, {String profile = 'local'}) {
    final key = _key(store, profile, create: true)!;
    final file = _file(store, key);
    if (file == null) {
      (_memory[store] ??= {})[key] = this;
      return;
    }
    final bytes = utf8.encode(
      jsonEncode({
        'id': id,
        'topic': topic.name,
        'message': message,
        'contact': contact,
        'includeDevice': includeDevice,
        'pending': pending,
      }),
    );
    if (bytes.length > _maxBytes) {
      throw const FormatException('Draft too large');
    }
    // A regular directory may inherit group-readable desktop permissions.
    // On POSIX createTemp uses a private (0700) directory.
    final folder = file.parent;
    if (!folder.existsSync()) {
      final staging = folder.parent.createTempSync('.support-');
      try {
        staging.renameSync(folder.path);
      } finally {
        if (staging.existsSync()) staging.deleteSync();
      }
    }
    final staging = File('${file.path}.pending');
    try {
      staging.writeAsBytesSync(bytes, flush: true);
      staging.renameSync(file.path);
    } finally {
      if (staging.existsSync()) staging.deleteSync();
    }
  }

  static void clear(JournalStore store, {String profile = 'local'}) {
    final key = _key(store, profile);
    if (key == null) return;
    final file = _file(store, key);
    if (file == null) {
      _memory[store]?.remove(key);
      return;
    }
    // Also remove an unfinished write after an abrupt shutdown.
    for (final entry in [file, File('${file.path}.pending')]) {
      try {
        entry.deleteSync();
      } on PathNotFoundException {
        // Nothing left to remove.
      }
    }
  }
}
