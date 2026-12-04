// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nazar_e_alam/util/app_fonts.dart';
import 'package:nazar_e_alam/util/styles.dart';
import 'package:nazar_e_alam/helper/theme_helper.dart';
import 'package:nazar_e_alam/controller/home_layout_controller.dart';

void main() {
  test('all supported locales resolve to bundled families', () {
    const expected = {
      'en': 'Roboto',
      'sw': 'Roboto',
      'gu': 'AnekGujarati',
      'guj_IN': 'AnekGujarati',
      'hi': 'Hind',
      'hin': 'Hind',
      'ar-SA': 'PlaypenSansArabic',
      'ur': 'NotoNastaliqUrdu',
    };

    for (final entry in expected.entries) {
      expect(
        AppFonts.forLanguage(entry.key),
        entry.value,
        reason: 'Incorrect font for ${entry.key}',
      );
    }
  });

  test('legacy styles inherit the active family', () {
    expect(robotoRegular.fontFamily, isNull);
    expect(robotoRegular.fontWeight, FontWeight.w500);
    expect(robotoBold.fontWeight, FontWeight.w700);
  });

  test('all four themes retain colors and localize typography', () {
    for (final layout in [
      HomeLayoutController.classic,
      HomeLayoutController.modern,
    ]) {
      for (final dark in [false, true]) {
        final original = getAppTheme(layout, dark);
        final localized = AppFonts.localize(original, 'guj');

        final reason = 'Layout: $layout, dark: $dark';

        expect(
          localized.textTheme.bodyMedium?.fontFamily,
          'AnekGujarati',
          reason: reason,
        );

        expect(
          localized.primaryTextTheme.bodyMedium?.fontFamily,
          'AnekGujarati',
          reason: reason,
        );

        expect(
          localized.textTheme.bodyMedium?.fontWeight,
          FontWeight.w500,
          reason: reason,
        );

        expect(
          localized.textTheme.titleMedium?.fontWeight,
          FontWeight.w600,
          reason: reason,
        );

        final originalSize = original.textTheme.bodyMedium?.fontSize;

        final localizedSize = localized.textTheme.bodyMedium?.fontSize;

        if (originalSize == null) {
          expect(localizedSize, isNull, reason: reason);
        } else {
          expect(
            localizedSize,
            closeTo(originalSize * 1.06, 0.001),
            reason: reason,
          );
        }

        expect(localized.colorScheme, original.colorScheme);
        expect(localized.brightness, original.brightness);
      }
    }
  });

  test('explicit font sizes are scaled correctly', () {
    final original = ThemeData(
      textTheme: const TextTheme(bodyMedium: TextStyle(fontSize: 16)),
    );

    final localized = AppFonts.localize(original, 'guj');

    expect(localized.textTheme.bodyMedium?.fontSize, closeTo(16 * 1.06, 0.001));
  });

  test('obsolete Quran preferences migrate safely', () {
    expect(AppFonts.normalizeQuranFont('Scheherazade New'), 'AmiriQuran');

    expect(AppFonts.normalizeQuranFont(null), 'AmiriQuran');

    expect(AppFonts.normalizeQuranFont('Amiri'), 'Amiri');
    expect(AppFonts.normalizeQuranFont('AmiriQuran'), 'AmiriQuran');
  });
}
