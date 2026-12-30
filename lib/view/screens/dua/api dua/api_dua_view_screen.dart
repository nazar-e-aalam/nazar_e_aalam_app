// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nazar_e_alam/controller/dua_controller.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';
import 'package:nazar_e_alam/view/base/modern/modern_local_entry.dart';

class DuasViewScreen extends StatelessWidget {
  final bool appBackButton;
  const DuasViewScreen({super.key, required this.appBackButton});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DuaController>(
      builder: (controller) {
        final data = controller.duaDetailApiData?.data;
        final loading = controller.isDuaDetailsLoading.value;
        final ready = !loading && data != null;
        return ModernScaffold(
          title: ready ? '${data.enShortName ?? '--'}' : '--',
          back: appBackButton,
          body: ready
              ? Builder(
                  builder: (context) {
                    final style = userArabicStyle(context);
                    return ListView(
                      padding: ModernStyle.page(context),
                      children: [
                        const Reveal(child: ModernBismillah()),
                        Reveal(
                          index: 1,
                          child: ModernTextBlock(
                            text: '${data.arFullName ?? '--'}',
                            arabic: true,
                            copy: true,
                            fontSize: style.fontSize,
                            fontFamily: style.fontFamily,
                          ),
                        ),
                        Reveal(
                          index: 2,
                          child: ModernTextBlock(
                            text: '${data.enFullName ?? '--'}',
                            copy: true,
                          ),
                        ),
                      ],
                    );
                  },
                )
              : loading
              ? const ModernLoader()
              : ModernEmptyState(
                  icon: Icons.menu_book_outlined,
                  title: 'collection_empty'.tr,
                ),
        );
      },
    );
  }
}
