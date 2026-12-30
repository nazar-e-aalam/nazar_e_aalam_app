// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nazar_e_alam/controller/dua_controller.dart';
import 'package:nazar_e_alam/view/base/modern/modern_local_entry.dart';
import 'package:nazar_e_alam/view/screens/dua/local%20stroge%20dua/local_dua_view_screen.dart';

class UserAddedDuaWidget extends StatefulWidget {
  const UserAddedDuaWidget({super.key});

  @override
  State<UserAddedDuaWidget> createState() => _UserAddedDuaWidgetState();
}

class _UserAddedDuaWidgetState extends State<UserAddedDuaWidget> {
  final DuaController controller = Get.put(
    DuaController(duaRepo: Get.find()),
  );

  @override
  void initState() {
    super.initState();
    controller.loadDuaList();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final rows = controller.duaList.toList();
      return ModernSavedList(
        itemCount: rows.length,
        emptyLabel: 'no_dua_added_here'.tr,
        confirmMessage: 'do_you_want_to_delete_this_dua'.tr,
        id: (i) => rows[i].id.toString(),
        title: (i) => rows[i].englishName,
        arabic: (i) => rows[i].arabicName,
        onOpen: (i) => Get.to(
          () => LocalDuasViewScreen(dua: rows[i], appBackButton: true),
        ),
        onDelete: controller.deleteDua,
      );
    });
  }
}
