// ignore_for_file: deprecated_member_use

import 'package:nazar_e_alam/view/base/modern/page_language.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../model/memorable_days_model.dart';
import '../widget/memorable_days_common.dart';
import '../widget/memorable_days_views.dart';
import 'modern_memorable_days_details_screen.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';

class ModernMemorableDaysScreen extends StatefulWidget {
  final bool appBackButton;
  const ModernMemorableDaysScreen({super.key, required this.appBackButton});
  @override
  State<ModernMemorableDaysScreen> createState() => _ModernMemorableDaysScreenState();
}

class _ModernMemorableDaysScreenState extends State<ModernMemorableDaysScreen> {
  @override
  Widget build(BuildContext context) => ModernScaffold(
    title: memorableLabel('title'),
    back: widget.appBackButton,
      actions: [
        PageLanguageButton(
          section: 'memorable',
          onChanged: () => setState(() {}),
        ),
      ],
    body: MemorableMonthLoader(
      key: ValueKey(memorableLanguage()),
      builder: (context, months) => MemorableMonthList(
        months: months,
        modern: true,
        onOpen: (MemorableMonth month) =>
            Get.to(() => ModernMemorableDaysDetailsScreen(month: month)),
      ),
    ),
  );
}
