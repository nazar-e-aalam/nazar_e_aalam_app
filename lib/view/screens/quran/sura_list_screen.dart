// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'modern/modern_sura_list_screen.dart';

/// Both layouts share one design; it adapts to the active theme.
class SuraList extends StatelessWidget {
  final bool appBackButton;

  const SuraList({super.key, required this.appBackButton});

  @override
  Widget build(BuildContext context) => ModernSuraListScreen(appBackButton: appBackButton);
}
