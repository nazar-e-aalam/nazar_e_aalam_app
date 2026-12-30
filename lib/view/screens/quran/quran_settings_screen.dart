// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nazar_e_alam/controller/quran_settings_controller.dart';
import 'package:nazar_e_alam/theme/app_design.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';
import 'package:nazar_e_alam/view/base/modern/modern_sheet.dart';

void openBottomSheet(BuildContext context) {
  showModernSheet(
    context,
    title: 'quran_settings'.tr,
    builder: (context) => GetBuilder<SettingsController>(
      builder: (settings) => Obx(() {
        final p = AppPalette.of(context);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ModernCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  ModernSliderRow(
                    label: 'arabic_font_size'.tr,
                    value: settings.arabicFontSize.value,
                    min: 14,
                    max: 40,
                    onChanged: settings.changeArabicFontSize,
                  ),
                  ModernSliderRow(
                    label: 'translate_font_size'.tr,
                    value: settings.translateFontSize.value,
                    min: 12,
                    max: 24,
                    onChanged: settings.changeTranslateFontSize,
                  ),
                ],
              ),
            ),
            ModernCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('arabic_font_style'.tr, style: AppType.body(p)),
                  if (settings.isSelectedFontLoading.value)
                    const ModernLoader()
                  else
                    DropdownButton<String>(
                      value: settings.selectedFont.value,
                      isExpanded: true,
                      underline: const SizedBox(),
                      dropdownColor: p.surface,
                      items: [
                        for (final font in settings.availableFonts)
                          DropdownMenuItem(
                            value: font,
                            child: Text(font, style: AppType.body(p)),
                          ),
                      ],
                      onChanged: (font) {
                        if (font != null) settings.changeArabicFont(font);
                      },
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
