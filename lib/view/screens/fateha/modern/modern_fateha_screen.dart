// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../fateha_screen.dart';

class ModernFatehaScreen extends StatelessWidget {
  final bool appBackButton;
  const ModernFatehaScreen({super.key, this.appBackButton = true});
  @override
  Widget build(BuildContext context) => FatehaScreen(
    appBackButton: appBackButton, layout: FatehaLayout.modern,
  );
}
