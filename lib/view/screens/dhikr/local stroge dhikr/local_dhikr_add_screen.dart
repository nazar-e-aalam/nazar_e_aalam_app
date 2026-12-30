// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nazar_e_alam/controller/dhikr_controller.dart';
import 'package:nazar_e_alam/view/base/custom_snackbar.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';
import 'package:nazar_e_alam/view/base/modern/modern_local_entry.dart';

class LocalDhikrAddScreen extends StatelessWidget {
  final bool appBackButton;
  const LocalDhikrAddScreen({super.key, required this.appBackButton});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(DhikrController(dhikrRepo: Get.find()));
    return ModernScaffold(
      title: 'add_your_dhikr'.tr,
      back: appBackButton,
      body: ModernEntryForm(
        fields: [
          ModernEntryField('dhikr_name_english'.tr, required: true),
          ModernEntryField('dhikr_name_arabic_optional'.tr, arabic: true),
          ModernEntryField('dhikr_english'.tr, required: true, lines: 3),
          ModernEntryField('dhikr_arabic_optional'.tr, lines: 3, arabic: true),
        ],
        buttonLabel: 'add_dhikr'.tr,
        onSubmit: (values) {
          controller.localAddDhikr(values[0], values[1], values[2], values[3]);
          showCustomSnackBar('dikir_add_successfully'.tr, isError: false);
        },
      ),
    );
  }
}
