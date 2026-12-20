part of 'journal_store.dart';

// The SQLite snapshot, journal exchange and account credentials never carry
// this installation's permission. A new recipient or policy requires opt-in.
final class _AnalyticsConsent {
  _AnalyticsConsent(Directory? directory)
    : _file = directory == null
          ? null
          : File('${directory.path}/analytics-consent-v1') {
    final file = _file;
    if (file == null) return;
    try {
      if (!file.existsSync() || file.lengthSync() > 512) return;
      final text = file.readAsStringSync();
      final uri = Uri.tryParse(text.trim());
      if (uri != null && _valid(uri) && text == '${uri.origin}\n') {
        recipient.value = uri.origin;
      }
    } on Object {
      // Unreadable or incomplete permission must not prevent opening the diary.
    }
  }

  final File? _file;
  final recipient = ValueNotifier<String?>(null);

  bool _valid(Uri uri) =>
      (uri.scheme == 'https' ||
          uri.scheme == 'http' &&
              const {'127.0.0.1', '::1'}.contains(uri.host)) &&
      uri.host.isNotEmpty &&
      uri.userInfo.isEmpty &&
      (uri.path.isEmpty || uri.path == '/') &&
      !uri.hasQuery &&
      !uri.hasFragment &&
      uri.port > 0 &&
      uri.port <= 65535 &&
      uri.origin.length < 512;

  void set(Uri origin, bool enabled) {
    final file = _file;
    if (enabled) {
      if (!_valid(origin)) throw ArgumentError('Invalid analytics origin');
      file?.writeAsStringSync('${origin.origin}\n', flush: true);
      recipient.value = origin.origin;
    } else {
      recipient.value = null;
      try {
        file?.deleteSync();
      } on PathNotFoundException {
        // Already off, including when retrying after a storage error.
      }
    }
  }

  void dispose() {
    recipient.value = null;
    recipient.dispose();
  }
}
