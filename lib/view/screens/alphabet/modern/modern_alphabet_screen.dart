// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';
import '../alphabet_setting_sheet.dart';
import '../widget/alphabet_tutorial.dart';
import '../widget/arabic_alphabet_grid.dart';

class ModernAlphabetScreen extends StatelessWidget {
  final bool? appBackButton;

  const ModernAlphabetScreen({super.key, this.appBackButton});

  @override
  Widget build(BuildContext context) => ModernScaffold(
    title: 'alphabet_key'.tr,
    back: appBackButton == true,
    actions: [
      IconButton(
        icon: const Icon(Icons.settings),
        onPressed: () => openAlphabetSettings(context),
      ),
    ],
    body: const AlphabetTutorial(child: ArabicAlphabetGrid()),
  );
}
