// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nazar_e_alam/controller/dhikr_controller.dart';
import 'package:nazar_e_alam/data/model/response/local_dhikr_model.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';
import 'package:nazar_e_alam/view/base/modern/modern_local_entry.dart';
import 'package:nazar_e_alam/view/screens/dhikr/dhikr_count_view.dart';

class LocalDhikrCountScreen extends StatefulWidget {
  final bool appBackButton;
  const LocalDhikrCountScreen({super.key, required this.appBackButton});

  @override
  State<LocalDhikrCountScreen> createState() => _LocalDhikrCountScreenState();
}

class _LocalDhikrCountScreenState extends State<LocalDhikrCountScreen> {
  final DhikrController controller = Get.put(
    DhikrController(dhikrRepo: Get.find()),
  );
  late final String id = controller.localDhikrId.toString();

  @override
  void initState() {
    super.initState();
    controller.count.value = 0;
    controller.localLoadCount(id);
  }

  @override
  Widget build(BuildContext context) {
    final LocalDhikrModel? dhikr = controller.dhikrList.firstWhereOrNull(
      (d) => d.id == id,
    );

    if (dhikr == null) {
      return ModernScaffold(
        title: '--',
        back: widget.appBackButton,
        body: ModernEmptyState(
          icon: Icons.search_off_rounded,
          title: 'dhikr_not_found_with_iD: $id'.tr,
        ),
      );
    }

    return ModernScaffold(
      title: dhikr.englishName,
      back: widget.appBackButton,
      bottomBar: ModernTasbihDock(
        count: controller.count,
        onIncrement: () => controller.localIncrementCount(id),
        onReset: () => controller.localDeleteCount(id),
      ),
      body: Builder(
        builder: (context) => DhikrReadingList(
          arabic: dhikr.arabicDescription.isNotEmpty
              ? dhikr.arabicDescription
              : dhikr.arabicName,
          meaning: dhikr.englishDescription,
        ),
      ),
    );
  }
}
