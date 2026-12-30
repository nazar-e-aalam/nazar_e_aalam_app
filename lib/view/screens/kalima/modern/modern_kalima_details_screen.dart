// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';
import '../model/kalima_model.dart';
import '../widget/kalima_content.dart';

class ModernKalimaDetailsScreen extends StatelessWidget {
  final KalimaModel kalima;

  const ModernKalimaDetailsScreen({super.key, required this.kalima});

  @override
  Widget build(BuildContext context) => ModernScaffold(
    title: kalima.localizedTitle(kalimaLanguage()),
    body: KalimaDetailsContent(kalima: kalima, modern: true),
  );
}
