// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nazar_e_alam/controller/noti_sound_controller.dart';
import 'package:nazar_e_alam/helper/salat_waqt_service.dart';
import 'package:nazar_e_alam/theme/app_design.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';

class NotificationSoundSelector extends StatelessWidget {
  const NotificationSoundSelector({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(NotiSoundController());
    return GetBuilder<NotiSoundController>(
      builder: (controller) => Obx(() {
        final p = AppPalette.of(context);
        final selected = controller.selectedSound.value;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 16, 4, 10),
              child: Text(
                'choose_sound_for_notification'.tr,
                style: AppType.title(p),
              ),
            ),
            for (final sound in controller.sounds)
              ModernCard(
                highlighted: sound['path'] == selected,
                padding: const EdgeInsets.all(14),
                onTap: () {
                  controller.selectSound(sound['path']);
                  SalatWaqtService.initializeSalatWaqt();
                },
                child: Row(
                  children: [
                    Icon(
                      sound['path'] == selected
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_off_rounded,
                      color: p.accent,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(sound['name']!, style: AppType.body(p)),
                    ),
                  ],
                ),
              ),
          ],
        );
      }),
    );
  }
}
