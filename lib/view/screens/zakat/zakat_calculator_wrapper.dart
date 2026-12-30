// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:nazar_e_alam/view/screens/zakat/modern/modern_zakat_calculator_screen.dart';

/// Entry point of the Zakat Calculator. Both layouts share one screen (and one
/// form key), so there is nothing to switch between.
class ZakatCalculatorWrapper extends StatelessWidget {
  final bool appBackButton;
  const ZakatCalculatorWrapper({super.key, required this.appBackButton});

  @override
  Widget build(BuildContext context) =>
      ModernZakatCalculatorScreen(appBackButton: appBackButton);
}
