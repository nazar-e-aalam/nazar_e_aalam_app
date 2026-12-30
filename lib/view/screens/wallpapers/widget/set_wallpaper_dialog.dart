// ignore_for_file: deprecated_member_use
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:gal/gal.dart';
import 'package:get/get.dart';
import 'package:nazar_e_alam/controller/wallpaper_controller.dart';
import 'package:nazar_e_alam/view/base/custom_snackbar.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';
import 'package:wallpaper_setter/wallpaper_setter.dart';

/// Full-screen wallpaper viewer: swipe between images, tap to hide controls.
/// The wallpaper is applied from the original image file, so it stays sharp.
class WallpaperViewer extends StatefulWidget {
  final int initialIndex;
  const WallpaperViewer({super.key, required this.initialIndex});

  static Future<void> open(BuildContext context, int index) {
    return Navigator.of(context, rootNavigator: true).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 260),
        reverseTransitionDuration: const Duration(milliseconds: 220),
        pageBuilder: (_, _, _) => WallpaperViewer(initialIndex: index),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  State<WallpaperViewer> createState() => _WallpaperViewerState();
}

class _WallpaperViewerState extends State<WallpaperViewer> {
  final controller = Get.find<WallPaperController>();
  late final PageController pages = PageController(
    initialPage: widget.initialIndex,
  );
  late int index = widget.initialIndex;
  bool chrome = true;
  bool busy = false;
  bool saving = false;

  @override
  void dispose() {
    pages.dispose();
    super.dispose();
  }

  String? get currentUrl {
    final list = controller.wallpaperModelData?.data;
    if (list == null || index < 0 || index >= list.length) return null;
    return list[index].image;
  }

  Future<void> apply(WallpaperTarget target) async {
    final url = currentUrl;
    if (url == null || url.isEmpty || busy) return;
    setState(() => busy = true);
    var ok = false;
    try {
      final file = await DefaultCacheManager().getSingleFile(url);
      final result = await WallpaperPlugin.setWallpaperFromFile(
        file,
        target,
        fit: WallpaperFit.cover,
      );
      ok = result.isSuccess;
      if (!ok) debugPrint('Wallpaper failed: ${result.message}');
    } catch (e) {
      debugPrint('Wallpaper failed: $e');
    }
    if (!mounted) return;
    setState(() => busy = false);
    if (ok) HapticFeedback.mediumImpact();
    showCustomSnackBar(
      ok
          ? modernText(const [
              'Wallpaper updated',
              'वॉलपेपर बदल गया',
              'વૉલપેપર બદલાઈ ગયું',
              'وال پیپر تبدیل ہو گیا',
              'تم تغيير الخلفية',
              'Mandhari imebadilishwa',
            ])
          : modernText(const [
              'Could not set wallpaper',
              'वॉलपेपर सेट नहीं हुआ',
              'વૉલપેપર સેટ થયું નહીં',
              'وال پیپر سیٹ نہیں ہو سکا',
              'تعذر تعيين الخلفية',
              'Imeshindikana kuweka mandhari',
            ]),
      isError: !ok,
    );
  }

  /// Saves the original image to the phone's gallery.
  Future<void> download() async {
    final url = currentUrl;
    if (url == null || url.isEmpty || saving) return;
    setState(() => saving = true);
    var ok = false;
    try {
      final file = await DefaultCacheManager().getSingleFile(url);
      // Some Android versions only allow an album after asking.
      if (!await Gal.hasAccess(toAlbum: true)) {
        await Gal.requestAccess(toAlbum: true);
      }
      await Gal.putImage(file.path, album: 'Nazar-e-Alam');
      ok = true;
    } catch (e) {
      debugPrint('Wallpaper download failed: $e');
    }
    if (!mounted) return;
    setState(() => saving = false);
    if (ok) HapticFeedback.mediumImpact();
    showCustomSnackBar(
      ok
          ? modernText(const [
              'Saved to your gallery',
              'गैलरी में सेव हो गया',
              'ગેલેરીમાં સેવ થયું',
              'گیلری میں محفوظ ہو گیا',
              'تم الحفظ في المعرض',
              'Imehifadhiwa kwenye picha zako',
            ])
          : modernText(const [
              'Could not download',
              'डाउनलोड नहीं हुआ',
              'ડાઉનલોડ થયું નહીં',
              'ڈاؤن لوڈ نہیں ہو سکا',
              'تعذر التنزيل',
              'Imeshindikana kupakua',
            ]),
      isError: !ok,
    );
  }

