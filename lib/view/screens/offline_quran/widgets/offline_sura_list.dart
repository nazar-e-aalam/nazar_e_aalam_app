// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nazar_e_alam/controller/offline_quran_controller.dart';
import 'package:nazar_e_alam/controller/quran_settings_controller.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';
import 'package:nazar_e_alam/view/base/modern/modern_local_entry.dart';
import 'package:nazar_e_alam/view/screens/offline_quran/offline_surah_detail_screen.dart';

class OfflineSuraList extends StatefulWidget {
  const OfflineSuraList({super.key});

  @override
  State<OfflineSuraList> createState() => _OfflineSuraListState();
}

class _OfflineSuraListState extends State<OfflineSuraList> {
  final OfflineQuranController controller = Get.put(OfflineQuranController());
  Worker? _language;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      controller.loadSurahList();
      _language = ever(
        controller.settingsController.quranLanguage,
        (_) => controller.loadSurahList(),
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

    return Obx(() {
      final surahs = controller.surahList;

      if (surahs.isEmpty) return const ModernLoader();

      return ListView.builder(
        padding: ModernStyle.page(context, top: 8),
        itemCount: surahs.length,
        itemBuilder: (context, index) {
          final sura = surahs[index];

          return Reveal(
            index: index,
            child: Obx(
              () => ModernListItem(
                index: sura.id,
                title: sura.translateName,
                subtitle: 'Verses: ${sura.versesCount}',
                arabic: sura.arabicName,
                arabicStyle: userArabicStyle(
                  context,
                  size: settings.arabicFontSize.value,
                ),
                margin: const EdgeInsets.only(bottom: 12),
                onTap: () {
                  controller.lastSurahNumber = sura.id;
                  Get.to(
                    () => OfflineSuraDetaileScreen(
                      appBackButton: true,
                      surahNumber: sura.id.toString(),
                    ),
                  );
                },
              ),
            ),
          );
        },
      );
    });
  }
}
