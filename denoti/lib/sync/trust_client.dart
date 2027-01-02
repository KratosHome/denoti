import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/services.dart';

import 'auth_client.dart';
import 'sync_traffic.dart';

final _uuid = RegExp(r'^[0-9a-f]{8}(?:-[0-9a-f]{4}){3}-[0-9a-f]{12}$');
final _opaque = RegExp(r'^[A-Za-z0-9_-]{43}$');

String _id(Object? value) {
  if (value is! String || !_uuid.hasMatch(value)) throw AuthFailure.invalid;
  return value;
}

String _encode(List<int> bytes) => base64Url.encode(bytes).replaceAll('=', '');

Uint8List _decode(Object? value) {
  if (value is! String || !_opaque.hasMatch(value)) throw AuthFailure.invalid;
  try {
    final bytes = base64Url.decode('$value=');
    if (_encode(bytes) != value || bytes.every((byte) => byte == 0)) {
      throw AuthFailure.invalid;
    }
    return bytes;
  } on FormatException {
    throw AuthFailure.invalid;
  }
}

Uint8List _publicBytes(Object? value) {
  final bytes = _decode(value);
  // Only accept the canonical little-endian X25519 public key encoding.
  if (bytes.last > 0x7f ||
      (bytes.last == 0x7f &&
          bytes.first >= 0xed &&
          bytes.getRange(1, 31).every((byte) => byte == 0xff))) {
    throw AuthFailure.invalid;
  }
  return bytes;
}

class TrustDevice {
  const TrustDevice({
    required this.id,
    required this.platform,
    required this.publicKey,
    required this.trusted,
    this.appRules = false,
    this.accountSync = false,
    this.areaEntries = false,
    this.goals = false,
    this.reminders = false,
    this.alarms = false,
    this.counter = false,
    this.relationships = false,
    this.preferences = false,
    this.holidayPreferences = false,
    this.statsPreferences = false,
    this.screenTime = false,
    this.healthDays = false,
    this.workoutSessions = false,
    this.healthSupportUntil,
    this.noteFolders = false,
    this.noteSort = false,
    this.noteFolderColors = false,
    this.attachments = false,
    this.categories,
  });

  final String id;
  final String platform;
  final String publicKey;
  final bool trusted;
  final bool appRules;
  final bool accountSync;
  final bool areaEntries;
  final bool goals;
  final bool reminders;
  final bool alarms;
  final bool counter;
  final bool relationships;
  final bool preferences;
  final bool holidayPreferences;
  final bool statsPreferences;
  final bool screenTime;
  final bool healthDays;
  final bool workoutSessions;
  // Zero is a cold discovery cache. A missing deadline never permits reuse.
  final int? healthSupportUntil;
  final bool noteFolders;
  final bool noteSort;
  final bool noteFolderColors;
  final bool attachments;
  final String? categories;

  // Never forward the selected categories or an arbitrary string as metadata.
  static final _categoryToken = RegExp(r'^v1(?:\.[0-9a-f]{32})?$');
  static bool validCategoryToken(Object? value) =>
      value is String && _categoryToken.hasMatch(value);

  static bool validHealthDeadline(Object? value) =>
      value is int &&
      value >= 0 &&
      value <= 253402300799999 &&
      value % Duration.millisecondsPerDay == 0;
}

/// Only the public key is enrolled. The seed stays in the platform vault.
class DeviceKeys {
  DeviceKeys._(this.seed, this.publicKey);

  final String seed;
  final String publicKey;

  static Future<DeviceKeys> generate() async {
    final seed = SecretKeyData.random(length: 32);
    try {
      return await restore(_encode(seed.bytes));
    } finally {
      seed.destroy();
    }
  }

  static Future<DeviceKeys> restore(String seed) async {
    final raw = _decode(seed);
    SimpleKeyPair? key;
    try {
      key = await X25519().newKeyPairFromSeed(raw);
      return DeviceKeys._(seed, _encode((await key.extractPublicKey()).bytes));
    } finally {
      raw.fillRange(0, raw.length, 0);
      key?.destroy();
    }
  }

