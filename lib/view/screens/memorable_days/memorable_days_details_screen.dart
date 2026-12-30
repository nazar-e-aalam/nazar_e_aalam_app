// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'model/memorable_days_model.dart';
import 'modern/modern_memorable_days_details_screen.dart';

/// Both layouts share one design; it adapts to the active theme.
class MemorableDaysDetailsScreen extends StatelessWidget {
  final MemorableMonth month;

  const MemorableDaysDetailsScreen({super.key, required this.month});

  @override
  Widget build(BuildContext context) => ModernMemorableDaysDetailsScreen(month: month);
}
