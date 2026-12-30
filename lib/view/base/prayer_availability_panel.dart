// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';
import 'package:nazar_e_alam/controller/prayer_time_controller.dart';
import 'package:nazar_e_alam/controller/internet_check_controller.dart';

class PrayerAvailabilityPanel extends StatelessWidget {
  final Widget child;
  const PrayerAvailabilityPanel({super.key, required this.child});
  @override
  Widget build(BuildContext context) => GetBuilder<PrayerTimeController>(
    builder: (c) {
      return Obx(() {
        final online = Get.find<InternetController>().hasInternet.value;
        final loading = c.isprayerTimeLoading.value;
        final valid =
            c.prayerTimeModel?.data?.date ==
            DateFormat('yyyy-MM-dd').format(DateTime.now());
        if (valid) return child;
        return ModernCard(
          padding: const EdgeInsets.all(16),
          child: Row(
              children: [
                if (online && loading)
                  const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else
                  const Icon(Icons.access_time),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    (online && loading
                            ? 'feature_prayer_loading'
                            : 'feature_prayer_unavailable')
                        .tr,
                  ),
                ),
              ],
          ),
        );
      });
    },
  );
}
