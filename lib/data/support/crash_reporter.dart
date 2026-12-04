import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import '../../view/base/custom_snackbar.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'support_service.dart';

/// Conservative opt-in Dart error reporting. No framework rendering errors.
class CrashReporter {
  static SharedPreferences? _prefs;
  static bool get enabled => _prefs?.getBool('support.crash.consent') ?? true;
  static const _key = 'support.crash.queue.v1';
  static bool _busy = false;
  static const testMode = bool.fromEnvironment('CRASH_TEST_MODE');
  static bool get allowedBuild => kReleaseMode || testMode;
  static void notice(
    String text, {
    bool isError = false,
    bool pending = false,
  }) {
    if (Get.context == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (Get.context == null) return;
      try {
        showCustomSnackBar(text, isError: isError, isLoading: pending);
      } catch (_) {}
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  static final _seen = <String, DateTime>{};
  static Timer? _timer;
  static Future<void> init(SharedPreferences prefs) async {
    _prefs = prefs;
    final previous = PlatformDispatcher.instance.onError;
    PlatformDispatcher.instance.onError = (error, stack) {
      unawaited(capture(error, stack));
      return previous?.call(error, stack) ?? false;
    };
    _timer?.cancel();
    _timer = Timer.periodic(
      const Duration(minutes: 5),
      (_) => unawaited(flush()),
    );
    unawaited(flush());
  }

  static Future<void> setConsent(bool value) async {
    await _prefs?.setBool('support.crash.consent', value);
    if (!value) {
      await _prefs?.remove(_key);
      _seen.clear();
      final prefs = _prefs;
      if (prefs != null) {
        for (final key in prefs.getKeys().where(
          (k) => k.startsWith('support.crash.seen.'),
        )) {
          await prefs.remove(key);
        }
      }
    }
  }

  static Future<void> test() async {
    if (!testMode || !enabled || !SupportService.available) {
      notice("Enable diagnostics and production authentication first");
      return;
    }
    await capture(
      StateError("Controlled crash test"),
      StackTrace.current,
      testing: true,
    );
    await flush();
  }

  static Future<void> capture(
    Object error,
    StackTrace stack, {
    bool testing = false,
  }) async {
    if (!enabled || !allowedBuild || !SupportService.available || _busy) return;
    // Only unexpected unhandled programming failures; never report raw messages.
    if (error is! StateError &&
        error is! TypeError &&
        error is! RangeError &&
        error is! AssertionError) {
      return;
    }
    _busy = true;
    try {
      final frames = <Map<String, dynamic>>[];
      final pattern = RegExp(
        r'^#\d+\s+([^\n]+?)\s+\((package:[A-Za-z0-9_./-]+\.dart):(\d+):(\d+)\)',
      );
      for (final line in stack.toString().split('\n')) {
        final m = pattern.firstMatch(line);
        if (m == null || m.group(2)!.contains('..')) continue;
        frames.add({
          'symbol': m
              .group(1)!
              .replaceAll(RegExp(r'[^A-Za-z0-9_.$<>:/-]'), '_'),
          'file': m.group(2),
          'line': int.parse(m.group(3)!),
          'column': int.parse(m.group(4)!),
        });
        if (frames.length == 40) break;
      }
      final own = frames.where(
        (f) => f['file'].toString().startsWith('package:nazar_e_alam/'),
      );
      if (own.isEmpty) {
        if (testing) notice("No application stack frame found");
        return;
      }
      final frame = own.first;
      final type = error is StateError
          ? 'StateError'
          : error is TypeError
          ? 'TypeError'
          : error is RangeError
          ? 'RangeError'
          : 'AssertionError';
      final signature = '$type:${frame['file']}:${frame['line']}';
      final now = DateTime.now();
      _seen.removeWhere(
        (_, v) => now.difference(v) > const Duration(hours: 24),
      );
      if (_seen.containsKey(signature)) {
        if (testing) notice("Duplicate crash suppressed");
        return;
      }
      final saved = _prefs!.getInt('support.crash.seen.$signature');
      if (saved != null && now.millisecondsSinceEpoch - saved < 86400000) {
        if (testing) notice("Duplicate crash suppressed");
        return;
      }
      final diagnostics = await SupportService.diagnostics();
      final version =
          '${diagnostics['app_version']}+${diagnostics['build_number']}';
      final queue = _prefs!.getStringList(_key) ?? [];
      if (!enabled || queue.length >= 10) return;
      if (queue.any((v) {
        final event = jsonDecode(v);
        final frames = event['stack'] as List;
        return event['exception'] == type &&
            frames.any(
              (f) => f['file'] == frame['file'] && f['line'] == frame['line'],
            );
      })) {
        return;
      }
      queue.add(
        jsonEncode({
          'event_id': const Uuid().v4(),
          'severity': 'critical',
          'fatal': true,
          'consent': true,
          'exception': type,
          'frame': frame['file'],
          'version': version,
          'diagnostics': diagnostics,
          'stack': frames,
        }),
      );
      await _prefs!.setStringList(_key, queue);
      _seen[signature] = now;
      await _prefs!.setInt(
        'support.crash.seen.$signature',
        now.millisecondsSinceEpoch,
      );
      for (final key in _prefs!.getKeys().where(
        (k) => k.startsWith('support.crash.seen.'),
      )) {
        if (now.millisecondsSinceEpoch - (_prefs!.getInt(key) ?? 0) >=
            86400000) {
          await _prefs!.remove(key);
        }
      }
      if (testing) notice("Test crash queued");
    } catch (_) {
      /* Reporting must never throw into the application. */
    } finally {
      _busy = false;
      unawaited(flush());
    }
  }

  static Future<void> flush() async {
    if (!enabled || !allowedBuild || !SupportService.available || _busy) return;
    _busy = true;
    try {
      final queue = _prefs!.getStringList(_key) ?? [];
      if (queue.isEmpty) return;
      final body = Map<String, dynamic>.from(jsonDecode(queue.first) as Map);
      if (!enabled) return;
      notice('Reporting crash…', pending: true);
      final response = await SupportService.request('crash-report', body: body);
      if (!enabled) return;
      if ((response.statusCode >= 200 && response.statusCode < 300)) {
        queue.removeAt(0);
        await _prefs!.setStringList(_key, queue);
        notice('Crash report sent');
      } else {
        notice(
          "Crash report pending (HTTP ${response.statusCode})",
          isError: true,
        );
      }
    } catch (_) {
      notice("Crash report queued for retry", isError: true);
    } finally {
      _busy = false;
    }
  }
}
