import 'package:nazar_e_alam/helper/route_helper.dart';
import 'package:nazar_e_alam/util/images.dart';

/// One tappable feature (Quran, Dua, Zakat...).
class FeatureItem {
  final String titleKey;
  final String icon;
  final String route;
  const FeatureItem({
    required this.titleKey,
    required this.icon,
    required this.route,
  });
}

/// Edit THIS list to add/remove features everywhere (home, category page).
/// Flat list — no sections, no Worship/Tools/More partitions.
class FeatureItems {
  static List<FeatureItem> all() => [
    FeatureItem(
      titleKey: 'audio_quran',
      icon: Images.Iocn_Audio,
      route: RouteHelper.recters,
    ),
    FeatureItem(
      titleKey: 'dhikr',
      icon: Images.Icon_Dikir,
      route: RouteHelper.dhikr,
    ),
    FeatureItem(titleKey: 'dua', icon: Images.Icon_Dua, route: RouteHelper.dua),
    FeatureItem(
      titleKey: 'hadith',
      icon: Images.Icon_Hadith,
      route: RouteHelper.hadithBookName,
    ),
    FeatureItem(
      titleKey: 'mubarak_names',
      icon: Images.Icon_Allah_99_name,
      route: RouteHelper.mubraak,
    ),
    FeatureItem(
      titleKey: 'kalima_sharif',
      icon: Images.Kalima_sharif,
      route: RouteHelper.kalima,
    ),
    FeatureItem(
      titleKey: 'shijra_mubarak',
      icon: Images.Shijra_sharif,
      route: RouteHelper.shijra,
    ),
    FeatureItem(
      titleKey: 'memorable_days',
      icon: Images.Memorable_days,
      route: RouteHelper.memorabledays,
    ),
    FeatureItem(
      titleKey: 'fateha',
      icon: Images.Fateha,
      route: RouteHelper.fateha,
    ),
    FeatureItem(
      titleKey: 'namaz',
      icon: Images.Icon_Namaz,
      route: RouteHelper.namaz,
    ),
    FeatureItem(
      titleKey: 'dua_book',
      icon: Images.Icon_DuaBook,
      route: RouteHelper.duaBook,
    ),
    FeatureItem(
      titleKey: 'alphabet_key',
      icon: Images.Icon_Alif,
      route: RouteHelper.alphabetScreens,
    ),
    FeatureItem(
      titleKey: 'wallpapers_key',
      icon: Images.wallpaper,
      route: RouteHelper.wallpaperScreens,
    ),
    FeatureItem(
      titleKey: 'wazaif',
      icon: Images.Icon_Dikir,
      route: RouteHelper.wazaif,
    ),
  ];
}
