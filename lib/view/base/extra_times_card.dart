import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nazar_e_alam/controller/prayer_time_controller.dart';
import 'package:nazar_e_alam/data/model/extra_prayer_times.dart';
import 'package:nazar_e_alam/helper/date_converter.dart';
import 'package:nazar_e_alam/helper/translator_helper.dart';
import 'package:nazar_e_alam/theme/app_design.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';

/// The extra times with their names in the app language, in day order.
List<({String name, String time, IconData icon})> extraTimes(
  ExtraPrayerTimes times,
) => [
  (
    name: modernText(const ['Sehri', 'सहरी', 'સહેરી', 'سحری', 'السحور', 'Daku']),
    time: times.sehriEnd,
    icon: Icons.restaurant_rounded,
  ),
  (
    name: modernText(const [
      'Sadiq',
      'सादिक़',
      'સાદિક',
      'صادق',
      'الصادق',
      'Sadiq',
    ]),
    time: times.subahSadiq,
    icon: Icons.wb_twilight_rounded,
  ),
  (
    name: modernText(const [
      'Ishraq',
      'इशराक़',
      'ઇશરાક',
      'اشراق',
      'الإشراق',
      'Ishraq',
    ]),
    time: times.ishraq,
    icon: Icons.light_mode_outlined,
  ),
  (
    name: modernText(const ['Zawal', 'ज़वाल', 'ઝવાલ', 'زوال', 'الزوال', 'Zawal']),
    time: times.zawal,
    icon: Icons.wb_sunny_rounded,
  ),
  (
    name: modernText(const [
      'Iftar',
      'इफ़्तार',
      'ઇફ્તાર',
      'افطار',
      'الإفطار',
      'Iftar',
    ]),
    time: times.iftar,
    icon: Icons.dinner_dining_rounded,
  ),
];

/// The extra times in one row, for the classic home.
class ExtraTimesCard extends StatelessWidget {
  final ExtraPrayerTimes times;
  const ExtraTimesCard({super.key, this.times = ExtraPrayerTimes.placeholder});

  @override
  Widget build(BuildContext context) => GetBuilder<PrayerTimeController>(
    builder: (controller) {
      final p = AppPalette.of(context);
      final is24 = controller.is24HourFormat.value;
      Widget fit(String text, TextStyle style) => FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(text, maxLines: 1, style: style),
      );
      return ModernCard(
        focus: false,
        margin: EdgeInsets.zero,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        child: Row(
          children: [
            for (final t in extraTimes(times))
              Expanded(
                child: Column(
                  children: [
                    fit(t.name, AppType.caption(p)),
                    const SizedBox(height: 2),
                    fit(
                      translateText(
                        DateConverter.formatPrayerTime(t.time, is24),
                      ),
                      AppType.body(p).copyWith(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
          ],
        ),
      );
    },
  );
}
