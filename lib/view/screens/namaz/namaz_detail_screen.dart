// ignore_for_file: deprecated_member_use

import 'package:nazar_e_alam/view/base/modern/page_language.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../controller/namaz_controller.dart';
import '../../../data/model/response/namaz_model.dart';
import '../../../theme/app_design.dart';
import '../../base/modern/modern_components.dart';
import 'widget/namaz_labels.dart';
import 'widget/namaz_section_renderer.dart';

class NamazDetailScreen extends StatelessWidget {
  final NamazItem item;
  final NamazController controller;
  final bool modern;
  const NamazDetailScreen({
    super.key,
    required this.item,
    required this.controller,
    this.modern = false,
  });
  void _settings(BuildContext context, String lang) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (_) => Directionality(
        textDirection: ['ar', 'ur'].contains(lang)
            ? TextDirection.rtl
            : TextDirection.ltr,
        child: SafeArea(
          child: Obx(
            () => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(nl('size', lang)),
                Slider(
                  min: 20,
                  max: 52,
                  value: controller.arabicSize.value,
                  onChanged: (v) => controller.arabicSize.value = v,
                ),
                SwitchListTile(
                  title: Text(nl('translation', lang)),
                  value: controller.showTranslation.value,
                  onChanged: (v) => controller.showTranslation.value = v,
                ),
                SwitchListTile(
                  title: Text(nl('transliteration', lang)),
                  value: controller.showTransliteration.value,
                  onChanged: (v) => controller.showTransliteration.value = v,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = namazLanguage(PageLanguage.of('namaz'));
    return Directionality(
      textDirection: ['ar', 'ur'].contains(lang)
          ? TextDirection.rtl
          : TextDirection.ltr,
      child: ModernScaffold(
        title: item.title(lang),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune_rounded),
            onPressed: () => _settings(context, lang),
          ),
        ],
        body: Builder(
          builder: (context) {
            final p = AppPalette.of(context);
            return ListView.builder(
              padding: ModernStyle.page(context),
              itemCount: item.sections.length + 2,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ModernHero(
                        icon: Icons.mosque_rounded,
                        title: item.title(lang),
                        subtitle: item.description(lang),
                      ),
                      if (item.needsReview)
                        ModernCard(
 framed: true,
                          child: Row(
                            children: [
                              Icon(Icons.info_outline_rounded, color: p.danger),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  nl('review', lang),
                                  style: TextStyle(color: p.danger),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  );
                }
                if (index == item.sections.length + 1) {
                  return item.references.isEmpty
                      ? const SizedBox.shrink()
                      : ModernCard(
 framed: true,
                          padding: EdgeInsets.zero,
                          child: ExpansionTile(
                            shape: const Border(),
                            collapsedShape: const Border(),
                            title: Text(nl('references', lang)),
                            children: [
                              for (final r in item.references)
                                ListTile(
                                  title: Text(
                                    (r['book'] ?? r['original_citation'])
                                        .toString(),
                                  ),
                                  subtitle: Text(
                                    [
                                      r['original_citation'],
                                      r['page'],
                                      r['verification_status'],
                                      r['notes'],
                                    ].where((v) => v != null).join(' • '),
                                  ),
                                ),
                            ],
                          ),
                        );
                }
                return Reveal(
                  index: index,
                  enabled: index < 6,
                  child: NamazSectionRenderer(
                    section: item.sections[index - 1],
                    item: item,
                    lang: lang,
                    modern: modern,
                    controller: controller,
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
