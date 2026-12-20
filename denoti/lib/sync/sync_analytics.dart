import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:listen/listen.dart' show ValueListenable;

import '../build_info.dart';
import 'auth_client.dart';

enum SyncResult { success, unavailable, unauthorized }

/// Best effort, independent of the authenticated sync transport. No retries,
/// persistent queue, per-record counters or raw error values.
final class SyncAnalytics {
  SyncAnalytics(AuthClient client, this._recipient)
    : _endpoint = client.origin.resolve('/v1/analytics/sync'),
      _platform = client.platform;

  final Uri _endpoint;
  final String _platform;
  final ValueListenable<String?> _recipient;
  final _sent = <SyncResult, Stopwatch>{};
  static const _timeout = Duration(seconds: 3);
  static final _version = RegExp(
    r'^(?:0|[1-9][0-9]{0,3})(?:\.(?:0|[1-9][0-9]{0,3})){2}\+(?:0|[1-9][0-9]{0,9})$',
  );

  bool get enabled => _recipient.value == _endpoint.origin;

  Future<void> report(SyncResult result) async {
    if (!enabled || !_version.hasMatch(buildVersion)) return;
    final last = _sent[result];
    if (last != null && last.elapsed < const Duration(minutes: 15)) return;
    _sent[result] = Stopwatch()..start();

    HttpClient? client;
    void cancel() => client?.close(force: true);
    try {
      _recipient.addListener(cancel);
      final http = client = HttpClient();
      http.userAgent = null;
      http.connectionTimeout = _timeout;
      http.findProxy = (_) => 'DIRECT';
      final body = utf8.encode(
        jsonEncode({
          'version': buildVersion,
          'platform': _platform,
          'result': result.name,
        }),
      );
      final request = await http.postUrl(_endpoint).timeout(_timeout);
      if (!enabled) return;
      request
        ..followRedirects = false
        ..headers.contentType = ContentType.json
        ..contentLength = body.length
        ..add(body);
      await request.close().timeout(_timeout);
    } on Object {
      // Reporting failure must neither affect delivery nor generate a report.
    } finally {
      _recipient.removeListener(cancel);
      cancel();
    }
  }
}
