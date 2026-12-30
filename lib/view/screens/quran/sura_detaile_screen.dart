// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'modern/modern_sura_detile_screen.dart';

/// Both layouts share one design; it adapts to the active theme.
class SuraDetaileScreen extends StatelessWidget {
  final bool appBackButton;

  const SuraDetaileScreen({super.key, required this.appBackButton});

  @override
  Widget build(BuildContext context) => ModernSuraDetileScreen(appBackButton: appBackButton);
}
