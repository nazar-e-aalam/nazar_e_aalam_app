import 'package:get/get.dart';
import 'package:nazar_e_alam/theme/app_motion.dart';
import 'package:nazar_e_alam/view/base/bottom_navbar.dart';
import 'package:nazar_e_alam/view/screens/alphabet/alphabet_wrapper.dart';
import 'package:nazar_e_alam/view/screens/audio/audio_list_wrapper.dart';
import 'package:nazar_e_alam/view/screens/audio/reciters_wrapper.dart';
import 'package:nazar_e_alam/view/screens/compass/compass_wrapper.dart';
import 'package:nazar_e_alam/view/screens/dhikr/api%20dhikr/dhikr_count_screen.dart';
import 'package:nazar_e_alam/view/screens/dhikr/dhikr_screen_wrapper.dart';
import 'package:nazar_e_alam/view/screens/dhikr/local%20stroge%20dhikr/local_dhikr_add_screen.dart';
import 'package:nazar_e_alam/view/screens/dua/api%20dua/api_dua_view_screen.dart';
import 'package:nazar_e_alam/view/screens/dua/dua_screen_wrapper.dart';
import 'package:nazar_e_alam/view/screens/dua/local%20stroge%20dua/local_dhikr_add_screen.dart';
import 'package:nazar_e_alam/view/screens/hadith/hadith_books_wrapper.dart';
import 'package:nazar_e_alam/view/screens/hadith/hadith_chapters_wrapper.dart';
import 'package:nazar_e_alam/view/screens/hadith/hadith_details_wrapper.dart';
import 'package:nazar_e_alam/view/screens/hadith/hadith_screen_wrapper.dart';
import 'package:nazar_e_alam/view/screens/home/home_screen.dart';
import 'package:nazar_e_alam/view/screens/mubarak_names/mubarak_names_wrapper.dart';
import 'package:nazar_e_alam/view/screens/nearby_mosque/nearby_mosque_wrapper.dart';
import 'package:nazar_e_alam/view/screens/prayer_adjustment/prayer_adjustment_wrapper.dart';
import 'package:nazar_e_alam/view/screens/quran/sura_detile_wrapper.dart';
import 'package:nazar_e_alam/view/screens/quran/sura_list_wrapper.dart';
import 'package:nazar_e_alam/view/screens/settings/settings_wrapper.dart';
import 'package:nazar_e_alam/view/screens/splash/splash_screen.dart';
import 'package:nazar_e_alam/view/screens/wallpapers/wallpaper_wrapper.dart';
import 'package:nazar_e_alam/view/screens/zakat/zakat_calculator_wrapper.dart';
import 'package:nazar_e_alam/view/screens/zakat/zakat_detaile_wrapper.dart';
import 'package:nazar_e_alam/view/screens/kalima/kalima_wrapper.dart';
import 'package:nazar_e_alam/view/screens/shijra/shijra_wrapper.dart';
import 'package:nazar_e_alam/view/screens/memorable_days/memorable_days_wrapper.dart';
import 'package:nazar_e_alam/view/screens/fateha/fateha_wrapper.dart';
import 'package:nazar_e_alam/view/screens/wazaif/wazaif_wrapper.dart';
import 'package:nazar_e_alam/view/screens/namaz/namaz_wrapper.dart';
import 'package:nazar_e_alam/view/screens/dua_book/dua_book_wrapper.dart';

class RouteHelper {
  static String initial = "/";
  static String home = "/home";
  static String bottomNavbar = "/bottomNavbar";
  static String dhikr = "/dhikr";
  static String dhikrCount = "/dhikrCount";
  static String addDhikr = "/addDhikr";
  static String compass = "/Compass";
  static String nearByMosque = "/nearByMosque";
  static String dua = "/dua";
  static String duaView = "/duaView";
  static String hadithChapters = "/hadithChapters";
  static String allHadith = "/allHadith";
  static String hadithDetails = "/hadithDetails";
  static String hadithBookName = "/hadithBookName";
  static String mubraak = "/mubarak_names";
  static String zakatCalculator = "/zakatCalculator";
  static String zakatDetaile = "/zakatDetaile";
  static String suraList = "/suraList";
  static String suraDetaile = "/suraDetaile";
  static String duaAdd = "/duaAdd";
  static String settings = "/settings";
  static String recters = "/recters";
  static String audioList = "/audioList";
  static String wallpaperScreens = "/wallpaperScreens";
  static String alphabetScreens = "/alphabetScreens";
  static String prayerAdjustment = "/prayerAdjustment";
  static String kalima = "/kalima";
  static String shijra = "/shijra";
  static String memorabledays = "/memorabledays";
  static String fateha = "/fateha";
  static String wazaif = "/wazaif";
  static String namaz = "/namaz";
  static String duaBook = "/duaBook";

  static String getInitialRoute() => initial;
  static String getHomeRoute() => home;
  static String getBottomNavbarRoute() => bottomNavbar;
  static String getDhikrRoute() => dhikr;
  static String getDhikrCountRoute() => dhikrCount;
  static String getAddDhikrRoute() => addDhikr;
  static String getCompassRoute() => compass;
  static String getNearByMosqueRoute() => compass;
  static String getDuaRoute() => dua;
  static String getDuaViewRoute() => duaView;
  static String getHadithChaptersRoute() => hadithChapters;
  static String getAllHadithRoute() => allHadith;
  static String getHadithDetailsRoute() => hadithDetails;
  static String getHadithBookNameRoute() => hadithBookName;
  static String getZakatCalculatorPageRoute() => zakatCalculator;
  static String getZakatDetailePageRoute() => zakatDetaile;
  static String getSuraListPageRoute() => suraList;
  static String getSuraDetailePageRoute() => suraDetaile;
  static String getDuaAddPageRoute() => duaAdd;
  static String getSettingsPageRoute() => settings;
  static String getRectersPageRoute() => recters;
  static String getAudioListPageRoute() => audioList;
  static String getWallpaperPageRoute() => wallpaperScreens;
  static String getAlphabetPageRoute() => alphabetScreens;
  static String getPrayerAdjustmentPageRoute() => prayerAdjustment;

