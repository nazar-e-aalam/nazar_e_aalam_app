import 'dart:async';
import 'package:get/get.dart';
import 'package:nazar_e_alam/controller/internet_check_controller.dart';
import 'package:nazar_e_alam/controller/prayer_time_controller.dart';
import 'package:nazar_e_alam/data/api/api_client.dart';
import 'package:nazar_e_alam/data/cache/api_cache_service.dart';
import 'package:nazar_e_alam/view/base/custom_snackbar.dart';

enum FeatureAvailability { available, cached, expiring, stale, blocked }

class FeatureAvailabilityController extends GetxController {
  static FeatureAvailabilityController get instance =>
      Get.isRegistered<FeatureAvailabilityController>()
      ? Get.find<FeatureAvailabilityController>()
      : Get.put(FeatureAvailabilityController(), permanent: true);
  final _clock = 0.obs;
  Timer? _timer;
  DateTime? _lastToast;
  @override
  void onInit() {
    super.onInit();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) => _clock.value++);
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }

  bool get online => Get.find<InternetController>().hasInternet.value;
  FeatureAvailability state(String feature) {
    if (online) return FeatureAvailability.available;
    final cache = Get.find<ApiCacheService>();
    // Subscribe to expiry ticks and cache mutations inside Obx.
    _clock.value;
    cache.revision.value;
    final api = Get.find<ApiClient>();
    FeatureAvailability inspect(
      String endpoint,
      Map<String, dynamic>? query, {
      bool stale = false,
      bool collection = false,
    }) {
      final key = api.publicCacheKey(endpoint, query: query);
      final data = cache.get(key, allowExpired: stale);
      final expiry = cache.expiry(key);
      if (data == null || expiry == null) return FeatureAvailability.blocked;
      if (collection) {
        final rows = data is List
            ? data
            : data is Map
            ? data['items']
            : null;
        if (rows is! List || rows.isEmpty) return FeatureAvailability.blocked;
      }
      final remaining = expiry.difference(DateTime.now());
      if (remaining <= Duration.zero) return FeatureAvailability.stale;
      if (remaining <= const Duration(minutes: 10)) {
        return FeatureAvailability.expiring;
      }
      return FeatureAvailability.cached;
    }

    switch (feature) {
      case 'dhikr':
        return inspect(
          'dhikrs',
          {'limit': 500, 'skip': 0},
          stale: true,
          collection: true,
        );
      case 'dua':
        final states = ['masnoon-duas', 'duas']
            .map(
              (e) => inspect(
                e,
                {'limit': 500, 'skip': 0},
                stale: true,
                collection: true,
              ),
            )
            .toList();
        return states.firstWhere(
          (s) => s != FeatureAvailability.blocked,
          orElse: () => FeatureAvailability.blocked,
        );
      case 'chand':
        final city = Get.find<PrayerTimeController>().currentAddress.value
            .trim()
            .toLowerCase();
        return inspect('hijri/now', {'city': city});
      case 'audio_quran':
      case 'wallpapers_key':
      case 'hadith':
      case 'nearby':
        return FeatureAvailability.blocked;
      default:
        return FeatureAvailability.available;
    }
  }

  String label(FeatureAvailability state) => switch (state) {
    FeatureAvailability.blocked => 'feature_offline_blocked'.tr,
    FeatureAvailability.cached => 'feature_cached'.tr,
    FeatureAvailability.expiring => 'feature_cache_expiring'.tr,
    FeatureAvailability.stale => 'feature_cache_stale'.tr,
    _ => '',
  };
  bool guard(String feature) {
    if (state(feature) != FeatureAvailability.blocked) return true;
    final now = DateTime.now();
    if (_lastToast == null ||
        now.difference(_lastToast!) > const Duration(seconds: 2)) {
      _lastToast = now;
      showCustomSnackBar('offline_turn_on_internet'.tr, isError: true);
    }
    return false;
  }
}
