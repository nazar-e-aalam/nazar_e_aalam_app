// ignore_for_file: deprecated_member_use

import 'package:nazar_e_alam/view/base/modern/page_language.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../controller/namaz_controller.dart';
import '../../../../data/model/response/namaz_model.dart';
import '../../../base/modern/modern_components.dart';
import '../namaz_detail_screen.dart';
import '../modern/modern_namaz_detail_screen.dart';
import 'namaz_labels.dart';

class NamazList extends StatefulWidget {
  final bool modern;
  final bool? appBackButton;
  const NamazList({super.key, required this.modern, this.appBackButton});
  @override
  State<NamazList> createState() => _NamazListState();
}

class _NamazListState extends State<NamazList> {
  late final NamazController controller;
  late final TextEditingController search;
  @override
  void initState() {
    super.initState();
    controller = Get.isRegistered<NamazController>()
        ? Get.find<NamazController>()
        : Get.put(NamazController(), permanent: true);
    search = TextEditingController(text: controller.query.value);
  }

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = namazLanguage(PageLanguage.of('namaz'));
    return Directionality(
      textDirection: ['ar', 'ur'].contains(lang)
          ? TextDirection.rtl
          : TextDirection.ltr,
      child: ModernScaffold(
        title: nl('title', lang),
        back: widget.appBackButton ?? true,
        actions: [
          PageLanguageButton(
            section: 'namaz',
            onChanged: () => setState(() {}),
          ),
        ],
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: ModernSearchField(
                controller: search,
                hint: nl('search', lang),
                onChanged: (v) => controller.query.value = v,
              ),
            ),
            Expanded(
              child: Obx(() {
                if (controller.loading.value) return const ModernLoader();
                if (controller.error.value != null) {
                  return ModernErrorState(
                    message: nl('error', lang),
                    onRetry: controller.load,
                  );
                }
                final items = controller.filtered(lang);
                if (items.isEmpty) {
                  return ModernEmptyState(
                    icon: Icons.search_off_rounded,
                    title: nl('empty', lang),
                  );
                }
                return ModernAnimatedList(
                  padding: ModernStyle.page(context, top: 0),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return ModernListItem(
                      index: item.order,
                      title: item.title(lang),
                      subtitle: item.description(lang),
                      margin: const EdgeInsets.only(bottom: 10),
                      onTap: () => Get.to(
                        () => widget.modern
                            ? ModernNamazDetailScreen(
                                item: item,
                                controller: controller,
                              )
                            : NamazDetailScreen(
                                item: item,
                                controller: controller,
                              ),
                      ),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
