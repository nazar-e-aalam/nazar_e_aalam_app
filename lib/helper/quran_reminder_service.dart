import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';

/// Daily "read the Quran" reminders. The next week is scheduled one day at a
/// time, so a day whose goal is already met can simply be left out.
class QuranReminderService {
  QuranReminderService._();

  static const payload = 'quran_goal';
  static const _firstId = 9100;
  static const _days = 7;

  static final _plugin = FlutterLocalNotificationsPlugin();
  static Future<void> _queue = Future.value();

  static Future<void> askPermission() async {
    final status = await Permission.notification.status;
    if (!status.isGranted) await Permission.notification.request();
  }

  /// [minutes] is the time of day; pass null to switch reminders off.
  static Future<void> sync({required int? minutes, required bool doneToday}) =>
      // One at a time, so two quick calls cannot interleave.
      _queue = _queue.then((_) => _sync(minutes, doneToday));

  static Future<void> _sync(int? minutes, bool doneToday) async {
    try {
      for (var i = 0; i < _days; i++) {
        await _plugin.cancel(id: _firstId + i);
      }
      if (minutes == null) return;
      final now = DateTime.now();
      for (var i = 0; i < _days; i++) {
        final at = DateTime(
          now.year,
          now.month,
          now.day + i,
          minutes ~/ 60,
          minutes % 60,
        );
        if (!at.isAfter(now) || (i == 0 && doneToday)) continue;
        await _plugin.zonedSchedule(
          id: _firstId + i,
          title: modernText(const [
            'Time to read the Quran',
            'क़ुरआन पढ़ने का समय',
            'કુરઆન વાંચવાનો સમય',
            'قرآن پڑھنے کا وقت',
            'وقت قراءة القرآن',
            'Wakati wa kusoma Quran',
          ]),
          body: modernText(const [
            'Your goal for today is waiting.',
            'आज का लक्ष्य बाकी है।',
            'આજનું લક્ષ્ય બાકી છે.',
            'آج کا ہدف باقی ہے۔',
            'هدف اليوم في انتظارك.',
            'Lengo lako la leo linasubiri.',
          ]),
          // An absolute instant, so UTC is exact in every time zone.
          scheduledDate: tz.TZDateTime.from(at, tz.UTC),
          notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails(
              'quran_goal',
              'Quran reading reminder',
              importance: Importance.high,
              priority: Priority.high,
            ),
            iOS: DarwinNotificationDetails(),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          payload: payload,
        );
      }
    } catch (e) {
      debugPrint('Quran reminder not scheduled: $e');
    }
  }
}
