// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'modern/modern_nearby_mosque_screen.dart';

/// Both layouts share one design; it adapts to the active theme.
class NearbyMosque extends StatelessWidget {
  final bool appBackButton;

  const NearbyMosque({super.key, required this.appBackButton});

  @override
  Widget build(BuildContext context) => ModernNearbyMosqueScreen(appBackButton: appBackButton);
}
