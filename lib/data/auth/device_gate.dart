// ignore_for_file: deprecated_member_use

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../support/support_notifications.dart';
import 'device_auth_service.dart';

class DeviceGate extends StatefulWidget {
  const DeviceGate({super.key, required this.child});
  final Widget child;
  @override
  State<DeviceGate> createState() => _DeviceGateState();
}

class _DeviceGateState extends State<DeviceGate> with WidgetsBindingObserver {
  final auth = Get.find<DeviceAuthService>();
  bool busy = false, permissionRequested = false;
  Timer? timer;
  StreamSubscription<RemoteMessage>? messages;
  StreamSubscription<RemoteMessage>? opened;
  int failures = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(check());
      SupportNotifications.instance.openPending();
      FirebaseMessaging.instance.getInitialMessage().then((message) {
        if (message != null) {
          SupportNotifications.instance.openFromMessage(message);
        }
      });
    });
    messages = FirebaseMessaging.onMessage.listen((message) {
      final type = message.data['type']?.toString();

      debugPrint('FCM foreground message received: $type');

      if (type?.startsWith('support') == true) {
        unawaited(SupportNotifications.instance.poll());
      } else {
        unawaited(
          SupportNotifications.instance.showRemoteNotification(message),
        );
      }
    });

    opened = FirebaseMessaging.onMessageOpenedApp.listen((message) {
      final type = message.data['type']?.toString();

      debugPrint('FCM notification opened: $type');

      unawaited(SupportNotifications.instance.openFromMessage(message));
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(check());
  }

  Future<void> check() async {
    if (!mounted || busy || auth.failure.value?.security == true) return;
    timer?.cancel();
    busy = true;
    try {
      await auth.checkStatus();
      failures = 0;
      if (!mounted) return;
      if (!permissionRequested) {
        permissionRequested = true;
        try {
          await FirebaseMessaging.instance.requestPermission().timeout(
            const Duration(seconds: 30),
          );
        } catch (_) {}
      }
      try {
        await auth.syncFcm();
      } catch (e) {
        debugPrint('FCM synchronization deferred: ${e.runtimeType}');
      }
    } catch (e) {
      failures++;
      debugPrint(
        'Device authentication deferred: ${e is DeviceFailure ? e.code : e.runtimeType}',
      );
    } finally {
      busy = false;
      if (mounted && auth.failure.value?.security != true) {
        const delays = [5, 15, 30, 60, 120, 300];
        final seconds = failures == 0
            ? 300
            : delays[(failures - 1).clamp(0, 5).toInt()];
        timer = Timer(Duration(seconds: seconds), () {
          if (mounted &&
              WidgetsBinding.instance.lifecycleState ==
                  AppLifecycleState.resumed) {
            unawaited(check());
          }
        });
      }
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    messages?.cancel();
    opened?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Obx(() {
    final error = auth.failure.value;
    if (error?.security != true) return widget.child;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.gpp_bad_outlined,
                  size: 64,
                  color: Theme.of(context).colorScheme.error,
                ),
                const SizedBox(height: 24),
                Text(
                  'Access restricted',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 12),
                const Text(
                  'This device session has a security or identity conflict. Please contact support.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                SelectableText('Reference: ${error!.code}'),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () {
                    auth.invalidateAccess();
                    auth.failure.value = null;
                    unawaited(check());
                  },
                  child: const Text('Check again'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  });
}
