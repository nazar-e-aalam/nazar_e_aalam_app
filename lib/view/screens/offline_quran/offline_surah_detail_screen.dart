// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:nazar_e_alam/controller/offline_quran_controller.dart';
import 'package:nazar_e_alam/util/images.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';
import 'package:nazar_e_alam/view/screens/offline_quran/widgets/offline_arabic_quran.dart';
import 'package:nazar_e_alam/view/screens/offline_quran/widgets/offline_ayah_translation_screen.dart';
import 'package:nazar_e_alam/view/screens/quran/quran_settings_screen.dart';

class OfflineSuraDetaileScreen extends StatefulWidget {
  final bool appBackButton;
  final String surahNumber;

  const OfflineSuraDetaileScreen({
    super.key,
    required this.appBackButton,
    required this.surahNumber,
  });

  @override
  State<OfflineSuraDetaileScreen> createState() =>
      _OfflineSuraDetaileScreenState();
}

class _OfflineSuraDetaileScreenState extends State<OfflineSuraDetaileScreen>
    with SingleTickerProviderStateMixin {
  final OfflineQuranController controller = Get.put(OfflineQuranController());
  late final TabController _tabs;
  late final int _openedSurah;
  int _savedPage = 0;
  String _highlightedWord = '';
  bool _resume = false;
  int _savedAyah = 0;
  double _align = 0;
  int _initialTab = 0;
  bool _requested = false;

  @override
  void initState() {
    super.initState();
    _openedSurah = int.parse(widget.surahNumber);

    // Read once: Get.arguments changes when sheets or dialogs open.
    final args = Get.arguments;
    if (args is Map<String, dynamic>) {
      _savedPage = int.tryParse('${args['pageNumber']}') ?? 0;
      _initialTab = args['initialTabIndex'] ?? 0;
      _resume = args['resume'] == true;
      _savedAyah = args['ayah'] ?? 0;
      _align = (args['align'] as num?)?.toDouble() ?? 0;
      _highlightedWord = args['highlightedWord'] ?? '';
    } else if (args is int) {
      _savedPage = args;
    }
    _tabs = TabController(length: 2, vsync: this, initialIndex: _initialTab);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _open(_openedSurah);
      // The controller may still hold the previous surah until now.
      setState(() => _requested = true);
    });
  }

  void _open(int surahNumber) {
    controller.loadSurahDetails(surahNumber: surahNumber);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<OfflineQuranController>(
      builder: (c) {
        final chapter = c.suraDetailsApiData?.data?.chapter;
        final currentSurah = c.lastSurahNumber ?? _openedSurah;

        return ModernScaffold(
          title:
              chapter?.translatedName ?? chapter?.arabicName ?? 'holy_quran'.tr,
          back: widget.appBackButton,
          actions: [
            IconButton(
              onPressed: () => openBottomSheet(context),
              icon: SvgPicture.asset(
                Images.Icon_Quran_Setting,
                color: Colors.white,
                height: 28,
              ),
            ),
          ],
          bottomBar: ModernPagerBar(
            previousLabel: 'previous_sura'.tr,
            nextLabel: 'next_sura'.tr,
            onPrevious: currentSurah > 1
                ? () => _open(currentSurah - 1)
                : null,
            onNext: currentSurah < 114 ? () => _open(currentSurah + 1) : null,
          ),
          body: Column(
            children: [
              ModernTabBar(
                controller: _tabs,
                tabs: [
                  Tab(text: 'arabic'.tr),
                  Tab(text: 'ayah_and_translation'.tr),
                ],
              ),
              Expanded(
                child: !_requested
                    ? const ModernLoader()
                    : TabBarView(
                  controller: _tabs,
                  children: [
                    OfflineArabicQuranAutoDetectScreen(
                      key: ValueKey('arabic_$currentSurah'),
                      pageNumber: currentSurah == _openedSurah ? _savedPage : 0,
                      highlightedWord: _highlightedWord,
                      align: currentSurah == _openedSurah ? _align : 0,
                      flash:
                          _resume &&
                          _initialTab == 0 &&
                          currentSurah == _openedSurah,
                    ),
                    OfflineAyanTranslationWidget(
                      key: ValueKey('translation_$currentSurah'),
                      resumeAyah:
                          _resume &&
                              _initialTab == 1 &&
                              currentSurah == _openedSurah
                          ? _savedAyah
                          : null,
                      align: currentSurah == _openedSurah ? _align : 0,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