  /// Account enrollment and legacy comparison share the same relay keys.
  Future<({String code, Uint8List pairKey})> pair(
    String profileId,
    String localDeviceId,
    TrustDevice peer,
  ) async {
    if (_id(localDeviceId) == _id(peer.id) || publicKey == peer.publicKey) {
      throw AuthFailure.invalid;
    }
    final remote = SimplePublicKey(
      _publicBytes(peer.publicKey),
      type: KeyPairType.x25519,
    );
    final participants = [
      '$localDeviceId:$publicKey',
      '${peer.id}:${peer.publicKey}',
    ]..sort();
    final context = utf8.encode(
      'denoti/pair/v1/${_id(profileId)}/${participants.join('/')}',
    );
    final salt = (await Sha256().hash(context)).bytes;
    final raw = _decode(seed);
    SimpleKeyPair? key;
    SecretKey? secret;
    SecretKeyData? comparison;
    SecretKeyData? relay;
    try {
      final algorithm = X25519();
      key = await algorithm.newKeyPairFromSeed(raw);
      secret = await algorithm.sharedSecretKey(
        keyPair: key,
        remotePublicKey: remote,
      );
      // RFC 7748 section 6.1: abort if the shared secret is all-zero.
      final bytes = await secret.extractBytes();
      if (bytes.fold<int>(0, (acc, byte) => acc | byte) == 0) {
        throw AuthFailure.invalid;
      }
      final hkdf = Hkdf(hmac: Hmac.sha256(), outputLength: 32);
      comparison = await hkdf.deriveKey(
        secretKey: secret,
        nonce: salt,
        info: ascii.encode('denoti/device-comparison/v1'),
      );
      relay = await hkdf.deriveKey(
        secretKey: secret,
        nonce: salt,
        info: ascii.encode('denoti/relay/aes-256-gcm/v1'),
      );
      final number = comparison.bytes.fold<int>(
        0,
        (acc, byte) => (acc * 256 + byte) % 1000000000000,
      );
      return (
        code: number.toString().padLeft(12, '0'),
        pairKey: Uint8List.fromList(relay.bytes),
      );
    } on Object {
      throw AuthFailure.invalid;
    } finally {
      raw.fillRange(0, raw.length, 0);
      key?.destroy();
      secret?.destroy();
      comparison?.destroy();
      relay?.destroy();
    }
  }
}

enum VaultFailure implements Exception { inaccessible, interactionRequired }

/// No file or preferences fallback if the system vault is locked or unavailable.
class DeviceVault {
  const DeviceVault();

  static const _channel = MethodChannel('app.denoti.journal/device_vault');

  String _validate(String value) {
    if (value.isEmpty || utf8.encode(value).length > 65536) {
      throw AuthFailure.invalid;
    }
    return value;
  }

  Future<T?> _invoke<T>(String method, [String? value]) async {
    try {
      return await _channel.invokeMethod<T>(method, value);
    } on PlatformException catch (error) {
      if (error.code == 'interaction_required') {
        throw VaultFailure.interactionRequired;
      }
      throw AuthFailure.unavailable;
    } on Object {
      throw AuthFailure.unavailable;
    }
  }

  Future<String?> read() async {
    final value = await _invoke<String>('read');
    return value == null ? null : _validate(value);
  }

  Future<String?> readInteractive() async {
    final value = await _invoke<String>('readInteractive');
    return value == null ? null : _validate(value);
  }

  Future<void> write(String value) async {
    await _invoke<void>('write', _validate(value));
  }

  Future<void> clear() => _invoke<void>('clear');
}

class TrustClient {
  TrustClient({
    required Uri origin,
    bool allowInsecureLoopback = false,
    this.timeout = const Duration(seconds: 15),
  }) : _origin = origin {
    final loopback =
        allowInsecureLoopback &&
        origin.scheme == 'http' &&
        const {'127.0.0.1', '::1'}.contains(origin.host);
    if ((!loopback && origin.scheme != 'https') ||
        origin.host.isEmpty ||
        (origin.hasPort && (origin.port < 1 || origin.port > 65535)) ||
        origin.userInfo.isNotEmpty ||
        (origin.path != '' && origin.path != '/') ||
        origin.hasQuery ||
        origin.hasFragment ||
        timeout <= Duration.zero) {
      throw ArgumentError('Invalid device service origin');
    }
  }

