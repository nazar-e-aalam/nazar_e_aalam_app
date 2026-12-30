// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nazar_e_alam/controller/home_layout_controller.dart';
import 'package:nazar_e_alam/theme/app_design.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';
import 'package:nazar_e_alam/view/screens/language/language_dw_widget.dart';
import 'package:nazar_e_alam/view/screens/notification/notification_dw_widget.dart';
import 'package:nazar_e_alam/view/screens/prayer_settings/prayer_calculation_settings.dart';
import 'package:nazar_e_alam/view/screens/settings/widgets/app_management.dart';
import 'package:nazar_e_alam/view/screens/settings/widgets/home_layout_dw_widget.dart';
import 'package:nazar_e_alam/view/screens/settings/widgets/settings_actions.dart';
import 'package:nazar_e_alam/view/screens/settings/widgets/settings_content.dart';

class SettingsScreen extends StatelessWidget {
  final bool appBackButton;
  final VoidCallback? onBackPressed;

  const SettingsScreen({
    super.key,
    required this.appBackButton,
    this.onBackPressed,
  });

  @override
  Widget build(BuildContext context) {
    void page(String module) => Get.to(
      () => SettingsContent(
        module: module,
        modern:
            Get.find<HomeLayoutController>().currentLayout.value ==
            HomeLayoutController.modern,
      ),
    );
    Widget heading(String key) => ModernSectionHeader(
      title: key,
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 12),
    );
    Widget tile(IconData icon, String key, VoidCallback action) => ModernTile(
      icon: icon,
      title: key.tr,
      onTap: action,
    );
    Widget social(IconData icon, String label, String url, Color color) =>
        Expanded(
          child: ModernCard(
            margin: const EdgeInsets.fromLTRB(4, 0, 4, 12),
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 4),
            onTap: () => SettingsActions.open(url),
            child: Column(
              children: [
                ModernIconBadge(icon: icon, color: color, size: 42),
                const SizedBox(height: 8),
                Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        );
    Widget management(IconData icon, String key) => ModernTile(
      icon: icon,
      title: key.tr,
      subtitle: '${key}_desc'.tr,
      onTap: () => Get.to(() => AppManagementPage(module: key)),
    );

    return ModernScaffold(
      title: 'settings'.tr,
      back: appBackButton,
      onBack: onBackPressed,
      body: Builder(
        builder: (context) {
          final p = AppPalette.of(context);
          final blocks = <Widget>[
            heading('preferences'),
            const PrayerTimeCalculationSettings(),
            const NofificationDWWidget(),
            const LanguageDWWidget(),
            const HomeLayoutDWWidget(),
            heading('spiritual_guidance'),
            ModernCard(
              highlighted: true,
              padding: const EdgeInsets.all(20),
              onTap: () => page('nasihat'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const ModernIconBadge(
                    icon: Icons.auto_stories_rounded,
                    filled: true,
                  ),
                  const SizedBox(height: 12),
                  Text('nasihat'.tr, style: AppType.title(p)),
                  const SizedBox(height: 6),
                  Text(
                    'spiritual_guidance_description'.tr,
                    style: AppType.muted(p),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Text('read_advice'.tr, style: TextStyle(color: p.accent)),
                      const SizedBox(width: 8),
                      Icon(Icons.arrow_forward, color: p.accent),
                    ],
                  ),
                ],
              ),
            ),
            heading('connect_with_us'),
            Row(
              children: [
                social(
                  Icons.play_circle_fill,
                  'YouTube',
                  SettingsActions.youtube,
                  Colors.red,
                ),
                social(
                  Icons.facebook,
                  'Facebook',
                  SettingsActions.facebook,
                  Colors.blue,
                ),
                social(
                  Icons.camera_alt_outlined,
                  'Instagram',
                  SettingsActions.instagram,
                  Colors.pink,
                ),
              ],
            ),
            heading('application'),
            ModernTileGroup(
              children: [
                tile(
                  Icons.share_outlined,
                  'share',
                  () => SettingsActions.share(context),
                ),
                tile(
                  Icons.star_border_rounded,
                  'rate_us',
                  () => SettingsActions.open(SettingsActions.store(context)),
                ),
                tile(Icons.info_outline, 'about_us', () => page('about_us')),
                tile(
                  Icons.privacy_tip_outlined,
                  'privacy_policy',
                  () => page('privacy_policy'),
                ),
              ],
            ),
            heading('am_support_dev'),
            ModernTileGroup(
              children: [
                management(Icons.headset_mic_outlined, 'am_support'),
                management(Icons.bug_report_outlined, 'am_report'),
                management(Icons.code, 'am_credits'),
              ],
            ),
            heading('am_management'),
            ModernTileGroup(
              children: [
                management(Icons.storage_outlined, 'am_storage'),
                management(Icons.info_outline, 'am_version_info'),
              ],
            ),
            const SizedBox(height: 10),
            const AppVersionFooter(),
          ];
          // A column (not a lazy list) keeps the expandable sections and their
          // controllers alive while scrolling.
          return SingleChildScrollView(
            padding: ModernStyle.page(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < blocks.length; i++)
                  Reveal(index: i, enabled: i < 8, child: blocks[i]),
              ],
            ),
          );
        },
      ),
    );
  }
}
