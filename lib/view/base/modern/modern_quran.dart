// ignore_for_file: deprecated_member_use
// Reading surfaces shared by the online and offline Quran screens.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nazar_e_alam/controller/quran_milestone_controller.dart';
import 'package:nazar_e_alam/controller/quran_settings_controller.dart';
import 'package:nazar_e_alam/theme/app_design.dart';
import 'package:nazar_e_alam/util/app_constants.dart';
import 'package:nazar_e_alam/util/images.dart';
import 'package:nazar_e_alam/view/base/custom_snackbar.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';
import 'package:nazar_e_alam/view/base/modern/modern_local_entry.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import 'package:share_plus/share_plus.dart';

/// The page frame artwork is light, so the ink stays dark in both themes.
const quranPaperInk = Color(0xFF1F1B16);

/// One mushaf page: the Arabic text inside the frame, with its page number
/// and an [action] (usually the bookmark button).
class QuranPaperPage extends StatelessWidget {
  final String text;
  final String pageNumber;
  final String highlight;
  final Widget action;
  const QuranPaperPage({
    super.key,
    required this.text,
    required this.pageNumber,
    this.highlight = '',
    required this.action,
  });

  @override
  Widget build(BuildContext context) {
    final settings = Get.find<SettingsController>();
    return Obx(() {
      final size = settings.arabicFontSize.value;
      final style = settings.selectedArabicFont.copyWith(
        fontSize: size,
        color: quranPaperInk,
        height: 1.9,
      );
      final spans = <TextSpan>[];
      if (highlight.isEmpty) {
        spans.add(TextSpan(text: text));
      } else {
        final parts = text.split(highlight);
        for (var i = 0; i < parts.length; i++) {
          if (i > 0) {
            spans.add(
              TextSpan(
                text: highlight,
                style: const TextStyle(
                  color: Colors.redAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
            );
          }
          spans.add(TextSpan(text: parts[i]));
        }
      }
      return Container(
        width: double.infinity,
        padding: EdgeInsets.all(size <= 25 ? 15 : 30),
        decoration: const BoxDecoration(
          color: Color(0xFFFFFBF0),
          image: DecorationImage(
            image: AssetImage(Images.Quran_Frame),
            fit: BoxFit.fill,
          ),
        ),
        child: Column(
          children: [
            SelectableText.rich(
              TextSpan(style: style, children: spans),
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Expanded(child: SizedBox()),
                Expanded(
                  child: Text(
                    pageNumber,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: quranPaperInk),
                  ),
                ),
                Expanded(child: action),
              ],
            ),
          ],
        ),
      );
    });
  }
}

/// Outlines the place the reader came back to; fades away when [active] ends.
class QuranGlow extends StatelessWidget {
  final bool active;
  final Widget child;
  const QuranGlow({super.key, required this.active, required this.child});

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 700),
      foregroundDecoration: BoxDecoration(
        borderRadius: ModernStyle.borderRadius,
        color: p.accent.withValues(alpha: active ? 0.10 : 0),
        border: Border.all(
          color: p.accent.withValues(alpha: active ? 1 : 0),
          width: 2.5,
        ),
      ),
      child: child,
    );
  }
}

/// First row that is really visible, not just a sliver at the top edge.
ItemPosition? _topRow(ItemPositionsListener listener) {
  ItemPosition? top;
  for (final position in listener.itemPositions.value) {
    if (position.itemTrailingEdge <= 0.08) continue;
    if (top == null || position.index < top.index) top = position;
  }
  return top;
}

