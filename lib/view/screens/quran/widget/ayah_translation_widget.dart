// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nazar_e_alam/controller/quran_controller.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';
import 'package:nazar_e_alam/view/base/modern/modern_quran.dart';

class AyanTranslationWidget extends StatelessWidget {
  final int? resumeAyah;
  final double align;
  const AyanTranslationWidget({super.key, this.resumeAyah, this.align = 0});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<QuranController>(
      builder: (controller) {
        final data = controller.suraDetaileApiData?.data;
        if (controller.isSuraDetaileLoading.value || data == null) {
          return const ModernLoader();
        }
        return QuranVerseList(
          surahId: data.chapter!.id,
          surahName: data.chapter!.translatedName.toString(),
          pages: data.chapterInfo!,
          resumeAyah: resumeAyah,
          resumeAlign: align,
          online: true,
        );
      },
    );
  }
}
