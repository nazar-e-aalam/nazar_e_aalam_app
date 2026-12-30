// ignore_for_file: deprecated_member_use
import 'package:nazar_e_alam/view/base/modern/page_language.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:nazar_e_alam/controller/quran_settings_controller.dart';
import 'package:nazar_e_alam/data/api/api_client.dart';
import 'package:nazar_e_alam/helper/route_helper.dart';
import 'package:nazar_e_alam/theme/app_design.dart';
import 'package:nazar_e_alam/util/images.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';
import 'package:nazar_e_alam/view/screens/dhikr/local%20stroge%20dhikr/user_added_dikir_list_widget.dart';
import 'package:nazar_e_alam/view/screens/dua/local%20stroge%20dua/user_added_dua_list_widget.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef Json = Map<String, dynamic>;
const languages = {
  'en': 'English',
  'gu': 'ગુજરાતી',
  'hi': 'हिन्दी',
  'ur': 'اردو',
  'ar': 'العربية',
  'sw': 'Kiswahili',
};
String language(String? code) => switch (code) {
  'guj' => 'gu',
  'hin' => 'hi',
  'gu' || 'hi' || 'ur' || 'ar' || 'sw' => code!,
  _ => 'en',
};
String clean(dynamic v) => v is String ? v.trim() : '';
Json object(dynamic v) => v is Map ? Map<String, dynamic>.from(v) : {};
List<Json> objects(dynamic v) =>
    v is List ? v.whereType<Map>().map(object).toList() : [];
String localized(dynamic v, String lang, {bool fallback = true}) {
  if (v is String) return clean(v);
  final m = object(v);
  final s = clean(m[lang]);
  return s.isNotEmpty || !fallback ? s : clean(m['en']);
}

String flat(Json v, String lang, String field, {bool fallback = true}) {
  final prefix = lang == 'gu'
      ? 'guj'
      : lang == 'hi'
      ? 'hin'
      : lang;
  final s = clean(v['${prefix}_$field']);
  return s.isNotEmpty || !fallback ? s : clean(v['en_$field']);
}

String name(Json v, String lang) => v.containsKey('title')
    ? localized(v['title'], lang)
    : flat(v, lang, 'short_name');
String identity(Json v, String kind) => '$kind:${v['id']}';

