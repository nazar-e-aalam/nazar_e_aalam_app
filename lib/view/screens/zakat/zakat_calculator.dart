// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:nazar_e_alam/view/screens/zakat/modern/modern_zakat_calculator_screen.dart';

/// Classic layout entry point; both layouts share one design.
class ZakatCalculator extends StatelessWidget {
  final bool appBackButton;
  const ZakatCalculator({super.key, required this.appBackButton});

  @override
  Widget build(BuildContext context) =>
      ModernZakatCalculatorScreen(appBackButton: appBackButton);
}