/// Saves the reading place shortly after the list stops moving (and once more
/// if the reader leaves before that), and ticks every second while the reader
/// is on screen so that reading time can be counted.
mixin _PlaceKeeper<T extends StatefulWidget> on State<T> {
  final positions = ItemPositionsListener.create();
  Timer? _saveTimer;
  Timer? _clock;
  QuranPlace? _pending;

  /// Seconds each row has been on screen.
  final Map<int, int> _seen = {};

  /// The place shown right now, or null when it cannot be told.
  QuranPlace? currentPlace();

  /// Called once a second while the reader is visible.
  void onSecond();

  /// Called whenever the list moves.
  void onMoved() {}

  /// Adds a second to [index] and returns its total.
  int addSecond(int index) => _seen[index] = (_seen[index] ?? 0) + 1;

  @override
  void initState() {
    super.initState();
    positions.itemPositions.addListener(_moved);
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      final state = WidgetsBinding.instance.lifecycleState;
      // Not while the app is away or a sheet or dialog covers the text.
      if (!mounted ||
          (state != null && state != AppLifecycleState.resumed) ||
          ModalRoute.of(context)?.isCurrent == false) {
        return;
      }
      onSecond();
    });
  }

  void _moved() {
    if (!mounted) return;
    onMoved();
    final place = currentPlace();
    if (place == null) return;
    _pending = place;
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 250), _save);
  }

  void _save() {
    final place = _pending;
    _pending = null;
    if (place != null) {
      Get.find<QuranMilestoneController>().recordPlace(place);
    }
  }

  @override
  void dispose() {
    positions.itemPositions.removeListener(_moved);
    _saveTimer?.cancel();
    _clock?.cancel();
    // After this frame: listeners may not be rebuilt while the tree is locked.
    Future.microtask(_save);
    super.dispose();
  }
}

/// How much of the screen a row covers, 0 to 1.
double _screenShare(ItemPosition p) =>
    p.itemTrailingEdge.clamp(0.0, 1.0) - p.itemLeadingEdge.clamp(0.0, 1.0);

int _number(Object? value) => int.tryParse('$value') ?? 0;

/// Lazy list of mushaf pages which remembers where reading stopped.
class QuranPageList extends StatefulWidget {
  final int surahId;
  final String surahName;
  final int pageCount;
  final int initialPage;
  final double initialAlign;
  final bool online;

  /// Highlights [initialPage] for a few seconds.
  final bool flash;

  /// The `chapterInfo` pages, used to count what has been read.
  final List<dynamic> pages;
  final Widget Function(BuildContext, int) pageBuilder;
  const QuranPageList({
    super.key,
    required this.surahId,
    required this.surahName,
    required this.pageCount,
    this.initialPage = 0,
    this.initialAlign = 0,
    this.online = false,
    this.flash = false,
    required this.pages,
    required this.pageBuilder,
  });

  @override
  State<QuranPageList> createState() => _QuranPageListState();
}

