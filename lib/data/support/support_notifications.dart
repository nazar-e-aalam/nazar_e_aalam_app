import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:get/get.dart';
import '../../view/screens/support/support_screen.dart';
import 'support_service.dart';

class SupportNotifications with WidgetsBindingObserver {
  static final instance = SupportNotifications();
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _busy = false;
  Timer? _timer;
  bool _ready = false;
  Future<void> init() async {
    if (_ready) return;
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/launcher_icon'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (r) {
        final id = r.payload;
        if (id != null && id.startsWith('support:')) {
          Get.to(() => SupportScreen(ticketId: id.substring(8)));
        }
      },
    );
    _ready = true;
    WidgetsBinding.instance.addObserver(this);
    _timer = Timer.periodic(
      const Duration(minutes: 2),
      (_) => unawaited(poll()),
    );
    unawaited(poll());
  }

  Future<void> showRemoteNotification(RemoteMessage message) async {
    try {
      if (!_ready) await init();

      final notification = message.notification;

      final title = notification?.title ?? message.data['title'];

      final body = notification?.body ?? message.data['body'];

      if (title == null && body == null) return;

      await _plugin.show(
        id:
            (message.messageId ??
                    DateTime.now().microsecondsSinceEpoch.toString())
                .hashCode &
            0x7fffffff,
        title: title,
        body: body,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'general_updates',
            'General notifications',
            channelDescription: 'Application updates and announcements',
            importance: Importance.high,
            priority: Priority.high,
            playSound: true,
            enableVibration: true,
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
      );

      debugPrint('FCM foreground notification displayed');
    } catch (e) {
      debugPrint('FCM notification display failed: ${e.runtimeType}');
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(poll());
  }

  void dispose() {
    _timer?.cancel();
    _timer = null;
    WidgetsBinding.instance.removeObserver(this);
    _ready = false;
  }

  Future<void> poll() async {
    if (!_ready || _busy || !SupportService.available) return;
    _busy = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final seen = (prefs.getStringList('support.notified.v1') ?? []).toSet();
      final rows = await SupportService.json('notifications') as List;
      for (final row in rows.reversed) {
        final id = row['id'].toString();
        if (row['read'] == true || seen.contains(id)) continue;
        await _plugin.show(
          id: id.hashCode & 0x7fffffff,
          title: 'Support update',
          body: 'Your support report has a new update.',
          notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails(
              'support_updates',
              'Support updates',
              importance: Importance.high,
              priority: Priority.high,
            ),
            iOS: DarwinNotificationDetails(),
          ),
          payload: 'support:${row['ticket_id']}',
        );
        seen.add(id);
        await prefs.setStringList(
          'support.notified.v1',
          seen.toList().reversed.take(500).toList().reversed.toList(),
        );
      }
    } catch (_) {
    } finally {
      _busy = false;
    }
  }
}
