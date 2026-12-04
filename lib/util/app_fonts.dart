// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Bundled font family names; keep in sync with pubspec.yaml.
class AppFonts {
  AppFonts._();

  static const english = 'Roboto';
  static const gujarati = 'AnekGujarati';
  static const hindi = 'Hind';
  static const arabic = 'PlaypenSansArabic';
  static const urdu = 'NotoNastaliqUrdu';
  static const traditionalArabic = 'Amiri';
  static const quran = 'AmiriQuran';

  static const fallback = [
    english,
    gujarati,
    hindi,
    arabic,
    urdu,
    traditionalArabic,
  ];

  static const quranChoices = [quran, traditionalArabic];

  static String forLanguage(String code) {
    final language = code.toLowerCase().replaceAll('-', '_').split('_').first;
    return switch (language) {
      'gu' || 'guj' => gujarati,
      'hi' || 'hin' => hindi,
      'ar' => arabic,
      'ur' => urdu,
      _ => english,
    };
  }

  static List<String> fallbackFor(String primary) =>
      fallback.where((family) => family != primary).toList(growable: false);

  static String normalizeQuranFont(String? saved) =>
      quranChoices.contains(saved) ? saved! : quran;

  static TextTheme _readableTheme(TextTheme source, String family) {
    final fallback = fallbackFor(family);

    const double sizeFactor = 1.06;

    final bodyWeight = family == urdu ? FontWeight.w400 : FontWeight.w500;

    final titleWeight = family == urdu ? FontWeight.w400 : FontWeight.w600;

    final headingWeight = family == urdu ? FontWeight.w400 : FontWeight.w700;

    TextStyle? resolve(TextStyle? style, FontWeight weight) {
      if (style == null) {
        return null;
      }

      final size = style.fontSize;

      return style.copyWith(
        fontFamily: family,
        fontFamilyFallback: fallback,
        fontWeight: weight,
        fontSize: size == null ? null : size * sizeFactor,
      );
    }

    return source.copyWith(
      bodySmall: resolve(source.bodySmall, bodyWeight),
      bodyMedium: resolve(source.bodyMedium, bodyWeight),
      bodyLarge: resolve(source.bodyLarge, bodyWeight),

      labelSmall: resolve(source.labelSmall, bodyWeight),
      labelMedium: resolve(source.labelMedium, titleWeight),
      labelLarge: resolve(source.labelLarge, titleWeight),

      titleSmall: resolve(source.titleSmall, titleWeight),
      titleMedium: resolve(source.titleMedium, titleWeight),
      titleLarge: resolve(source.titleLarge, titleWeight),

      headlineSmall: resolve(source.headlineSmall, headingWeight),
      headlineMedium: resolve(source.headlineMedium, headingWeight),
      headlineLarge: resolve(source.headlineLarge, headingWeight),

      displaySmall: resolve(source.displaySmall, headingWeight),
      displayMedium: resolve(source.displayMedium, headingWeight),
      displayLarge: resolve(source.displayLarge, headingWeight),
    );
  }

  static ThemeData localize(ThemeData theme, String languageCode) {
    final family = forLanguage(languageCode);
    return theme.copyWith(
      textTheme: _readableTheme(theme.textTheme, family),
      primaryTextTheme: _readableTheme(theme.primaryTextTheme, family),
    );
  }
}
