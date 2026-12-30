// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:audio_service/audio_service.dart';
import 'package:nazar_e_alam/controller/audio_player_controller.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:nazar_e_alam/theme/app_design.dart';
import 'package:nazar_e_alam/theme/app_motion.dart';
import 'package:nazar_e_alam/view/base/modern/modern_sheet.dart';

class FullScreenBottomSheet extends StatelessWidget {
  final AudioPlayerController controller;

  const FullScreenBottomSheet({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Container(
      height: MediaQuery.sizeOf(context).height * 0.75,
      decoration: BoxDecoration(
        color: p.bg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
          child: Obx(() {
            final mediaItem = controller.currentMediaItem.value;
            return Column(
              children: [
                const ModernSheetHandle(),
                // The artwork takes what is left, so small screens never
                // overflow.
                Expanded(
                  child: Center(child: _buildMediaImage(p, mediaItem?.artUri)),
                ),
                const SizedBox(height: 16),
                _buildMediaInfo(p, mediaItem),
                const SizedBox(height: 8),
                _buildSlider(p, mediaItem),
                const SizedBox(height: 8),
                _buildControlButtons(p),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _buildMediaImage(AppPalette p, Uri? artUri) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 280, maxHeight: 280),
      child: AspectRatio(
        aspectRatio: 1,
        child: ClipOval(
          child: artUri != null
              ? CachedNetworkImage(
                  imageUrl: artUri.toString(),
                  fit: BoxFit.cover,
                  memCacheWidth: 700,
                  placeholder: (context, url) => _buildPlaceholderArt(p),
                  errorWidget: (context, url, error) => _buildPlaceholderArt(p),
                )
              : _buildPlaceholderArt(p),
        ),
      ),
    );
  }

  Widget _buildPlaceholderArt(AppPalette p) {
    return ColoredBox(
      color: p.accentSoft,
      child: Center(child: Icon(Icons.music_note, size: 80, color: p.accent)),
    );
  }

  Widget _buildMediaInfo(AppPalette p, MediaItem? mediaItem) {
    return Column(
      children: [
        Text(
          mediaItem?.title ?? 'unknown_title_key'.tr,
          style: AppType.title(p).copyWith(fontSize: 21),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 6),
        Text(
          mediaItem?.artist ?? 'unknown_artist_key'.tr,
          style: AppType.muted(p),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildSlider(AppPalette p, MediaItem? mediaItem) {
    return StreamBuilder<Duration>(
      stream: AudioService.positionStream,
      builder: (context, snapshot) {
        final position = snapshot.data ?? Duration.zero;
        final duration = mediaItem?.duration ?? Duration.zero;
        final total = duration.inMilliseconds.toDouble();

        return Column(
          children: [
            Slider(
              min: 0,
              max: total,
              value: position.inMilliseconds.toDouble().clamp(0, total),
              onChanged: (value) => controller.seekToPosition(value),
              activeColor: p.accent,
              inactiveColor: p.accentSoft,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(_formatDuration(position), style: AppType.caption(p)),
                  Text(_formatDuration(duration), style: AppType.caption(p)),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildControlButtons(AppPalette p) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _button(p, Icons.skip_previous_rounded, controller.skipToPrevious),
        Obx(
          () => _button(
            p,
            controller.isPlaying.value
                ? Icons.pause_rounded
                : Icons.play_arrow_rounded,
            controller.togglePlayPause,
            primary: true,
          ),
        ),
        _button(p, Icons.skip_next_rounded, controller.skipToNext),
      ],
    );
  }

  Widget _button(
    AppPalette p,
    IconData icon,
    VoidCallback onTap, {
    bool primary = false,
  }) {
    return Pressable(
      onTap: onTap,
      haptic: true,
      pressedScale: 0.9,
      child: Container(
        width: primary ? 72 : 56,
        height: primary ? 72 : 56,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: primary ? p.accent : p.accentSoft,
        ),
        child: Icon(icon, size: 34, color: primary ? Colors.white : p.accent),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));

    return "$minutes:$seconds";
  }
}
