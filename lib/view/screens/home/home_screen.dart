// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nazar_e_alam/controller/home_layout_controller.dart';
import 'package:nazar_e_alam/controller/internet_check_controller.dart';
import 'package:nazar_e_alam/controller/prayer_time_controller.dart';
import 'package:nazar_e_alam/controller/prayer_time_adjustment.dart';
import 'package:nazar_e_alam/controller/alphabet_controller.dart';
import 'package:nazar_e_alam/controller/chand_controller.dart';
import 'package:nazar_e_alam/controller/quran_milestone_controller.dart';
import 'package:nazar_e_alam/helper/salat_waqt_service.dart';
import 'package:nazar_e_alam/util/app_constants.dart';
import 'package:nazar_e_alam/view/screens/home/classic/classic_home_screen.dart';
import 'package:nazar_e_alam/view/screens/home/modern/modern_home_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  Worker? _online;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _online = ever<bool>(Get.find<InternetController>().hasInternet, (online) {
      if (online) _refreshPlace();
    });
    _loadInitialData();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _online?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    Get.find<QuranMilestoneController>().refreshDay();
    _refreshPlace();
  }

  /// Retries when the location was missing or only approximate, for example
  /// after the reader turned location or the internet on.
  Future<void> _refreshPlace() async {
    final prayer = Get.find<PrayerTimeController>();
    if (!prayer.isApproximate.value && prayer.prayerTimeModel != null) return;
    await _fetchPrayerTimes(prayer);
    await Get.find<ChandController>().fetchChandData();
  }

  void _loadInitialData() {
    Get.find<InternetController>().checkConnection();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      debugPrint('Calling Prayer Time Controller');
      final prayerTimeController = Get.find<PrayerTimeController>();

      // 1. Get location first
      debugPrint('Calling Location Get');
      await prayerTimeController.getLocation();

      // 2. Load settings
      debugPrint('Loading local settings');
      prayerTimeController.loadSwitchValue();

      // 3. Fetch prayer time
      debugPrint('Fetching prayer time');
      await _fetchPrayerTimes(prayerTimeController);

      // 4. Init adjustment
      Get.find<PrayerTimeAdjustmentController>().init();
      await SalatWaqtService.initializeSalatWaqt();

      // Adhan setup clears notifications, so ours are scheduled after it.
      final quranGoal = Get.find<QuranMilestoneController>();
      quranGoal.refreshDay();
      await quranGoal.syncReminders();

      // The Hijri date needs the city, which is known by now.
      await Get.find<ChandController>().fetchChandData();

      // Warm up speech so the alphabet screen answers on the first tap.
      Get.find<AlphabetController>();
    });
  }

  Future<void> _fetchPrayerTimes(
    PrayerTimeController prayerTimeController,
  ) async {
    final prefs = Get.find<SharedPreferences>();

    final isPrayerTme = prefs.getBool(AppConstants.isPrayerTme);
    final saveCityName = prefs.getString(AppConstants.saveCityName);

    await prayerTimeController.fetchPrayerTime(
      isManualPrayerTme: isPrayerTme ?? false,
      manualCity:
          saveCityName ?? prayerTimeController.currentAddress.toString(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final layout = Get.find<HomeLayoutController>().currentLayout.value;
      return AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position:
                Tween<Offset>(
                  begin: const Offset(0, 0.03),
                  end: Offset.zero,
                ).animate(
                  CurvedAnimation(parent: animation, curve: Curves.easeOut),
                ),
            child: child,
          ),
        ),
        child: layout == HomeLayoutController.classic
            ? const ClassicHomeScreen(key: ValueKey('classic'))
            : const ModernHomeScreen(key: ValueKey('modern')),
      );
    });
  }
}
