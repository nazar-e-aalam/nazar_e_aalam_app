// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'modern/modern_hadith_details_screen.dart';

/// Both layouts share one design; it adapts to the active theme.
class HadithDetailsScreen extends StatelessWidget {
  final bool appBackButton;

  const HadithDetailsScreen({super.key, required this.appBackButton});

  @override
  Widget build(BuildContext context) => ModernHadithDetailsScreen(appBackButton: appBackButton);
}
