// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'modern/modern_compass_screen.dart';

/// Both layouts share one design; it adapts to the active theme.
class CompassScreen extends StatelessWidget {
  final bool appBackButton;

  const CompassScreen({super.key, required this.appBackButton});

  @override
  Widget build(BuildContext context) => ModernCompassScreen(appBackButton: appBackButton);
}
