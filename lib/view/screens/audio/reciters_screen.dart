// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'modern/modern_reciters_screen.dart';

/// Both layouts share one design; it adapts to the active theme.
class ReciterScreen extends StatelessWidget {
  final bool? appBackButton;

  const ReciterScreen({super.key, this.appBackButton});

  @override
  Widget build(BuildContext context) => ModernRecitersScreen(appBackButton: appBackButton);
}
