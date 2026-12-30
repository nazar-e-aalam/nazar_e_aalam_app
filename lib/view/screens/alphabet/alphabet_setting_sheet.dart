// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nazar_e_alam/controller/alphabet_controller.dart';
import 'package:nazar_e_alam/theme/app_design.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';
import 'package:nazar_e_alam/view/base/modern/modern_sheet.dart';
import 'package:stts/stts.dart';

void openAlphabetSettings(BuildContext context) {
  showModernSheet(
    context,
    title: 'alphabet_settings'.tr,
    builder: (context) => GetBuilder<AlphabetController>(
      builder: (controller) => Obx(() {
        final p = AppPalette.of(context);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ModernCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('voice_key'.tr, style: AppType.body(p)),
                  if (controller.availableVoices.isEmpty)
                    const ModernLoader()
                  else
                    DropdownButtonFormField<TtsVoice>(
                      isExpanded: true,
                      dropdownColor: p.surface,
                      initialValue: controller.selectedVoice.value,
                      items: [
                        for (final voice in controller.availableVoices)
                          DropdownMenuItem<TtsVoice>(
                            value: voice,
                            child: Text(
                              controller.voiceDisplayNames[voice.id] ??
                                  voice.name,
                              style: AppType.body(p),
                            ),
                          ),
                      ],
                      onChanged: (voice) async {
                        if (voice != null) {
                          await controller.setVoice(voice);
                          await controller.speak(
                            'السلام عليكم ورحمة الله وبركاته',
                          );
                        }
                      },
                    ),
                ],
              ),
            ),
            ModernCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  ModernSliderRow(
                    label: 'pitch_key'.tr,
                    value: controller.pitch.value,
                    min: 0,
                    max: 10,
                    digits: 1,
                    onChanged: controller.setPitch,
                  ),
                  ModernSliderRow(
                    label: 'speech_rate_key'.tr,
                    value: controller.rate.value,
                    min: 0.1,
                    max: 1,
                    digits: 2,
                    onChanged: controller.setRate,
                  ),
                ],
              ),
            ),
          ],
        );
      }),
    ),
  );
}
