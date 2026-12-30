// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';
import 'package:nazar_e_alam/view/base/modern/modern_local_entry.dart';

/// Reading area of a counting screen; the counter is docked below it.
class DhikrReadingList extends StatelessWidget {
  final String arabic;
  final String meaning;
  const DhikrReadingList({
    super.key,
    required this.arabic,
    required this.meaning,
  });

  @override
  Widget build(BuildContext context) {
    final style = userArabicStyle(context);
    return ListView(
      padding: ModernStyle.page(context),
      children: [
        const Reveal(child: ModernBismillah()),
        Reveal(
          index: 1,
          child: ModernTextBlock(
            label: 'arabic'.tr,
            text: arabic.isEmpty ? '--' : arabic,
            arabic: true,
            fontSize: style.fontSize,
            fontFamily: style.fontFamily,
          ),
        ),
        Reveal(
          index: 2,
          child: ModernTextBlock(
            label: 'english'.tr,
            text: meaning.isEmpty ? '--' : meaning,
          ),
        ),
      ],
    );
  }
}
