// ignore_for_file: deprecated_member_use
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:vibration/vibration.dart';
import 'package:nazar_e_alam/theme/light_theme.dart';
import 'package:nazar_e_alam/util/dimensions.dart';
import 'package:nazar_e_alam/util/images.dart';
import 'package:nazar_e_alam/util/styles.dart';

import '../../../../controller/alphabet_controller.dart';

class ArabicAlphabetGrid extends StatelessWidget {
  const ArabicAlphabetGrid({super.key});

  static const _columns = 4;
  static const _rows = 6;
  static const _gap = 7.0;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AlphabetController>();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: LayoutBuilder(
        builder: (context, constraints) {
          const pad = Dimensions.PADDING_SIZE_SMALL;
          final bottom = MediaQuery.paddingOf(context).bottom;
          final wide =
              (constraints.maxWidth - 2 * pad - (_columns - 1) * _gap) /
              _columns;
          final tall =
              (constraints.maxHeight - bottom - 2 * pad - (_rows - 1) * _gap) /
              _rows;
          // All 28 letters fit unless the screen is very short.
          final size = math.max(math.min(wide, tall), math.min(56.0, wide));
          final width = _columns * size + (_columns - 1) * _gap;

          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(pad, pad, pad, pad + bottom),
            child: Center(
              child: SizedBox(
                width: width,
                child: Wrap(
                  spacing: _gap,
                  runSpacing: _gap,
                  children: [
                    for (final letter in controller.letters)
                      SizedBox.square(
                        // A hair under, so rounding never wraps a fourth tile.
                        dimension: size - .01,
                        child: _ArabicTile(
                          text: letter,
                          size: size,
                          onTap: () {
                            Vibration.vibrate(duration: 50);
                            controller.speak(letter);
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ArabicTile extends StatefulWidget {
  const _ArabicTile({
    required this.text,
    required this.size,
    required this.onTap,
  });

  final String text;
  final double size;
  final VoidCallback onTap;

  @override
  State<_ArabicTile> createState() => _ArabicTileState();
}

class _ArabicTileState extends State<_ArabicTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _pressed ? 0.97 : 1.0,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(Dimensions.RADIUS_DEFAULT),
        child: InkWell(
          onTap: widget.onTap,
          onTapDown: (_) => setState(() => _pressed = true),
          onTapCancel: () => setState(() => _pressed = false),
          onTapUp: (_) => Future.delayed(const Duration(milliseconds: 90), () {
            if (mounted) setState(() => _pressed = false);
          }),
          borderRadius: BorderRadius.circular(Dimensions.RADIUS_DEFAULT),
          child: Ink(
            child: Stack(
              alignment: Alignment.center,
              children: [
                // SVG Background
                Positioned.fill(
                  child: SvgPicture.asset(
                    Get.isDarkMode
                        ? Images.Dark_Alphabet_Frame
                        : Images.Alphabet_Frame,
                    fit: BoxFit.cover,
                  ),
                ),
                Center(
                  child: Text(
                    widget.text,
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.rtl,
                    style: robotoBlack.copyWith(
                      fontFamily: 'AmiriQuran',
                      color: Get.isDarkMode
                          ? AppColor.cardColor
                          : Theme.of(context).textTheme.bodyLarge!.color,
                      fontSize: widget.size * .4,
                      height: 1.2,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
