// ignore_for_file: deprecated_member_use

import 'package:nazar_e_alam/view/base/modern/page_language.dart';
import 'package:flutter/material.dart';

import '../model/kalima_model.dart';
import 'package:nazar_e_alam/theme/app_design.dart';
import 'package:nazar_e_alam/view/base/modern/modern_local_entry.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';
import '../service/kalima_local_service.dart';

String kalimaLanguage() {
  final code = PageLanguage.of('kalima');
  return const {'en', 'ar', 'hi', 'sw', 'ur'}.contains(code) ? code : 'en';
}

class KalimaListContent extends StatelessWidget {
  final bool modern;
  final void Function(KalimaModel kalima) onSelected;

  const KalimaListContent({
    super.key,
    required this.onSelected,
    this.modern = false,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<KalimaModel>>(
      future: KalimaLocalService.getKalimas(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Text('Unable to load Kalima: ${snapshot.error}'),
          );
        }

        if (!snapshot.hasData) return const ModernLoader();

        final kalimas = snapshot.data!;
        final language = kalimaLanguage();

        return ListView.builder(
          padding: ModernStyle.page(context),
          itemCount: kalimas.length,
          itemBuilder: (context, index) {
            final kalima = kalimas[index];
            return Reveal(
              index: index,
              child: ModernListItem(
                index: kalima.position,
                title: kalima.localizedTitle(language),
                margin: const EdgeInsets.only(bottom: 12),
                onTap: () => onSelected(kalima),
              ),
            );
          },
        );
      },
    );
  }
}

class KalimaDetailsContent extends StatelessWidget {
  final KalimaModel kalima;
  final bool modern;

  const KalimaDetailsContent({
    super.key,
    required this.kalima,
    this.modern = false,
  });

  @override
  Widget build(BuildContext context) {
    final language = kalimaLanguage();

    return SingleChildScrollView(
      padding: ModernStyle.page(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            kalima.localizedTitle(language),
            textAlign: TextAlign.center,
            style: AppType.title(AppPalette.of(context)),
          ),
          const SizedBox(height: 16),
          const ModernBismillah(),
          ModernTextBlock(
            text: kalima.arabicText,
            arabic: true,
            fontSize: 29,
            copy: true,
          ),
          ModernTextBlock(
            label: _meaningLabel(language),
            text: kalima.localizedTranslation(language),
            rtl: const {'ar', 'ur'}.contains(language),
            fontSize: 17,
            copy: true,
          ),
        ],
      ),
    );
  }
  String _meaningLabel(String language) {
    switch (language) {
      case 'ar':
        return 'المعنى';
      case 'hi':
        return 'अर्थ';
      case 'sw':
        return 'Maana';
      case 'ur':
        return 'ترجمہ';
      default:
        return 'Meaning';
    }
  }
}
