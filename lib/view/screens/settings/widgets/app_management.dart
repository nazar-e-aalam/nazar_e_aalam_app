import '../../support/support_screen.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:nazar_e_alam/data/cache/api_cache_service.dart';
import 'package:nazar_e_alam/view/base/custom_app_bar.dart';
import 'package:nazar_e_alam/view/base/custom_snackbar.dart';
import 'settings_actions.dart';
import 'package:nazar_e_alam/controller/home_layout_controller.dart';

final Future<PackageInfo> _package = PackageInfo.fromPlatform();
const _channel = String.fromEnvironment(
  'RELEASE_CHANNEL',
  defaultValue: 'unknown',
);
const _support = 'help@macnet.co.in';

class AppVersionFooter extends StatelessWidget {
  const AppVersionFooter({super.key});
  @override
  Widget build(BuildContext context) => FutureBuilder<PackageInfo>(
    future: _package,
    builder: (context, snapshot) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Text(
        snapshot.hasData
            ? 'Nazar E Aalam · v${snapshot.data!.version} (${snapshot.data!.buildNumber})'
            : 'Nazar E Aalam',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
      ),
    ),
  );
}

class AppManagementPage extends StatefulWidget {
  final String module;
  const AppManagementPage({super.key, required this.module});
  @override
  State<AppManagementPage> createState() => _AppManagementPageState();
}

