// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nazar_e_alam/controller/nearby_mosque_controller.dart';
import 'package:nazar_e_alam/data/model/response/nearby_mosque_model.dart';
import 'package:nazar_e_alam/helper/translator_helper.dart';
import 'package:nazar_e_alam/shimmer/all_shimmer_loder.dart';
import 'package:nazar_e_alam/theme/app_design.dart';
import 'package:nazar_e_alam/view/base/custom_snackbar.dart';
import 'package:nazar_e_alam/view/base/location_error_widget.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';
import 'package:url_launcher/url_launcher.dart';

class ModernNearbyMosqueScreen extends StatefulWidget {
  final bool appBackButton;

  const ModernNearbyMosqueScreen({super.key, required this.appBackButton});

  @override
  State<ModernNearbyMosqueScreen> createState() =>
      _ModernNearbyMosqueScreenState();
}

class _ModernNearbyMosqueScreenState extends State<ModernNearbyMosqueScreen> {
  late final NearbyMosqueController controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();

    _ownsController = !Get.isRegistered<NearbyMosqueController>();

    controller = _ownsController
        ? Get.put(NearbyMosqueController(apiClient: Get.find()))
        : Get.find<NearbyMosqueController>();
  }

  @override
  void dispose() {
    if (_ownsController &&
        Get.isRegistered<NearbyMosqueController>() &&
        identical(Get.find<NearbyMosqueController>(), controller)) {
      Get.delete<NearbyMosqueController>();
    }

    super.dispose();
  }

  // ==================== MAIN SCREEN ====================

  @override
  Widget build(BuildContext context) {
    return ModernScaffold(
      title: 'nearby_mosque'.tr,
      back: widget.appBackButton,
      body: Obx(() {
        if (controller.isLocationDenied.value) {
          return _buildLocationDenied();
        }

        // GPS service disabled.
        if (controller.isLocationServiceDisabled.value) {
          return _buildStatus(
            icon: Icons.location_off_outlined,
            title: 'location_service_disabled'.tr,
            description: 'enable_location_service'.tr,
            onSettings: controller.openLocationSettings,
            onRetry: controller.refreshLocation,
          );
        }

        // Location acquisition error.
        if (controller.locationError.value.isNotEmpty) {
          return _buildStatus(
            icon: Icons.location_searching_rounded,
            title: 'location_unavailable'.tr,
            description: controller.locationError.value,
            onRetry: controller.refreshLocation,
          );
        }

        return Column(
          children: [
            const SizedBox(height: 14),
            _buildFilter(context),
            _buildResultsHeader(context),
            // Only this section changes when searching.
            Expanded(child: _buildResults(context)),
          ],
        );
      }),
    );
  }

  // ==================== RADIUS FILTER ====================

  Widget _buildFilter(BuildContext context) {
    final p = AppPalette.of(context);

    return ModernCard(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'if_you_cant_find_the_mosque_according_to_the_predefined_area_then_search_for_the_mosque_by_selecting_area_by_kilometers_from_below'
                .tr,
            style: AppType.muted(p),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: p.surfaceAlt,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: p.line),
            ),
            child: Obx(
              () => DropdownButton<int>(
                menuMaxHeight: 500,
                value: controller.radiusKm.value,
                isExpanded: true,
                underline: const SizedBox.shrink(),
                icon: Icon(Icons.keyboard_arrow_down_rounded, color: p.accent),
                items: NearbyMosqueController.availableRadii
                    .map(
                      (radius) => DropdownMenuItem<int>(
                        value: radius,
                        child: Text(
                          translateText('$radius  KM'),
                          style: AppType.body(p),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    controller.changeRadius(value);
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==================== RESULTS HEADER ====================

  Widget _buildResultsHeader(BuildContext context) {
    final p = AppPalette.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 12, 0),
      child: Obx(() {
        final loading =
            controller.isLocationLoading.value || controller.isLoading.value;
        final count = controller.places.length;
        final hasError = controller.errorMessage.value.isNotEmpty;

        return Row(
          children: [
            Icon(Icons.mosque_outlined, color: p.accent, size: 18),

            const SizedBox(width: 8),

            Expanded(
              child: Text(
                loading
                    ? 'searching_nearby_mosques'.tr
                    : hasError
                    ? 'unable_to_load_mosques'.tr
                    : '${translateText('$count')} '
                          '${'mosques_found'.tr}',
                style: AppType.muted(p),
              ),
            ),

            IconButton(
              tooltip: 'refresh_location'.tr,
              visualDensity: VisualDensity.compact,
              onPressed: controller.refreshLocation,
              icon: Icon(
                Icons.my_location_rounded,
                size: 20,
                color: p.accent,
              ),
            ),
          ],
        );
      }),
    );
  }

  // ==================== RESULTS STATE ====================

  Widget _buildResults(BuildContext context) {
    return Obx(() {
      // Radius change: only results show shimmer.
      if (controller.isLocationLoading.value || controller.isLoading.value) {
        return const NearbyMosqueShimmerScreen();
      }

      // API or network error.
      if (controller.errorMessage.value.isNotEmpty) {
        return _buildStatus(
          icon: Icons.cloud_off_outlined,
          title: 'unable_to_load_mosques'.tr,
          description: controller.errorMessage.value,
          onRetry: controller.refreshMosques,
        );
      }

      // No results.
      if (controller.places.isEmpty) {
        return _buildStatus(
          icon: Icons.mosque_outlined,
          title: 'no_mosques_found'.tr,
          description: 'try_increasing_search_radius'.tr,
          onRetry: controller.refreshMosques,
        );
      }

      // Mosque list.
      return _buildMosqueList(context);
    });
  }

  // ==================== MOSQUE LIST ====================

  Widget _buildMosqueList(BuildContext context) {
    // Take a snapshot to avoid indexing a changing RxList.
    final places = controller.places.toList(growable: false);
    final mosqueCount = places.length;

    return RefreshIndicator(
      color: Theme.of(context).primaryColor,
      onRefresh: controller.refreshMosques,
      child: ListView.builder(
        primary: false,
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: mosqueCount,
        padding: EdgeInsets.only(
          top: 4,
          bottom: 24 + MediaQuery.paddingOf(context).bottom,
        ),
        itemBuilder: (context, index) {
          final mosque = places[index];

          return Reveal(
            index: index,
            child: ModernListItem(
 framed: false,
              key: ValueKey(
                'mosque_${mosque.name}_${mosque.lat}_${mosque.lon}_$index',
              ),
              index: index + 1,
              title: mosque.name,
              subtitle: mosque.address?.isNotEmpty == true
                  ? mosque.address!
                  : '--',
              trailing: mosque.distanceKm != null
                  ? _formatDistance(mosque.distanceKm!)
                  : null,
              accentColor: Theme.of(context).primaryColor,
              onTap: () => _openMosqueInMaps(mosque),
            ),
          );
        },
      ),
    );
  }

  // ==================== LOCATION DENIED ====================

  Widget _buildLocationDenied() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LocationErrorWidget(
              error:
                  'location_service_permission_denied_for_getting_this_service_please_enable_location'
                      .tr,
            ),

            const SizedBox(height: 16),

            ModernPrimaryButton(
              text: 'open_settings'.tr,
              icon: Icons.settings_outlined,
              onPressed: controller.openPermissionSettings,
            ),

            const SizedBox(height: 10),

            ModernSecondaryButton(
              text: 'please_try_again'.tr,
              icon: Icons.refresh_rounded,
              onPressed: controller.refreshLocation,
            ),
          ],
        ),
      ),
    );
  }

  // ==================== ERROR / EMPTY STATE ====================

  Widget _buildStatus({
    required IconData icon,
    required String title,
    required String description,
    Future<void> Function()? onRetry,
    Future<void> Function()? onSettings,
  }) {
    return Center(
      child: SingleChildScrollView(
        child: ModernEmptyState(
          icon: icon,
          title: title,
          subtitle: description,
          action: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (onSettings != null) ...[
                ModernPrimaryButton(
                  text: 'open_settings'.tr,
                  icon: Icons.settings_outlined,
                  onPressed: () => onSettings(),
                ),
                const SizedBox(height: 10),
              ],
              if (onRetry != null)
                ModernSecondaryButton(
                  text: 'please_try_again'.tr,
                  icon: Icons.refresh_rounded,
                  onPressed: () => onRetry(),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ==================== DISTANCE FORMAT ====================

  String _formatDistance(double distanceKm) {
    if (distanceKm < 1) {
      return translateText('${(distanceKm * 1000).round()} m');
    }

    return translateText('${distanceKm.toStringAsFixed(2)} km');
  }

  // ==================== GOOGLE MAPS ====================

  Future<void> _openMosqueInMaps(MosqueModel mosque) async {
    try {
      Uri? destination;

      final mapsUrl = mosque.googleMapsUrl;

      if (mapsUrl != null && mapsUrl.isNotEmpty) {
        final candidate = Uri.tryParse(mapsUrl);

        if (candidate != null &&
            candidate.scheme == 'https' &&
            candidate.host == 'www.google.com' &&
            candidate.path.startsWith('/maps/')) {
          destination = candidate;
        }
      }

      // Fallback to coordinates.
      if (destination == null && mosque.hasValidCoordinates) {
        destination = Uri.https('www.google.com', '/maps/search/', {
          'api': '1',
          'query': '${mosque.lat},${mosque.lon}',
        });
      }

      if (destination == null) {
        throw const FormatException('Invalid mosque destination');
      }

      final launched = await launchUrl(
        destination,
        mode: LaunchMode.externalApplication,
      );

      if (!launched) {
        throw Exception('Unable to launch Google Maps');
      }
    } catch (e) {
      debugPrint('Google Maps launch error: $e');

      if (mounted) {
        showCustomSnackBar('please_try_again'.tr, isError: true);
      }
    }
  }
}
