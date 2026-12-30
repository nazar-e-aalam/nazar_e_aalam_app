// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:nazar_e_alam/view/screens/wallpapers/wallpaper_screen.dart';

class ModernWallpaperScreens extends StatelessWidget {
  final bool? appBackButton;

  const ModernWallpaperScreens({super.key, this.appBackButton});

  @override
  Widget build(BuildContext context) =>
      WallpaperScreens(appBackButton: appBackButton);
}