  Future<void> chooseTarget() async {
    final target = await showModalBottomSheet<WallpaperTarget>(
      context: context,
      builder: (sheet) {
        Widget option(IconData icon, List<String> label, WallpaperTarget t) =>
            ModernTile(
              icon: icon,
              title: modernText(label),
              onTap: () => Navigator.pop(sheet, t),
            );
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                option(Icons.home_rounded, const [
                  'Home screen',
                  'होम स्क्रीन',
                  'હોમ સ્ક્રીન',
                  'ہوم اسکرین',
                  'الشاشة الرئيسية',
                  'Skrini ya mwanzo',
                ], WallpaperTarget.home),
                option(Icons.lock_rounded, const [
                  'Lock screen',
                  'लॉक स्क्रीन',
                  'લૉક સ્ક્રીન',
                  'لاک اسکرین',
                  'شاشة القفل',
                  'Skrini ya kufunga',
                ], WallpaperTarget.lock),
                option(Icons.smartphone_rounded, const [
                  'Both',
                  'दोनों',
                  'બંને',
                  'دونوں',
                  'كلاهما',
                  'Zote mbili',
                ], WallpaperTarget.both),
              ],
            ),
          ),
        );
      },
    );
    if (target != null && mounted) await apply(target);
  }

  Widget roundButton(IconData icon, VoidCallback onTap) => Pressable(
    onTap: onTap,
    pressedScale: 0.9,
    child: Container(
      width: 46,
      height: 46,
      decoration: const BoxDecoration(
        color: Color(0x99000000),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: Colors.white, size: 22),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final decodeHeight = (media.size.height * media.devicePixelRatio).round();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: GetBuilder<WallPaperController>(
          builder: (_) {
            final list = controller.wallpaperModelData?.data ?? [];
            return Stack(
              fit: StackFit.expand,
              children: [
                GestureDetector(
                  onTap: () => setState(() => chrome = !chrome),
                  child: PageView.builder(
                    controller: pages,
                    itemCount: list.length,
                    onPageChanged: (value) {
                      setState(() => index = value);
                      if (value >= list.length - 4) {
                        controller.loadMoreWallpapers();
                      }
                    },
                    itemBuilder: (context, i) {
                      final url = list[i].image ?? '';
                      // Same cache key as the grid, so it shows instantly.
                      final thumb = CachedNetworkImage(
                        imageUrl: url,
                        fit: BoxFit.cover,
                        memCacheWidth: 450,
                        errorWidget: (_, _, _) => const Center(
                          child: Icon(
                            Icons.broken_image_outlined,
                            color: Colors.white54,
                            size: 48,
                          ),
                        ),
                      );
                      return Hero(
                        tag: 'wallpaper_${list[i].id ?? i}',
                        child: CachedNetworkImage(
                          imageUrl: url,
                          fit: BoxFit.cover,
                          width: media.size.width,
                          height: media.size.height,
                          memCacheHeight: decodeHeight,
                          fadeInDuration: const Duration(milliseconds: 200),
                          placeholder: (_, _) => thumb,
                          errorWidget: (_, _, _) => thumb,
                        ),
                      );
                    },
                  ),
                ),
                IgnorePointer(
                  ignoring: !chrome,
                  child: AnimatedOpacity(
                    opacity: chrome ? 1 : 0,
                    duration: AppMotion.fast,
                    child: SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                roundButton(
                                  Icons.close_rounded,
                                  () => Navigator.pop(context),
                                ),
                                const Spacer(),
                                roundButton(Icons.share_rounded, () {
                                  final url = currentUrl;
                                  if (url != null) {
                                    controller.shareFilePdf(url);
                                  }
                                }),
                              ],
                            ),
                            const Spacer(),
                            Row(
                              children: [
                                Expanded(
                                  child: FilledButton.icon(
                                    style: FilledButton.styleFrom(
                                      backgroundColor: const Color(0xCC000000),
                                      foregroundColor: Colors.white,
                                      minimumSize: const Size(0, 50),
                                    ),
                                    onPressed: saving ? null : download,
                                    icon: saving
                                        ? const _Spinner()
                                        : const Icon(Icons.download_rounded),
                                    label: Text(
                                      modernText(const [
                                        'Download',
                                        'डाउनलोड',
                                        'ડાઉનલોડ',
                                        'ڈاؤن لوڈ',
                                        'تنزيل',
                                        'Pakua',
                                      ]),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ),
                                if (Platform.isAndroid) ...[
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: FilledButton.icon(
                                      style: FilledButton.styleFrom(
                                        minimumSize: const Size(0, 50),
                                      ),
                                      onPressed: busy ? null : chooseTarget,
                                      icon: busy
                                          ? const _Spinner()
                                          : const Icon(Icons.wallpaper_rounded),
                                      label: Text(
                                        'set_wallpaper_key'.tr,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Spinner extends StatelessWidget {
  const _Spinner();

  @override
  Widget build(BuildContext context) => const SizedBox(
    width: 18,
    height: 18,
    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
  );
}
