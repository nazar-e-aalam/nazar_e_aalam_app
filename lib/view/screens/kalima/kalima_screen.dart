// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'modern/modern_kalima_screen.dart';

/// Both layouts share one design; it adapts to the active theme.
class KalimaScreen extends StatelessWidget {
  final bool? appBackButton;

  const KalimaScreen({super.key, this.appBackButton});

  @override
  Widget build(BuildContext context) => ModernKalimaScreen(appBackButton: appBackButton);
}
