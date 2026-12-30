// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'modern/wazaif_modern.dart';

/// Both layouts share one design; it adapts to the active theme.
class WazaifClassicScreen extends StatelessWidget {
  const WazaifClassicScreen({super.key});

  @override
  Widget build(BuildContext context) => const WazaifModernScreen();
}
