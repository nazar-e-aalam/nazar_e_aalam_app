// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nazar_e_alam/controller/quran_settings_controller.dart';
import 'package:nazar_e_alam/data/model/response/hadith_model.dart';
import 'package:nazar_e_alam/view/base/modern/modern_local_entry.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';

/// Hadith details: Arabic, translation and source facts.
class ModernHadithDetailsScreen extends StatelessWidget {
  final bool appBackButton;
  ModernHadithDetailsScreen({super.key, required this.appBackButton});

  final Data data = Get.arguments as Data;

  @override
  Widget build(BuildContext context) {
    final facts = <(IconData, String, String?)>[
      (Icons.numbers, "hadith_number", data.hadithNumber?.toString()),
      (Icons.book, "book_name", data.book?.bookName),
      (Icons.person, "writer_name", data.book?.writerName),
      (Icons.event, "writer_death", data.book?.writerDeath),
      (Icons.numbers, "chapter_number", data.chapter?.chapterNumber?.toString()),
      (Icons.bookmark, "chapter_name", data.chapter?.chapterEnglish),
      (Icons.person, "english_narrator", data.englishNarrator),
    ].where((f) => f.$3 != null && f.$3!.isNotEmpty).toList();

    return ModernScaffold(
      title: "hadith_details".tr,
      back: appBackButton,
      body: Builder(
        builder: (context) {
          final arabic = userArabicStyle(context);
          return ListView(
            padding: ModernStyle.page(context),
            children: [
              const Reveal(child: ModernBismillah()),
              Reveal(
                index: 1,
                child: ModernTextBlock(
                  label: "hadith_arabic".tr,
                  text: data.hadithArabic ?? '',
                  arabic: true,
                  copy: true,
                  fontSize: arabic.fontSize,
                  fontFamily: Get.find<SettingsController>()
                      .selectedArabicFont
                      .fontFamily,
                ),
              ),
              Reveal(
                index: 2,
                child: ModernTextBlock(
                  label: "hadith_english".tr,
                  text: data.hadithEnglish ?? '',
                  copy: true,
                ),
              ),
              Reveal(
                index: 3,
                child: ModernTileGroup(
                  children: [
                    for (final fact in facts)
                      ModernTile(
                        icon: fact.$1,
                        title: fact.$3!,
                        subtitle: fact.$2.tr,
                        trailing: const SizedBox.shrink(),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
