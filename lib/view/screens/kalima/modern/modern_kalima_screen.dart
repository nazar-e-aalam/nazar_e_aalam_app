// ignore_for_file: deprecated_member_use

import 'package:nazar_e_alam/view/base/modern/page_language.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';
import '../widget/kalima_content.dart';
import 'modern_kalima_details_screen.dart';

class ModernKalimaScreen extends StatefulWidget {
  final bool? appBackButton;

  const ModernKalimaScreen({super.key, this.appBackButton});

  @override
  State<ModernKalimaScreen> createState() => _ModernKalimaScreenState();
}

class _ModernKalimaScreenState extends State<ModernKalimaScreen> {
  @override
  Widget build(BuildContext context) => ModernScaffold(
    title: 'Kalima Sharif',
      actions: [
        PageLanguageButton(
          section: 'kalima',
          codes: const ['en', 'hi', 'ur', 'ar', 'sw'],
          onChanged: () => setState(() {}),
        ),
      ],
    back: widget.appBackButton == true,
    body: KalimaListContent(
      key: ValueKey(kalimaLanguage()),
      modern: true,
      onSelected: (kalima) =>
          Get.to(() => ModernKalimaDetailsScreen(kalima: kalima)),
    ),
  );
}
