// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nazar_e_alam/controller/home_layout_controller.dart';
import 'package:nazar_e_alam/util/dimensions.dart';
import 'package:nazar_e_alam/view/screens/settings/widgets/home_layout_option_card.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';

/// Settings → Appearance → Home Screen Layout section.
class HomeLayoutDWWidget extends StatelessWidget {
  const HomeLayoutDWWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return ModernExpandCard(
      icon: Icons.dashboard_customize_outlined,
          title: 'home_screen_layout_settings'.tr,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Dimensions.PADDING_SIZE_DEFAULT,
                0,
                Dimensions.PADDING_SIZE_DEFAULT,
                Dimensions.PADDING_SIZE_DEFAULT,
              ),
              child: Obx(() {
                final controller = Get.find<HomeLayoutController>();
                final current = controller.currentLayout.value;

                return Column(
                  children: [
                    HomeLayoutOptionCard(
                      title: 'modern_layout_title'.tr,
                      description: 'modern_layout_desc'.tr,
                      isSelected: current == HomeLayoutController.modern,
                      previewBuilder: (_) => const ModernLayoutPreviewMock(),
                      onTap: () =>
                          controller.setUserLayout(HomeLayoutController.modern),
                    ),
                    HomeLayoutOptionCard(
                      title: 'classic_layout_title'.tr,
                      description: 'classic_layout_desc'.tr,
                      isSelected: current == HomeLayoutController.classic,
                      previewBuilder: (_) => const ClassicLayoutPreviewMock(),
                      onTap: () => controller.setUserLayout(
                        HomeLayoutController.classic,
                      ),
                    ),
                  ],
                );
              }),
            ),
          ],
        );
  }
}
