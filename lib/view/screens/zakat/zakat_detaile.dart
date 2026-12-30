// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'modern/modern_zakat_detaile_screen.dart';

/// Both layouts share one design; it adapts to the active theme.
class ZakatDetaile extends StatelessWidget {
  final bool appBackButton;

  const ZakatDetaile({super.key, required this.appBackButton});

  @override
  Widget build(BuildContext context) => ModernZakatDetaileScreen(appBackButton: appBackButton);
}
