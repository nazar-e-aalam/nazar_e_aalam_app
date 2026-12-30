// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';

class LocationErrorWidget extends StatelessWidget {
  final String? error;

  const LocationErrorWidget({super.key, this.error});

  @override
  Widget build(BuildContext context) => Center(
    child: ModernEmptyState(
      icon: Icons.location_off_outlined,
      title: error ?? '',
    ),
  );
}
