// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nazar_e_alam/controller/home_layout_controller.dart';
import 'package:nazar_e_alam/theme/app_motion.dart';
import 'package:nazar_e_alam/theme/dark_theme.dart';
import 'package:nazar_e_alam/theme/light_theme.dart';
import 'package:nazar_e_alam/theme/modern_dark_theme.dart';
import 'package:nazar_e_alam/theme/modern_light_theme.dart';

final Map<String, ThemeData> _themes = <String, ThemeData>{};

/// One component language for all four variants (classic/modern x light/dark).
/// Cards, inputs, buttons, dialogs and sheets are styled here, so screens that
/// use plain Material widgets still match the shared Modern* components.
ThemeData getAppTheme(String layout, bool isDark) =>
    _themes.putIfAbsent('$layout-$isDark', () => _build(layout, isDark));

ThemeData _build(String layout, bool isDark) {
  final isClassic = layout == HomeLayoutController.classic;

  final base = isClassic
      ? (isDark ? dark : light)
      : (isDark ? modernDark : modernLight);

  final accent = base.primaryColor;
  final card = base.cardColor;
  final line = isDark ? const Color(0xFF3A2E24) : const Color(0xFFEFE3D3);
  final ink = isDark ? const Color(0xFFFFF4E8) : const Color(0xFF1A1A1A);
  final muted = isDark ? const Color(0xFFC9B8A6) : const Color(0xFF6B5E52);
  final soft = accent.withValues(alpha: isDark ? 0.16 : 0.09);
  final radius = isClassic ? 14.0 : 20.0;
  final control = BorderRadius.circular(isClassic ? 12 : 16);
  final controlShape = RoundedRectangleBorder(borderRadius: control);

  OutlineInputBorder input(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: control,
        borderSide: BorderSide(color: color, width: width),
      );

  return base.copyWith(
    // One page-transition language for every screen, in both layouts.
    pageTransitionsTheme: AppMotion.pageTransitions,
    colorScheme: base.colorScheme.copyWith(
      surface: card,
      onSurface: ink,
      onSurfaceVariant: muted,
      outlineVariant: line,
    ),
    dividerColor: line,
    splashColor: accent.withValues(alpha: 0.08),
    highlightColor: accent.withValues(alpha: 0.05),
    dividerTheme: DividerThemeData(color: line, thickness: 1),
    appBarTheme: AppBarTheme(
      backgroundColor: isDark ? card : accent,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      systemOverlayStyle: SystemUiOverlayStyle.light,
    ),
    cardTheme: CardThemeData(
      color: card,
      elevation: 0,
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: BorderSide(color: line),
      ),
    ),
    listTileTheme: ListTileThemeData(iconColor: accent),
    expansionTileTheme: ExpansionTileThemeData(
      iconColor: accent,
      textColor: ink,
      collapsedTextColor: ink,
      collapsedIconColor: muted,
      shape: const Border(),
      collapsedShape: const Border(),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: card,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: input(line),
      enabledBorder: input(line),
      focusedBorder: input(accent, 1.6),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: accent,
        foregroundColor: Colors.white,
        minimumSize: const Size(64, 46),
        shape: controlShape,
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: accent,
        foregroundColor: Colors.white,
        elevation: 0,
        minimumSize: const Size(64, 46),
        shape: controlShape,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: accent,
        side: BorderSide(color: accent.withValues(alpha: 0.45)),
        minimumSize: const Size(64, 46),
        shape: controlShape,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: accent,
        shape: controlShape,
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: soft,
      selectedColor: accent.withValues(alpha: isDark ? 0.42 : 0.26),
      shape: StadiumBorder(side: BorderSide(color: line)),
      labelStyle: TextStyle(color: ink, fontWeight: FontWeight.w600),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: card,
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius + 4),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: card,
      modalBackgroundColor: card,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(color: card, shape: controlShape),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: accent,
      linearTrackColor: accent.withValues(alpha: 0.12),
    ),
    sliderTheme: base.sliderTheme.copyWith(
      activeTrackColor: accent,
      thumbColor: accent,
      inactiveTrackColor: accent.withValues(alpha: 0.18),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? accent : null,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? accent.withValues(alpha: 0.45)
            : null,
      ),
    ),
  );
}