class _QuranPageListState extends State<QuranPageList>
    with _PlaceKeeper<QuranPageList> {
  late final int _initial = widget.initialPage.clamp(0, widget.pageCount - 1);
  late bool _flash = widget.flash;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (_flash) {
      _timer = Timer(const Duration(seconds: 4), () {
        if (mounted) setState(() => _flash = false);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  /// Seconds on a page before it counts as read.
  static const _secondsPerPage = 10;

  /// Pages whose last line has been on screen.
  final Set<int> _reachedEnd = {};
  final Set<int> _counted = {};

  @override
  void onMoved() {
    for (final p in positions.itemPositions.value) {
      if (p.itemTrailingEdge <= 1.05 && p.itemTrailingEdge > 0.15) {
        _reachedEnd.add(p.index);
      }
    }
  }

  @override
  void onSecond() {
    onMoved();
    for (final p in positions.itemPositions.value) {
      final index = p.index;
      if (index >= widget.pages.length || _screenShare(p) < 0.3) continue;
      if (addSecond(index) < _secondsPerPage ||
          !_reachedEnd.contains(index) ||
          !_counted.add(index)) {
        continue;
      }
      final dynamic page = widget.pages[index];
      final number = _number(page.pageNumber);
      Get.find<QuranMilestoneController>()
        ..markAyahs(widget.surahId, [
          for (final dynamic verse in page.pageVerses ?? const [])
            _number(verse.versesNumber),
        ])
        ..markPage(widget.surahId, number > 0 ? number : index + 1);
    }
  }

  @override
  QuranPlace? currentPlace() {
    final top = _topRow(positions);
    if (top == null) return null;
    return QuranPlace(
      surah: widget.surahId,
      name: widget.surahName,
      tab: 0,
      page: top.index,
      align: top.itemLeadingEdge,
      online: widget.online,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bismillah = widget.surahId != 1 && widget.surahId != 9;
    return ScrollablePositionedList.builder(
      itemPositionsListener: positions,
      initialScrollIndex: _initial,
      initialAlignment: widget.initialAlign,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      itemCount: widget.pageCount,
      itemBuilder: (context, index) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          children: [
            if (index == 0 && bismillah) const QuranBismillahCard(),
            QuranGlow(
              active: _flash && index == _initial,
              child: widget.pageBuilder(context, index),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bismillah banner shown above a surah.
class QuranBismillahCard extends StatelessWidget {
  const QuranBismillahCard({super.key});

  @override
  Widget build(BuildContext context) => const ModernCard(
    framed: true,
    focus: false,
    padding: EdgeInsets.fromLTRB(12, 14, 12, 0),
    child: SizedBox(width: double.infinity, child: ModernBismillah()),
  );
}

/// Ayah with translation, number and share button.
class QuranVerseCard extends StatelessWidget {
  final String arabic;
  final String translation;
  final String number;
  final String surahName;
  final int surahId;
  final bool online;
  const QuranVerseCard({
    super.key,
    this.online = false,
    required this.surahId,
    required this.arabic,
    required this.translation,
    required this.number,
    required this.surahName,
  });

  @override
  Widget build(BuildContext context) {
    final settings = Get.find<SettingsController>();
    final p = AppPalette.of(context);
    return ModernCard(
      framed: true,
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(16),
      // Reading text stays sharp right to the edges.
      focus: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Obx(
            () => SelectableText(
              arabic,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              style: userArabicStyle(
                context,
                size: settings.arabicFontSize.value,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Obx(
            () => SelectableText(
              translation,
              style: AppType.body(p)
                  .copyWith(fontSize: settings.translateFontSize.value),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              ModernIconBadge(label: number, size: 36),
              const Spacer(),
              Obx(() {
                final places = Get.find<QuranMilestoneController>();
                final ayah = int.tryParse(number) ?? 0;
                final saved = places.isSaved(surahId, ayah);
                return IconButton(
                  onPressed: () {
                    final now = places.toggleSaved(
                      QuranPlace(
                        surah: surahId,
                        name: surahName,
                        tab: 1,
                        ayah: ayah,
                        online: online,
                      ),
                    );
                    showCustomSnackBar(
                      modernText(
                        now
                            ? const [
                                'Ayah saved. Continue from Home.',
                                'आयत सेव हो गई। होम से जारी रखें।',
                                'આયત સેવ થઈ. હોમથી ચાલુ રાખો.',
                                'آیت محفوظ ہو گئی۔ ہوم سے جاری رکھیں۔',
                                'تم حفظ الآية. تابع من الرئيسية.',
                                'Aya imehifadhiwa. Endelea kutoka Mwanzo.',
                              ]
                            : const [
                                'Saved ayah removed',
                                'सेव की गई आयत हटाई गई',
                                'સેવ કરેલી આયત દૂર કરી',
                                'محفوظ آیت ہٹا دی گئی',
                                'تمت إزالة الآية المحفوظة',
                                'Aya iliyohifadhiwa imeondolewa',
                              ],
                      ),
                      isError: false,
                    );
                  },
                  icon: Icon(
                    saved
                        ? Icons.bookmark_added_rounded
                        : Icons.bookmark_add_outlined,
                    color: p.accent,
                  ),
                );
              }),
              Builder(
                builder: (buttonContext) => IconButton(
                  onPressed: () {
                    final box = buttonContext.findRenderObject() as RenderBox;
                    Share.share(
                      'Arabic Ayah: $arabic\n\n'
                      'Translation: $translation\n\n'
                      'Sura Name: $surahName\n'
                      'Ayah Number: $number\n'
                      'Powered By: ${AppConstants.APP_NAME}',
                      sharePositionOrigin:
                          box.localToGlobal(Offset.zero) & box.size,
                    );
                  },
                  icon: Icon(Icons.share_rounded, color: p.accent),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Flat, lazily built ayah list: long surahs only build what is on screen.
/// It remembers where reading stopped.
class QuranVerseList extends StatefulWidget {
  final int? surahId;
  final String surahName;

  /// The `chapterInfo` pages of a surah detail model.
  final List<dynamic> pages;

  /// Scrolls to this ayah and highlights it for a few seconds.
  final int? resumeAyah;
  final double resumeAlign;
  final bool online;
  const QuranVerseList({
    super.key,
    required this.surahId,
    required this.surahName,
    required this.pages,
    this.resumeAyah,
    this.resumeAlign = 0,
    this.online = false,
  });

  @override
  State<QuranVerseList> createState() => _QuranVerseListState();
}

class _QuranVerseListState extends State<QuranVerseList>
    with _PlaceKeeper<QuranVerseList> {
  Timer? _timer;
  bool _flash = false;
  int _initial = 0;
  double _align = 0;

  int get _head => widget.surahId != 1 && widget.surahId != 9 ? 1 : 0;

  // A page number is a String entry, an ayah is the verse model.
  late List<Object?> _rows = _flatten();

  List<Object?> _flatten() => [
    for (final page in widget.pages) ...[
      ...?page.pageVerses,
      '${page.pageNumber}',
    ],
  ];

  static int _ayahOf(Object? row) {
    if (row == null || row is String) return 0;
    final dynamic verse = row;
    return int.tryParse('${verse.versesNumber}') ?? 0;
  }

  @override
  void initState() {
    super.initState();
    final target = widget.resumeAyah ?? 0;
    if (target > 0) {
      final found = _rows.indexWhere((row) => _ayahOf(row) == target);
      if (found >= 0) {
        _align = widget.resumeAlign;
        // With no exact line, the first ayah keeps the Bismillah in view.
        _initial = found == 0 && _align == 0 ? 0 : found + _head;
        _flash = true;
        _timer = Timer(const Duration(seconds: 4), () {
          if (mounted) setState(() => _flash = false);
        });
      }
    }
  }

  @override
  void didUpdateWidget(QuranVerseList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.pages, widget.pages)) _rows = _flatten();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  /// Seconds on an ayah before it counts as read.
  static const _secondsPerAyah = 3;

  @override
  void onSecond() {
    final surah = widget.surahId;
    if (surah == null) return;
    final places = Get.find<QuranMilestoneController>();
    for (final p in positions.itemPositions.value) {
      final i = p.index - _head;
      if (i < 0 || i >= _rows.length) continue;
      final ayah = _ayahOf(_rows[i]);
      if (ayah == 0) continue;
      final height = p.itemTrailingEdge - p.itemLeadingEdge;
      final share = _screenShare(p);
      // Mostly visible, or a long ayah filling half the screen.
      if (height <= 0 || (share / height < 0.6 && share < 0.5)) continue;
      if (addSecond(i) != _secondsPerAyah) continue;
      places.markAyahs(surah, [ayah]);
      _countPage(places, surah, i);
    }
  }

  /// Counts the page holding row [index] once all of its ayahs are read.
  void _countPage(QuranMilestoneController places, int surah, int index) {
    var start = index;
    while (start > 0 && _rows[start - 1] is! String) {
      start--;
    }
    var end = index;
    while (end < _rows.length && _rows[end] is! String) {
      if (!places.readToday(surah, _ayahOf(_rows[end]))) return;
      end++;
    }
    for (var i = start; i < index; i++) {
      if (!places.readToday(surah, _ayahOf(_rows[i]))) return;
    }
    if (end < _rows.length) places.markPage(surah, _number(_rows[end]));
  }

  /// The first ayah at or after the top of the screen.
  @override
  QuranPlace? currentPlace() {
    final surah = widget.surahId;
    final top = _topRow(positions);
    if (surah == null || top == null) return null;
    final head = _head;
    for (
      var i = (top.index - head).clamp(0, _rows.length);
      i < _rows.length;
      i++
    ) {
      final ayah = _ayahOf(_rows[i]);
      if (ayah == 0) continue;
      var align = 0.0;
      for (final position in positions.itemPositions.value) {
        if (position.index == i + head) align = position.itemLeadingEdge;
      }
      return QuranPlace(
        surah: surah,
        name: widget.surahName,
        tab: 1,
        ayah: ayah,
        align: align,
        online: widget.online,
      );
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final rows = _rows;
    final head = _head;

    return ScrollablePositionedList.builder(
      itemPositionsListener: positions,
      initialScrollIndex: _initial,
      initialAlignment: _align,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      itemCount: rows.length + head,
      itemBuilder: (context, index) {
        if (index < head) return const QuranBismillahCard();
        final row = rows[index - head];
        if (row is String) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              row,
              textAlign: TextAlign.center,
              style: AppType.caption(AppPalette.of(context)),
            ),
          );
        }
        final dynamic verse = row;
        final card = QuranVerseCard(
          surahId: widget.surahId ?? 0,
          online: widget.online,
          arabic: verse.arabicName.toString(),
          translation: verse.translatedName.toString(),
          number: verse.versesNumber.toString(),
          surahName: widget.surahName,
        );
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: QuranGlow(
            active: _flash && _ayahOf(row) == widget.resumeAyah,
            child: card,
          ),
        );
      },
    );
  }
}
