// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:nazar_e_alam/controller/home_layout_controller.dart';
import 'package:nazar_e_alam/theme/app_motion.dart';
import 'package:nazar_e_alam/util/dimensions.dart';
import 'package:nazar_e_alam/util/styles.dart';
import 'package:nazar_e_alam/view/base/grain_overlay.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final bool? isBackButtonExist;
  final Function? onBackPressed;
  final List<Widget>? actions;
  final bool? centerTitle;
  const CustomAppBar({
    super.key,
    this.actions,
    this.title,
    this.isBackButtonExist,
    this.onBackPressed,
    this.centerTitle,
  });

  bool get _isClassic =>
      Get.find<HomeLayoutController>().currentLayout.value ==
      HomeLayoutController.classic;

  bool get _hasBack => isBackButtonExist ?? false;

  void _back(BuildContext context) =>
      onBackPressed != null ? onBackPressed!() : Navigator.pop(context);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final classic = _isClassic;
    final shape = BorderRadius.vertical(
      bottom: Radius.circular(classic ? 18 : 26),
    );
    final text = title?.tr ?? '';
    final twoLines = text.contains('\n');

    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      systemOverlayStyle: SystemUiOverlayStyle.light,
      iconTheme: const IconThemeData(color: Colors.white),
      actionsIconTheme: const IconThemeData(color: Colors.white),
      flexibleSpace: ClipRRect(
        borderRadius: shape,
        child: RepaintBoundary(
          child: Stack(
            fit: StackFit.expand,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: dark
                        ? const [Color(0xFF231A14), Color(0xFF33200F)]
                        : classic
                        ? const [Color(0xFFF26B21), Color(0xFFE8621A)]
                        : const [Color(0xFFF26B21), Color(0xFFF58A20)],
                  ),
                ),
              ),
              if (!classic)
                const IgnorePointer(child: GrainOverlay(animate: false)),
            ],
          ),
        ),
      ),
      title: Text(
        text,
        maxLines: twoLines ? 2 : 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: robotoMedium.copyWith(
          fontSize: twoLines ? 13.5 : Dimensions.FONT_SIZE_LARGE,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
          color: Colors.white,
        ),
      ),
      centerTitle: centerTitle == null ? true : false,
      automaticallyImplyLeading: false,
      leading: _hasBack
          ? Center(
              child: Pressable(
                haptic: true,
                pressedScale: 0.9,
                onTap: () => _back(context),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.18),
                  ),
                  child: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 16,
                    color: Colors.white,
                  ),
                ),
              ),
            )
          : null,
      actions: actions,
      shape: RoundedRectangleBorder(borderRadius: shape),
    );
  }

  @override
  Size get preferredSize => const Size(1170, 56);
}
