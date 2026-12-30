// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nazar_e_alam/controller/dhikr_controller.dart';
import 'package:nazar_e_alam/view/base/modern/modern_local_entry.dart';
import 'package:nazar_e_alam/view/screens/dhikr/local%20stroge%20dhikr/local_dhikr_count_screen.dart';

class UserAddedDikirWidget extends StatefulWidget {
  const UserAddedDikirWidget({super.key});

  @override
  State<UserAddedDikirWidget> createState() => _UserAddedDikirWidgetState();
}

class _UserAddedDikirWidgetState extends State<UserAddedDikirWidget> {
  final DhikrController controller = Get.put(
    DhikrController(dhikrRepo: Get.find()),
  );

  @override
  void initState() {
    super.initState();
    controller.localLoadDhikrList();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final rows = controller.dhikrList.toList();
      return ModernSavedList(
        itemCount: rows.length,
        emptyLabel: 'no_dhikr_added_here'.tr,
        confirmMessage: 'do_you_want_to_delete_this_dhikr'.tr,
        id: (i) => rows[i].id.toString(),
        title: (i) => rows[i].englishName,
        arabic: (i) => rows[i].arabicName,
        onOpen: (i) {
          controller.localDhikrId = rows[i].id;
          Get.to(() => const LocalDhikrCountScreen(appBackButton: true));
        },
        onDelete: controller.localDeleteDhikr,
      );
    });
  }
}
