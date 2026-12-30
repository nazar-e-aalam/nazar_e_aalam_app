// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nazar_e_alam/controller/dua_controller.dart';
import 'package:nazar_e_alam/view/base/custom_snackbar.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';
import 'package:nazar_e_alam/view/base/modern/modern_local_entry.dart';

class LocalDuaAddScreen extends StatelessWidget {
  final bool appBackButton;
  const LocalDuaAddScreen({super.key, required this.appBackButton});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(DuaController(duaRepo: Get.find()));
    return ModernScaffold(
      title: 'add_your_dua'.tr,
      back: appBackButton,
      body: ModernEntryForm(
        fields: [
          ModernEntryField('dua_name_english'.tr, required: true),
          ModernEntryField('dua_name_arabic_optional'.tr, arabic: true),
          ModernEntryField('dua_discription_english'.tr, required: true, lines: 3),
          ModernEntryField('dua_discription_arabic_optional'.tr, lines: 3, arabic: true),
        ],
        buttonLabel: 'add_dua'.tr,
        onSubmit: (values) {
          controller.addDua(values[0], values[1], values[2], values[3]);
          showCustomSnackBar('dua_add_successfully'.tr, isError: false);
        },
      ),
    );
  }
}