class CollectionScreen extends StatefulWidget {
  final bool dhikr, modern, appBackButton;
  const CollectionScreen({
    super.key,
    required this.dhikr,
    required this.modern,
    required this.appBackButton,
  });
  @override
  State<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends State<CollectionScreen> {
  final prefs = Get.find<SharedPreferences>();
  final api = Get.find<ApiClient>();
  final scroll = ScrollController();
  final search = TextEditingController();
  final data = <String, List<Json>>{};
  final errors = <String>{};
  final loading = <String>{};
  List<String> get endpoints =>
      widget.dhikr ? ['dhikrs'] : ['masnoon-duas', 'duas', 'dua-categories'];
  bool favorites = false;
  late Set<String> saved = (prefs.getStringList('collection.saved.v1') ?? [])
      .toSet();
  String get section => widget.dhikr ? 'dhikr' : 'dua';
  String get lang => PageLanguage.of(section);
  @override
  void initState() {
    super.initState();
    for (final endpoint in endpoints) {
      load(endpoint);
    }
  }

  @override
  void dispose() {
    scroll.dispose();
    search.dispose();
    super.dispose();
  }

  Future<void> load(String endpoint, {bool refresh = false}) async {
    if (loading.contains(endpoint)) return;
    setState(() {
      loading.add(endpoint);
      errors.remove(endpoint);
    });
    try {
      final rows = <Json>[];
      int skip = 0;
      while (true) {
        final r = await api.getData(
          endpoint,
          query: endpoint == 'dua-categories'
              ? null
              : {'limit': 500, 'skip': skip},
          cacheDuration: const Duration(hours: 1),
          offlineFallback: true,
          forceRefresh: refresh,
        );
        if (r.statusCode != 200) throw StateError('HTTP ${r.statusCode}');
        final body = r.body;
        if (body is! List && (body is! Map || body['items'] is! List)) {
          throw const FormatException('Invalid collection');
        }
        final batch = objects(body is List ? body : body['items']);
        rows.addAll(batch);
        final total = object(object(body)['meta'])['total'];
        if (body is List ||
            batch.isEmpty ||
            total is! num ||
            rows.length >= total) {
          break;
        }
        skip += batch.length;
      }
      if (mounted) setState(() => data[endpoint] = rows);
    } catch (_) {
      if (mounted) setState(() => errors.add(endpoint));
    } finally {
      if (mounted) setState(() => loading.remove(endpoint));
    }
  }

  Future<void> refresh() async {
    await Future.wait(endpoints.map((e) => load(e, refresh: true)));
  }

  void toggle(Json item, String kind) {
    final key = identity(item, kind);
    setState(() {
      if (!saved.add(key)) saved.remove(key);
    });
    prefs.setStringList('collection.saved.v1', saved.toList());
  }

  Future<void> open(List<Json> rows, int index, String kind) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CollectionReader(
          rows: rows,
          index: index,
          kind: kind,
          modern: widget.modern,
        ),
      ),
    );
    if (mounted) {
      setState(
        () =>
            saved = (prefs.getStringList('collection.saved.v1') ?? []).toSet(),
      );
    }
  }

  void personal() {
    Get.to(
      () => ModernScaffold(
        title: (widget.dhikr ? 'added_dhikr' : 'added_dua').tr,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            onPressed: () => Get.toNamed(
              widget.dhikr ? RouteHelper.addDhikr : RouteHelper.duaAdd,
            ),
          ),
        ],
        body: widget.dhikr
            ? const UserAddedDikirWidget()
            : const UserAddedDuaWidget(),
      ),
    );
  }

  Widget tile(List<Json> rows, int i, String kind) {
    final v = rows[i];
    final p = AppPalette.of(context);
    final ar = kind == 'masnoon-duas'
        ? clean(
            (objects(object(v['content'])['recitations']).isEmpty
                ? <String, dynamic>{}
                : objects(object(v['content'])['recitations']).first)['arabic'],
          )
        : flat(v, 'ar', 'full_name', fallback: false);
    final marked = saved.contains(identity(v, kind));
    return ModernListItem(
      index: i + 1,
      title: name(v, lang),
      arabic: ar,
      margin: const EdgeInsets.only(bottom: 10),
      onTap: () => open(rows, i, kind),
      trailingWidget: IconButton(
        visualDensity: VisualDensity.compact,
        onPressed: () => toggle(v, kind),
        icon: AnimatedSwitcher(
          duration: AppMotion.fast,
          transitionBuilder: (child, animation) =>
              ScaleTransition(scale: animation, child: child),
          child: Icon(
            marked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
            key: ValueKey(marked),
            color: p.accent,
          ),
        ),
      ),
    );
  }

  Future<void> categoryPage(Json c, List<Json> rows) async {
    await Get.to(
      () => CollectionCategoryPage(
        title: localized(c['title'], lang),
        rows: rows,
        modern: widget.modern,
      ),
    );
    if (mounted) {
      setState(
        () =>
            saved = (prefs.getStringList('collection.saved.v1') ?? []).toSet(),
      );
    }
  }

  Widget categoryCard(Json c, List<Json> rows, int i) {
    final p = AppPalette.of(context);
    const icons = [
      Icons.nights_stay_outlined,
      Icons.mosque,
      Icons.water_drop_outlined,
      Icons.wb_twilight,
      Icons.home_outlined,
      Icons.restaurant_outlined,
      Icons.directions_car_outlined,
      Icons.favorite_border,
      Icons.local_florist_outlined,
      Icons.public,
      Icons.volunteer_activism_outlined,
      Icons.cloud_outlined,
      Icons.spa_outlined,
      Icons.campaign_outlined,
      Icons.auto_awesome_outlined,
    ];
    return ModernCard(
      framed: true,
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(12),
      onTap: () => categoryPage(c, rows),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ModernIconBadge(icon: icons[i % icons.length], size: 36),
              const Spacer(),
              Text('${rows.length}', style: AppType.caption(p)),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Text(
              localized(c['title'], lang),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppType.title(p).copyWith(fontSize: 13.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget heading(String title, {String? count}) => ModernSectionHeader(
    title: title,
    trailing: count,
    padding: const EdgeInsets.fromLTRB(0, 14, 0, 12),
  );

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final q = search.text.trim().toLowerCase();
    final categories = data['dua-categories'] ?? [];
    final masnoon = data['masnoon-duas'] ?? [];
    final kinds = widget.dhikr ? ['dhikrs'] : ['masnoon-duas', 'duas'];
    List<Json> filtered(String k) => (data[k] ?? [])
        .where(
          (v) =>
              (!favorites || saved.contains(identity(v, k))) &&
              (q.isEmpty ||
                  languages.keys.any(
                    (l) => name(v, l).toLowerCase().contains(q),
                  )),
        )
        .toList();
    final browsing = q.isEmpty && !favorites;
    final total = kinds.fold<int>(0, (n, k) => n + (data[k]?.length ?? 0));

    Widget box(Widget child) => SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      sliver: SliverToBoxAdapter(child: child),
    );

    return ModernScaffold(
      title: widget.dhikr ? 'all_dhikr'.tr : 'all_duas'.tr,
      back: widget.appBackButton,
      actions: [
        PageLanguageButton(section: section, onChanged: () => setState(() {})),
        IconButton(
          tooltip: 'collection_saved'.tr,
          icon: Icon(
            favorites ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
          ),
          onPressed: () => setState(() => favorites = !favorites),
        ),
      ],
      body: Builder(
        builder: (context) {
          final sections = <Widget>[];
          for (final k in kinds) {
            final rows = filtered(k);
            sections.add(
              box(
                heading(
                  (k == 'masnoon-duas'
                          ? 'collection_masnoon'
                          : k == 'duas'
                          ? 'collection_general'
                          : 'all_dhikr')
                      .tr,
                  count: '${rows.length}',
                ),
              ),
            );
            if (rows.isEmpty && !loading.contains(k)) {
              sections.add(
                box(Text('collection_empty'.tr, style: AppType.muted(p))),
              );
            }
            sections.add(
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList.builder(
                  itemCount: rows.length,
                  itemBuilder: (_, i) =>
                      Reveal(index: i, enabled: i < 8, child: tile(rows, i, k)),
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: refresh,
            child: CustomScrollView(
              controller: scroll,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                const SliverToBoxAdapter(child: SizedBox(height: 16)),
                if (browsing)
                  box(
                    ModernHero(
                      svg: widget.dhikr ? Images.Icon_Dikir : Images.Icon_Dua,
                      title: widget.dhikr
                          ? 'all_dhikr'.tr
                          : 'collection_masnoon'.tr,
                      subtitle: widget.dhikr
                          ? '$total · ${'all_dhikr'.tr}'
                          : '$total · ${'all_duas'.tr}\n${categories.length} · ${'collection_occasions'.tr}',
                    ),
                  ),
                box(
                  ModernSearchField(
                    controller: search,
                    hint: 'collection_search'.tr,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                if (browsing)
                  box(
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () =>
                                      setState(() => favorites = true),
                                  icon: const Icon(Icons.bookmark_border),
                                  label: Text('collection_saved'.tr),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: personal,
                                  icon: const Icon(Icons.edit_note),
                                  label: Text(
                                    (widget.dhikr ? 'added_dhikr' : 'added_dua')
                                        .tr,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          for (final k in kinds)
                            for (final v in (data[k] ?? []).where(
                              (v) =>
                                  identity(v, k) ==
                                  prefs.getString('collection.recent.$k'),
                            ))
                              Padding(
                                padding: const EdgeInsets.only(top: 12),
                                child: ModernListItem(
                                  index: 0,
                                  leading: const ModernIconBadge(
                                    icon: Icons.history_rounded,
                                  ),
                                  title: 'collection_continue'.tr,
                                  subtitle: name(v, lang),
                                  margin: EdgeInsets.zero,
                                  onTap: () =>
                                      open(data[k]!, data[k]!.indexOf(v), k),
                                ),
                              ),
                        ],
                      ),
                    ),
                  ),
                if (loading.isNotEmpty) box(const ModernLoader()),
                if (errors.isNotEmpty)
                  box(
                    TextButton.icon(
                      onPressed: refresh,
                      icon: const Icon(Icons.refresh),
                      label: Text('collection_retry'.tr),
                    ),
                  ),
                if (!widget.dhikr && browsing && categories.isNotEmpty) ...[
                  box(
                    heading(
                      'collection_occasions'.tr,
                      count: '${categories.length}',
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverGrid.builder(
                      itemCount: categories.length,
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 240,
                            mainAxisExtent: 112,
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                          ),
                      itemBuilder: (_, i) => categoryCard(
                        categories[i],
                        masnoon
                            .where(
                              (v) => v['category_id'] == categories[i]['id'],
                            )
                            .toList(),
                        i,
                      ),
                    ),
                  ),
                ],
                ...sections,
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 24 + MediaQuery.paddingOf(context).bottom,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class CollectionCategoryPage extends StatefulWidget {
  final String title;
  final List<Json> rows;
  final bool modern;
  const CollectionCategoryPage({
    super.key,
    required this.title,
    required this.rows,
    required this.modern,
  });
  @override
  State<CollectionCategoryPage> createState() => _CollectionCategoryPageState();
}

class _CollectionCategoryPageState extends State<CollectionCategoryPage> {
  final prefs = Get.find<SharedPreferences>();

  @override
  Widget build(BuildContext context) {
    final lang = PageLanguage.of(
      widget.rows.isNotEmpty && widget.rows.first['content'] != null
          ? 'dua'
          : 'dhikr',
    );
    final saved = (prefs.getStringList('collection.saved.v1') ?? []).toSet();
    return ModernScaffold(
      title: widget.title,
      body: widget.rows.isEmpty
          ? ModernEmptyState(
              icon: Icons.menu_book_outlined,
              title: 'collection_empty'.tr,
            )
          : Builder(
              builder: (context) => ModernAnimatedList(
                padding: ModernStyle.page(context),
                itemCount: widget.rows.length,
                itemBuilder: (context, i) => ModernListItem(
                  index: i + 1,
                  title: name(widget.rows[i], lang),
                  margin: const EdgeInsets.only(bottom: 10),
                  trailingWidget:
                      saved.contains(identity(widget.rows[i], 'masnoon-duas'))
                      ? Icon(
                          Icons.bookmark_rounded,
                          color: Theme.of(context).primaryColor,
                        )
                      : null,
                  onTap: () async {
                    await Get.to(
                      () => CollectionReader(
                        rows: widget.rows,
                        index: i,
                        kind: 'masnoon-duas',
                        modern: widget.modern,
                      ),
                    );
                    if (mounted) setState(() {});
                  },
                ),
              ),
            ),
    );
  }
}

class CollectionReader extends StatefulWidget {
  final List<Json> rows;
  final int index;
  final String kind;
  final bool modern;
  const CollectionReader({
    super.key,
    required this.rows,
    required this.index,
    required this.kind,
    required this.modern,
  });
  @override
  State<CollectionReader> createState() => _CollectionReaderState();
}

class _CollectionReaderState extends State<CollectionReader> {
  final prefs = Get.find<SharedPreferences>();
  late int index = widget.index;
  int direction = 1;
  String get section => widget.kind == 'dhikrs' ? 'dhikr' : 'dua';
  late String lang = PageLanguage.of(section);
  late Set<String> saved = (prefs.getStringList('collection.saved.v1') ?? [])
      .toSet();
  Json get item => widget.rows[index];
  String get key => identity(item, widget.kind);
  @override
  void initState() {
    super.initState();
    remember();
  }

  void remember() {
    prefs.setString('collection.recent.${widget.kind}', key);
  }

  void move(int delta) {
    final next = index + delta;
    if (next < 0 || next >= widget.rows.length) return;
    setState(() {
      direction = delta;
      index = next;
    });
    remember();
  }

  Widget block(
    String label,
    String value, {
    bool rtl = false,
    bool arabic = false,
  }) {
    final settings = Get.find<SettingsController>();
    return ModernTextBlock(
      label: label.tr,
      text: value,
      arabic: arabic,
      rtl: rtl,
      copy: true,
      fontSize: arabic ? settings.arabicFontSize.value : null,
      fontFamily: arabic ? settings.selectedArabicFont.fontFamily : null,
    );
  }

  List<Widget> structured(Json content) {
    final out = <Widget>[];
    final rtl = lang == 'ar' || lang == 'ur';
    void add(String label, dynamic value) {
      final s = localized(value, lang);
      if (s.isNotEmpty) out.add(block(label, s, rtl: rtl));
    }

    add('collection_occasion', content['occasion']);
    for (final r in objects(content['recitations'])) {
      add('collection_recitation', r['label']);
      final ar = clean(r['arabic']);
      if (ar.isNotEmpty) {
        out.add(block('collection_arabic', ar, rtl: true, arabic: true));
      }
      if (lang != 'ar') add('collection_pronunciation', r['transliteration']);
      add('collection_meaning', r['meaning']);
      add('collection_repetition', object(r['repetition'])['description']);
    }
    for (final field in [
      'instructions',
      'steps',
      'virtues_and_benefits',
      'notes',
    ]) {
      for (final r in objects(content[field])) {
        add(
          field == 'virtues_and_benefits'
              ? 'collection_fazilat'
              : field == 'notes'
              ? 'collection_notes'
              : 'collection_instructions',
          r['text'],
        );
      }
    }
    for (final r in objects(content['nested_sections'])) {
      add('collection_section', r['title']);
      out.addAll(structured(r));
    }
    for (final r in objects(content['references'])) {
      final s = [
        clean(r['source_book']),
        clean(r['details']),
      ].where((v) => v.isNotEmpty).join(' · ');
      if (s.isNotEmpty) out.add(block('collection_reference', s));
    }
    return out;
  }

  void toggleSaved() {
    setState(() {
      if (!saved.add(key)) saved.remove(key);
    });
    prefs.setStringList('collection.saved.v1', saved.toList());
  }

  void share() {
    final masnoon = widget.kind == 'masnoon-duas';
    final ar = flat(item, 'ar', 'full_name', fallback: false);
    final rec = flat(item, lang, 'full_name', fallback: false);
    final text = masnoon
        ? objects(object(item['content'])['recitations'])
              .map((r) => clean(r['arabic']))
              .join('\n')
        : [ar, rec].where((s) => s.isNotEmpty).toSet().join('\n');
    SharePlus.instance.share(ShareParams(text: '${name(item, lang)}\n$text'));
  }

  Widget page(BuildContext context) {
    final rtl = lang == 'ar' || lang == 'ur';
    final ar = flat(item, 'ar', 'full_name', fallback: false);
    final rec = flat(item, lang, 'full_name', fallback: false);
    final faz = flat(item, lang, 'fazilat', fallback: false);
    final masnoon = widget.kind == 'masnoon-duas';
    final p = AppPalette.of(context);
    return ListView(
      key: ValueKey<int>(index),
      primary: false,
      padding: ModernStyle.page(context),
      children: [
        ModernHero(
          title: name(item, lang),
          subtitle: '${index + 1} / ${widget.rows.length}',
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: (index + 1) / widget.rows.length,
              color: Colors.white,
              backgroundColor: Colors.white24,
              minHeight: 4,
            ),
          ),
        ),
        ModernCard(
          framed: true,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            children: [
              Expanded(
                child: Text('collection_language'.tr, style: AppType.muted(p)),
              ),
              DropdownButton<String>(
                value: lang,
                underline: const SizedBox.shrink(),
                dropdownColor: p.surface,
                items: languages.entries
                    .map(
                      (e) =>
                          DropdownMenuItem(value: e.key, child: Text(e.value)),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) {
                    setState(() => lang = v);
                    PageLanguage.save(section, v);
                  }
                },
              ),
            ],
          ),
        ),
        if (masnoon)
          ...structured(object(item['content']))
        else ...[
          if (ar.isNotEmpty)
            block('collection_arabic', ar, rtl: true, arabic: true),
          if (lang != 'ar' && rec.isNotEmpty && rec != ar)
            block('collection_recitation', rec, rtl: rtl),
          if (lang != 'ar' && rec.isEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text('collection_missing'.tr, style: AppType.muted(p)),
            ),
          if (faz.isNotEmpty) block('collection_fazilat', faz, rtl: rtl),
        ],
        if (widget.kind == 'dhikrs')
          CollectionCounter(
            key: ValueKey(key),
            id: item['id'].toString(),
            modern: widget.modern,
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return ModernScaffold(
      title: name(item, lang),
      actions: [
        IconButton(
          icon: Icon(
            saved.contains(key)
                ? Icons.bookmark_rounded
                : Icons.bookmark_border_rounded,
          ),
          onPressed: toggleSaved,
        ),
        IconButton(icon: const Icon(Icons.share_rounded), onPressed: share),
      ],
      bottomBar: ModernPagerBar(
        previousLabel: 'collection_previous'.tr,
        nextLabel: 'collection_next'.tr,
        onPrevious: index == 0 ? null : () => move(-1),
        onNext: index == widget.rows.length - 1 ? null : () => move(1),
      ),
      body: GestureDetector(
        onHorizontalDragEnd: (details) {
          final velocity = details.primaryVelocity ?? 0;
          if (velocity.abs() > 350) move(velocity < 0 ? 1 : -1);
        },
        child: AnimatedSwitcher(
          duration: AppMotion.base,
          switchInCurve: AppMotion.emphasized,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: Offset(
                  child.key == ValueKey<int>(index)
                      ? 0.08 * direction
                      : -0.08 * direction,
                  0,
                ),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          ),
          child: KeyedSubtree(
            key: ValueKey<int>(index),
            child: Builder(builder: (context) => page(context)),
          ),
        ),
      ),
    );
  }
}

class CollectionCounter extends StatefulWidget {
  final String id;
  final bool modern;
  const CollectionCounter({super.key, required this.id, required this.modern});
  @override
  State<CollectionCounter> createState() => _CollectionCounterState();
}

class _CollectionCounterState extends State<CollectionCounter> {
  final prefs = Get.find<SharedPreferences>();
  late int count = prefs.getInt(widget.id) ?? 0;
  late int target = prefs.getInt('collection.target.${widget.id}') ?? 33;

  void change(int value) {
    final previous = count;
    setState(() => count = value < 0 ? 0 : value);
    prefs.setInt(widget.id, count);
    if (count > previous) {
      if (target > 0 && count % target == 0) {
        HapticFeedback.mediumImpact();
      } else {
        HapticFeedback.selectionClick();
      }
    }
  }

  Future<void> reset() async {
    final ok = await showModernConfirm(
      context,
      title: 'collection_reset'.tr,
      message: '$count → 0',
      confirm: 'collection_reset'.tr,
      cancel: 'collection_cancel'.tr,
    );
    if (mounted && ok) change(0);
  }

  void choose(int n) {
    setState(() => target = n);
    prefs.setInt('collection.target.${widget.id}', n);
  }

  @override
  Widget build(BuildContext context) => ModernCounter(
    label: 'collection_count'.tr,
    count: count,
    target: target,
    onTarget: choose,
    onReset: reset,
    onIncrement: () => change(count + 1),
    onDecrement: () => change(count - 1),
  );
}
