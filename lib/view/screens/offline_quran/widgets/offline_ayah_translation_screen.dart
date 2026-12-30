// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nazar_e_alam/controller/offline_quran_controller.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';
import 'package:nazar_e_alam/view/base/modern/modern_quran.dart';

class OfflineAyanTranslationWidget extends StatelessWidget {
  final int? resumeAyah;
  final double align;
  const OfflineAyanTranslationWidget({
    super.key,
    this.resumeAyah,
    this.align = 0,
  });

  @override
  Widget build(BuildContext context) {
    return GetBuilder<OfflineQuranController>(
      builder: (controller) {
        final data = controller.suraDetailsApiData?.data;
        if (controller.isSurahDetailsLoading.value || data == null) {
          return const ModernLoader();
        }
        return QuranVerseList(
          surahId: data.chapter!.id,
          surahName: data.chapter!.translatedName.toString(),
          pages: data.chapterInfo!,
          resumeAyah: resumeAyah,
          resumeAlign: align,
        );
      },
    );
  }
}
