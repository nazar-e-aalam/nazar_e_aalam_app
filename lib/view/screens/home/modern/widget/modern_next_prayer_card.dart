import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:nazar_e_alam/controller/prayer_time_controller.dart';
import 'package:nazar_e_alam/data/model/extra_prayer_times.dart';
import 'package:nazar_e_alam/helper/date_converter.dart';
import 'package:nazar_e_alam/helper/translator_helper.dart';
import 'package:nazar_e_alam/util/images.dart';
import 'package:nazar_e_alam/util/styles.dart';
import 'package:nazar_e_alam/view/base/extra_times_card.dart';

/// Countdown to the next prayer, then every time of the day as one scrolling
/// row which opens at the next prayer.
class ModernNextPrayerCard extends StatefulWidget {
  final PrayerTimeController prayerTimeController;
  const ModernNextPrayerCard({super.key, required this.prayerTimeController});

  @override
  State<ModernNextPrayerCard> createState() => _ModernNextPrayerCardState();
}

/// One tile of the row: a prayer (with [prayer] 0 to 4) or an extra time.
typedef _Time = ({
  String name,
  String time,
  String? svg,
  IconData? icon,
  int? prayer,
});

class _ModernNextPrayerCardState extends State<ModernNextPrayerCard> {
  static const double _chipWidth = 58;
  static const double _chipGap = 6;
  static const double _height = 92;

  final _scroll = ScrollController();
  Timer? _ticker;
  Duration _remaining = Duration.zero;
  int _shownIndex = -1;

  @override
  void initState() {
    super.initState();
    _recompute();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _recompute());
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  /// Today's moment for an "HH:mm" string, or null.
  DateTime? _today(String? value) {
    final parts = value?.split(':');
    if (parts == null || parts.length < 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null) return null;
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day, h, m);
  }

  void _recompute() {
    var target = _today(widget.prayerTimeController.currentWaktTime.value);
    final now = DateTime.now();
    if (target != null && target.isBefore(now)) {
      target = target.add(const Duration(days: 1));
    }
    if (mounted) {
      setState(() => _remaining = target?.difference(now) ?? Duration.zero);
    }
  }

  String get _countdown {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(_remaining.inHours)}:${two(_remaining.inMinutes % 60)}:'
        '${two(_remaining.inSeconds % 60)}';
  }

  /// Brings the next prayer into view, with one time before it.
  void _showActive(int index) {
    if (index == _shownIndex) return;
    _shownIndex = index;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      _scroll.jumpTo(
        ((index - 1) * (_chipWidth + _chipGap)).clamp(
          0.0,
          _scroll.position.maxScrollExtent,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final primary = theme.primaryColor;
    final controller = widget.prayerTimeController;
    final is24Hour = controller.is24HourFormat.value;
    final data = controller.prayerTimeModel?.data;

    _Time prayer(int i, String name, String? time, String svg) =>
        (name: name, time: time ?? '00:00', svg: svg, icon: null, prayer: i);

    final times = <_Time>[
      prayer(0, 'fajr'.tr, data?.fajrStart, Images.ModernPrayer_FajrSunrise),
      prayer(
        1,
        data?.isJumma == true ? 'jumuah'.tr : 'dhuhr'.tr,
        data?.zuhrStart,
        Images.ModernPrayer_DhuhrSun,
      ),
      prayer(2, 'asr'.tr, data?.asrStart, Images.ModernPrayer_AsrCloudy),
      prayer(
        3,
        'magrib'.tr,
        data?.maghribStart,
        Images.ModernPrayer_MaghribSunset,
      ),
      prayer(4, 'isha'.tr, data?.ishaStart, Images.ModernPrayer_IshaMoon),
      for (final e in extraTimes(ExtraPrayerTimes.placeholder))
        (name: e.name, time: e.time, svg: null, icon: e.icon, prayer: null),
    ]..sort((a, b) => a.time.padLeft(5, '0').compareTo(b.time.padLeft(5, '0')));

    final now = DateTime.now();
    bool passed(_Time t) => _today(t.time)?.isAfter(now) == false;
    var active = times.indexWhere((t) => t.prayer != null && !passed(t));
    // After Isha the next prayer is tomorrow's Fajr.
    final tomorrow = active < 0;
    if (tomorrow) active = times.indexWhere((t) => t.prayer == 0);
    _showActive(active);

    final gradient = dark
        ? const [Color(0xFF4A2E18), Color(0xFF2B1D13)]
        : [primary, Color.lerp(primary, const Color(0xFFE8202A), 0.25)!];

    return Container(
      padding: const EdgeInsets.all(10),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: dark
            ? Border.all(color: primary.withValues(alpha: 0.35))
            : null,
        boxShadow: [
          BoxShadow(
            color: primary.withValues(alpha: dark ? 0.18 : 0.3),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 72,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _fit(
                  'next_prayer'.tr,
                  robotoRegular.copyWith(color: Colors.white70, fontSize: 11),
                ),
                const SizedBox(height: 2),
                _fit(
                  controller.currentWaqtName.value,
                  robotoBold.copyWith(color: Colors.white, fontSize: 18),
                ),
                const SizedBox(height: 4),
                _fit(
                  translateText(_countdown),
                  robotoBold.copyWith(color: Colors.white, fontSize: 13),
                ),
              ],
            ),
          ),
          Container(
            width: 0.5,
            height: _height - 16,
            color: Colors.white38,
            margin: const EdgeInsets.symmetric(horizontal: 8),
          ),
          Expanded(
            child: SizedBox(
              height: _height,
              child: ListView.separated(
                controller: _scroll,
                scrollDirection: Axis.horizontal,
                itemCount: times.length,
                separatorBuilder: (_, _) => const SizedBox(width: _chipGap),
                itemBuilder: (context, i) => _chip(
                  times[i],
                  isActive: i == active,
                  isPassed: !tomorrow && passed(times[i]),
                  is24Hour: is24Hour,
                  accent: primary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _fit(String text, TextStyle style) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(text, maxLines: 1, style: style),
  );

  Widget _chip(
    _Time t, {
    required bool isActive,
    required bool isPassed,
    required bool is24Hour,
    required Color accent,
  }) {
    final ink = isActive
        ? Color.lerp(accent, Colors.black, 0.35)!
        : Colors.white;
    return Container(
      width: _chipWidth,
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 3),
      decoration: BoxDecoration(
        color: isActive ? Colors.white : Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
      ),
      // Shrinks as one with very large system text instead of overflowing.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: _chipWidth - 6,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 22,
                child: t.svg != null
                    ? SvgPicture.asset(t.svg!, height: 22)
                    : Icon(t.icon, size: 20, color: ink),
              ),
              const SizedBox(height: 4),
              _fit(t.name, robotoMedium.copyWith(fontSize: 11.5, color: ink)),
              const SizedBox(height: 2),
              _fit(
                translateText(DateConverter.formatPrayerTime(t.time, is24Hour)),
                robotoRegular.copyWith(
                  fontSize: 10.5,
                  color: ink.withValues(alpha: 0.8),
                ),
              ),
              const SizedBox(height: 3),
              Icon(
                isPassed
                    ? Icons.check
                    : isActive
                    ? Icons.circle
                    : Icons.circle_outlined,
                size: isPassed ? 11 : 7,
                color: isActive ? accent : Colors.white70,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
