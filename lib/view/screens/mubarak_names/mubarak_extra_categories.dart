// ignore_for_file: deprecated_member_use

import 'package:nazar_e_alam/view/base/modern/page_language.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nazar_e_alam/data/model/mubarak_category_model.dart';
import 'package:nazar_e_alam/data/repository/mubarak_categories_repository.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';
import 'mubarak_category_details_wrapper.dart';

/// Appends the 12 XML-derived categories after the three existing name collections.
/// The repository caches the parsed JSON across Classic/Modern switches.
class MubarakExtraCategories extends StatefulWidget {
  final bool modern;
  const MubarakExtraCategories({super.key, required this.modern});

  @override
  State<MubarakExtraCategories> createState() => _MubarakExtraCategoriesState();
}

class _MubarakExtraCategoriesState extends State<MubarakExtraCategories> {
  late Future<List<MubarakCategory>> _future;

  @override
  void initState() {
    super.initState();
    _future = MubarakCategoriesRepository().load();
  }

  void _retry() {
    MubarakCategoriesRepository.clearCache();

    final nextFuture = MubarakCategoriesRepository().load();

    setState(() {
      _future = nextFuture;
    });
  }

  @override
  Widget build(BuildContext context) {
    final language = PageLanguage.of('mubarak');
    return FutureBuilder<List<MubarakCategory>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const ModernLoader();
        }
        if (snapshot.hasError) {
          return ModernErrorState(
            message:
                'Unable to load Mubarak Naam categories: ${snapshot.error}',
            onRetry: _retry,
          );
        }
        final categories = snapshot.data!;
        return Column(
          children: [
            for (var i = 0; i < categories.length; i++)
              Reveal(
                index: i + 3,
                enabled: i < 6,
                child: ModernListItem(
                  index: i + 4,
                  title: categories[i].localizedTitle(language),
                  subtitle:
                      categories[i].localizedHeading(language) ==
                          categories[i].localizedTitle(language)
                      ? null
                      : categories[i].localizedHeading(language),
                  margin: const EdgeInsets.only(bottom: 12),
                  onTap: () => Get.to(
                    () => MubarakCategoryDetailsWrapper(
                      category: categories[i],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
