import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import '../build_info.dart';
import 'support_draft.dart';

export 'support_draft.dart';

enum SupportResult {
  sent,
  unknown,
  unavailable,
  invalid,
  limited,
  dailyLimit,
  offline,
}

/// A manual submission has no account credentials or background retry.
class SupportClient {
  const SupportClient(
    this._origin, {
    this.timeout = const Duration(seconds: 15),
  });

  final Uri? _origin;
  final Duration timeout;
  static const _messages = '/v1/support/messages';

  Future<SupportResult> send(SupportDraft draft) async {
    if (!draft.valid) return SupportResult.invalid;
    final image = draft.screenshot?.bytes;
    return _post(image == null ? _messages : '$_messages/screenshot', {
      'id': draft.id,
      'topic': draft.topic.name,
      'message': draft.message.trim(),
      if (draft.contact.trim().isNotEmpty) 'contact': draft.contact.trim(),
      if (draft.includeDevice)
        'device': {
          'platform': Platform.operatingSystem,
          'version': buildVersion,
        },
    }, image: image);
  }

  /// A lost acknowledgement must not cause the content to be sent again.
  Future<SupportResult> check(String id) async {
    if (!SupportDraft.validId(id)) return SupportResult.invalid;
    return _post('$_messages/status', {'id': id});
  }

  Future<SupportResult> _post(
    String path,
    Map<String, Object> payload, {
    Uint8List? image,
  }) async {
    final origin = _origin;
    if (origin == null ||
        origin.scheme != 'https' ||
        origin.host.isEmpty ||
        origin.userInfo.isNotEmpty ||
        origin.hasQuery ||
        origin.hasFragment ||
        (origin.path.isNotEmpty && origin.path != '/') ||
        origin.port < 1 ||
        origin.port > 65535) {
      return SupportResult.unavailable;
    }
    HttpClient? client;
    var dispatched = false;
    try {
      final body = image == null
          ? utf8.encode(jsonEncode(payload))
          : await _withScreenshot(payload, image);
      final http = client = HttpClient()
        ..userAgent = null
        ..connectionTimeout = timeout
        ..findProxy = (_) => 'DIRECT';
      final request = await http.postUrl(origin.resolve(path)).timeout(timeout);
      request
        ..followRedirects = false
        ..headers.contentType = ContentType.json
        ..contentLength = body.length;
      dispatched = true;
      request.add(body);
      return await _result(request).timeout(timeout);
    } on SocketException {
      return dispatched ? SupportResult.unknown : SupportResult.offline;
    } on Object {
      // Once the body leaves this client, a lost reply cannot prove failure.
      return dispatched ? SupportResult.unknown : SupportResult.unavailable;
    } finally {
      client?.close(force: true);
    }
  }

  static Future<Uint8List> _withScreenshot(
    Map<String, Object> fields,
    Uint8List image,
  ) => Isolate.run(
    () =>
        utf8.encode(jsonEncode({...fields, 'screenshot': base64Encode(image)})),
  );

  Future<SupportResult> _result(HttpClientRequest request) async {
    final response = await request.close();
    switch (response.statusCode) {
      case 413 || 415:
        return SupportResult.invalid;
      case 429:
        return await _status(response) == 'daily_limit'
            ? SupportResult.dailyLimit
            : SupportResult.limited;
      case 404 || 405 || 503 || >= 300 && < 400:
        return SupportResult.unavailable;
      case 400:
        // Earlier servers reject POST bodies on unknown routes with bad_request.
        return await _status(response) == 'invalid'
            ? SupportResult.invalid
            : SupportResult.unavailable;
      case 200:
        if (await _status(response) == 'sent') return SupportResult.sent;
    }
    return SupportResult.unknown;
  }

  Future<String?> _status(HttpClientResponse response) async {
    final bytes = BytesBuilder(copy: false);
    await for (final chunk in response) {
      if (bytes.length + chunk.length > 1024) return null;
      bytes.add(chunk);
    }
    try {
      final data = jsonDecode(utf8.decode(bytes.takeBytes()));
      if (data case {'status': String value}) return value;
    } on FormatException {
      return null;
    }
    return null;
  }
}
