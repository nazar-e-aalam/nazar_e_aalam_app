// ignore_for_file: deprecated_member_use
import 'package:nazar_e_alam/view/base/modern/page_language.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../controller/dua_book_controller.dart';
import '../../../data/model/dua_book_model.dart';
import '../../../theme/app_design.dart';
import '../../base/modern/modern_components.dart';

class DuaBookScreen extends StatefulWidget {
  final bool? appBackButton;
  final bool modern;
  const DuaBookScreen({super.key, this.appBackButton, this.modern = false});
  @override
  State<DuaBookScreen> createState() => _DuaBookScreenState();
}

class _DuaBookScreenState extends State<DuaBookScreen> {
  static const int pageCount = 28;
  final c = DuaBookController();
  PageController? pager;
  final counts = <String, int>{};
  List<DuaItem> items = [];
  final byPage = <int, List<DuaItem>>{};
  SharedPreferences? prefs;
  String lang = 'en';
  int page = 1;
  bool ready = false;
  String get pageWord =>
      modernText(const ['Page', 'पेज', 'પેજ', 'صفحہ', 'صفحة', 'Ukurasa']);

  @override
  void initState() {
    super.initState();
    lang = duaLanguage(Get.locale?.languageCode);
    load();
  }

  Future<void> load() async {
    await c.load();
    if (!mounted) return;
    prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    lang = PageLanguage.of('dua_book');
    page = (prefs!.getInt('dua_book_reader_page') ?? 1)
        .clamp(1, pageCount)
        .toInt();
    items = c.book?.sections.expand((s) => s.items).toList() ?? <DuaItem>[];
    byPage.clear();
    for (final item in items) {
      byPage.putIfAbsent(pages(item).first, () => []).add(item);
    }
    pager?.dispose();
    pager = PageController(initialPage: page - 1);
    setState(() => ready = true);
  }

  void changed(int index) {
    setState(() => page = index + 1);
    prefs?.setInt('dua_book_reader_page', page);
  }

  void jump(int p) {
    if (pager?.hasClients ?? false) pager!.jumpToPage(p - 1);
  }

  void turn(int delta) {
    pager?.animateToPage(
      page - 1 + delta,
      duration: AppMotion.base,
      curve: AppMotion.standard,
    );
  }

  @override
  void dispose() {
    pager?.dispose();
    c.dispose();
    super.dispose();
  }

  List<int> pages(DuaItem i) => (i.data['source_pages'] as List).cast<int>();

