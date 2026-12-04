import 'dart:convert';
import 'dart:io';
import 'dart:ui';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../auth/device_auth_service.dart';
import '../../controller/home_layout_controller.dart';

class SupportService {
  static DeviceAuthService get auth => Get.find<DeviceAuthService>();
  static bool get available =>
      Get.isRegistered<DeviceAuthService>() && !auth.debugMode;
  static Future<http.Response> request(
    String path, {
    Map<String, dynamic>? body,
    File? file,
    void Function(double)? onProgress,
  }) async {
    if (!available) {
      throw StateError('Support requires production device authentication.');
    }
    final uri = Uri.parse(
      '${auth.baseUrl.replaceFirst(RegExp(r'/+$'), '')}/support/$path',
    );
    Future<http.Response> send(String token) async {
      final headers = {'Authorization': 'Bearer $token'};
      if (file != null) {
        final req = _ProgressRequest(uri, onProgress)..headers.addAll(headers);
        req.files.add(
          await http.MultipartFile.fromPath(
            'file',
            file.path,
            contentType: MediaType('application', 'octet-stream'),
          ),
        );
        return http.Response.fromStream(await req.send());
      }
      if (body == null) return http.get(uri, headers: headers);
      return http.post(
        uri,
        headers: {...headers, 'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );
    }

    final token = await auth.getAccessToken();
    if (token == null) throw StateError('Authentication unavailable.');
    var r = await send(token).timeout(const Duration(seconds: 40));
    if (r.statusCode == 401) {
      final fresh = await auth.refreshAccessToken(rejectedToken: token);
      if (fresh != null) {
        r = await send(fresh).timeout(const Duration(seconds: 40));
      }
    }
    auth.observeResponse(r);
    return r;
  }

  static Future<dynamic> json(
    String path, {
    Map<String, dynamic>? body,
    File? file,
    void Function(double)? onProgress,
  }) async {
    final r = await request(
      path,
      body: body,
      file: file,
      onProgress: onProgress,
    );
    if (r.statusCode < 200 || r.statusCode >= 300) {
      throw SupportFailure(r.statusCode);
    }
    return jsonDecode(utf8.decode(r.bodyBytes));
  }

  static Future<Map<String, dynamic>> diagnostics() async {
    final p = await PackageInfo.fromPlatform();
    const channel = String.fromEnvironment(
      'RELEASE_CHANNEL',
      defaultValue: 'unknown',
    );
    final extra = <String, dynamic>{};
    try {
      final info = DeviceInfoPlugin();
      if (Platform.isAndroid) {
        final d = await info.androidInfo;
        extra.addAll({
          'manufacturer': d.manufacturer,
          'device_model': d.model,
          'os_version': d.version.release,
          if (d.supportedAbis.isNotEmpty) 'architecture': d.supportedAbis.first,
        });
      }
      if (Platform.isIOS) {
        final d = await info.iosInfo;
        extra.addAll({
          'manufacturer': 'Apple',
          'device_model': d.utsname.machine,
          'os_version': d.systemVersion,
        });
      }
    } catch (_) {}
    final views = PlatformDispatcher.instance.views;
    if (views.isNotEmpty) {
      final size = views.first.physicalSize;
      if (size.width > 0 && size.height > 0) {
        extra['screen_width'] = size.width.round();
        extra['screen_height'] = size.height.round();
      }
    }
    return {
      ...extra,
      'dart_version': Platform.version.split(' ').first,
      'platform': Platform.isAndroid ? 'android' : 'ios',
      'app_version': p.version,
      'build_number': int.tryParse(p.buildNumber),
      'release_channel':
          [
            'production',
            'development',
            'github',
            'playstore',
            'appstore',
          ].contains(channel)
          ? channel
          : 'unknown',
      'locale': Platform.localeName.split('.').first,
      if (Get.isRegistered<HomeLayoutController>())
        'theme': Get.find<HomeLayoutController>().currentLayout.value,
    };
  }
}

class SupportFailure implements Exception {
  final int status;
  SupportFailure(this.status);
  @override
  String toString() => status == 429
      ? 'Report limit reached. Try again later.'
      : status == 409
      ? 'This report is closed.'
      : 'Request failed (HTTP $status).';
}

class _ProgressRequest extends http.MultipartRequest {
  final void Function(double)? progress;
  _ProgressRequest(Uri uri, this.progress) : super('POST', uri);
  @override
  http.ByteStream finalize() {
    final total = contentLength;
    var sent = 0;
    return http.ByteStream(
      super.finalize().map((chunk) {
        sent += chunk.length;
        if (total > 0) {
          progress?.call((sent / total).clamp(0.0, 1.0).toDouble());
        }
        return chunk;
      }),
    );
  }
}
