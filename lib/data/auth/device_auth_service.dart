import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:flutter_timezone/flutter_timezone.dart';

class DeviceFailure implements Exception {
  final String code;
  @override
  String toString() => 'DeviceFailure($code)';
  final bool retryable;
  const DeviceFailure(this.code, {this.retryable = false});
  bool get security => const {
    'device_revoked',
    'device_identity_conflict',
    'firebase_wrong_project',
    'firebase_wrong_provider',
    'local_identity_changed',
    'insecure_endpoint',
  }.contains(code);
}

class DeviceAuthService extends GetxService {
  DeviceAuthService({required this.baseUrl, this.debugMode = false});
  final String baseUrl;
  final bool debugMode;
  static const _storage = FlutterSecureStorage();
  static const _bridge = MethodChannel('nazar/device_certificate');
  final _client = http.Client();
  final failure = Rxn<DeviceFailure>();
  Map<String, dynamic> _session = {};
  Future<String?>? _flight;
  Future<void>? _syncFlight;
  StreamSubscription<String>? _subscription;
  String? _installation;
  String? _uid;
  String? _pendingFcm;
  bool _closed = false;
  static const _recover = {
    'refresh_token_reused',
    'refresh_token_invalid',
    'refresh_token_expired',
    'session_revoked',
    'device_not_found',
    'access_token_invalid',
  };
  DateTime? _date(String key) => DateTime.tryParse('${_session[key]}');
  bool get hasValidToken =>
      _session['access_token'] is String &&
      (_date(
            'expiry',
          )?.isAfter(DateTime.now().add(const Duration(seconds: 30))) ??
          false);

