// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';

import 'package:nazar_e_alam/controller/wallpaper_controller.dart';
import 'package:nazar_e_alam/shimmer/all_shimmer_loder.dart';
import 'package:nazar_e_alam/theme/app_design.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';
import 'package:nazar_e_alam/view/screens/wallpapers/widget/set_wallpaper_dialog.dart';

class WallpaperGrid extends StatefulWidget {
  final bool modern;

  const WallpaperGrid({super.key, this.modern = false});

  @override
  State<WallpaperGrid> createState() => _WallpaperGridState();
}

class _WallpaperGridState extends State<WallpaperGrid> {
  late final WallPaperController controller;
  late final ScrollController scrollController;

  @override
  void initState() {
    super.initState();

    controller = Get.find<WallPaperController>();
    scrollController = ScrollController();

    scrollController.addListener(_onScroll);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        controller.wallpaperCategoryListData();
      }
    });
  }

  void _onScroll() {
    if (!scrollController.hasClients) return;

    if (scrollController.position.extentAfter < 500) {
      controller.loadMoreWallpapers();
    }
  }

  @override
  void dispose() {
    scrollController.removeListener(_onScroll);
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<WallPaperController>(
      builder: (wallPaperController) {
        final loading = wallPaperController.isWallPaperListLoading.value;

        final wallpapers = wallPaperController.wallpaperModelData?.data;

        if (loading && wallpapers == null) {
          return const WallpaperListTypeShimmer();
        }

        if (wallpapers == null || wallpapers.isEmpty) {
          return ModernErrorState(
            message: 'no_data_found'.tr,
            onRetry: () =>
                wallPaperController.wallpaperCategoryListData(refresh: true),
          );
        }

        final p = AppPalette.of(context);
        final radius = ModernStyle.borderRadius;
        final loadingMore = wallPaperController.isLoadingMoreWallpapers.value;

        return RefreshIndicator(
          color: p.accent,
          displacement: 45,
          onRefresh: () async {
            await wallPaperController.wallpaperCategoryListData(refresh: true);
          },
          child: RevealScope(
            child: CustomScrollView(
              controller: scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.all(12),
                  sliver: SliverGrid.builder(
                    itemCount: wallpapers.length,
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 220,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: 0.58,
                        ),
                    itemBuilder: (context, index) {
                      final wallpaper = wallpapers[index];
                      final imageUrl = wallpaper.image ?? '';

                      return Reveal(
                        index: index,
                        enabled: index < 8,
                        child: Pressable(
                          onTap: imageUrl.isEmpty
                              ? null
                              : () => WallpaperViewer.open(context, index),
                          child: ClipRRect(
                            borderRadius: radius,
                            child: ColoredBox(
                              color: p.surfaceAlt,
                              child: Hero(
                                tag: 'wallpaper_${wallpaper.id ?? index}',
                                child: CachedNetworkImage(
                                  imageUrl: imageUrl,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  height: double.infinity,
                                  memCacheWidth: 450,
                                  placeholder: (_, _) => Icon(
                                    Icons.image_outlined,
                                    color: p.inkFaint,
                                  ),
                                  errorWidget: (_, _, _) => Icon(
                                    Icons.broken_image_outlined,
                                    color: p.inkFaint,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 72 + MediaQuery.paddingOf(context).bottom,
                    child: loadingMore ? const ModernLoader() : null,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
