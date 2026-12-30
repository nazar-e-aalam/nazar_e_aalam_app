// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nazar_e_alam/data/model/response/local_dua_model.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';
import 'package:nazar_e_alam/view/base/modern/modern_local_entry.dart';

class LocalDuasViewScreen extends StatelessWidget {
  final bool appBackButton;
  final LocalDuaModel dua;
  const LocalDuasViewScreen({
    super.key,
    required this.appBackButton,
    required this.dua,
  });

  @override
  Widget build(BuildContext context) {
    final style = userArabicStyle(context);
    return ModernScaffold(
      title: dua.englishName,
      back: appBackButton,
      body: Builder(
        builder: (context) => ListView(
          padding: ModernStyle.page(context),
          children: [
            const Reveal(child: ModernBismillah()),
            Reveal(
              index: 1,
              child: ModernTextBlock(
                label: 'arabic'.tr,
                text: dua.arabicDescription.isEmpty
                    ? '--'
                    : dua.arabicDescription,
                arabic: true,
                copy: dua.arabicDescription.isNotEmpty,
                fontSize: style.fontSize,
                fontFamily: style.fontFamily,
              ),
            ),
            Reveal(
              index: 2,
              child: ModernTextBlock(
                label: 'english'.tr,
                text: dua.englishDescription.isEmpty
                    ? '--'
                    : dua.englishDescription,
                copy: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
