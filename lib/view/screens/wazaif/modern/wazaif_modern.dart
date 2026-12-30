// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:nazar_e_alam/view/base/modern/page_language.dart';
import '../../../../data/model/wazaif_data.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';
import '../wazaif_detail.dart';

class WazaifModernScreen extends StatefulWidget {
  const WazaifModernScreen({super.key});

  @override
  State<WazaifModernScreen> createState() => _WazaifModernScreenState();
}

class _WazaifModernScreenState extends State<WazaifModernScreen> {
  late final Future<List<Wazifa>> future = WazaifData.load();

  @override
  Widget build(BuildContext context) {
    return ModernScaffold(
      title: 'Wazaif',
      actions: [
        PageLanguageButton(
          section: 'wazaif',
          onChanged: () => setState(() {}),
        ),
      ],
      body: FutureBuilder<List<Wazifa>>(
        future: future,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return ModernEmptyState(
              icon: Icons.error_outline,
              title: 'Could not load Wazaif: ${snapshot.error}',
            );
          }
          if (!snapshot.hasData) return const ModernLoader();
          final items = snapshot.data!;
          if (items.isEmpty) {
            return const ModernEmptyState(
              icon: Icons.auto_stories_outlined,
              title: 'No Wazaif available',
            );
          }
          return ModernAnimatedList(
            padding: ModernStyle.page(context),
            itemCount: items.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return ModernHero(
                  icon: Icons.auto_stories_rounded,
                  title: 'Daily Wazaif',
                  subtitle: '${items.length} recitation collections',
                );
              }
              final item = items[index - 1];
              return Directionality(
                textDirection: WazaifData.rtl
                    ? TextDirection.rtl
                    : TextDirection.ltr,
                child: ModernListItem(
                  index: index,
                  title: item.name,
                  subtitle: item.summary,
                  margin: const EdgeInsets.only(bottom: 10),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          WazaifDetailScreen(wazifa: item, modern: true),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
