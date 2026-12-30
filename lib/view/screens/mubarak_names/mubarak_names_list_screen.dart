// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:nazar_e_alam/data/repository/mubarak_names_repository.dart';
import 'modern/modern_mubarak_names_list_screen.dart';

/// Both layouts share one design; it adapts to the active theme.
class MubarakNamesListScreen extends StatelessWidget {
  final MubarakNamesCategory category;

  const MubarakNamesListScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context) => ModernMubarakNamesListScreen(category: category);
}
