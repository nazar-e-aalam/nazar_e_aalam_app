// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nazar_e_alam/controller/prayer_time_adjustment.dart';
import 'package:nazar_e_alam/controller/prayer_time_controller.dart';
import 'package:nazar_e_alam/data/model/response/prayer_item.dart';
import 'package:nazar_e_alam/util/images.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';
import '../widget/time_selector_screen.dart';

/// Modern Prayer Adjustment screen — wraps classic prayer cards in glass panel.
class ModernPrayerAdjustmentScreen extends StatelessWidget {
  final bool appBackButton;
  ModernPrayerAdjustmentScreen({super.key, required this.appBackButton});

  late final Future<PrayerTimeAdjustmentController> _ready = _initController();

  final PrayerTimeAdjustmentController _adjustmentController = Get.put(
    PrayerTimeAdjustmentController(),
  );

  @override
  Widget build(BuildContext context) {
    return ModernScaffold(
      title: "adjust_prayer_time".tr,
      back: appBackButton,
      body: FutureBuilder(
        future: _ready,
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const ModernLoader();
          return GetBuilder<PrayerTimeController>(
            builder: (autoController) {
              final data = autoController.prayerTimeModel?.data;
              if (data == null) return const SizedBox();

              final items = _buildPrayerItems(data);
              List<Widget> cards(List<String> keys) => [
                for (final item in items)
                  if (keys.contains(item.key)) _buildPrayerCard(context, item),
              ];
              const heading = EdgeInsets.fromLTRB(4, 8, 4, 12);

              return ListView(
                padding: ModernStyle.page(context),
                children: [
                  const ModernSectionHeader(
                    title: 'prayer_times',
                    padding: heading,
                  ),
                  ...cards(['fajr', 'zuhr', 'asr', 'maghrib', 'isha']),
                  const ModernSectionHeader(
                    title: 'ramadan_times',
                    padding: heading,
                  ),
                  ...cards(['sehri', 'iftar']),
                ],
              );
            },
          );
        },
      ),
    );
  }

  List<PrayerItem> _buildPrayerItems(dynamic data) {
    return [
      PrayerItem(
        key: 'fajr',
        name: 'fajr'.tr,
        defaultTime: data.fajrStart ?? '00:00',
        icon: Images.Icon_Fajr,
        gradient: [const Color(0xFF667eea), const Color(0xFF764ba2)],
      ),
      PrayerItem(
        key: 'zuhr',
        name: data.isJumma == true ? 'jumuah'.tr : 'dhuhr'.tr,
        defaultTime: data.zuhrStart ?? '00:00',
        icon: Images.Icon_Dhuhr,
        gradient: [const Color(0xFFf093fb), const Color(0xFFF5576C)],
      ),
      PrayerItem(
        key: 'asr',
        name: 'asr'.tr,
        defaultTime: data.asrStart ?? '00:00',
        icon: Images.Icon_Asr,
        gradient: [const Color(0xFFfa709a), const Color(0xFFfee140)],
      ),
      PrayerItem(
        key: 'maghrib',
        name: 'magrib'.tr,
        defaultTime: data.maghribStart ?? '00:00',
        icon: Images.Icon_Maghrib,
        gradient: [const Color(0xFFa8edea), const Color(0xFFfed6e3)],
      ),
      PrayerItem(
        key: 'isha',
        name: 'isha'.tr,
        defaultTime: data.ishaStart ?? '00:00',
        icon: Images.Icon_Isha,
        gradient: [const Color(0xFF4facfe), const Color(0xFF00f2fe)],
      ),
      PrayerItem(
        key: 'sehri',
        name: 'Sehri'.tr,
        defaultTime: data.sehriEnd ?? '00:00',
        icon: Images.sehri,
        gradient: [const Color(0xFF667eea), const Color(0xFF764ba2)],
      ),
      PrayerItem(
        key: 'iftar',
        name: 'Iftar'.tr,
        defaultTime: data.iftarStart ?? '00:00',
        icon: Images.ifter,
        gradient: [const Color(0xFFa8edea), const Color(0xFFfed6e3)],
      ),
    ];
  }

  Widget _buildPrayerCard(BuildContext context, PrayerItem prayer) {
    return Obx(() {
      final isAdjusted = _adjustmentController.isAdjusted(prayer.key);
      final adjustment = _adjustmentController.getAdjustmentString(prayer.key);

      return ModernListItem(
 framed: false,
        index: 0,
        leading: ModernIconBadge(svg: prayer.icon, filled: isAdjusted),
        title: prayer.name.tr,
        subtitle: isAdjusted && adjustment != null
            ? null
            : "not_adjusted".tr,
        trailing: isAdjusted ? adjustment : null,
        margin: const EdgeInsets.only(bottom: 10),
        onTap: () => _showTimeAdjustmentDialog(context, prayer),
      );
    });
  }

  Future<PrayerTimeAdjustmentController> _initController() async {
    await _adjustmentController.init();
    return _adjustmentController;
  }

  void _showTimeAdjustmentDialog(BuildContext context, PrayerItem prayer) {
    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (_) {
        return TimeSelectorScreen(
          prayerKey: prayer.key,
          prayerName: prayer.name,
          defaultTime: prayer.defaultTime,
          onSave: (key, minutes) async {
            await _adjustmentController.updateAdjustment(key, minutes);
            Get.back();
          },
          onCancel: () {
            Get.back();
          },
        );
      },
    );
  }
}
