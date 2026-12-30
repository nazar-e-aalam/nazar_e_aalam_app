// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:nazar_e_alam/view/base/modern/modern_components.dart';
import 'package:nazar_e_alam/view/screens/wallpapers/widget/wallpaper_grid.dart';

class WallpaperScreens extends StatelessWidget {
  final bool? appBackButton;

  const WallpaperScreens({super.key, this.appBackButton});

  @override
  Widget build(BuildContext context) => ModernScaffold(
    title: 'wallpapers_key'.tr,
    back: appBackButton == true,
    body: const WallpaperGrid(),
  );
}
