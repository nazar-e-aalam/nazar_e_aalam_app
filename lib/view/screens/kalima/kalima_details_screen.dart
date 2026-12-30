// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'model/kalima_model.dart';
import 'modern/modern_kalima_details_screen.dart';

/// Both layouts share one design; it adapts to the active theme.
class KalimaDetailsScreen extends StatelessWidget {
  final KalimaModel kalima;

  const KalimaDetailsScreen({super.key, required this.kalima});

  @override
  Widget build(BuildContext context) => ModernKalimaDetailsScreen(kalima: kalima);
}
