import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:denoti/build_info.dart';
import 'package:denoti/support/support_client.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/screenshot_fixture.dart';

final _origin = Uri.parse('https://denoti.invalid');

SupportDraft _draft({String contact = '  ', bool includeDevice = false}) =>
    SupportDraft(
      id: SupportDraft.newId(),
      topic: SupportTopic.bug,
      message: '  Помилка 🐞\n<текст>  ',
      contact: contact,
      includeDevice: includeDevice,
    );

void main() {
  test(
    'A screenshot and caption use one request and status only sends the ID',
    () async {
      final draft = SupportDraft(
        id: SupportDraft.newId(),
        topic: SupportTopic.idea,
        message: '  На скриншоті видно помилку. ',
        contact: '',
        includeDevice: false,
        screenshot: SupportScreenshot.fromJpeg(supportJpeg()),
      );
      final http = _Http()
        ..request.reply = () async => _Response(202, '{"status":"unknown"}');
      expect(await http.run(draft), SupportResult.unknown);
      expect(http.uri, _origin.resolve('/v1/support/messages/screenshot'));
      expect(http.posts, 1);
      expect(http.request.followRedirects, isFalse);
      expect(jsonDecode(utf8.decode(http.request.bytes)), {
        'id': draft.id,
        'topic': 'idea',
        'message': 'На скриншоті видно помилку.',
        'screenshot': base64Encode(supportJpeg()),
      });
      final status = _Http();
      expect(await status.check(draft.id), SupportResult.sent);
      expect(status.uri, _origin.resolve('/v1/support/messages/status'));
      expect(jsonDecode(utf8.decode(status.request.bytes)), {'id': draft.id});
    },
  );

  test(
    'Sends only explicitly selected fields and never follows redirects',
    () async {
      for (final enabled in [false, true]) {
        final draft = enabled
            ? _draft(contact: ' @hello_1 ', includeDevice: true)
            : _draft();
        final http = _Http();
        final result = await http.run(draft);
        expect(result, SupportResult.sent);
        expect(http.closed, isTrue);
        expect(http.userAgent, isNull);
        expect(http.posts, 1);
        expect(http.uri, _origin.resolve('/v1/support/messages'));
        final request = http.request;
        expect(request.followRedirects, isFalse);
        expect(request.headers.contentType, ContentType.json);
        expect(request.contentLength, request.bytes.length);
        expect(jsonDecode(utf8.decode(request.bytes)), {
          'id': draft.id,
          'topic': 'bug',
          'message': 'Помилка 🐞\n<текст>',
          if (enabled) 'contact': '@hello_1',
          if (enabled)
            'device': {
              'platform': Platform.operatingSystem,
              'version': buildVersion,
            },
        });
      }
    },
  );

  test(
    'Invalid data or missing and unsafe origins never open a connection',
    () async {
      var clients = 0;
      await HttpOverrides.runZoned(
        () async {
          for (final uri in [
            null,
            Uri.parse('http://denoti.invalid'),
            Uri.parse('https://user@denoti.invalid'),
            Uri.parse('https://denoti.invalid/extra'),
            Uri.parse('https://denoti.invalid?query'),
            Uri.parse('https://denoti.invalid#fragment'),
          ]) {
            expect(
              await SupportClient(uri).send(_draft()),
              SupportResult.unavailable,
            );
          }
          expect(
            await SupportClient(_origin).send(_draft(contact: 'foo')),
            SupportResult.invalid,
          );
          expect(
            await SupportClient(_origin).check('not an id'),
            SupportResult.invalid,
          );
        },
        createHttpClient: (_) {
          clients++;
          return _Http();
        },
      );
      expect(clients, 0);
    },
  );

  test(
    'Only a confirmed 200 sent result clears a pending submission',
    () async {
      for (final (status, body, expected) in [
        (200, '{"status":"sent"}', SupportResult.sent),
        (200, '{"status":"unknown"}', SupportResult.unknown),
        (200, 'not JSON', SupportResult.unknown),
        (200, '{"status":"sent"}${' ' * 1024}', SupportResult.unknown),
        (202, '{"status":"unknown"}', SupportResult.unknown),
        (202, '{"status":"sent"}', SupportResult.unknown),
        (307, '', SupportResult.unavailable),
        (400, '{"status":"invalid"}', SupportResult.invalid),
        (400, '{"error":"bad_request"}', SupportResult.unavailable),
        (400, '', SupportResult.unavailable),
        (400, '{"status":"sent"}', SupportResult.unavailable),
        (413, '', SupportResult.invalid),
        (415, '', SupportResult.invalid),
        (429, '', SupportResult.limited),
        (429, '{"status":"limited"}', SupportResult.limited),
        (429, '{"status":"daily_limit"}', SupportResult.dailyLimit),
        (429, '{"status":"daily_limit"}${' ' * 1024}', SupportResult.limited),
        (503, '', SupportResult.unavailable),
        (504, '', SupportResult.unknown),
      ]) {
        final http = _Http()
          ..request.reply = () async => _Response(status, body);
        expect(await http.run(_draft()), expected, reason: 'HTTP $status');
        expect(http.posts, 1);
        expect(http.closed, isTrue);
      }
    },
  );

  test('A disconnect before sending differs from a lost response', () async {
    final draft = _draft();
    final unavailable = _Http()..offline = true;
    expect(await unavailable.run(draft), SupportResult.offline);
    expect(unavailable.request.bytes, isEmpty);
    final lost = _Http()
      ..request.reply = () async => throw const SocketException('closed');
    expect(await lost.run(draft), SupportResult.unknown);
    expect(lost.posts, 1);
    final check = _Http();
    expect(await check.check(draft.id), SupportResult.sent);
    expect(check.uri, _origin.resolve('/v1/support/messages/status'));
    expect(jsonDecode(utf8.decode(check.request.bytes)), {'id': draft.id});
  });

  test('Checking an unknown result only transmits the ID, even with device consent', () async {
    final draft = _draft(contact: '@hello_1', includeDevice: true);
    for (final (status, body, expected) in [
      (200, '{"status":"sent"}', SupportResult.sent),
      (200, '{"status":"unknown"}', SupportResult.unknown),
      (202, '{"status":"unknown"}', SupportResult.unknown),
      (429, '{"status":"limited"}', SupportResult.limited),
      (503, '{"status":"unavailable"}', SupportResult.unavailable),
    ]) {
      final http = _Http()..request.reply = () async => _Response(status, body);
      expect(await http.check(draft.id), expected);
      expect(http.posts, 1);
      expect(http.uri, _origin.resolve('/v1/support/messages/status'));
      expect(http.request.followRedirects, isFalse);
      expect(jsonDecode(utf8.decode(http.request.bytes)), {'id': draft.id});
      expect(http.closed, isTrue);
    }
  });

  test('A timed out submission never schedules a second delivery', () async {
    final lateReply = Completer<HttpClientResponse>();
    final http = _Http()..request.reply = () => lateReply.future;
    final result = await http.run(
      _draft(),
      timeout: const Duration(milliseconds: 10),
    );
    expect(result, SupportResult.unknown);
    expect(http.closed, isTrue);
    lateReply.complete(_Response(200, '{"status":"sent"}'));
    await Future<void>.delayed(Duration.zero);
    expect(http.posts, 1);
  });
}

