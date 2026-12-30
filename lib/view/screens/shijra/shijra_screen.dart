// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'modern/modern_shijra_screen.dart';

/// Both layouts share one design; it adapts to the active theme.
class ShijraScreen extends StatelessWidget {
  final bool appBackButton;

  const ShijraScreen({super.key, required this.appBackButton});

  @override
  Widget build(BuildContext context) => ModernShijraScreen(appBackButton: appBackButton);
}