  Future<void> navigate({bool saved = false}) async {
    String query = '';
    final selected = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, update) {
            final browsing = !saved && query.isEmpty;
            final found = browsing
                ? const <DuaItem>[]
                : items
                      .where(
                        (i) =>
                            (!saved || c.bookmarks.contains(i.id)) &&
                            (query.isEmpty ||
                                i.matches(query) ||
                                pages(i).any((p) => p.toString() == query)),
                      )
                      .toList();
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.viewInsetsOf(ctx).bottom,
              ),
              child: SafeArea(
                child: SizedBox(
                  height: MediaQuery.sizeOf(ctx).height * .72,
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: TextFormField(
                          initialValue: query,
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.search_rounded),
                            hintText: modernText(const [
                              'Search book or page',
                              'किताब या पेज खोजें',
                              'કિતાબ અથવા પેજ શોધો',
                              'کتاب یا صفحہ تلاش کریں',
                              'ابحث في الكتاب أو الصفحة',
                              'Tafuta kitabu au ukurasa',
                            ]),
                          ),
                          onChanged: (v) =>
                              update(() => query = v.trim().toLowerCase()),
                        ),
                      ),
                      Expanded(
                        child: ListView.builder(
                          itemCount: browsing ? pageCount : found.length,
                          itemBuilder: (_, index) {
                            if (browsing) {
                              return ListTile(
                                leading: ModernIconBadge(
                                  label: '${index + 1}',
                                  size: 36,
                                  filled: page == index + 1,
                                ),
                                title: Text('$pageWord ${index + 1}'),
                                onTap: () => Navigator.pop(ctx, index + 1),
                              );
                            }
                            final i = found[index];
                            return ListTile(
                              title: Text(
                                i.title(lang).isNotEmpty
                                    ? i.title(lang)
                                    : i.recitation
                                    ? i.arabic
                                    : i.text(lang),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: Text('$pageWord ${pages(i).join('–')}'),
                              onTap: () => Navigator.pop(ctx, pages(i).first),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
    if (mounted && selected != null) jump(selected);
  }

  Widget paragraph(String value, {bool arabic = false, bool heading = false}) {
    final p = AppPalette.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SelectableText(
        value,
        textDirection: arabic ? TextDirection.rtl : duaDirection(lang),
        textAlign: arabic || heading ? TextAlign.center : TextAlign.start,
        style: TextStyle(
          color: heading ? p.accent : p.ink,
          fontSize: arabic
              ? c.fontSize
              : heading
              ? 19
              : 17,
          height: arabic ? 1.9 : 1.65,
          fontWeight: heading ? FontWeight.w700 : FontWeight.normal,
        ),
      ),
    );
  }

  Widget block(DuaItem i) {
    final p = AppPalette.of(context);
    final title = i.title(lang);
    final repeat = i.repeat ?? 0;
    final count = counts[i.id] ?? 0;
    final done = repeat > 0 && count >= repeat;
    final marked = c.bookmarks.contains(i.id);
    return ModernCard(
      framed: true,
      highlighted: done,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (pages(i).length > 1)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                '$pageWord ${pages(i).join('–')}',
                style: AppType.caption(p),
              ),
            ),
          if (title.isNotEmpty) paragraph(title, heading: true),
          if (i.recitation) ...[
            if (i.arabic.isNotEmpty) paragraph(i.arabic, arabic: true),
            if (i.pronunciation(lang).isNotEmpty)
              paragraph(i.pronunciation(lang)),
            if (i.meaning(lang).isNotEmpty) paragraph(i.meaning(lang)),
          ] else if (i.text(lang).isNotEmpty)
            paragraph(i.text(lang), heading: i.type == 'subheading'),
          for (final ref
              in (i.data['references'] as List? ?? []).whereType<Map>())
            Text(
              '${ref['source'] ?? ''} ${ref['reference_number'] ?? ''}'.trim(),
              style: AppType.caption(p),
            ),
          Row(
            children: [
              if (i.recitation && repeat > 0)
                FilledButton.tonalIcon(
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    setState(() => counts[i.id] = done ? 0 : count + 1);
                  },
                  icon: AnimatedSwitcher(
                    duration: AppMotion.fast,
                    child: Icon(
                      done ? Icons.restart_alt_rounded : Icons.add_rounded,
                      key: ValueKey(done),
                    ),
                  ),
                  label: Text('$count / $repeat'),
                ),
              const Spacer(),
              IconButton(
                tooltip: 'Bookmark',
                icon: AnimatedSwitcher(
                  duration: AppMotion.fast,
                  transitionBuilder: (child, animation) =>
                      ScaleTransition(scale: animation, child: child),
                  child: Icon(
                    marked
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    key: ValueKey(marked),
                    color: p.accent,
                  ),
                ),
                onPressed: () async {
                  await c.toggle(i.id);
                  if (mounted) setState(() {});
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget bookPage(int number) {
    final p = AppPalette.of(context);
    final rows = byPage[number] ?? const <DuaItem>[];
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          key: PageStorageKey<int>(number),
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          children: [
            if (number == 1)
              ModernHero(
                icon: Icons.menu_book_rounded,
                title: c.book!.title(lang),
              ),
            for (var i = 0; i < rows.length; i++)
              Reveal(index: i, enabled: i < 4, child: block(rows[i])),
            if (rows.isEmpty)
              ModernCard(
                framed: true,
                child: Text(
                  modernText(const [
                    'Content continues from the preceding page.',
                    'सामग्री पिछले पेज से जारी है।',
                    'લખાણ પાછલા પેજથી ચાલુ છે.',
                    'مواد پچھلے صفحے سے جاری ہے۔',
                    'المحتوى متصل بالصفحة السابقة.',
                    'Maudhui yanaendelea kutoka ukurasa uliotangulia.',
                  ]),
                  style: AppType.muted(p),
                ),
              ),
            Center(child: Text('— $number —', style: AppType.caption(p))),
          ],
        ),
      ),
    );
  }

  Widget toolbar() {
    final p = AppPalette.of(context);
    return Container(
      color: p.surface,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          TextButton.icon(
            onPressed: navigate,
            icon: const Icon(Icons.auto_stories_rounded),
            label: Text('$page / $pageCount'),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.text_decrease),
            onPressed: c.fontSize <= 22
                ? null
                : () async {
                    await c.settings(
                      size: (c.fontSize - 2).clamp(22, 48).toDouble(),
                    );
                    if (mounted) setState(() {});
                  },
          ),
          IconButton(
            icon: const Icon(Icons.text_increase),
            onPressed: c.fontSize >= 48
                ? null
                : () async {
                    await c.settings(
                      size: (c.fontSize + 2).clamp(22, 48).toDouble(),
                    );
                    if (mounted) setState(() {});
                  },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final usable = ready && c.error == null;
    return ModernScaffold(
      title: 'dua_book'.tr,
      back: widget.appBackButton ?? true,
      actions: [
        PageLanguageButton(
          section: 'dua_book',
          onChanged: () => setState(() => lang = PageLanguage.of('dua_book')),
        ),
        IconButton(
          icon: const Icon(Icons.search_rounded),
          onPressed: usable ? navigate : null,
        ),
        IconButton(
          icon: const Icon(Icons.bookmarks_outlined),
          onPressed: usable ? () => navigate(saved: true) : null,
        ),
      ],
      bottomBar: usable
          ? ModernPagerBar(
              previousLabel: 'collection_previous'.tr,
              nextLabel: 'collection_next'.tr,
              onPrevious: page <= 1 ? null : () => turn(-1),
              onNext: page >= pageCount ? null : () => turn(1),
            )
          : null,
      body: !ready
          ? const ModernLoader()
          : c.error != null
          ? ModernErrorState(
              message: modernText(const [
                'Unable to load the book',
                'किताब लोड नहीं हुई',
                'કિતાબ લોડ થઈ નથી',
                'کتاب لوڈ نہیں ہو سکی',
                'تعذر تحميل الكتاب',
                'Imeshindikana kupakia kitabu',
              ]),
              onRetry: () {
                setState(() => ready = false);
                load();
              },
            )
          : Column(
              children: [
                toolbar(),
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(end: page / pageCount),
                  duration: AppMotion.base,
                  builder: (context, value, _) =>
                      LinearProgressIndicator(value: value, minHeight: 2),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: pager,
                    itemCount: pageCount,
                    onPageChanged: changed,
                    itemBuilder: (context, index) => bookPage(index + 1),
                  ),
                ),
              ],
            ),
    );
  }
}
