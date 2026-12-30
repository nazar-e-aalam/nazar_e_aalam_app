// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nazar_e_alam/controller/dhikr_controller.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';
import 'package:nazar_e_alam/view/base/modern/modern_local_entry.dart';
import 'package:nazar_e_alam/view/screens/dhikr/dhikr_count_view.dart';

class DhikrCountScreen extends StatelessWidget {
  final bool appBackButton;
  const DhikrCountScreen({super.key, required this.appBackButton});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DhikrController>(
      builder: (controller) {
        final data = controller.dikirDetailApiData?.data;
        final loading = controller.isDikirDetailsLoading.value;
        final ready = !loading && data != null;
        final id = controller.dikirId.toString();
        controller.loadCount(id);
        return ModernScaffold(
          title: ready ? '${data.enShortName ?? '--'}' : '--',
          back: appBackButton,
          bottomBar: ready
              ? ModernTasbihDock(
                  count: controller.count,
                  onIncrement: () => controller.incrementCount(id),
                  onReset: () => controller.deleteCount(id),
                )
              : null,
          body: ready
              ? Builder(
                  builder: (context) => DhikrReadingList(
                    arabic: '${data.arFullName ?? ''}',
                    meaning: '${data.enFullName ?? ''}',
                  ),
                )
              : loading
              ? const ModernLoader()
              : ModernErrorState(
                  message: 'collection_empty'.tr,
                  onRetry: () => controller.fetchDikirDetailsData(
                    dikirId: controller.dikirId,
                  ),
                ),
        );
      },
    );
  }
}
