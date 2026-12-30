// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nazar_e_alam/controller/localization_controller.dart';
import 'package:nazar_e_alam/util/images.dart';
import 'package:nazar_e_alam/view/screens/language/widget/language_widget.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';

class LanguageDWWidget extends StatelessWidget {
  const LanguageDWWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<LocalizationController>(
      builder: (localizationController) {
        return ModernExpandCard(
          svg: Images.Icon_select_language,
          title: 'language_settings'.tr,
          children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(
                    localizationController.languages.length,
                    (index) => LanguageWidget(
                      languageModel: localizationController.languages[index],
                      localizationController: localizationController,
                      index: index,
                    ),
                  ),
                ),
              ],
        );
      },
    );
  }
}
