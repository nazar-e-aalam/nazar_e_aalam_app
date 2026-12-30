// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nazar_e_alam/controller/hadith_controller.dart';
import 'package:nazar_e_alam/helper/route_helper.dart';
import 'package:nazar_e_alam/shimmer/all_shimmer_loder.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';

/// Modern All Hadith screen.
class ModernAllHadithScreen extends StatefulWidget {
  final bool appBackButton;
  const ModernAllHadithScreen({super.key, required this.appBackButton});

  @override
  State<ModernAllHadithScreen> createState() => _ModernAllHadithScreenState();
}

class _ModernAllHadithScreenState extends State<ModernAllHadithScreen> {
  late final HadithController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.put(HadithController());
    _controller.getAllHadithData(Get.arguments[1], Get.arguments[2]);
  }

  @override
  Widget build(BuildContext context) {
    final title = "${Get.arguments[0]} ${"hadith".tr}";

    return ModernScaffold(
      title: title,
      back: widget.appBackButton,
      body: GetBuilder<HadithController>(
        builder: (_) {
          if (_controller.isLoadingHadith.value) {
            return const Center(child: HadisChapterShimmer());
          }

          final data = _controller.hadithModel?.hadiths?.data;

          if (data == null || data.isEmpty) {
            return ModernEmptyState(
              icon: Icons.book_outlined,
              title: 'no_hadith_found'.tr,
              subtitle: 'no_hadith_found_in_this_chapter'.tr,
            );
          }

          return ModernAnimatedList(
            itemCount: data.length + 1,
            padding: ModernStyle.page(context),
            itemBuilder: (context, position) {
              if (position == 0) {
                return ModernHero(
                  icon: Icons.book_outlined,
                  title: title,
                  subtitle:
                      '${data.length} ${"hadiths".tr} · ${"tap_any_hadith_to_read".tr}',
                );
              }
              final index = position - 1;
              final item = data[index];
              final writer =
                  item.book?.writerName ?? item.englishNarrator ?? "";
              return ModernListItem(
                key: ValueKey('hadith_${item.id}_$index'),
                index: index + 1,
                title: item.hadithEnglish ?? "",
                subtitle: writer.isEmpty ? null : "${"writer".tr}: $writer",
                margin: const EdgeInsets.only(bottom: 10),
                onTap: () =>
                    Get.toNamed(RouteHelper.hadithDetails, arguments: item),
              );
            },
          );
        },
      ),
    );
  }
}
