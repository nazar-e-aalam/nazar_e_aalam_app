// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:nazar_e_alam/data/remote_fx/remote_fx_layer.dart';
import 'package:get/get.dart';
import 'package:nazar_e_alam/view/base/prayer_availability_panel.dart';
import 'package:nazar_e_alam/controller/prayer_time_controller.dart';
import 'package:nazar_e_alam/controller/quran_settings_controller.dart';
import 'package:nazar_e_alam/helper/date_converter.dart';
import 'package:nazar_e_alam/helper/time_adjustment_helper.dart';
import 'package:nazar_e_alam/helper/translator_helper.dart';
import 'package:nazar_e_alam/util/dimensions.dart';
import 'package:nazar_e_alam/util/images.dart';
import 'package:nazar_e_alam/view/base/extra_times_card.dart';
import 'package:nazar_e_alam/view/base/feature_grid.dart';
import 'package:nazar_e_alam/view/screens/home/modern/widget/modern_quran_milestone_card.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';
import 'package:nazar_e_alam/view/screens/home/modern/widget/modern_greeting_header.dart';
import 'package:nazar_e_alam/view/screens/home/classic/widget/bannder_widget.dart';
import 'package:nazar_e_alam/view/screens/home/classic/widget/today_prayer_list_item.dart';

/// Classic home: shared greeting header, banner, today's prayer grid, then
/// every feature. Presentational only; data
/// loading is done once by HomeScreen.
///
/// Vertical rhythm: 12 under the app bar, 16 between sections,
/// 12 between prayer rows, 24 before the feature grid.
class ClassicHomeScreen extends StatelessWidget {
  const ClassicHomeScreen({super.key});

  static const double _rowGap = 12;

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SettingsController>(
      builder: (settingsController) {
        return GetBuilder<PrayerTimeController>(
          builder: (prayerTimeController) {
            return Scaffold(
              extendBodyBehindAppBar: true,
              body: RemoteFxLayer(
                placement: 'home',
                child: _buildBody(context, prayerTimeController),
              ),
            );
          },
        );
      },
    );
  }

  // ───────────── Body ─────────────

  Widget _buildBody(
    BuildContext context,
    PrayerTimeController prayerTimeController,
  ) {
    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const ModernGreetingHeader(),
          const SizedBox(height: 16),
          Reveal(
            index: 1,
            child: PrayerAvailabilityPanel(
              child: Column(
                children: [
                  const BannerWidget(),
                  const SizedBox(height: 12),
                  _buildPrayerTimesSection(),
                  const SizedBox(height: 12),
                  const Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: Dimensions.PADDING_SIZE_DEFAULT,
                    ),
                    child: ExtraTimesCard(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Padding(
            padding: EdgeInsets.symmetric(
              horizontal: Dimensions.PADDING_SIZE_DEFAULT,
            ),
            child: ModernQuranMilestoneCard(),
          ),
          const SizedBox(height: 12),
          FeatureGrid(
            modern: false,
            bottomPadding: 24 + MediaQuery.paddingOf(context).bottom,
          ),
        ],
      ),
    );
  }

  Widget _buildPrayerTimesSection() {
    return GetBuilder<PrayerTimeController>(
      builder: (controller) {
        final is24HourFormat = controller.is24HourFormat.value;
        final prayerData = controller.prayerTimeModel?.data;

        return Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Dimensions.PADDING_SIZE_DEFAULT,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPrayerTimesGrid(prayerData, is24HourFormat),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPrayerTimesGrid(dynamic prayerData, bool is24HourFormat) {

    return Column(
      children: [
        _buildPrayerRow(
          leftPrayer: _buildPrayerCard(
            icon: Images.Icon_Fajr,
            name: 'fajr'.tr,
            prayerKey: 'fajr',
            time: prayerData?.fajrStart ?? "00:00",
            is24HourFormat: is24HourFormat,
          ),
          rightPrayer: _buildPrayerCard(
            icon: Images.Sunrise,
            name: 'sunrise'.tr,
            time: prayerData?.sunrise ?? "00:00",
            is24HourFormat: is24HourFormat,
            isSunrise: true,
          ),
        ),
        const SizedBox(height: _rowGap),
        _buildPrayerRow(
          leftPrayer: _buildPrayerCard(
            icon: Images.Icon_Dhuhr,
            name: prayerData?.isJumma == true ? 'jumuah'.tr : 'dhuhr'.tr,
            prayerKey: 'zuhr',
            time: prayerData?.zuhrStart ?? "00:00",
            is24HourFormat: is24HourFormat,
          ),
          rightPrayer: _buildPrayerCard(
            icon: Images.Icon_Asr,
            name: 'asr'.tr,
            prayerKey: 'asr',
            time: prayerData?.asrStart ?? "00:00",
            is24HourFormat: is24HourFormat,
          ),
        ),
        const SizedBox(height: _rowGap),
        _buildPrayerRow(
          leftPrayer: _buildPrayerCard(
            icon: Images.Icon_Maghrib,
            name: 'magrib'.tr,
            prayerKey: 'maghrib',
            time: prayerData?.maghribStart ?? "00:00",
            is24HourFormat: is24HourFormat,
          ),
          rightPrayer: _buildPrayerCard(
            icon: Images.Icon_Isha,
            name: 'isha'.tr,
            prayerKey: 'isha',
            time: prayerData?.ishaStart ?? "00:00",
            is24HourFormat: is24HourFormat,
          ),
        ),
      ],
    );
  }

  Widget _buildPrayerRow({
    required Widget leftPrayer,
    required Widget rightPrayer,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          leftPrayer,
          const SizedBox(width: _rowGap),
          rightPrayer,
        ],
      ),
    );
  }

  Widget _buildPrayerCard({
    required String icon,
    required String name,
    required String time,
    required bool is24HourFormat,
    String? prayerKey,
    bool isSunrise = false,
  }) {
    return GetBuilder<PrayerTimeController>(
      builder: (prayerController) {
        final isManual = prayerController.isManualPrayerTime.value;
        final canAdjust = prayerKey != null && !isManual;

        // Don't apply adjustment if manual prayer times are active
        final adjustedTime = canAdjust
            ? TimeAdjustmentHelper().getDisplayTime(
                prayerKey: prayerKey,
                defaultTime: time,
              )
            : time;

        final displayTime = translateText(
          DateConverter.formatPrayerTime(adjustedTime, is24HourFormat),
        );

        return TodaysprayerWidget(
          iconImage: icon,
          prayerName: name,
          adhan: displayTime,
          jamah: displayTime,
          isSunrise: isSunrise,
          sunriseStart: isSunrise ? displayTime : "00:00",
          isAdjusted: canAdjust
              ? TimeAdjustmentHelper().isTimeAdjusted(prayerKey)
              : false,
          adjustmentText: canAdjust
              ? TimeAdjustmentHelper().getAdjustmentText(prayerKey)
              : '',
        );
      },
    );
  }
}
