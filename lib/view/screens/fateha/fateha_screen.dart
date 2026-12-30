// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nazar_e_alam/util/app_constants.dart';
import 'package:nazar_e_alam/util/app_fonts.dart';

import '../../../data/model/fateha_model.dart';
import '../../../data/repository/fateha_repository.dart';

import 'package:nazar_e_alam/theme/app_design.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';

enum FatehaLayout { classic, modern }

class FatehaScreen extends StatefulWidget {
  final FatehaLayout layout;
  final bool appBackButton;
  const FatehaScreen({
    super.key,
    this.layout = FatehaLayout.classic,
    this.appBackButton = true,
  });
  @override
  State<FatehaScreen> createState() => _FatehaScreenState();
}

class _FatehaScreenState extends State<FatehaScreen> {
  late Future<FatehaDocument> _future;
  final _pages = PageController();
  int _page = 0;
  double _scale = 1;
  final _prefs = Get.find<SharedPreferences>();
  late String _script;
  String get recitationLanguage =>
      const ['gu', 'hi', 'ur'].contains(language) ? language : 'ar';
  String get appLanguage => switch (Get.locale?.languageCode) {
    'guj' => 'gu',
    'hin' => 'hi',
    final String code => code,
    _ => 'gu',
  };
  String get language => _script == 'auto' ? appLanguage : _script;
  String tr(List<String> values) =>
      values[const {
            'en': 0,
            'hi': 1,
            'gu': 2,
            'ur': 3,
            'ar': 4,
            'sw': 5,
          }[appLanguage] ??
          0];
  @override
  void initState() {
    super.initState();
    _script = _prefs.getString('fateha.recitation_script') ?? 'auto';
    if (!const ['auto', 'ar', 'gu', 'hi', 'en', 'ur', 'sw'].contains(_script)) {
      _script = 'auto';
    }
    _future = FatehaRepository().load();
  }

  void _turn(int page) => _pages.animateToPage(
    page,
    duration: AppMotion.base,
    curve: AppMotion.standard,
  );

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _retry() {
    FatehaRepository.clearCache();
    setState(() {
      _future = FatehaRepository().load();
      _page = 0;
    });
  }

