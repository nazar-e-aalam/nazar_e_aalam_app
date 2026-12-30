// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'modern/modern_audio_list_screen.dart';

/// Both layouts share one design; it adapts to the active theme.
class AudioPlayerView extends StatelessWidget {
  final bool? appBackButton;

  const AudioPlayerView({super.key, this.appBackButton});

  @override
  Widget build(BuildContext context) => ModernAudioListScreen(appBackButton: appBackButton);
}
