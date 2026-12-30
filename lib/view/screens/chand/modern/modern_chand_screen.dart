// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:get/get.dart';

import 'package:nazar_e_alam/controller/chand_controller.dart';
import 'package:nazar_e_alam/data/remote_fx/remote_fx_layer.dart';
import 'package:nazar_e_alam/shimmer/all_shimmer_loder.dart';
import 'package:nazar_e_alam/theme/app_design.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';
import 'package:nazar_e_alam/view/screens/chand/modern/moon_globe.dart';

/// Modern Chand (Islamic Calendar) screen.
class ModernChandScreen extends StatelessWidget {
  final bool appBackButton;

  const ModernChandScreen({super.key, required this.appBackButton});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ChandController>();
    return ModernScaffold(
      title: 'chand'.tr,
      back: appBackButton,
      body: RemoteFxLayer(
        placement: 'chand',
        child: Obx(() {
        if (controller.isLoading.value) return const ChandShimmer();

        final data = controller.chandData.value;

        if (data == null) {
          return ModernErrorState(
            message: 'chand_no_data'.tr,
            onRetry: controller.fetchChandData,
          );
        }

        final hijriDate = _hijriDate(
          day: data.hijriDay,
          month: data.hijriMonthName,
          year: data.hijriYear,
        );

        return ListView(
          padding: ModernStyle.page(context),
          children: [
            _MoonCard(
              day: data.hijriDay ?? 1,
              hijri: hijriDate,
              gregorian: _displayValue(data.gregorianDate),
            ),
            Reveal(
              index: 2,
              child: ModernCard(
                padding: EdgeInsets.zero,
                child: ModernTile(
                  icon: Icons.location_on_outlined,
                  title: _formatCity(data.city),
                  subtitle:
                      '${'updated_at'.tr} ${DateFormat('hh:mm a').format(DateTime.now())}',
                  trailing: const SizedBox.shrink(),
                ),
              ),
            ),
          ],
        );
      }),
      ),
    );
  }

  String _hijriDate({
    required int? day,
    required String? month,
    required int? year,
  }) {
    final dayText = day?.toString() ?? '--';
    final monthText = _displayValue(month);
    final yearText = year?.toString() ?? '--';

    return '$dayText $monthText $yearText';
  }

  String _displayValue(String? value) {
    if (value == null || value.trim().isEmpty) {
      return '--';
    }

    return value.trim();
  }

  String _formatCity(String? city) {
    if (city == null || city.trim().isEmpty) {
      return '--';
    }

    return city
        .trim()
        .replaceAll('_', ' ')
        .split(RegExp(r'\s+'))
        .map(
          (word) => word.isEmpty
              ? word
              : '${word[0].toUpperCase()}${word.substring(1)}',
        )
        .join(' ');
  }
}

/// Night sky card holding the turning moon and today's dates.
class _MoonCard extends StatelessWidget {
  final int day;
  final String hijri;
  final String gregorian;
  const _MoonCard({
    required this.day,
    required this.hijri,
    required this.gregorian,
  });

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(ModernStyle.radius + 8),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0E0B1F), Color(0xFF2A1830), Color(0xFF7A3309)],
        ),
        boxShadow: ModernStyle.shadow(p.dark),
      ),
      child: Column(
        children: [
          MoonGlobe(hijriDay: day, size: 250),
          const SizedBox(height: 8),
          Text(
            hijri,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w800,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            gregorian,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xCCFFFFFF)),
          ),
        ],
      ),
    );
  }
}