  Future<void> _contents(FatehaDocument doc) async {
    final index = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: doc.sections.length,
          itemBuilder: (_, i) => ListTile(
            leading: ModernIconBadge(label: '${i + 1}', size: 36),
            title: Text(
              doc.sections[i].localizedTitle(language, doc.defaultLanguage),
            ),
            onTap: () => Navigator.pop(ctx, i),
          ),
        ),
      ),
    );
    if (!mounted || index == null || !_pages.hasClients) return;
    _pages.jumpToPage(index);
  }

  Future<void> _chooseLanguage() async {
    String draft = _script;
    final selected = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: StatefulBuilder(
            builder: (context, update) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'fateha_reading_language'.tr,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text('fateha_reading_language_hint'.tr),
                const SizedBox(height: 20),
                DropdownButtonFormField<String>(
                  value: draft,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    DropdownMenuItem(
                      value: 'auto',
                      child: Text('same_as_app_language'.tr),
                    ),
                    for (final lang in AppConstants.languages)
                      DropdownMenuItem(
                        value: lang.languageCode == 'guj'
                            ? 'gu'
                            : lang.languageCode == 'hin'
                            ? 'hi'
                            : lang.languageCode,
                        child: Row(
                          children: [
                            Image.asset(lang.imageUrl!, width: 26),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                lang.languageName!,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) update(() => draft = value);
                  },
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: () => Navigator.pop(ctx, draft),
                  child: Text('onboarding_continue'.tr),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (!mounted || selected == null) return;
    setState(() => _script = selected);
    await _prefs.setString('fateha.recitation_script', selected);
  }

  void _zoom(double delta) =>
      setState(() => _scale = (_scale + delta).clamp(.8, 1.8).toDouble());

  Widget _toolbar(BuildContext context, FatehaDocument doc) {
    final p = AppPalette.of(context);
    return Container(
      color: p.surface,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Row(
        children: [
          TextButton.icon(
            onPressed: () => _contents(doc),
            icon: const Icon(Icons.format_list_numbered_rounded),
            label: Text(
              tr([
                'Contents',
                'विषय सूची',
                'વિષયસૂચિ',
                'فہرست',
                'المحتويات',
                'Yaliyomo',
              ]),
            ),
          ),
          const Spacer(),
          IconButton(
            tooltip: tr([
              'Smaller text',
              'छोटा अक्षर',
              'નાના અક્ષર',
              'چھوٹا متن',
              'تصغير الخط',
              'Maandishi madogo',
            ]),
            onPressed: _scale <= .8 ? null : () => _zoom(-.1),
            icon: const Icon(Icons.text_decrease),
          ),
          Text(
            '${_page + 1} / ${doc.sections.length}  ·  ${(_scale * 100).round()}%',
            style: AppType.muted(p),
          ),
          IconButton(
            tooltip: tr([
              'Larger text',
              'बड़ा अक्षर',
              'મોટા અક્ષર',
              'بڑا متن',
              'تكبير الخط',
              'Maandishi makubwa',
            ]),
            onPressed: _scale >= 1.8 ? null : () => _zoom(.1),
            icon: const Icon(Icons.text_increase),
          ),
        ],
      ),
    );
  }

  Widget _section(BuildContext context, FatehaDocument doc, int i) {
    final p = AppPalette.of(context);
    final section = doc.sections[i];
    final title = section.localizedTitle(language, doc.defaultLanguage);
    return ModernCard(
      framed: true,
      // Long readings stay sharp right to the edges.
      focus: false,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(child: ModernIconBadge(label: '${i + 1}', size: 36)),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            textDirection: language == 'ar' || language == 'ur'
                ? TextDirection.rtl
                : TextDirection.ltr,
            style: TextStyle(
              color: p.accent,
              fontWeight: FontWeight.w700,
              fontSize: 21 * _scale,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 18),
          for (final item in section.items)
            _FatehaItemView(
              item: item,
              language: language,
              recitationLanguage: recitationLanguage,
              fallback: doc.defaultLanguage,
              scale: _scale,
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ModernScaffold(
      back: widget.appBackButton,
      actions: [
        IconButton(
          tooltip: 'fateha_reading_language'.tr,
          icon: const Icon(Icons.translate_rounded, color: Colors.white),
          onPressed: _chooseLanguage,
        ),
      ],
      title: tr([
        'Fateha Ka Tarika',
        'फ़ातिहा का तरीक़ा',
        'ફાતિહે કા તરીકા',
        'فاتحہ کا طریقہ',
        'طريقة الفاتحة',
        'Utaratibu wa Fatiha',
      ]),
      body: FutureBuilder<FatehaDocument>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const ModernLoader();
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return ModernErrorState(
              message: tr([
                'Unable to load Fateha',
                'फ़ातिहा लोड नहीं हुई',
                'ફાતિહા લોડ થઈ નથી',
                'فاتحہ لوڈ نہیں ہو سکی',
                'تعذر تحميل الفاتحة',
                'Imeshindikana kupakia Fatiha',
              ]),
              onRetry: _retry,
            );
          }
          final doc = snapshot.requireData;
          final total = doc.sections.length;
          final page = _page.clamp(0, total - 1);
          return Column(
            children: [
              _toolbar(context, doc),
              TweenAnimationBuilder<double>(
                tween: Tween<double>(end: (page + 1) / total),
                duration: AppMotion.base,
                builder: (context, value, _) =>
                    LinearProgressIndicator(value: value, minHeight: 2),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pages,
                  itemCount: total,
                  onPageChanged: (i) => setState(() => _page = i),
                  itemBuilder: (context, i) => SelectionArea(
                    child: SingleChildScrollView(
                      key: PageStorageKey<int>(i),
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 760),
                          child: _section(context, doc, i),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              SafeArea(
                top: false,
                child: ModernPagerBar(
                  previousLabel: 'collection_previous'.tr,
                  nextLabel: 'collection_next'.tr,
                  onPrevious: page == 0 ? null : () => _turn(page - 1),
                  onNext: page >= total - 1 ? null : () => _turn(page + 1),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _FatehaItemView extends StatelessWidget {
  final FatehaItem item;
  final String language, fallback, recitationLanguage;
  final double scale;
  const _FatehaItemView({
    required this.item,
    required this.language,
    required this.recitationLanguage,
    required this.fallback,
    required this.scale,
  });
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    final recitation = const ['recitation', 'duo_durood'].contains(item.type);
    final selected = recitation ? recitationLanguage : language;
    final value = item.localizedText(selected, recitation ? 'ar' : fallback);
    final arabic = RegExp(r'[\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF]');
    final letters = RegExp(r'[A-Za-z\u0900-\u097F\u0A80-\u0AFF]');
    final rtl =
        arabic.hasMatch(value) && !letters.hasMatch(value) ||
        selected == 'ar' ||
        selected == 'ur';
    final heading = item.type == 'heading';
    final reference = item.type == 'reference';
    final instruction = item.type == 'instruction';
    final separator = item.type == 'separator';
    final size = separator
        ? 14.0
        : reference
        ? 14.0
        : instruction
        ? 16.0
        : heading
        ? 19.0
        : rtl
        ? 25.0
        : 19.0;
    if (separator) {
      return SizedBox();
    }
    final text = Text(
      value,
      textAlign: instruction || reference ? TextAlign.start : TextAlign.center,
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      style: theme.textTheme.bodyLarge?.copyWith(
        fontSize: size * scale,
        height: rtl ? 2.0 : 1.8,
        fontWeight: heading || instruction ? FontWeight.w600 : FontWeight.w400,
        color: heading || instruction || separator
            ? c.primary
            : reference
            ? c.onSurfaceVariant
            : c.onSurface,
        fontStyle: reference ? FontStyle.italic : FontStyle.normal,
        fontFamily: selected == 'ar'
            ? (recitation ? AppFonts.quran : AppFonts.traditionalArabic)
            : AppFonts.forLanguage(selected),
        fontFamilyFallback: const [
          AppFonts.traditionalArabic,
          ...AppFonts.fallback,
        ],
      ),
    );
    return Padding(
      padding: EdgeInsets.only(bottom: separator ? 12 : 18),
      child: instruction
          ? Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: c.primaryContainer.withValues(alpha: .35),
                borderRadius: BorderRadius.circular(12),
              ),
              child: text,
            )
          : text,
    );
  }
}
