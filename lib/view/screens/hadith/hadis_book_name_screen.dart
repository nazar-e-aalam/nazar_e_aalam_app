// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'modern/modern_hadith_books_screen.dart';

/// Both layouts share one design; it adapts to the active theme.
class HadisBookNameScreen extends StatelessWidget {
  final bool appBackButton;

  const HadisBookNameScreen({super.key, required this.appBackButton});

  @override
  Widget build(BuildContext context) => ModernHadithBooksScreen(appBackButton: appBackButton);
}
