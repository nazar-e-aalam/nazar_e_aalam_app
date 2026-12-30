// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:nazar_e_alam/theme/modern_dark_theme.dart';
import 'package:nazar_e_alam/theme/modern_light_theme.dart';

/// Spacing on a 4-pt grid.
class AppSpace {
  AppSpace._();
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double huge = 32;
}

/// Corner radii. Cards use [lg], controls use [md], hero surfaces use [xl].
class AppRadius {
  AppRadius._();
  static const double sm = 10;
  static const double md = 14;
  static const double lg = 20;
  static const double xl = 28;

  static BorderRadius get smAll => BorderRadius.circular(sm);
  static BorderRadius get mdAll => BorderRadius.circular(md);
  static BorderRadius get lgAll => BorderRadius.circular(lg);
  static BorderRadius get xlAll => BorderRadius.circular(xl);
}

/// Resolved, brightness-aware colours for the current theme. Surfaces come
/// from the active theme (so classic and modern layouts both stay coherent);
/// ink and line colours come from the shared warm palette.
@immutable
class AppPalette {
  final bool dark;
  final Color accent;
  final Color accentDeep;
  final Color accentSoft;
  final Color bg;
  final Color surface;
  final Color surfaceAlt;
  final Color line;
  final Color ink;
  final Color inkMuted;
  final Color inkFaint;
  final Color danger;
  final Color success;
  final Color info;

  const AppPalette._({
    required this.dark,
    required this.accent,
    required this.accentDeep,
    required this.accentSoft,
    required this.bg,
    required this.surface,
    required this.surfaceAlt,
    required this.line,
    required this.ink,
    required this.inkMuted,
    required this.inkFaint,
    required this.danger,
    required this.success,
    required this.info,
  });

  factory AppPalette.of(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final accent = theme.primaryColor;
    return AppPalette._(
      dark: dark,
      accent: accent,
      accentDeep: dark
          ? AppColorModernDark.primaryColorDark
          : AppColorModern.primaryColorDark,
      accentSoft: dark
          ? accent.withValues(alpha: 0.16)
          : accent.withValues(alpha: 0.10),
      bg: theme.scaffoldBackgroundColor,
      surface: theme.cardColor,
      surfaceAlt: dark ? const Color(0xFF2A221B) : const Color(0xFFFFF1E2),
      line: dark ? const Color(0xFF3A2E24) : const Color(0xFFEFE3D3),
      ink: dark ? AppColorModernDark.textPrimary : AppColorModern.textPrimary,
      inkMuted: dark
          ? AppColorModernDark.textSecondary
          : AppColorModern.textSecondary,
      inkFaint: dark ? const Color(0xFF8A7D70) : const Color(0xFFA7A29B),
      danger: dark ? AppColorModernDark.errorColor : AppColorModern.errorColor,
      success: dark ? const Color(0xFF4CC38A) : const Color(0xFF1F9D68),
      info: dark ? const Color(0xFF6FA8FF) : const Color(0xFF3B6FD8),
    );
  }

  /// Hairline border used on every card so surfaces feel related.
  Border get hairline => Border.all(color: line, width: 1);

  /// Two-layer shadow: a tight contact shadow plus a wide ambient one.
  List<BoxShadow> get softShadow => [
    BoxShadow(
      color: Colors.black.withValues(alpha: dark ? 0.28 : 0.04),
      blurRadius: 2,
      offset: const Offset(0, 1),
    ),
    BoxShadow(
      color: Colors.black.withValues(alpha: dark ? 0.30 : 0.06),
      blurRadius: 24,
      offset: const Offset(0, 10),
    ),
  ];

  List<BoxShadow> accentGlow([double strength = 1]) => [
    BoxShadow(
      color: accent.withValues(alpha: 0.34 * strength),
      blurRadius: 22,
      offset: const Offset(0, 10),
    ),
  ];

  LinearGradient get accentGradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color.lerp(accent, Colors.white, 0.18)!, accent, accentDeep],
    stops: const [0, 0.55, 1],
  );
}

/// Type scale. Sizes are deliberately few; hierarchy comes from weight,
/// tracking and colour rather than from many different sizes.
class AppType {
  AppType._();

  static TextStyle eyebrow(AppPalette p) => TextStyle(
    color: p.accent,
    fontSize: 11,
    fontWeight: FontWeight.w800,
    letterSpacing: 1.8,
    height: 1.2,
  );

  static TextStyle display(AppPalette p) => TextStyle(
    color: p.ink,
    fontSize: 28,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.9,
    height: 1.12,
  );

  static TextStyle title(AppPalette p) => TextStyle(
    color: p.ink,
    fontSize: 17,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.2,
    height: 1.25,
  );

  static TextStyle body(AppPalette p) => TextStyle(
    color: p.ink,
    fontSize: 14.5,
    fontWeight: FontWeight.w500,
    height: 1.5,
  );

  static TextStyle muted(AppPalette p) => TextStyle(
    color: p.inkMuted,
    fontSize: 13.5,
    fontWeight: FontWeight.w500,
    height: 1.45,
  );

  static TextStyle caption(AppPalette p) => TextStyle(
    color: p.inkFaint,
    fontSize: 11.5,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.2,
  );
}
