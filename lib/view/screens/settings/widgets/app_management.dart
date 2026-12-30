import '../../support/support_screen.dart';
// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:nazar_e_alam/data/cache/api_cache_service.dart';
import 'package:nazar_e_alam/util/images.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';
import 'package:nazar_e_alam/view/base/custom_snackbar.dart';
import 'settings_actions.dart';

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

  ThemeData get t => Theme.of(context);
  Color get accent => t.primaryColor;
  Widget panel(List<Widget> children) => ModernCard(
    padding: const EdgeInsets.all(18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    ),
  );
  Widget emblem(IconData icon) =>
      Center(child: ModernIconBadge(icon: icon, size: 72, filled: true));
  Widget detail(String key, String value) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: accent.withValues(alpha: .07),
      borderRadius: ModernStyle.borderRadius,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(key.tr, style: t.textTheme.bodySmall?.copyWith(color: accent)),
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
    child: secondary
        ? OutlinedButton.icon(
            onPressed: callback,
            icon: Icon(icon, size: 20),
            label: Text(label, textAlign: TextAlign.center),
          )
        : FilledButton.icon(
            onPressed: callback,
            icon: Icon(icon, size: 20),
            label: Text(label, textAlign: TextAlign.center),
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
            borderRadius: ModernStyle.borderRadius,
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
      : ModernScaffold(
          title: widget.module.tr,
          body: Builder(
            builder: (context) => ListView(
              padding: ModernStyle.page(context),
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
                              style: Theme.of(context).textTheme.headlineMedium,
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
                        return const ModernLoader();
                      }
                      final p = s.data!;
                      final channel = _channel == 'unknown'
                          ? 'am_unknown'.tr
                          : _channel;
                      return panel([
                        Center(child: Image.asset(Images.APP_LOGO, height: 95)),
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
        );
}
