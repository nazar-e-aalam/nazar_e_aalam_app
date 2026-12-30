// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';
import '../widget/shijra_items.dart';
import 'modern_shijra_details_screen.dart';

class ModernShijraScreen extends StatelessWidget {
  final bool appBackButton;

  const ModernShijraScreen({super.key, required this.appBackButton});

  @override
  Widget build(BuildContext context) => ModernScaffold(
    title: 'shijra_mubarak'.tr,
    back: appBackButton,
    body: Builder(
      builder: (context) => ModernAnimatedList(
        padding: ModernStyle.page(context),
        itemCount: ShijraItems.all.length,
        itemBuilder: (context, index) {
          final item = ShijraItems.all[index];
          return ModernListItem(
            index: index + 1,
            title: item.titleKey.tr,
            margin: const EdgeInsets.only(bottom: 12),
            leading: Image.asset(
              item.imagePath,
              width: 72,
              height: 86,
              fit: BoxFit.cover,
              cacheWidth: 220,
            ),
            onTap: () =>
                Get.to(() => ModernShijraDetailsScreen(item: item)),
          );
        },
      ),
    ),
  );
}
