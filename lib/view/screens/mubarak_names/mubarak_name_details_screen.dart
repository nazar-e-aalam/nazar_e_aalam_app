// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:nazar_e_alam/data/model/mubarak_name_model.dart';
import 'modern/modern_mubarak_name_details_screen.dart';

/// Both layouts share one design; it adapts to the active theme.
class MubarakNameDetailsScreen extends StatelessWidget {
  final MubarakName name;

  const MubarakNameDetailsScreen({super.key, required this.name});

  @override
  Widget build(BuildContext context) => ModernMubarakNameDetailsScreen(name: name);
}
