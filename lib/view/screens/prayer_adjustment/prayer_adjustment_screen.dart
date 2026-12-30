// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'modern/modern_prayer_adjustment_screen.dart';

/// Both layouts share one design; it adapts to the active theme.
class PrayerAdjustmentScreen extends StatelessWidget {
  final bool appBackButton;

  const PrayerAdjustmentScreen({super.key, required this.appBackButton});

  @override
  Widget build(BuildContext context) => ModernPrayerAdjustmentScreen(appBackButton: appBackButton);
}
