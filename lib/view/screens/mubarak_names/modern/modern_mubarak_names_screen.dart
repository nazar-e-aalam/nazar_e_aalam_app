// ignore_for_file: deprecated_member_use

import 'package:nazar_e_alam/view/base/modern/page_language.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nazar_e_alam/data/repository/mubarak_names_repository.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';
import '../mubarak_names_list_wrapper.dart';
import '../mubarak_extra_categories.dart';

class ModernMubarakNamesScreen extends StatefulWidget {
  final bool appBackButton;
  const ModernMubarakNamesScreen({super.key, required this.appBackButton});

  @override
  State<ModernMubarakNamesScreen> createState() => _ModernMubarakNamesScreenState();
}

class _ModernMubarakNamesScreenState extends State<ModernMubarakNamesScreen> {
  @override
  Widget build(BuildContext context) {
    const existing = [
      (MubarakNamesCategory.allah, '99 Names of Allah ﷻ'),
      (MubarakNamesCategory.muhammad, '99 Names of Muhammad ﷺ'),
      (MubarakNamesCategory.ghaus, '11 Names of Ghaus-e-Azam'),
    ];
    return ModernScaffold(
      title: 'Mubarak Names',
      back: widget.appBackButton,
      actions: [
        PageLanguageButton(
          section: 'mubarak',
          onChanged: () => setState(() {}),
        ),
      ],
      body: Builder(
        builder: (context) => ListView(
          padding: ModernStyle.page(context),
          children: [
            for (var i = 0; i < existing.length; i++)
              Reveal(
                index: i,
                child: ModernListItem(
                  index: i + 1,
                  title: existing[i].$2,
                  margin: const EdgeInsets.only(bottom: 12),
                  onTap: () => Get.to(
                    () => MubarakNamesListWrapper(category: existing[i].$1),
                  ),
                ),
              ),
            MubarakExtraCategories(
              key: ValueKey(PageLanguage.of('mubarak')),
              modern: true,
            ),
          ],
        ),
      ),
    );
  }
}
