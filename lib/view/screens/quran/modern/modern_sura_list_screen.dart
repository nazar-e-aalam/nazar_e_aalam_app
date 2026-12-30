// ignore_for_file: deprecated_member_use

import 'package:nazar_e_alam/data/model/quran_reading_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import 'package:nazar_e_alam/controller/bookmark_controller.dart';
import 'package:nazar_e_alam/controller/quran_settings_controller.dart';


import 'package:nazar_e_alam/util/images.dart';

import 'package:nazar_e_alam/view/base/modern/modern_components.dart';

import 'package:nazar_e_alam/view/screens/quran/quran_settings_screen.dart';
import 'widget/modern_sura_list_widget.dart';
import 'widget/modern_juz_list_widget.dart';
import 'widget/modern_bookmark_tab.dart';
import 'widget/modern_quran_language_menu.dart';

class ModernSuraListScreen extends StatefulWidget {
  final bool appBackButton;

  const ModernSuraListScreen({super.key, required this.appBackButton});

  @override
  State<ModernSuraListScreen> createState() => _ModernSuraListScreenState();
}

class _ModernSuraListScreenState extends State<ModernSuraListScreen>
    with SingleTickerProviderStateMixin {
  late final BookMarkController _bookMarkController;
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();

    if (!Get.isRegistered<SettingsController>()) {
      Get.put(SettingsController());
    }

    _bookMarkController = Get.isRegistered<BookMarkController>()
        ? Get.find<BookMarkController>()
        : Get.put(BookMarkController());

    _tabController = TabController(
      length: 3,
      vsync: this,
      initialIndex: _bookMarkController.bookMarks.isEmpty ? 0 : 2,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ModernScaffold(
      title: 'holy_quran'.tr,
      back: widget.appBackButton,
      actions: [
        const ModernQuranLanguageMenu(iconColor: Colors.white),
        IconButton(
          tooltip: 'settings'.tr,
          onPressed: () => openBottomSheet(context),
          icon: SvgPicture.asset(
            Images.Icon_Quran_Setting,
            height: 28,
            colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
          ),
        ),
      ],
      body: Column(
        children: [
          ModernTabBar(
            controller: _tabController,
            tabs: [
              _buildTab(Icons.menu_book_rounded, 'surah_list'.tr),
              _buildTab(Icons.auto_stories_rounded, paraListTitle),
              _buildTab(Icons.bookmark_border_rounded, 'bookmark'.tr),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: const [
                ModernSuraListWidget(),
                ModernJuzListWidget(),
                ModernBookmarkTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTab(IconData icon, String label) {
    return Tab(
      height: 56,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 20),
          const SizedBox(height: 5),
          Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}