class _AppManagementPageState extends State<AppManagementPage> {
  bool busy = false;
  ApiCacheService get cache => Get.find<ApiCacheService>();
  Future<void> clear() async {
    if (busy) return;
    setState(() => busy = true);
    try {
      final yes = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text('am_clear'.tr),
          content: Text('am_clear_confirm'.tr),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text('am_cancel'.tr),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text('am_clear'.tr),
            ),
          ],
        ),
      );
      if (yes != true || !mounted) return;
      await cache.clear();
      if (mounted) showCustomSnackBar('am_cleared'.tr);
    } catch (_) {
      if (mounted) showCustomSnackBar('am_failed'.tr, isError: true);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> copy(String value) async {
    try {
      await Clipboard.setData(ClipboardData(text: value));
      if (mounted) showCustomSnackBar('am_copied'.tr);
    } catch (_) {
      if (mounted) showCustomSnackBar('am_failed'.tr, isError: true);
    }
  }

  bool get modern =>
      Get.find<HomeLayoutController>().currentLayout.value ==
      HomeLayoutController.modern;
  ThemeData get t => Theme.of(context);
  bool get dark => t.brightness == Brightness.dark;
  Color get accent => dark ? t.primaryColor : const Color(0xFFC9540F);
  Widget panel(List<Widget> children) => Container(
    margin: const EdgeInsets.only(bottom: 18),
    decoration: BoxDecoration(
      color: t.cardColor,
      gradient: modern
          ? LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.alphaBlend(
                  t.primaryColor.withValues(alpha: dark ? .10 : .035),
                  t.cardColor,
                ),
                t.cardColor,
              ],
            )
          : null,
      borderRadius: BorderRadius.circular(modern ? 30 : 8),
      border: Border.all(
        color: modern ? t.primaryColor.withValues(alpha: .20) : t.dividerColor,
      ),
      boxShadow: modern
          ? [
              BoxShadow(
                color: t.primaryColor.withValues(alpha: dark ? .06 : .09),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ]
          : null,
    ),
    padding: EdgeInsets.all(modern ? 22 : 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    ),
  );
  Widget emblem(IconData icon) => Center(
    child: Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        gradient: modern
            ? const LinearGradient(
                colors: [Color(0xFFF26B21), Color(0xFFC9540F)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        color: t.primaryColor.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(modern ? 28 : 12),
        boxShadow: modern
            ? [
                BoxShadow(
                  color: t.primaryColor.withValues(alpha: .22),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: Icon(
        icon,
        size: 36,
        color: modern ? Colors.white : t.primaryColor,
      ),
    ),
  );
  Widget detail(String key, String value) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(14),
    decoration: modern
        ? BoxDecoration(
            color: t.primaryColor.withValues(alpha: .065),
            borderRadius: BorderRadius.circular(18),
          )
        : null,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          key.tr,
          style: t.textTheme.bodySmall?.copyWith(color: modern ? accent : null),
        ),
        const SizedBox(height: 5),
        SelectableText(
          value,
          style: t.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    ),
  );
  Widget action(
    String label,
    IconData icon,
    VoidCallback? callback, {
    bool secondary = false,
  }) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Material(
      color: !modern || secondary
          ? t.primaryColor.withValues(alpha: .09)
          : const Color(0xFFC9540F),
      borderRadius: BorderRadius.circular(modern ? 20 : 8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: callback,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: modern && !secondary ? Colors.white : accent,
                size: 21,
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: t.textTheme.titleSmall?.copyWith(
                    color: modern && !secondary ? Colors.white : accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  Widget contact(String name, String email) => panel([
    Row(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: t.primaryColor.withValues(alpha: .14),
            borderRadius: BorderRadius.circular(modern ? 20 : 8),
          ),
          child: Icon(Icons.person_outline, color: accent, size: 28),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name.tr,
                style: t.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              SelectableText(email, textDirection: TextDirection.ltr),
            ],
          ),
        ),
      ],
    ),
    const SizedBox(height: 12),
    action(
      'am_email'.tr,
      Icons.mail_outline,
      () => SettingsActions.open(Uri(scheme: 'mailto', path: email).toString()),
    ),
    action('am_copy'.tr, Icons.copy, () => copy(email), secondary: true),
  ]);
  @override
  Widget build(BuildContext context) =>
      (widget.module == 'am_report' || widget.module == 'am_support')
      ? SupportScreen(compose: widget.module == 'am_report')
      : Theme(
          data: modern
              ? t.copyWith(
                  filledButtonTheme: FilledButtonThemeData(
                    style: FilledButton.styleFrom(
                      backgroundColor: t.primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                  outlinedButtonTheme: OutlinedButtonThemeData(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: t.primaryColor,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                )
              : t,
          child: Scaffold(
            backgroundColor: modern
                ? (dark ? t.scaffoldBackgroundColor : const Color(0xFFFFF9EE))
                : t.scaffoldBackgroundColor,
            appBar: CustomAppBar(
              title: widget.module.tr,
              isBackButtonExist: true,
            ),
            body: SafeArea(
              top: false,
              child: ListView(
                padding: EdgeInsets.fromLTRB(16, modern ? 24 : 16, 16, 24),
                children: [
                  if (widget.module == 'am_storage') ...[
                    panel([
                      emblem(Icons.storage_outlined),
                      const SizedBox(height: 18),
                      Text(
                        'am_cache'.tr,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      Obx(() {
                        final revision = cache.revision.value;
                        return KeyedSubtree(
                          key: ValueKey(revision),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${(cache.payloadBytes / 1048576).toStringAsFixed(2)} MB',
                                style: Theme.of(
                                  context,
                                ).textTheme.headlineMedium,
                              ),
                              Text('${cache.entryCount} ${'am_entries'.tr}'),
                            ],
                          ),
                        );
                      }),
                      const SizedBox(height: 12),
                      Text('am_cache_note'.tr),
                      const SizedBox(height: 16),
                      action(
                        'am_clear'.tr,
                        Icons.delete_outline,
                        busy ? null : clear,
                      ),
                    ]),
                  ] else if (widget.module == 'am_version_info') ...[
                    FutureBuilder<PackageInfo>(
                      future: _package,
                      builder: (context, s) {
                        if (s.hasError) return Text('am_failed'.tr);
                        if (!s.hasData) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }
                        final p = s.data!;
                        final channel = _channel == 'unknown'
                            ? 'am_unknown'.tr
                            : _channel;
                        return panel([
                          emblem(Icons.info_outline),
                          const SizedBox(height: 16),
                          Text(
                            p.appName,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 16),
                          detail('am_version', p.version),
                          detail('am_build', p.buildNumber),
                          detail('am_channel', channel),
                          detail('am_package', p.packageName),
                          action(
                            'am_copy'.tr,
                            Icons.copy,
                            () => copy(
                              '${p.appName}\nVersion: ${p.version}\nBuild: ${p.buildNumber}\nChannel: $_channel\nPackage: ${p.packageName}',
                            ),
                            secondary: true,
                          ),
                        ]);
                      },
                    ),
                  ] else if (widget.module == 'am_credits') ...[
                    panel([
                      emblem(Icons.code_rounded),
                      const SizedBox(height: 16),
                      Text(
                        'Nazar E Aalam',
                        textAlign: TextAlign.center,
                        style: t.textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 8),
                      Text('am_care'.tr, textAlign: TextAlign.center),
                    ]),
                    contact('Ayaz momin', 'ayaz.momin@macnet.co.in'),
                    contact('Momin Naiem', 'naiem.momin@macnet.co.in'),
                  ] else if (widget.module == 'am_report') ...[
                    panel([
                      emblem(Icons.bug_report_outlined),
                      const SizedBox(height: 16),
                      Text('am_report_later'.tr, textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      action(
                        'am_support'.tr,
                        Icons.headset_mic_outlined,
                        () => Get.to(
                          () => const AppManagementPage(module: 'am_support'),
                        ),
                      ),
                    ]),
                  ] else ...[
                    panel([
                      emblem(Icons.headset_mic_outlined),
                      const SizedBox(height: 12),
                      Text('am_support_note'.tr, textAlign: TextAlign.center),
                    ]),
                    contact('am_support'.tr, _support),
                  ],
                ],
              ),
            ),
          ),
        );
}
