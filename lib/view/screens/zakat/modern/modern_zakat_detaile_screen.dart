// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';

/// Modern Zakat Detail screen — glass surface.
class ModernZakatDetaileScreen extends StatelessWidget {
  final bool appBackButton;
  const ModernZakatDetaileScreen({super.key, required this.appBackButton});

  @override
  Widget build(BuildContext context) {
    return ModernScaffold(
      title: "about_zakat".tr,
      back: appBackButton,
      body: Builder(
        builder: (context) => ListView(
          padding: ModernStyle.page(context),
          children: const [
            // Get.find<SettingsController>()
            //     .mosqueSettingsApiData!.data!.zakatDescription
            ModernTextBlock(text: 'Hello'),
          ],
        ),
      ),
    );
  }
}
