// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'modern/modern_memorable_days_screen.dart';

/// Both layouts share one design; it adapts to the active theme.
class MemorableDaysScreen extends StatelessWidget {
  final bool appBackButton;

  const MemorableDaysScreen({super.key, required this.appBackButton});

  @override
  Widget build(BuildContext context) => ModernMemorableDaysScreen(appBackButton: appBackButton);
}
