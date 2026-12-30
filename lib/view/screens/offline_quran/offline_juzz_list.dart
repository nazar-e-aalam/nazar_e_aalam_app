// ignore_for_file: deprecated_member_use

import 'package:nazar_e_alam/data/model/quran_reading_data.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nazar_e_alam/controller/offline_quran_controller.dart';
import 'package:nazar_e_alam/controller/quran_settings_controller.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';
import 'package:nazar_e_alam/view/base/modern/modern_local_entry.dart';
import 'package:nazar_e_alam/view/screens/offline_quran/offline_surah_detail_screen.dart';

class OfflineJuzListWidget extends StatefulWidget {
  const OfflineJuzListWidget({super.key});

  @override
  State<OfflineJuzListWidget> createState() => _OfflineJuzListWidgetState();
}

class _OfflineJuzListWidgetState extends State<OfflineJuzListWidget> {
  final OfflineQuranController controller = Get.put(OfflineQuranController());
  Worker? _language;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      controller.loadJuzzList();
      _language = ever(
        controller.settingsController.quranLanguage,
        (_) => controller.loadJuzzList(),
      );
    });
  }

  @override
  void dispose() {
    _language?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = Get.find<SettingsController>();

    return GetBuilder<OfflineQuranController>(
      builder: (c) {
        final juzList = c.juzListApiData?.data;
        if (juzList == null) return const ModernLoader();

        // Headers and chapters in one flat list, so rows are built lazily.
        final rows = <Widget Function(BuildContext)>[];
        for (final juz in juzList) {
          rows.add(
            (context) => ModernSectionHeader(
              title: '$paraWord ${juz.juzNumber}',
              padding: const EdgeInsets.fromLTRB(4, 8, 4, 10),
            ),
          );
          for (final chapter in juz.chapterList!) {
            rows.add(
              (context) => Obx(
                () => ModernListItem(
                  index: int.tryParse('${chapter.serialNumber}') ?? 0,
                  title: chapter.translatedName.toString(),
                  subtitle:
                      '${chapter.versesTranslateName}: ${chapter.verseNumber}',
                  arabic: chapter.arabicName.toString(),
                  arabicStyle: userArabicStyle(
                    context,
                    size: settings.arabicFontSize.value,
                  ),
                  margin: const EdgeInsets.only(bottom: 12),
                  onTap: () {
                    c.lastSurahNumber = chapter.chapterId!;
                    Get.to(
                      () => OfflineSuraDetaileScreen(
                        appBackButton: true,
                        surahNumber: chapter.chapterId!.toString(),
                      ),
                    );
                  },
                ),
              ),
            );
          }
        }

        return ListView.builder(
          padding: ModernStyle.page(context, top: 8),
          itemCount: rows.length,
          itemBuilder: (context, index) =>
              Reveal(index: index, child: rows[index](context)),
        );
      },
    );
  }
}
