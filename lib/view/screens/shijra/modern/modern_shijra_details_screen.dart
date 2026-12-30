// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';
import '../widget/shijra_image_viewer.dart';
import '../widget/shijra_items.dart';

class ModernShijraDetailsScreen extends StatelessWidget {
  final ShijraItem item;

  const ModernShijraDetailsScreen({super.key, required this.item});

  @override
  Widget build(BuildContext context) => ModernScaffold(
    title: item.titleKey.tr,
    body: Padding(
      padding: const EdgeInsets.all(8),
      child: ShijraImageViewer(imagePath: item.imagePath),
    ),
  );
}
