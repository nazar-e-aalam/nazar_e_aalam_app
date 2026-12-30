// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'modern/modern_hadith_chapters_screen.dart';

/// Both layouts share one design; it adapts to the active theme.
class HadithChaptersScreen extends StatelessWidget {
  final bool appBackButton;

  const HadithChaptersScreen({super.key, required this.appBackButton});

  @override
  Widget build(BuildContext context) => ModernHadithChaptersScreen(appBackButton: appBackButton);
}
