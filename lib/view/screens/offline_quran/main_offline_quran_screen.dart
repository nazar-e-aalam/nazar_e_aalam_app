// ignore_for_file: deprecated_member_use
import 'package:nazar_e_alam/data/model/quran_reading_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:nazar_e_alam/util/images.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';
import 'package:nazar_e_alam/view/screens/offline_quran/offline_juzz_list.dart';
import 'package:nazar_e_alam/view/screens/offline_quran/widgets/offline_sura_list.dart';
import 'package:nazar_e_alam/view/screens/quran/modern/widget/modern_bookmark_tab.dart';
import 'package:nazar_e_alam/view/screens/quran/quran_settings_screen.dart';

class MainOfflineQuranScreen extends StatefulWidget {
  final bool appBackButton;
  const MainOfflineQuranScreen({super.key, required this.appBackButton});

  @override
  State<MainOfflineQuranScreen> createState() => _MainOfflineQuranScreenState();
}

class _MainOfflineQuranScreenState extends State<MainOfflineQuranScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this, initialIndex: 2);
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
        IconButton(
          onPressed: () => openBottomSheet(context),
          icon: SvgPicture.asset(
            Images.Icon_Quran_Setting,
            color: Colors.white,
            height: 28,
          ),
        ),
      ],
      body: Column(
        children: [
          ModernTabBar(
            controller: _tabController,
            tabs: [
              Tab(text: 'surah_list'.tr),
              Tab(text: paraListTitle),
              Tab(text: 'bookmark'.tr),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: const [
                OfflineSuraList(),
                OfflineJuzListWidget(),
                ModernBookmarkTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
