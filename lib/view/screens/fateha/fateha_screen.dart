// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math' as math;
import 'package:nazar_e_alam/util/app_constants.dart';
import '../../../data/model/fateha_model.dart';
import '../../../data/repository/fateha_repository.dart';
import 'package:nazar_e_alam/view/base/custom_app_bar.dart';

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
  final _scroll = ScrollController();
  final _anchors = <int, GlobalKey>{};
  double _scale = 1, _progress = 0;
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
  bool get modern => widget.layout == FatehaLayout.modern;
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
    if (!const ['auto', 'ar', 'gu', 'hi', 'en', 'ur', 'sw'].contains(_script)){
      _script = 'auto';}
    _future = FatehaRepository().load();
    _scroll.addListener(_updateProgress);
  }

  void _updateProgress() {
    if (!_scroll.hasClients || !_scroll.position.hasContentDimensions) return;
    final max = _scroll.position.maxScrollExtent;
    final next = max > 0
        ? (_scroll.offset / max).clamp(0.0, 1.0).toDouble()
        : 0.0;
    if ((next - _progress).abs() > .005 && mounted) {
      setState(() => _progress = next);
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _retry() {
    FatehaRepository.clearCache();
    setState(() {
      _future = FatehaRepository().load();
      _progress = 0;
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
            leading: Text('${i + 1}'),
            title: Text(
              doc.sections[i].localizedTitle(language, doc.defaultLanguage),
            ),
            onTap: () => Navigator.pop(ctx, i),
          ),
        ),
      ),
    );
    if (!mounted || index == null) return;
    final target = _anchors[index]?.currentContext;
    if (target != null && target.mounted) {
      await Scrollable.ensureVisible(
        target,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    }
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = theme.colorScheme;
    return Scaffold(
      appBar: CustomAppBar(
        isBackButtonExist: widget.appBackButton,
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
      ),
      body: SafeArea(
        top: false,
        child: FutureBuilder<FatehaDocument>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError || !snapshot.hasData) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.error_outline, color: c.error, size: 36),
                      const SizedBox(height: 12),
                      Text(
                        tr([
                          'Unable to load Fateha',
                          'फ़ातिहा लोड नहीं हुई',
                          'ફાતિહા લોડ થઈ નથી',
                          'فاتحہ لوڈ نہیں ہو سکی',
                          'تعذر تحميل الفاتحة',
                          'Imeshindikana kupakia Fatiha',
                        ]),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: _retry,
                        child: Text(
                          tr([
                            'Retry',
                            'फिर कोशिश करें',
                            'ફરી પ્રયાસ કરો',
                            'دوبارہ کوشش کریں',
                            'إعادة المحاولة',
                            'Jaribu tena',
                          ]),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }
            final doc = snapshot.requireData;
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: tr([
                          'Contents',
                          'विषय सूची',
                          'વિષયસૂચિ',
                          'فہرست',
                          'المحتويات',
                          'Yaliyomo',
                        ]),
                        onPressed: () => _contents(doc),
                        icon: const Icon(Icons.format_list_numbered),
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
                        onPressed: _scale <= .8
                            ? null
                            : () => setState(
                                () => _scale = (_scale - .1)
                                    .clamp(.8, 1.8)
                                    .toDouble(),
                              ),
                        icon: const Icon(Icons.text_decrease),
                      ),
                      Text('${(_scale * 100).round()}%'),
                      IconButton(
                        tooltip: tr([
                          'Larger text',
                          'बड़ा अक्षर',
                          'મોટા અક્ષર',
                          'بڑا متن',
                          'تكبير الخط',
                          'Maandishi makubwa',
                        ]),
                        onPressed: _scale >= 1.8
                            ? null
                            : () => setState(
                                () => _scale = (_scale + .1)
                                    .clamp(.8, 1.8)
                                    .toDouble(),
                              ),
                        icon: const Icon(Icons.text_increase),
                      ),
                    ],
                  ),
                ),
                LinearProgressIndicator(value: _progress, minHeight: 2),
                Expanded(
                  child: SelectionArea(
                    child: SingleChildScrollView(
                      controller: _scroll,
                      padding: EdgeInsets.fromLTRB(
                        modern ? 16 : 12,
                        16,
                        modern ? 16 : 12,
                        28,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 760),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (var i = 0; i < doc.sections.length; i++)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 16),
                                  child: CustomPaint(
                                    foregroundPainter: _FatehaFrame(
                                      c.primary.withValues(alpha: .35),
                                      modern,
                                    ),
                                    child: Container(
                                      key: _anchors.putIfAbsent(
                                        i,
                                        () => GlobalKey(),
                                      ),

                                      padding: EdgeInsets.all(modern ? 22 : 16),
                                      decoration: BoxDecoration(
                                        color: c.surface,
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                          color: c.outlineVariant,
                                        ),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Divider(
                                                  color: c.outlineVariant,
                                                ),
                                              ),
                                              Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 12,
                                                    ),
                                                child: Text(
                                                  '${i + 1}',
                                                  style: TextStyle(
                                                    color: c.primary,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                              Expanded(
                                                child: Divider(
                                                  color: c.outlineVariant,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 12),
                                          Text(
                                            doc.sections[i].localizedTitle(
                                              language,
                                              doc.defaultLanguage,
                                            ),
                                            textAlign: TextAlign.center,
                                            textDirection:
                                                language == 'ar' ||
                                                    language == 'ur'
                                                ? TextDirection.rtl
                                                : TextDirection.ltr,
                                            style: theme.textTheme.titleLarge
                                                ?.copyWith(
                                                  color: c.primary,
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 21 * _scale,
                                                ),
                                          ),
                                          const SizedBox(height: 18),
                                          for (final item
                                              in doc.sections[i].items)
                                            _FatehaItemView(
                                              item: item,
                                              language: language,
                                              recitationLanguage:
                                                  recitationLanguage,
                                              fallback: doc.defaultLanguage,
                                              scale: _scale,
                                              modern: modern,
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _FatehaItemView extends StatelessWidget {
  final FatehaItem item;
  final String language, fallback, recitationLanguage;
  final double scale;
  final bool modern;
  const _FatehaItemView({
    required this.item,
    required this.language,
    required this.recitationLanguage,
    required this.fallback,
    required this.scale,
    required this.modern,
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
    if (separator){
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Expanded(child: Divider(color: c.outlineVariant)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Icon(Icons.auto_awesome, size: 14, color: c.primary),
            ),
            Expanded(child: Divider(color: c.outlineVariant)),
          ],
        ),
      );}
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
        fontFamily: switch (selected) {
          'ar' => recitation ? 'AmiriQuran' : 'NotoNaskhArabic',
          'gu' => 'NotoSansGujarati',
          'hi' => 'NotoSansDevanagari',
          'ur' => 'NotoNastaliqUrdu',
          _ => 'Roboto',
        },
        fontFamilyFallback: const [
          'NotoNaskhArabic',
          'NotoSansArabic',
          'NotoSansGujarati',
          'NotoSansDevanagari',
        ],
      ),
    );
    return Padding(
      padding: EdgeInsets.only(bottom: separator ? 12 : 18),
      child: instruction && modern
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

class _FatehaFrame extends CustomPainter {
  final Color color;
  final bool modern;
  _FatehaFrame(this.color, this.modern);
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = .8;
    final rect = Offset.zero & size;
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.deflate(5), const Radius.circular(15)),
      p,
    );
    if (!modern) return;
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.deflate(9), const Radius.circular(12)),
      p,
    );
    for (final center in [
      const Offset(15, 15),
      Offset(size.width - 15, 15),
      Offset(15, size.height - 15),
      Offset(size.width - 15, size.height - 15),
    ]) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      for (var i = 0; i < 8; i++) {
        canvas.drawOval(
          Rect.fromCenter(center: Offset.zero, width: 5, height: 19),
          p,
        );
        canvas.rotate(math.pi / 4);
      }
      canvas.drawCircle(Offset.zero, 3, p);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _FatehaFrame oldDelegate) =>
      oldDelegate.color != color || oldDelegate.modern != modern;
}
