// ignore_for_file: deprecated_member_use

import 'package:nazar_e_alam/view/base/modern/page_language.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nazar_e_alam/controller/quran_settings_controller.dart';
import 'package:nazar_e_alam/data/model/mubarak_name_model.dart';
import 'package:nazar_e_alam/theme/app_design.dart';
import 'package:nazar_e_alam/view/base/modern/modern_local_entry.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';

class ModernMubarakNameDetailsScreen extends StatelessWidget {
  final MubarakName name;

  const ModernMubarakNameDetailsScreen({super.key, required this.name});

  @override
  Widget build(BuildContext context) {
    final language = PageLanguage.of('mubarak');
    final settings = Get.find<SettingsController>();

    return ModernScaffold(
      title: name.name(language),
      body: Builder(
        builder: (context) {
          final p = AppPalette.of(context);
          final arabic = settings.selectedArabicFont;
          return ListView(
            padding: ModernStyle.page(context),
            children: [
              Reveal(
                child: ModernCard(
 framed: true,
                  highlighted: true,
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    children: [
                      ModernIconBadge(label: '${name.id}', filled: true),
                      const SizedBox(height: 18),
                      const ModernBismillah(),
                      Text(
                        name.arabicName,
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.rtl,
                        style: arabic.copyWith(
                          fontSize: settings.arabicFontSize.value + 12,
                          height: 1.9,
                          color: p.accent,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        name.name(language),
                        textAlign: TextAlign.center,
                        style: AppType.display(p).copyWith(fontSize: 23),
                      ),
                      if (name.name(language) != name.name('en')) ...[
                        const SizedBox(height: 8),
                        Text(name.name('en'), style: AppType.muted(p)),
                      ],
                      if (name.honorific?.isNotEmpty ?? false) ...[
                        const SizedBox(height: 14),
                        Text(
                          name.honorific!,
                          textDirection: TextDirection.rtl,
                          textAlign: TextAlign.center,
                          style: arabic.copyWith(
                            fontSize: settings.arabicFontSize.value,
                            color: p.ink,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              Reveal(
                index: 2,
                child: ModernTextBlock(
                  label: 'meaning'.tr,
                  text: name.meaning(language),
                  rtl: language == 'ar' || language == 'ur',
                  copy: true,
                ),
              ),
              Reveal(
                index: 4,
                child: ModernTextBlock(
                  label: 'benefits'.tr,
                  text: name.nameBenefits(language),
                  rtl: language == 'ar' || language == 'ur',
                  copy: true,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
