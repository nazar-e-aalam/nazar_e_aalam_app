// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'modern/modern_alphabet_screen.dart';

/// Both layouts share one design; it adapts to the active theme.
class AlphabetScreen extends StatelessWidget {
  final bool? appBackButton;

  const AlphabetScreen({super.key, this.appBackButton});

  @override
  Widget build(BuildContext context) => ModernAlphabetScreen(appBackButton: appBackButton);
}
