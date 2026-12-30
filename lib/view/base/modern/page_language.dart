import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nazar_e_alam/theme/app_design.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';
import 'package:nazar_e_alam/view/base/modern/modern_sheet.dart';

/// The reading language of one section (Dua, Namaz, Wazaif and so on). Each
/// section remembers its own choice and follows the app until one is made.
class PageLanguage {
  PageLanguage._();

  static const names = {
    'en': 'English',
    'hi': 'हिन्दी',
    'gu': 'ગુજરાતી',
    'ur': 'اردو',
    'ar': 'العربية',
    'sw': 'Kiswahili',
  };

  static String get app => switch (Get.locale?.languageCode) {
    'hi' || 'hin' => 'hi',
    'gu' || 'guj' => 'gu',
    'ur' => 'ur',
    'ar' || 'ara' => 'ar',
    'sw' => 'sw',
    _ => 'en',
  };

  static String of(String section) {
    final saved = Get.isRegistered<SharedPreferences>()
        ? Get.find<SharedPreferences>().getString('page_lang.$section')
        : null;
    return names.containsKey(saved) ? saved! : app;
  }

  static Future<void> save(String section, String code) async =>
      Get.find<SharedPreferences>().setString('page_lang.$section', code);
}

/// App bar button showing the section's language; tap to change it.
class PageLanguageButton extends StatelessWidget {
  final String section;
  final VoidCallback onChanged;

  /// Only languages the section has content for.
  final List<String>? codes;

  const PageLanguageButton({
    super.key,
    required this.section,
    required this.onChanged,
    this.codes,
  });

  Future<void> _choose(BuildContext context) async {
    final current = PageLanguage.of(section);
    String? picked;
    await showModernSheet(
      context,
      title: modernText(const [
        'Reading language',
        'पढ़ने की भाषा',
        'વાંચનની ભાષા',
        'پڑھنے کی زبان',
        'لغة القراءة',
        'Lugha ya kusoma',
      ]),
      builder: (sheet) {
          final p = AppPalette.of(sheet);
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final code in codes ?? PageLanguage.names.keys)
                ListTile(
                  title: Text(
                    PageLanguage.names[code]!,
                    style: AppType.title(p).copyWith(fontSize: 15),
                  ),
                  trailing: code == current
                      ? Icon(Icons.check_circle_rounded, color: p.accent)
                      : null,
                  onTap: () {
                    picked = code;
                    Navigator.pop(sheet);
                  },
                ),
            ],
          );
      },
    );
    if (picked == null) return;
    await PageLanguage.save(section, picked!);
    onChanged();
  }

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: modernText(const [
      'Language',
      'भाषा',
      'ભાષા',
      'زبان',
      'اللغة',
      'Lugha',
    ]),
    onPressed: () => _choose(context),
    icon: const Icon(Icons.translate_rounded, color: Colors.white),
  );
}