  final Uri _origin;
  final Duration timeout;

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    String? token,
    Map<String, String>? body,
    bool noContent = false,
    bool attachments = false,
    String categories = 'v1',
  }) async {
    if (token != null && !_opaque.hasMatch(token)) {
      throw AuthFailure.unauthorized;
    }
    final client = HttpClient()..findProxy = (_) => 'DIRECT';
    Future<Map<String, dynamic>> run() async {
      final roster = method == 'GET' && path == '/v1/trust';
      if (roster) SyncTraffic.rosterGets.record();
      final request = await client.openUrl(method, _origin.resolve(path));
      request.followRedirects = false;
      if (roster) {
        request.headers.set('X-Denoti-Sync-Features', 'app-rules-v1');
        request.headers.set('X-Denoti-Account-Sync', 'v1');
        request.headers.set('X-Denoti-Area-Entries', 'v1');
        request.headers.set('X-Denoti-Goals', 'v1');
        request.headers.set('X-Denoti-Reminders', 'v1');
        request.headers.set('X-Denoti-Alarms', 'v1');
        request.headers.set('X-Denoti-Counter', 'v1');
        request.headers.set('X-Denoti-Relationships', 'v1');
        request.headers.set('X-Denoti-Preferences', 'v1');
        request.headers.set('X-Denoti-Holiday-Preferences', 'v1');
        request.headers.set('X-Denoti-Stats-Preferences', 'v1');
        request.headers.set('X-Denoti-Screen-Time', 'v1');
        request.headers.set('X-Denoti-Health-Days', 'v1');
        request.headers.set('X-Denoti-Workout-Sessions', 'v1');
        request.headers.set('X-Denoti-Health-Discovery', 'v1');
        request.headers.set('X-Denoti-Note-Folders', 'v1');
        request.headers.set('X-Denoti-Note-Sort', 'v1');
        request.headers.set('X-Denoti-Note-Folder-Colors', 'v1');
        request.headers.set('X-Denoti-Categories', categories);
        if (attachments) request.headers.set('X-Denoti-Attachments', 'v1');
      }
      if (token != null) {
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
      }
      if (body != null) {
        request.headers.contentType = ContentType.json;
        request.add(utf8.encode(jsonEncode(body)));
      }
      final response = await request.close();
      switch (response.statusCode) {
        case 400:
          throw AuthFailure.invalid;
        case 401:
          throw AuthFailure.unauthorized;
        case 403 || 409:
          throw AuthFailure.conflict;
        case 204 when noContent:
          return const {};
        case 200 when !noContent:
          break;
        default:
          throw AuthFailure.unavailable;
      }
      final bytes = BytesBuilder(copy: false);
      await for (final part in response) {
        if (bytes.length + part.length > 65536) throw AuthFailure.invalid;
        bytes.add(part);
      }
      final result = jsonDecode(utf8.decode(bytes.takeBytes()));
      if (result is! Map<String, dynamic>) throw AuthFailure.invalid;
      return result;
    }

    try {
      return await run().timeout(timeout);
    } on AuthFailure {
      rethrow;
    } on FormatException {
      throw AuthFailure.invalid;
    } on Object {
      throw AuthFailure.unavailable;
    } finally {
      client.close(force: true);
    }
  }

  Future<List<TrustDevice>> devices(
    String token, {
    bool attachments = false,
    String categories = 'v1',
  }) async {
    if (!TrustDevice.validCategoryToken(categories)) throw AuthFailure.invalid;
    final response = await _request(
      'GET',
      '/v1/trust',
      token: token,
      attachments: attachments,
      categories: categories,
    );
    final entries = response['devices'];
    if (response.length != 1 || entries is! List) throw AuthFailure.invalid;
    final seenIds = <String>{};
    final seenKeys = <String>{};
    const features = {
      'appRules',
      'accountSync',
      'areaEntries',
      'goals',
      'reminders',
      'alarms',
      'counter',
      'relationships',
      'preferences',
      'holidayPreferences',
      'statsPreferences',
      'screenTime',
      'healthDays',
      'workoutSessions',
      'noteFolders',
      'noteSort',
      'noteFolderColors',
      'attachments',
    };
    return entries.map<TrustDevice>((entry) {
      if (entry is! Map<String, dynamic> ||
          entry.length !=
              4 +
                  features.where(entry.containsKey).length +
                  (entry.containsKey('healthSupportUntil') ? 1 : 0) +
                  (entry.containsKey('categories') ? 1 : 0) ||
          (entry.containsKey('categories') &&
              (entry['trusted'] != true ||
                  !TrustDevice.validCategoryToken(entry['categories']))) ||
          features.any(
            (key) => entry.containsKey(key) && entry[key] is! bool,
          ) ||
          (entry['areaEntries'] == true && entry['trusted'] != true) ||
          (entry['goals'] == true && entry['areaEntries'] != true) ||
          (entry['reminders'] == true && entry['goals'] != true) ||
          (entry['alarms'] == true && entry['reminders'] != true) ||
          (entry['counter'] == true && entry['reminders'] != true) ||
          (entry['relationships'] == true && entry['counter'] != true) ||
          (entry['preferences'] == true && entry['trusted'] != true) ||
          (entry.containsKey('holidayPreferences') &&
              !entry.containsKey('preferences')) ||
          (entry['holidayPreferences'] == true &&
              entry['preferences'] != true) ||
          (entry.containsKey('statsPreferences') &&
              !entry.containsKey('preferences')) ||
          (entry['statsPreferences'] == true && entry['preferences'] != true) ||
          (entry['screenTime'] == true && entry['trusted'] != true) ||
          (entry.containsKey('healthDays') &&
              !entry.containsKey('areaEntries')) ||
          (entry['healthDays'] == true && entry['areaEntries'] != true) ||
          (entry.containsKey('workoutSessions') &&
              !entry.containsKey('healthDays')) ||
          (entry['workoutSessions'] == true && entry['healthDays'] != true) ||
          (entry.containsKey('healthSupportUntil') &&
              (entry['trusted'] != true ||
                  !TrustDevice.validHealthDeadline(
                    entry['healthSupportUntil'],
                  ) ||
                  (entry['healthSupportUntil'] == 0
                      ? entry['areaEntries'] != false ||
                            entry['healthDays'] != false
                      : entry['healthDays'] != true))) ||
          (entry['noteFolders'] == true && entry['trusted'] != true) ||
          (entry['noteSort'] == true && entry['noteFolders'] != true) ||
          (entry['noteFolderColors'] == true && entry['noteFolders'] != true) ||
          (entry['attachments'] == true && entry['trusted'] != true) ||
          (entry['accountSync'] == true && entry['trusted'] != true) ||
          !const {
            'android',
            'ios',
            'linux',
            'macos',
            'windows',
          }.contains(entry['platform']) ||
          entry['trusted'] is! bool) {
        throw AuthFailure.invalid;
      }
      final id = _id(entry['id']);
      _publicBytes(entry['publicKey']);
      final publicKey = entry['publicKey'] as String;
      if (!seenIds.add(id) || !seenKeys.add(publicKey)) {
        throw AuthFailure.invalid;
      }
      return TrustDevice(
        id: id,
        platform: entry['platform'] as String,
        publicKey: publicKey,
        trusted: entry['trusted'] as bool,
        appRules: entry['appRules'] == true,
        areaEntries: entry['areaEntries'] == true,
        goals: entry['goals'] == true,
        reminders: entry['reminders'] == true,
        alarms: entry['alarms'] == true,
        counter: entry['counter'] == true,
        relationships: entry['relationships'] == true,
        preferences: entry['preferences'] == true,
        holidayPreferences: entry['holidayPreferences'] == true,
        statsPreferences: entry['statsPreferences'] == true,
        screenTime: entry['screenTime'] == true,
        healthDays: entry['healthDays'] == true,
        workoutSessions: entry['workoutSessions'] == true,
        healthSupportUntil: entry['healthSupportUntil'] as int?,
        noteFolders: entry['noteFolders'] == true,
        noteSort: entry['noteSort'] == true,
        noteFolderColors: entry['noteFolderColors'] == true,
        attachments: attachments && entry['attachments'] == true,
        categories: entry['categories'] as String?,
        accountSync: entry['accountSync'] == true,
      );
    }).toList();
  }

  Future<void> enroll(String token, String publicKey) =>
      _register('/v1/trust', token, publicKey);

  Future<void> enrollAccount(String token, String publicKey) =>
      _register('/v1/trust/account', token, publicKey);

  Future<void> _register(String path, String token, String publicKey) async {
    _publicBytes(publicKey);
    await _request(
      'POST',
      path,
      token: token,
      body: {'publicKey': publicKey},
      noContent: true,
    );
  }

  Future<void> approve(String token, TrustDevice peer) async {
    _publicBytes(peer.publicKey);
    await _request(
      'POST',
      '/v1/trust/approve',
      token: token,
      body: {'deviceId': _id(peer.id), 'publicKey': peer.publicKey},
      noContent: true,
    );
  }

  String _credential(Object? value) {
    _decode(value);
    return value as String;
  }

  Future<String> issueRefresh(String token) async {
    final data = await _request(
      'POST',
      '/v1/session/refresh-token',
      token: token,
    );
    if (data.length != 1) throw AuthFailure.invalid;
    return _credential(data['refreshToken']);
  }

  Future<({AuthResult grant, String refreshToken})> rotate(
    String refreshToken,
  ) async {
    final data = await _request(
      'POST',
      '/v1/session/rotate',
      body: {'refreshToken': _credential(refreshToken)},
    );
    final expires = data['expiresAt'];
    final expiry = expires is String ? DateTime.tryParse(expires) : null;
    final next = _credential(data['refreshToken']);
    final access = _credential(data['token']);
    if (data.length != 6 ||
        next == refreshToken ||
        access == next ||
        access == refreshToken ||
        expiry == null ||
        !expiry.isUtc ||
        expiry.toIso8601String() != expires ||
        !expiry.isAfter(DateTime.now())) {
      throw AuthFailure.invalid;
    }
    return (
      grant: AuthResult(
        token: access,
        expiresAt: expiry,
        profileId: _id(data['profileId']),
        deviceId: _id(data['deviceId']),
        sessionId: _id(data['sessionId']),
      ),
      refreshToken: next,
    );
  }

  Future<void> revoke(String token, String deviceId) async {
    await _request(
      'DELETE',
      '/v1/trust/${_id(deviceId)}',
      token: token,
      noContent: true,
    );
  }

  Future<void> deleteProfile(String token) async {
    await _request('DELETE', '/v1/me', token: token, noContent: true);
  }
}
