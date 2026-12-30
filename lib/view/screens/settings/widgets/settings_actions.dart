// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:nazar_e_alam/view/base/custom_snackbar.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';

class SettingsActions {
  static const youtube = 'https://www.youtube.com/@khankaheintekhabiya';
  static const facebook = 'https://www.facebook.com/khankah.e.intekhabiy';
  static const instagram = 'https://www.instagram.com/khankah_e_intekhabiya/';
  static const playStore =
      'https://play.google.com/store/apps/details?id=com.fazilshah.nazareaalam';
  static const appStore = '';
  static String store(BuildContext context) =>
      Theme.of(context).platform == TargetPlatform.iOS ? appStore : playStore;
  static Future<void> open(String url) async {
    try {
      final uri = Uri.tryParse(url);
      if (uri == null ||
          !((uri.scheme == 'https' && uri.host.isNotEmpty) ||
              (uri.scheme == 'mailto' && uri.path.isNotEmpty)) ||
          !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        showCustomSnackBar('Link unavailable'.tr, isError: true);
      }
    } catch (_) {
      showCustomSnackBar('Unable to open link'.tr, isError: true);
    }
  }

  static Future<void> share(BuildContext context) async {
    final url = store(context);
    if (url.isEmpty) {
      showCustomSnackBar('Link unavailable'.tr, isError: true);
      return;
    }
    final box = context.findRenderObject();
    try {
      // ignore: deprecated_member_use
      final about = modernText([
        'Assalamu alaikum! I use Nazar e Aalam: Quran, prayer times, duas, dhikr, namaz guide, Qibla compass and more in one app. Try it:',
        'अस्सलामु अलैकुम! मैं Nazar e Aalam ऐप इस्तेमाल करता हूँ: क़ुरआन, नमाज़ के वक़्त, दुआ, ज़िक्र, नमाज़ का तरीक़ा, क़िब्ला कम्पास और बहुत कुछ। आप भी आज़माएँ:',
        'અસ્સલામુ અલયકુમ! હું Nazar e Aalam એપ વાપરું છું: કુરઆન, નમાઝનો સમય, દુઆ, ઝિક્ર, નમાઝની રીત, કિબ્લા કંપાસ અને ઘણું બધું. તમે પણ અજમાવો:',
        'السلام علیکم! میں Nazar e Aalam ایپ استعمال کرتا ہوں: قرآن، اوقاتِ نماز، دعائیں، ذکر، طریقۂ نماز، قبلہ نما اور بہت کچھ۔ آپ بھی آزمائیں:',
        'السلام عليكم! أستخدم تطبيق Nazar e Aalam: القرآن ومواقيت الصلاة والأدعية والأذكار وتعليم الصلاة واتجاه القبلة وغير ذلك. جرّبه:',
        'Assalamu alaikum! Ninatumia Nazar e Aalam: Quran, nyakati za sala, dua, dhikri, mwongozo wa sala, dira ya Qibla na zaidi katika programu moja. Ijaribu:',
      ]);
      await Share.share(
        '$about\n\n$url',
        subject: 'Nazar e Aalam',
        sharePositionOrigin: box is RenderBox && box.hasSize
            ? box.localToGlobal(Offset.zero) & box.size
            : null,
      );
    } catch (_) {
      showCustomSnackBar('Unable to share app'.tr, isError: true);
    }
  }
}
