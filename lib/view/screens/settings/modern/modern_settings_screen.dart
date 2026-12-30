// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import '../settings_screen.dart';

/// Both layouts share one settings design; it adapts to the active theme.
class ModernSettingsScreen extends StatelessWidget {
  final bool appBackButton;
  final VoidCallback? onBackPressed;

  const ModernSettingsScreen({
    super.key,
    required this.appBackButton,
    this.onBackPressed,
  });

  @override
  Widget build(BuildContext context) => SettingsScreen(
    appBackButton: appBackButton,
    onBackPressed: onBackPressed,
  );
}
