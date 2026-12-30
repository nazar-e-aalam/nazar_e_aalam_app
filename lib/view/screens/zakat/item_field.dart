// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nazar_e_alam/theme/app_design.dart';
import 'package:nazar_e_alam/view/screens/zakat/result_field.dart';

/// A labelled amount input of the zakat calculator.
class ItemField extends StatelessWidget {
  final String fieldName;
  final TextEditingController controllerValue;

  const ItemField({
    required this.fieldName,
    required this.controllerValue,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(fieldName, style: AppType.body(AppPalette.of(context))),
        const SizedBox(height: 6),
        TextFormField(
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textInputAction: TextInputAction.next,
          controller: controllerValue,
          decoration: zakatDecoration(context, hint: 'amount'.tr),
        ),
      ],
    );
  }
}