// Exercise production serialization and response handling without opening a socket.
class _Http extends Fake implements HttpClient {
  Future<SupportResult> check(String id) => HttpOverrides.runZoned(
    () => SupportClient(_origin).check(id),
    createHttpClient: (_) => this,
  );

  final request = _Request();
  bool offline = false;
  bool closed = false;
  int posts = 0;
  Uri? uri;
  @override
  String? userAgent = 'agent';
  @override
  Duration? connectionTimeout;
  @override
  set findProxy(String Function(Uri)? callback) {}

  Future<SupportResult> run(
    SupportDraft draft, {
    Duration timeout = const Duration(seconds: 1),
  }) => HttpOverrides.runZoned(
    () => SupportClient(_origin, timeout: timeout).send(draft),
    createHttpClient: (_) => this,
  );

  @override
  Future<HttpClientRequest> postUrl(Uri url) async {
    posts++;
    uri = url;
    if (offline) throw const SocketException('offline');
    return request;
  }

  @override
  void close({bool force = false}) => closed = force;
}

class _Request extends Fake implements HttpClientRequest {
  @override
  final HttpHeaders headers = _Headers();
  @override
  bool followRedirects = true;
  @override
  int contentLength = -1;
  final bytes = <int>[];
  @override
  void add(List<int> data) => bytes.addAll(data);

  Future<HttpClientResponse> Function() reply = () async =>
      _Response(200, '{"status":"sent"}');
  @override
  Future<HttpClientResponse> close() => reply();
}

class _Headers extends Fake implements HttpHeaders {
  @override
  ContentType? contentType;
}

class _Response extends Fake implements HttpClientResponse {
  _Response(this.statusCode, this.body);
  @override
  final int statusCode;
  final String body;
  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int>)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) => Stream<List<int>>.value(utf8.encode(body)).listen(
    onData,
    onError: onError,
    onDone: onDone,
    cancelOnError: cancelOnError,
  );
}
