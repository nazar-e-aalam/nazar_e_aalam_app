// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'widget/shijra_items.dart';
import 'modern/modern_shijra_details_screen.dart';

/// Both layouts share one design; it adapts to the active theme.
class ShijraDetailsScreen extends StatelessWidget {
  final ShijraItem item;

  const ShijraDetailsScreen({super.key, required this.item});

  @override
  Widget build(BuildContext context) => ModernShijraDetailsScreen(item: item);
}
