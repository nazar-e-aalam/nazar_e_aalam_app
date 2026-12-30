// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nazar_e_alam/controller/chand_controller.dart';
import 'package:nazar_e_alam/controller/internet_check_controller.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';
import 'package:nazar_e_alam/helper/translator_helper.dart';
import 'package:nazar_e_alam/controller/prayer_time_controller.dart';
import 'package:nazar_e_alam/controller/theme_controller.dart';
import 'package:nazar_e_alam/helper/route_helper.dart';
import 'package:nazar_e_alam/util/styles.dart';
import 'package:nazar_e_alam/view/base/grain_overlay.dart';

/// Modern header: deep, rich brand gradient (no pale/white corner) with a
/// heavy static grain for a premium matte look.
class ModernGreetingHeader extends StatelessWidget {
  const ModernGreetingHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final primary = theme.primaryColor;
    // Every stop is a saturated colour, so nothing reads as a white shade.
    final gradient = dark
        ? const [Color(0xFF3A2112), Color(0xFF241810), Color(0xFF16100B)]
        : [
            const Color(0xFFF26B21),
            const Color(0xFFE0561A),
            Color.lerp(primary, const Color(0xFFE8202A), 0.55)!,
          ];

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            stops: const [0.0, 0.55, 1.0],
          ),
        ),
        child: Stack(
          children: [
            // Fine, moving film grain.
            Positioned.fill(
              child: GrainOverlay(
                density: dark ? 0.45 : 0.42,
                opacity: dark ? 0.16 : 0.20,
                animate: false,
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                MediaQuery.of(context).padding.top + 14,
                20,
                14,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Nazar e Aalam',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: robotoBold.copyWith(
                            fontSize: 24,
                            letterSpacing: 0.2,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      _GlassButton(
                        icon: dark
                            ? Icons.light_mode_outlined
                            : Icons.dark_mode_outlined,
                        tooltip: 'light_or_dark_mode'.tr,
                        onTap: () => Get.find<ThemeController>().toggleTheme(),
                      ),
                      const SizedBox(width: 10),
                      _GlassButton(
                        icon: Icons.settings_outlined,
                        tooltip: 'settings'.tr,
                        onTap: () => Get.toNamed(RouteHelper.settings),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const _Place(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Where the times are for: the place, the Hijri date under it, and a note
/// when the location is missing or only approximate.
class _Place extends StatelessWidget {
  const _Place();

  static Widget _line(IconData icon, String text) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 14, color: Colors.white),
      const SizedBox(width: 6),
      Flexible(
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: robotoMedium.copyWith(fontSize: 13, color: Colors.white),
        ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final prayer = Get.find<PrayerTimeController>();
    final internet = Get.find<InternetController>();
    final chand = Get.find<ChandController>();
    return Obx(() {
      final online = internet.hasInternet.value;
      final approximate = prayer.isApproximate.value;
      final full = prayer.currentAddressFull.value;
      final known = full.isNotEmpty && full != '--';
      final loading = prayer.isprayerTimeLoading.value;
      final date = chand.chandData.value;

      final place = known
          ? full
          : modernText(
              loading && online
                  ? const [
                      'Finding your location…',
                      'आपकी लोकेशन खोज रहे हैं…',
                      'તમારું લોકેશન શોધી રહ્યા છીએ…',
                      'آپ کا مقام تلاش ہو رہا ہے…',
                      'جارٍ تحديد موقعك…',
                      'Inatafuta mahali ulipo…',
                    ]
                  : const [
                      'Unable to get location',
                      'लोकेशन नहीं मिल सकी',
                      'લોકેશન મળી શક્યું નથી',
                      'مقام معلوم نہیں ہو سکا',
                      'تعذر تحديد الموقع',
                      'Imeshindwa kupata mahali',
                    ],
            );

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _line(Icons.location_on_rounded, place),
          if (date != null) ...[
            const SizedBox(height: 3),
            _line(
              Icons.nightlight_round,
              translateText(
                '${date.hijriDay} ${date.hijriMonthName} ${date.hijriYear}',
              ),
            ),
          ],
          if (!online) ...[
            const SizedBox(height: 6),
            _status(
              Icons.wifi_off_rounded,
              modernText(const [
                'No internet connection',
                'इंटरनेट कनेक्शन नहीं है',
                'ઇન્ટરનેટ કનેક્શન નથી',
                'انٹرنیٹ کنکشن نہیں ہے',
                'لا يوجد اتصال بالإنترنت',
                'Hakuna mtandao',
              ]),
            ),
          ] else if (approximate || (!known && !loading)) ...[
            const SizedBox(height: 6),
            _status(
              Icons.my_location_rounded,
              modernText(const [
                'Approximate location · Turn on location',
                'अनुमानित लोकेशन · लोकेशन चालू करें',
                'અંદાજિત લોકેશન · લોકેશન ચાલુ કરો',
                'اندازاً مقام · لوکیشن آن کریں',
                'موقع تقريبي · فعّل الموقع',
                'Mahali pa kukadiria · Washa eneo',
              ]),
              onTap: prayer.turnOnLocation,
            ),
          ],
        ],
      );
    });
  }

  Widget _status(IconData icon, String text, {VoidCallback? onTap}) => Material(
    color: Colors.white.withValues(alpha: 0.18),
    borderRadius: BorderRadius.circular(20),
    child: InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: _line(icon, text),
      ),
    ),
  );
}

class _GlassButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  const _GlassButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withOpacity(0.18),
            border: Border.all(color: Colors.white.withOpacity(0.35)),
          ),
          child: Icon(icon, size: 20, color: Colors.white),
        ),
      ),
    );
  }
}
