// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'modern/modern_chand_screen.dart';

/// Both layouts share one design; it adapts to the active theme.
class ChandScreen extends StatelessWidget {
  final bool appBackButton;

  const ChandScreen({super.key, required this.appBackButton});

  @override
  Widget build(BuildContext context) => ModernChandScreen(appBackButton: appBackButton);
}
