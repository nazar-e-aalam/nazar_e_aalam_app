// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:nazar_e_alam/theme/app_design.dart';

InputDecoration zakatDecoration(
  BuildContext context, {
  String? label,
  String? hint,
}) {
  final p = AppPalette.of(context);
  OutlineInputBorder border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: width),
      );
  return InputDecoration(
    labelText: label,
    hintText: hint,
    isDense: true,
    filled: true,
    fillColor: p.surfaceAlt,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    enabledBorder: border(p.line),
    focusedBorder: border(p.accent, 1.5),
    errorBorder: border(p.danger),
    focusedErrorBorder: border(p.danger, 1.5),
  );
}

class ResultField extends StatelessWidget {
  final String labelText;
  final TextEditingController controllerValue;
  final bool readOnly;
  final bool large;
  final String? Function(String?)? validator;
  final Function(String?)? onSaved;

  const ResultField({
    required this.labelText,
    required this.controllerValue,
    super.key,
    required this.readOnly,
    this.large = false,
    this.validator,
    this.onSaved,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      readOnly: readOnly,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      controller: controllerValue,
      validator: validator,
      onSaved: onSaved,
      maxLines: large ? null : 1,
      style: large ? AppType.title(AppPalette.of(context)) : null,
      decoration: zakatDecoration(context, label: labelText),
    );
  }
}
