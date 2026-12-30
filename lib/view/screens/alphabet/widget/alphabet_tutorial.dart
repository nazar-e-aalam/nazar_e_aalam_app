import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nazar_e_alam/controller/alphabet_controller.dart';
import 'package:nazar_e_alam/theme/app_design.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// First visit only: a tapping hand over the first letter (top right) showing
/// that a tap plays its sound.
class AlphabetTutorial extends StatefulWidget {
  final Widget child;
  const AlphabetTutorial({super.key, required this.child});

  @override
  State<AlphabetTutorial> createState() => _AlphabetTutorialState();
}

class _AlphabetTutorialState extends State<AlphabetTutorial>
    with SingleTickerProviderStateMixin {
  static const _seenKey = 'alphabet_tutorial_done';

  late final _tap = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 750),
  );
  late bool _show = false;
  @override
  void initState() {
    super.initState();
    if (_show) _tap.repeat(reverse: true);
  }

  @override
  void dispose() {
    _tap.dispose();
    super.dispose();
  }

  void _done() {
    Get.find<SharedPreferences>().setBool(_seenKey, true);
    final controller = Get.find<AlphabetController>();
    controller.speak(controller.letters.first);
    _tap.stop();
    setState(() => _show = false);
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Stack(
      children: [
        widget.child,
        if (_show)
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _done,
              child: ColoredBox(
                color: Colors.black54,
                child: Stack(
                  children: [
                    Positioned(
                      top: 40,
                      right: 26,
                      child: SlideTransition(
                        position: Tween(
                          begin: const Offset(.2, .2),
                          end: Offset.zero,
                        ).animate(_tap),
                        child: const Icon(
                          Icons.touch_app_rounded,
                          size: 64,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    Positioned(
                      top: 120,
                      left: 24,
                      right: 24,
                      child: ModernCard(
                        focus: false,
                        onTap: _done,
                        child: Text(
                          modernText(const [
                            'Tap a letter to hear its sound',
                            'आवाज़ सुनने के लिए किसी अक्षर को दबाएँ',
                            'અવાજ સાંભળવા કોઈ અક્ષર દબાવો',
                            'آواز سننے کے لیے کسی حرف کو دبائیں',
                            'اضغط على الحرف لسماع صوته',
                            'Gusa herufi usikie sauti yake',
                          ]),
                          textAlign: TextAlign.center,
                          style: AppType.title(p),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
