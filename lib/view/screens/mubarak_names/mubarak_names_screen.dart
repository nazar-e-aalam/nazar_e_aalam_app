// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'modern/modern_mubarak_names_screen.dart';

/// Both layouts share one design; it adapts to the active theme.
class MubarakNamesScreen extends StatelessWidget {
  final bool appBackButton;

  const MubarakNamesScreen({super.key, required this.appBackButton});

  @override
  Widget build(BuildContext context) => ModernMubarakNamesScreen(appBackButton: appBackButton);
}
