// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nazar_e_alam/controller/home_layout_controller.dart';
import 'settings_screen.dart';
import 'modern/modern_settings_screen.dart';

class SettingsWrapper extends StatelessWidget {
  final bool appBackButton;
  final VoidCallback? onBackPressed;

  const SettingsWrapper({
    super.key,
    required this.appBackButton,
    this.onBackPressed,
  });
  @override
  Widget build(BuildContext context) => Obx(() {
    final modern =
        Get.find<HomeLayoutController>().currentLayout.value ==
        HomeLayoutController.modern;
    return modern
        ? ModernSettingsScreen(
            appBackButton: appBackButton,
            onBackPressed: onBackPressed,
          )
        : SettingsScreen(
            appBackButton: appBackButton,
            onBackPressed: onBackPressed,
          );
  });
}
