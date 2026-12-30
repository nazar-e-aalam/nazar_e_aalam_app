// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:nazar_e_alam/controller/quran_controller.dart';
import 'package:nazar_e_alam/util/images.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';
import 'package:nazar_e_alam/view/screens/quran/quran_settings_screen.dart';
import 'package:nazar_e_alam/view/screens/quran/widget/arabic_quran_widget.dart';
import 'package:nazar_e_alam/view/screens/quran/widget/ayah_translation_widget.dart';

/// Modern Quran Surah Detail screen — glass surface, modern tab bar.
class ModernSuraDetileScreen extends StatefulWidget {
  final bool appBackButton;
  const ModernSuraDetileScreen({super.key, required this.appBackButton});

  @override
  State<ModernSuraDetileScreen> createState() => _ModernSuraDetileScreenState();
}

class _ModernSuraDetileScreenState extends State<ModernSuraDetileScreen>
    with SingleTickerProviderStateMixin {
  late final QuranController _quranController;
  late final TabController _tabController;
  int? _openedSurah;
  int _savedPage = 0;
  int _initialTab = 0;
  int _savedAyah = 0;
  double _align = 0;
  bool _resume = false;
  bool _requested = false;

  @override
  void initState() {
    super.initState();
    _quranController = Get.find<QuranController>();
    // Read once: Get.arguments changes when sheets or dialogs open.
    final args = Get.arguments;
    if (args is Map) {
      _resume = args['resume'] == true;
      _savedPage = int.tryParse('${args['pageNumber']}') ?? 0;
      _initialTab = args['initialTabIndex'] ?? 0;
      _savedAyah = args['ayah'] ?? 0;
      _align = (args['align'] as num?)?.toDouble() ?? 0;
    } else {
      _savedPage = int.tryParse('$args') ?? 0;
    }
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: _initialTab,
    );
    _openedSurah = _quranController.suraNumber;

    // Defer API fetch until after build to avoid setState-during-build error
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final suraId = _quranController.suraNumber;

      if (suraId != null && suraId >= 1 && suraId <= 114) {
        _quranController.fetchSuraDetaileData(suraId: suraId.toString());
      } else {
        debugPrint('Invalid Surah ID in modern detail screen: $suraId');
      }
      // The controller may still hold the previous surah until now.
      setState(() => _requested = true);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _go(QuranController quranController, int suraNumber) {
    quranController.suraNumber = suraNumber;
    quranController.fetchSuraDetaileData(suraId: suraNumber.toString());
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<QuranController>(
      builder: (quranController) {
        final isLoading = quranController.isSuraDetaileLoading.value;
        final sura = quranController.suraDetaileApiData?.data?.chapter;
        final opened = quranController.suraNumber == _openedSurah;

        return ModernScaffold(
          title: isLoading || sura == null
              ? 'holy_quran'.tr
              : [
                  (sura.translatedName?.trim().isNotEmpty == true
                      ? sura.translatedName!
                      : (sura.arabicName ?? 'holy_quran'.tr)),
                  if (sura.versesCount != null)
                    '${sura.versesTranslateName ?? 'Verses'}: ${sura.versesCount}',
                ].join('\n'),
          back: widget.appBackButton,
          actions: [
            if (!isLoading)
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
            onPrevious: !isLoading && (quranController.suraNumber ?? 1) > 1
                ? () => _go(
                    quranController,
                    (quranController.suraNumber ?? 1) - 1,
                  )
                : null,
            onNext: !isLoading && (quranController.suraNumber ?? 114) < 114
                ? () => _go(
                    quranController,
                    (quranController.suraNumber ?? 1) + 1,
                  )
                : null,
          ),
          body: Column(
            children: [
              ModernTabBar(
                controller: _tabController,
                tabs: [
                  Tab(text: 'arabic'.tr),
                  Tab(text: 'ayah_and_translation'.tr),
                ],
              ),
              Expanded(
                child: !_requested
                    ? const ModernLoader()
                    : TabBarView(
                        controller: _tabController,
                        children: [
                          // The saved place belongs only to the surah opened
                          // first.
                          ArabicQuranWidget(
                            key: ValueKey(quranController.suraNumber),
                            pageNumber: opened ? _savedPage : 0,
                            align: opened ? _align : 0,
                            flash: opened && _resume && _initialTab == 0,
                          ),
                          AyanTranslationWidget(
                            key: ValueKey(
                              'translation_${quranController.suraNumber}',
                            ),
                            resumeAyah:
                                opened && _resume && _initialTab == 1
                                ? _savedAyah
                                : null,
                            align: opened ? _align : 0,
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
