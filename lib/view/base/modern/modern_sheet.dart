// ignore_for_file: deprecated_member_use
// The one bottom sheet of the app, with its common controls.
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nazar_e_alam/theme/app_design.dart';

Future<void> showModernSheet(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
}) {
  final p = AppPalette.of(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: p.bg,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    builder: (sheetContext) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.85,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ModernSheetHandle(),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 8, 4),
              child: Row(
                children: [
                  Expanded(child: Text(title, style: AppType.title(p))),
                  IconButton(
                    tooltip: 'close'.tr,
                    onPressed: () => Navigator.pop(sheetContext),
                    icon: Icon(Icons.close_rounded, color: p.inkMuted),
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                child: builder(sheetContext),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class ModernSheetHandle extends StatelessWidget {
  const ModernSheetHandle({super.key});

  @override
  Widget build(BuildContext context) => Container(
    width: 40,
    height: 5,
    margin: const EdgeInsets.symmetric(vertical: 10),
    decoration: BoxDecoration(
      color: AppPalette.of(context).line,
      borderRadius: BorderRadius.circular(10),
    ),
  );
}

/// Labelled slider showing its current value.
class ModernSliderRow extends StatelessWidget {
  final String label;
  final double value;
  final double min;
  final double max;
  final int digits;
  final ValueChanged<double> onChanged;
  const ModernSliderRow({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    this.digits = 0,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: AppType.body(p))),
            Text(
              value.toStringAsFixed(digits),
              style: AppType.body(p).copyWith(color: p.accent),
            ),
          ],
        ),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          activeColor: p.accent,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
