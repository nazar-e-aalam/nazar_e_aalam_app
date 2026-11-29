// ignore_for_file: deprecated_member_use

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:nazar_e_alam/main.dart';
import 'package:nazar_e_alam/helper/get_di.dart' as di;
import 'package:nazar_e_alam/controller/home_layout_controller.dart';
import 'package:nazar_e_alam/helper/theme_helper.dart';
import 'package:nazar_e_alam/view/base/feature_availability.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Map<String, Map<String, String>> languages;
  late Directory testDirectory;

  final messenger = TestDefaultBinaryMessengerBinding
      .instance.defaultBinaryMessenger;

  const secureStorageChannel = MethodChannel(
    'plugins.it_nomads.com/flutter_secure_storage',
  );

  const pathProviderChannel = MethodChannel(
    'plugins.flutter.io/path_provider',
  );

  final secureStorage = <String, String>{};

  setUpAll(() async {
    Get.testMode = true;

    testDirectory = await Directory.systemTemp.createTemp(
      'nazar_e_alam_widget_test_',
    );

    messenger.setMockMethodCallHandler(
      secureStorageChannel,
      (call) async {
        final args = Map<String, dynamic>.from(
          (call.arguments as Map?) ?? {},
        );

        final key = args['key']?.toString();

        switch (call.method) {
          case 'read':
            return secureStorage[key];

          case 'write':
            if (key != null && args['value'] != null) {
              secureStorage[key] = args['value'].toString();
            }
            return null;

          case 'delete':
            secureStorage.remove(key);
            return null;

          case 'deleteAll':
            secureStorage.clear();
            return null;

          case 'readAll':
            return Map<String, String>.from(secureStorage);

          case 'containsKey':
            return secureStorage.containsKey(key);

          default:
            throw MissingPluginException(
              'Unmocked secure storage method: ${call.method}',
            );
        }
      },
    );

    messenger.setMockMethodCallHandler(
      pathProviderChannel,
      (call) async {
        switch (call.method) {
          case 'getApplicationDocumentsDirectory':
          case 'getApplicationSupportDirectory':
          case 'getTemporaryDirectory':
          case 'getApplicationCacheDirectory':
            return testDirectory.path;

          default:
            throw MissingPluginException(
              'Unmocked path_provider method: ${call.method}',
            );
        }
      },
    );

    SharedPreferences.setMockInitialValues({});

    debugPrint('STEP 1: Starting dependency initialization');

    final prefs = await SharedPreferences.getInstance();

    debugPrint('STEP 2: SharedPreferences initialized');

    languages = await di.init(prefs);

    debugPrint('STEP 3: Dependencies initialized');
  });

  tearDownAll(() async {
    Get.reset();
    Get.testMode = false;

    messenger.setMockMethodCallHandler(
      secureStorageChannel,
      null,
    );

    messenger.setMockMethodCallHandler(
      pathProviderChannel,
      null,
    );

    secureStorage.clear();

    if (await testDirectory.exists()) {
      await testDirectory.delete(recursive: true);
    }
  });

  testWidgets('App starts successfully', (tester) async {
    try {
      final layoutController = Get.find<HomeLayoutController>();
      final currentLayout = layoutController.currentLayout.value;

      await tester.pumpWidget(
        MyApp(
          languages: languages,
          lightTheme: getAppTheme(currentLayout, false),
          darkTheme: getAppTheme(currentLayout, true),
        ),
      );

      debugPrint('STEP 4: App widget built');

      expect(find.byType(MyApp), findsOneWidget);
      expect(find.byType(GetMaterialApp), findsOneWidget);

      await tester.pump(const Duration(seconds: 3));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      debugPrint('STEP 5: Splash timer processed');

      expect(find.byType(MyApp), findsOneWidget);
      expect(tester.takeException(), isNull);
    } finally {
      // Dispose the widget tree first.
      await tester.pumpWidget(const SizedBox.shrink());

      // Stop the feature availability controller's periodic timer.
      if (Get.isRegistered<FeatureAvailabilityController>()) {
        await Get.delete<FeatureAvailabilityController>(
          force: true,
        );
      }

      // Clean up remaining GetX dependencies.
      Get.reset();

      await tester.pump();

      debugPrint('STEP 6: Widget and controller cleanup completed');
    }
  });
}