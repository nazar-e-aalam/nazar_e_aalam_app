// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';

import 'package:nazar_e_alam/controller/audio_player_controller.dart';
import 'package:nazar_e_alam/helper/route_helper.dart';
import 'package:nazar_e_alam/shimmer/all_shimmer_loder.dart';
import 'package:nazar_e_alam/util/images.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';

class ModernRecitersScreen extends StatefulWidget {
  final bool? appBackButton;

  const ModernRecitersScreen({super.key, this.appBackButton});

  @override
  State<ModernRecitersScreen> createState() => _ModernRecitersScreenState();
}

class _ModernRecitersScreenState extends State<ModernRecitersScreen> {
  late final AudioPlayerController controller;

  @override
  void initState() {
    super.initState();

    controller = Get.isRegistered<AudioPlayerController>()
        ? Get.find<AudioPlayerController>()
        : Get.put(AudioPlayerController(apiClient: Get.find()));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) controller.fetchReciterData();
    });
  }

  Widget _avatar(String? url) => ClipRRect(
    borderRadius: BorderRadius.circular(ModernStyle.radius - 4),
    child: SizedBox(
      width: 56,
      height: 56,
      child: url != null && url.isNotEmpty
          ? CachedNetworkImage(
              imageUrl: url,
              fit: BoxFit.cover,
              memCacheWidth: 180,
              placeholder: (_, _) => const Icon(Icons.person),
              errorWidget: (_, _, _) =>
                  Image.asset(Images.Reciter_Person, fit: BoxFit.cover),
            )
          : Image.asset(Images.Reciter_Person, fit: BoxFit.cover),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return ModernScaffold(
      title: 'all_reciters_key'.tr,
      back: widget.appBackButton == true,
      body: GetBuilder<AudioPlayerController>(
        builder: (audioController) {
          if (audioController.isRecitersLoading.value) {
            return const Center(child: DhuaShimmer());
          }

          final data = audioController.recitersListApiData?.data;

          if (data == null || data.isEmpty) {
            return ModernEmptyState(
              icon: Icons.person_outline,
              title: 'no_name_found_key'.tr,
              subtitle: 'no_data_found'.tr,
            );
          }

          return ModernAnimatedList(
            padding: ModernStyle.page(context),
            itemCount: data.length,
            itemBuilder: (context, index) {
              final reciter = data[index];
              return ModernListItem(
 framed: false,
                key: ValueKey('reciter_${reciter.slug}_$index'),
                index: index + 1,
                leading: _avatar(reciter.profilePicture),
                title: reciter.name ?? 'no_name_found_key'.tr,
                margin: const EdgeInsets.only(bottom: 10),
                onTap: () => Get.toNamed(
                  RouteHelper.audioList,
                  arguments: reciter.slug,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