  Future<DeviceAuthService> init() async {
    final raw = await _storage.read(key: 'device_v2_session');
    if (raw != null) {
      try {
        _session = Map<String, dynamic>.from(jsonDecode(raw) as Map);
      } catch (_) {
        _session = {};
      }
    }
    _installation = await _storage.read(key: 'device_v2_installation');
    _uid = await _storage.read(key: 'device_v2_uid');
    // ignore: deprecated_member_use
    _subscription = FirebaseMessaging.instance.onTokenRefresh.listen((token) {
      _pendingFcm = token;
      unawaited(syncFcm().catchError((Object _) {}));
    });
    return this;
  }

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    String? token,
    Map<String, dynamic>? body,
  }) async {
    final uri = Uri.parse(
      '${baseUrl.replaceFirst(RegExp(r'/+$'), '')}/device/$path',
    );
    if (uri.scheme != 'https') throw const DeviceFailure('insecure_endpoint');
    final req = http.Request(method, uri)..followRedirects = false;
    req.headers.addAll({
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    });
    if (body != null) req.body = jsonEncode(body);
    final response = await (() async => http.Response.fromStream(
      await _client.send(req),
    ))().timeout(const Duration(seconds: 30));
    Map<String, dynamic> json;
    try {
      json = Map<String, dynamic>.from(jsonDecode(response.body) as Map);
    } catch (_) {
      throw const DeviceFailure('server_response_invalid', retryable: true);
    }
    if (response.statusCode >= 200 &&
        response.statusCode < 300 &&
        json['success'] == true) {
      final data = json['data'];

      if (data is! Map<String, dynamic>) {
        throw const DeviceFailure('server_response_invalid', retryable: true);
      }

      return data;
    }
    final error = json['error'];
    throw DeviceFailure(
      error is Map ? '${error['code']}' : 'http_${response.statusCode}',
      retryable:
          response.statusCode >= 500 ||
          response.statusCode == 429 ||
          (error is Map && error['retryable'] == true),
    );
  }

  Future<String> _save(Map<String, dynamic> data) async {
    if (data['access_token'] is! String ||
        data['refresh_token'] is! String ||
        data['expires_in'] is! num) {
      throw const DeviceFailure('server_response_invalid', retryable: true);
    }
    final next = {
      ...data,
      'expiry': DateTime.now()
          .add(Duration(seconds: (data['expires_in'] as num).toInt()))
          .toIso8601String(),
    };
    await _storage.write(key: 'device_v2_session', value: jsonEncode(next));
    _session = next;
    return data['access_token'] as String;
  }

  void invalidateAccess() => _session.remove('expiry');

  Future<String?> getAccessToken() => _ensure();
  Future<String?> registerDevice() => _ensure();
  Future<String?> refreshAccessToken({String? rejectedToken}) =>
      _ensure(force: true, rejectedToken: rejectedToken);
  Future<String?> _ensure({bool force = false, String? rejectedToken}) {
    if (failure.value?.security == true) return Future.error(failure.value!);
    return _flight ??= _run(
      force: force,
      rejectedToken: rejectedToken,
    ).whenComplete(() => _flight = null);
  }

  Future<String?> _run({required bool force, String? rejectedToken}) async {
    try {
      if (hasValidToken &&
          (!force ||
              (rejectedToken != null &&
                  rejectedToken != _session['access_token']))) {
        return _session['access_token'] as String;
      }
      if (_session['refresh_token'] is String) {
        try {
          return await _save(
            await _request(
              'POST',
              'refresh',
              body: {'refresh_token': _session['refresh_token']},
            ),
          );
        } on DeviceFailure catch (e) {
          if (!_recover.contains(e.code)) rethrow;
        }
      }
      return await _register();
    } on DeviceFailure catch (e) {
      if (e.security) failure.value = e;
      rethrow;
    }
  }

  Future<String> _register() async {
    final auth = FirebaseAuth.instance;
    final restored =
        auth.currentUser ??
        await auth.authStateChanges().first.timeout(
          const Duration(seconds: 10),
        );
    if (_uid != null && restored?.uid != _uid) {
      throw const DeviceFailure('local_identity_changed');
    }
    final user =
        restored ??
        (await auth.signInAnonymously().timeout(
          const Duration(seconds: 20),
        )).user;

    if (user == null) {
      throw const DeviceFailure('firebase_user_unavailable', retryable: true);
    }
    _uid ??= user.uid;
    await _storage.write(key: 'device_v2_uid', value: _uid);
    _installation ??= const Uuid().v4();
    await _storage.write(key: 'device_v2_installation', value: _installation);
    final id = await user.getIdToken(true).timeout(const Duration(seconds: 20));
    if (id == null) throw const DeviceFailure('firebase_token_invalid');
    final platform = Platform.isAndroid ? 'android' : 'ios';
    final pkg = await PackageInfo.fromPlatform();
    final info = DeviceInfoPlugin();
    final device = <String, dynamic>{};
    final app = <String, dynamic>{
      'version': pkg.version,
      'build_number': pkg.buildNumber,
      'build_mode': kReleaseMode
          ? 'release'
          : kProfileMode
          ? 'profile'
          : 'debug',
    };
    if (Platform.isAndroid) {
      final d = await info.androidInfo;
      device.addAll({
        'manufacturer': d.manufacturer,
        'brand': d.brand,
        'model': d.model,
        'os_name': 'Android',
        'os_version': d.version.release,
        'sdk_int': d.version.sdkInt,
      });
      try {
        final certs = await _bridge
            .invokeListMethod<String>('sha256')
            .timeout(const Duration(seconds: 2));
        if (certs != null && certs.isNotEmpty) {
          app['signing_cert_sha256'] = certs;
        }
      } catch (_) {} // Optional metadata, never authentication proof.
    } else if (Platform.isIOS) {
      final d = await info.iosInfo;
      device.addAll({
        'manufacturer': 'Apple',
        'model': d.utsname.machine,
        'os_name': 'iOS',
        'os_version': d.systemVersion,
      });
    } else {
      throw const DeviceFailure('unsupported_platform');
    }
    String? timezone;
    try {
      timezone = (await FlutterTimezone.getLocalTimezone()).identifier;
    } catch (_) {}

    final data = await _request(
      'POST',
      'register',
      token: id,
      body: {
        'installation_uuid': _installation,
        'platform': platform,
        'release_channel': !kReleaseMode
            ? 'dev'
            : Platform.isIOS
            ? 'app_store'
            : const String.fromEnvironment(
                'RELEASE_CHANNEL',
                defaultValue: 'github_apk',
              ),
        'device': device,
        'app': app,
        'locale': PlatformDispatcher.instance.locale.toLanguageTag(),
        'timezone': ?timezone,
      },
    );
    return _save(data);
  }

  Future<String?> _getFcm() async {
    try {
      if (Platform.isIOS &&
          await FirebaseMessaging.instance.getAPNSToken() == null) {
        return null;
      }
      // ignore: deprecated_member_use
      return await FirebaseMessaging.instance.getToken().timeout(
        const Duration(seconds: 10),
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> syncFcm() =>
      _syncFlight ??= _drainFcm().whenComplete(() => _syncFlight = null);
  Future<void> _drainFcm() async {
    do {
      await _sync();
    } while (_pendingFcm != null &&
        !_closed &&
        failure.value?.security != true);
  }

  Future<void> _sync() async {
    if (_closed || failure.value?.security == true) return;
    final token = _pendingFcm ?? await _getFcm();
    if (token == null) return;
    final access = await getAccessToken();
    try {
      try {
        await _request(
          'PUT',
          'fcm-token',
          token: access,
          body: {'fcm_token': token},
        );
      } on DeviceFailure catch (e) {
        if (!{
          'access_token_expired',
          'access_token_invalid',
          'session_revoked',
        }.contains(e.code)) {
          rethrow;
        }
        final fresh = await refreshAccessToken(rejectedToken: access);
        await _request(
          'PUT',
          'fcm-token',
          token: fresh,
          body: {'fcm_token': token},
        );
      }
    } on DeviceFailure catch (e) {
      if (e.security) failure.value = e;
      rethrow;
    }
    if (_pendingFcm == token) _pendingFcm = null;
  }

  Future<void> checkStatus() async {
    try {
      var access = await getAccessToken();
      Map<String, dynamic> status;
      try {
        status = await _request('GET', 'status', token: access);
      } on DeviceFailure catch (e) {
        if (!{
          'access_token_expired',
          'access_token_invalid',
          'session_revoked',
          'device_not_found',
        }.contains(e.code)) {
          rethrow;
        }
        access = await refreshAccessToken(rejectedToken: access);
        status = await _request('GET', 'status', token: access);
      }
      if (status['revoked'] == true) {
        throw const DeviceFailure('device_revoked');
      }
    } on DeviceFailure catch (e) {
      if (e.security) failure.value = e;
      rethrow;
    }
  }

  String? responseCode(http.Response response) {
    try {
      return jsonDecode(response.body)['error']['code'] as String?;
    } catch (_) {
      return null;
    }
  }

  void observeResponse(http.Response response) {
    try {
      final json = jsonDecode(response.body);
      final e = DeviceFailure('${json['error']['code']}');
      if (e.security) failure.value = e;
    } catch (_) {}
  }

  @override
  void onClose() {
    _closed = true;
    _subscription?.cancel();
    _client.close();
    super.onClose();
  }
}
