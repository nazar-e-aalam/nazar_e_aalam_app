// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:nazar_e_alam/theme/light_theme.dart';
import 'package:nazar_e_alam/theme/modern_light_theme.dart';
import 'package:nazar_e_alam/util/dimensions.dart';
import 'package:nazar_e_alam/theme/app_design.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';

/// A selectable card for Settings → Appearance → Home Screen Layout.
/// [previewBuilder] draws a small mockup of the layout (no image assets).
class HomeLayoutOptionCard extends StatelessWidget {
  final String title;
  final String description;
  final bool isSelected;
  final WidgetBuilder previewBuilder;
  final VoidCallback onTap;

  const HomeLayoutOptionCard({
    super.key,
    required this.title,
    required this.description,
    required this.isSelected,
    required this.previewBuilder,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);

    return Pressable(
      onTap: onTap,
      haptic: true,
      child: AnimatedContainer(
        duration: AppMotion.base,
        margin: const EdgeInsets.only(bottom: Dimensions.PADDING_SIZE_SMALL),
        padding: const EdgeInsets.all(Dimensions.PADDING_SIZE_SMALL),
        decoration: BoxDecoration(
          color: isSelected
              ? Color.alphaBlend(p.accentSoft, p.surface)
              : p.surface,
          borderRadius: ModernStyle.borderRadius,
          border: Border.all(
            color: isSelected ? p.accent : p.line,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(Dimensions.RADIUS_DEFAULT),
              child: SizedBox(
                width: 78,
                height: 90,
                child: previewBuilder(context),
              ),
            ),
            const SizedBox(width: Dimensions.PADDING_SIZE_SMALL),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: AppType.title(p).copyWith(fontSize: 15),
                        ),
                      ),
                      Icon(
                        isSelected
                            ? Icons.check_circle
                            : Icons.radio_button_unchecked,
                        color: isSelected ? p.accent : p.inkFaint,
                        size: 22,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(description, style: AppType.muted(p)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tiny illustrative mockup of the Modern layout (header + card + grid).
class ModernLayoutPreviewMock extends StatelessWidget {
  const ModernLayoutPreviewMock({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColorModern.emeraldSoftBg,
      padding: const EdgeInsets.all(6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 26,
            decoration: BoxDecoration(
              color: AppColorModern.emerald,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          const SizedBox(height: 5),
          Container(
            height: 20,
            decoration: BoxDecoration(
              color: AppColorModern.emeraldLight,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          const SizedBox(height: 5),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 22,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Container(
                  height: 22,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Tiny illustrative mockup of the Classic layout (dark header + list rows).
class ClassicLayoutPreviewMock extends StatelessWidget {
  const ClassicLayoutPreviewMock({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFEFEFEF),
      padding: const EdgeInsets.all(6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 34,
            decoration: BoxDecoration(
              color: AppColor.primaryColor,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 5),
          Container(
            height: 16,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 5),
          Row(
            children: List.generate(
              4,
              (i) => Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 1.5),
                  height: 14,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
