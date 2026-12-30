import 'package:nazar_e_alam/view/base/modern/modern_components.dart';

/// Ayah counts of the 114 surahs and where each of the 30 paras begins.
class QuranReadingData {
  QuranReadingData._();

  static const ayahCounts = [
    7, 286, 200, 176, 120, 165, 206, 75, 129, 109, 123, 111, 43, 52, 99, 128, //
    111, 110, 98, 135, 112, 78, 118, 64, 77, 227, 93, 88, 69, 60, 34, 30, 73,
    54, 45, 83, 182, 88, 75, 85, 54, 53, 89, 59, 37, 35, 38, 29, 18, 45, 60,
    49, 62, 55, 78, 96, 29, 22, 24, 13, 14, 11, 11, 18, 12, 12, 30, 52, 52,
    44, 28, 28, 20, 56, 40, 31, 50, 40, 46, 42, 29, 19, 36, 25, 22, 17, 19,
    26, 30, 20, 15, 21, 11, 8, 8, 19, 5, 8, 8, 11, 11, 8, 3, 9, 5, 4, 7, 3,
    6, 3, 5, 4, 5, 6,
  ];

  static const paraStarts = [
    (1, 1), (2, 142), (2, 253), (3, 93), (4, 24), (4, 148), (5, 82), //
    (6, 111), (7, 88), (8, 41), (9, 93), (11, 6), (12, 53), (15, 1), (17, 1),
    (18, 75), (21, 1), (23, 1), (25, 21), (27, 56), (29, 46), (33, 31),
    (36, 28), (39, 32), (41, 47), (46, 1), (51, 31), (58, 1), (67, 1), (78, 1),
  ];

  static final List<int> _before = () {
    var sum = 0;
    return [
      for (final count in ayahCounts) (sum += count) - count,
    ];
  }();

  static const total = 6236;

  /// Position of an ayah in the whole Quran, from 0; -1 if out of range.
  static int index(int surah, int ayah) {
    if (surah < 1 || surah > 114) return -1;
    if (ayah < 1 || ayah > ayahCounts[surah - 1]) return -1;
    return _before[surah - 1] + ayah - 1;
  }

  /// Para number 1 to 30.
  static int paraOf(int surah, int ayah) {
    var para = 1;
    for (var i = 0; i < paraStarts.length; i++) {
      final (s, a) = paraStarts[i];
      if (surah > s || (surah == s && ayah >= a)) para = i + 1;
    }
    return para;
  }

  /// First and one-past-last ayah index of a para (1 to 30).
  static (int, int) paraRange(int para) {
    final (s, a) = paraStarts[para - 1];
    if (para == 30) return (index(s, a), total);
    final (ns, na) = paraStarts[para];
    return (index(s, a), index(ns, na));
  }
}

String get paraWord => modernText(const [
  'Para',
  'पारा',
  'પારા',
  'پارہ',
  'جزء',
  'Juzuu',
]);

String get paraListTitle => modernText(const [
  'Paras',
  'पारे',
  'પારા',
  'پارے',
  'الأجزاء',
  'Juzuu',
]);
