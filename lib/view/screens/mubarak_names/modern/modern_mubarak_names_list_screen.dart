// ignore_for_file: deprecated_member_use

import 'package:nazar_e_alam/view/base/modern/page_language.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:nazar_e_alam/controller/mubarak_names_controller.dart';
import 'package:nazar_e_alam/data/repository/mubarak_names_repository.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';
import 'modern_mubarak_name_details_screen.dart';

class ModernMubarakNamesListScreen extends StatefulWidget {
  final MubarakNamesCategory category;

  const ModernMubarakNamesListScreen({super.key, required this.category});

  @override
  State<ModernMubarakNamesListScreen> createState() =>
      _ModernMubarakNamesListScreenState();
}

class _ModernMubarakNamesListScreenState
    extends State<ModernMubarakNamesListScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      Get.find<MubarakNamesController>().loadCategory(widget.category);
    });
  }

  String get title {
    switch (widget.category) {
      case MubarakNamesCategory.allah:
        return '99 Names of Allah ﷻ';
      case MubarakNamesCategory.muhammad:
        return '99 Names of Muhammad ﷺ';
      case MubarakNamesCategory.ghaus:
        return '11 Names of Ghaus-e-Azam';
    }
  }

  @override
  Widget build(BuildContext context) {
    final language = PageLanguage.of('mubarak');

    return ModernScaffold(
      title: title,
      body: GetBuilder<MubarakNamesController>(
        builder: (controller) {
          if (controller.currentCategory != widget.category ||
              controller.isLoading) {
            return const ModernLoader();
          }

          if (controller.errorMessage != null) {
            return ModernErrorState(
              message: controller.errorMessage!,
              onRetry: () => controller.loadCategory(widget.category),
            );
          }

          if (controller.names.isEmpty) {
            return ModernEmptyState(
              icon: Icons.menu_book_outlined,
              title: 'no_data_found'.tr,
              subtitle: title,
            );
          }

          return ModernAnimatedList(
            itemCount: controller.names.length,
            padding: ModernStyle.page(context),
            itemBuilder: (context, index) {
              final name = controller.names[index];
              return ModernListItem(
                key: ValueKey('${widget.category.name}_${name.id}'),
                index: index + 1,
                title: name.name(language),
                arabic: name.arabicName,
                margin: const EdgeInsets.only(bottom: 10),
                onTap: () =>
                    Get.to(() => ModernMubarakNameDetailsScreen(name: name)),
              );
            },
          );
        },
      ),
    );
  }
}