  static List<GetPage> routes = [
    GetPage(
      name: initial,
      page: () => const SplashScreen(),
      customTransition: AppRouteTransition(),
    ),
    GetPage(
      name: home,
      page: () => const HomeScreen(),
      customTransition: AppRouteTransition(),
    ),
    GetPage(
      name: bottomNavbar,
      page: () => const BottomNavbarScreen(),
      customTransition: AppRouteTransition(),
    ),
    GetPage(
      name: dhikr,
      page: () => const DhikrScreenWrapper(appBackButton: true),
      customTransition: AppRouteTransition(),
    ),
    GetPage(
      name: mubraak,
      page: () => const MubarakNamesWrapper(appBackButton: true),
      customTransition: AppRouteTransition(),
    ),
    GetPage(
      name: memorabledays,
      page: () => const MemorableDaysWrapper(appBackButton: true),
      customTransition: AppRouteTransition(),
    ),
    GetPage(
      name: dhikrCount,
      page: () => const DhikrCountScreen(appBackButton: true),
      customTransition: AppRouteTransition(),
    ),
    GetPage(
      name: addDhikr,
      page: () => LocalDhikrAddScreen(appBackButton: true),
      customTransition: AppRouteTransition(),
    ),
    GetPage(
      name: compass,
      page: () => const CompassWrapper(appBackButton: true),
      customTransition: AppRouteTransition(),
    ),
    GetPage(
      name: nearByMosque,
      page: () => const NearbyMosqueWrapper(appBackButton: true),
      customTransition: AppRouteTransition(),
    ),
    GetPage(
      name: dua,
      page: () => const DuaScreenWrapper(appBackButton: true),
      customTransition: AppRouteTransition(),
    ),
    GetPage(
      name: duaView,
      page: () => const DuasViewScreen(appBackButton: true),
      customTransition: AppRouteTransition(),
    ),
    GetPage(
      name: kalima,
      page: () => const KalimaWrapper(appBackButton: true),
      customTransition: AppRouteTransition(),
    ),
    GetPage(
      name: shijra,
      page: () => const ShijraWrapper(appBackButton: true),
      customTransition: AppRouteTransition(),
    ),
    GetPage(
      name: wazaif,
      page: () => const WazaifWrapper(appBackButton: true),
      customTransition: AppRouteTransition(),
    ),
    GetPage(
      name: hadithChapters,
      page: () => const HadithChaptersWrapper(appBackButton: true),
      customTransition: AppRouteTransition(),
    ),
    GetPage(
      name: allHadith,
      page: () => const HadithScreenWrapper(appBackButton: true),
      customTransition: AppRouteTransition(),
    ),
    GetPage(
      name: hadithDetails,
      page: () => const HadithDetailsWrapper(appBackButton: true),
      customTransition: AppRouteTransition(),
    ),
    GetPage(
      name: hadithBookName,
      page: () => const HadithBooksWrapper(appBackButton: true),
      customTransition: AppRouteTransition(),
    ),
    GetPage(
      name: fateha,
      page: () => const FatehaWrapper(appBackButton: true),
      customTransition: AppRouteTransition(),
    ),
    GetPage(
      name: duaBook,
      page: () => const DuaBookWrapper(appBackButton: true),
      customTransition: AppRouteTransition(),
    ),
    GetPage(
      name: namaz,
      page: () => const NamazWrapper(appBackButton: true),
      customTransition: AppRouteTransition(),
    ),
    GetPage(
      name: zakatCalculator,
      page: () => const ZakatCalculatorWrapper(appBackButton: true),
      customTransition: AppRouteTransition(),
    ),
    GetPage(
      name: zakatDetaile,
      page: () => const ZakatDetaileWrapper(appBackButton: true),
      customTransition: AppRouteTransition(),
    ),
    GetPage(
      name: suraList,
      page: () => const SuraListWrapper(appBackButton: true),
      customTransition: AppRouteTransition(),
    ),
    GetPage(
      name: suraDetaile,
      page: () => const SuraDetileWrapper(appBackButton: true),
      customTransition: AppRouteTransition(),
    ),
    GetPage(
      name: duaAdd,
      page: () => LocalDuaAddScreen(appBackButton: true),
      customTransition: AppRouteTransition(),
    ),
    GetPage(
      name: settings,
      page: () => const SettingsWrapper(appBackButton: true),
      customTransition: AppRouteTransition(),
    ),
    GetPage(
      name: recters,
      page: () => const RecitersWrapper(appBackButton: true),
      customTransition: AppRouteTransition(),
    ),
    GetPage(
      name: audioList,
      page: () => const AudioListWrapper(appBackButton: true),
      customTransition: AppRouteTransition(),
    ),
    GetPage(
      name: wallpaperScreens,
      page: () => const WallpaperWrapper(appBackButton: true),
      customTransition: AppRouteTransition(),
    ),
    GetPage(
      name: alphabetScreens,
      page: () => const AlphabetWrapper(appBackButton: true),
      customTransition: AppRouteTransition(),
    ),
    GetPage(
      name: prayerAdjustment,
      page: () => const PrayerAdjustmentWrapper(appBackButton: true),
      customTransition: AppRouteTransition(),
    ),
  ];
}
